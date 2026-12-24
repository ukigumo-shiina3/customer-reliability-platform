module Detection
  # Examines one customer. Every check answers found, clear or unknown, and says why.
  class Checks
    API_PERIOD = 24.hours
    BATCH_PERIOD = 7.days
    INQUIRY_PERIOD = 28.days

    def initialize(customer, now: Time.current)
      @customer = customer
      @organization = customer.organization
      @thresholds = @organization.thresholds
      @now = now
      @today = now.in_time_zone.to_date
    end

    def results
      KINDS.keys.map do |kind|
        state, summary, facts = send(kind)
        Result.new(kind:, state:, summary:, facts: (facts || {}).map { |label, value| { "label" => label, "value" => value.to_s } })
      end
    end

    private

    def no_recent_login
      last_login = @customer.daily_usages.where("login_count > 0").maximum(:date)
      since = last_login || @customer.contract_started_on
      facts = { "最後のログイン" => last_login ? day(last_login) : "記録なし" }
      return data_missing(facts) unless current?
      return [ :unknown, "契約開始日とログインの記録がどちらもありません", facts ] unless since

      days = (@today - since).to_i
      return [ :clear, last_login ? "#{days}日前にログインしています" : "契約から#{days}日です", facts ] if days < @thresholds.no_login_days

      [ :found, last_login ? "#{days}日間ログインがありません" : "契約から#{days}日間、一度もログインがありません", facts ]
    end

    def onboarding_stalled
      required = @organization.onboarding_steps
      return [ :clear, "必須の初期設定が決められていません" ] if required.empty?

      done = @customer.events.where(kind: "onboarding_step_completed").distinct.pluck(Arel.sql("details->>'step'"))
      remaining = required - done
      return [ :clear, "初期設定は完了しています" ] if remaining.empty?

      facts = { "完了" => "#{required.size}項目のうち#{required.size - remaining.size}項目",
                "残っている設定" => remaining.map { |step| @organization.label_for(step) }.join("、") }
      return data_missing(facts) unless current?
      return [ :unknown, "契約開始日がわかりません", facts ] unless (started_on = @customer.contract_started_on)

      days = (@today - started_on).to_i
      facts = { "契約開始日" => day(started_on), **facts }
      return [ :clear, "契約から#{days}日で、設定を進めている期間です", facts ] if days < @thresholds.onboarding_days

      [ :found, "契約から#{days}日たっても、初期設定が#{remaining.size}項目残っています", facts ]
    end

    # Compares two periods that end yesterday, because today is not over.
    def usage_declining
      length = @thresholds.usage_period_days
      days = UsageHistory.new(@customer).days((@today - length * 2)..(@today - 1))
      return data_missing unless current?
      return [ :unknown, "比べるために必要な#{length * 2}日分のデータがまだありません" ] unless days.all? { |d| d.coverage == :complete }

      previous, recent = days.each_slice(length).map { |period| period.sum { |d| d.usage.login_count } }
      facts = { "直近#{length}日のログイン" => "#{recent}回", "その前の#{length}日のログイン" => "#{previous}回" }
      return [ :clear, "以前から利用が少なく、減少とはいえません", facts ] if previous < @thresholds.usage_min_logins

      # Rounded down, so that a figure below the limit is never shown as reaching it.
      drop = ((previous - recent) * 100.0 / previous).floor
      return [ :clear, drop.positive? ? "減少は#{drop}%で、基準の範囲内です" : "利用は減っていません", facts ] if drop < @thresholds.usage_drop_percent

      [ :found, "ログインが#{drop}%減っています", facts ]
    end

    def api_failing
      return data_missing unless current?

      requests = @customer.events.where(kind: "api_request", occurred_at: (@now - API_PERIOD)..@now)
      total = requests.count
      return [ :clear, "24時間以内のAPIの利用はありません" ] if total.zero?

      failed = requests.where("(details->>'status')::integer >= 500")
      failures = failed.count
      percent = (failures * 100.0 / total).floor(1)
      facts = { "24時間のAPI呼び出し" => "#{total}回", "失敗" => "#{failures}回（#{percent}%）" }
      if failures < @thresholds.api_min_failures || percent < @thresholds.api_failure_percent
        return [ :clear, failures.zero? ? "失敗はありません" : "失敗は基準の範囲内です", facts ]
      end

      facts["失敗が多いAPI"] = failed.group(Arel.sql("details->>'path'")).count.max_by(&:last).first
      facts["最初の失敗"] = time(failed.minimum(:occurred_at))
      [ :found, "24時間でAPIが#{failures}回失敗しています（#{percent}%）", facts ]
    end

    # A job that succeeded after its failure needs no attention.
    def batch_failing
      return data_missing unless current?

      runs = @customer.events.where(kind: "batch_finished", occurred_at: (@now - BATCH_PERIOD)..@now)
      latest = runs.order(Arel.sql("details->>'job_name'"), occurred_at: :desc, id: :desc)
        .select("DISTINCT ON (details->>'job_name') events.*")
      failed = latest.select { |run| run.details["status"] == "failed" }
      return [ :clear, "失敗したままの処理はありません" ] if failed.empty?

      run = failed.max_by(&:occurred_at)
      name = @organization.label_for(run.details["job_name"])
      failures = runs.where("details->>'job_name' = ? AND details->>'status' = 'failed'", run.details["job_name"]).count
      facts = { "処理" => failed.map { |other| @organization.label_for(other.details["job_name"]) }.join("、"),
                "最後の失敗" => time(run.occurred_at), "7日間の失敗" => "#{failures}回",
                "内容" => run.details["message"], "リクエストID" => run.request_id }.compact
      [ :found, "「#{name}」が失敗したままです", facts ]
    end

    def repeated_inquiries
      counts = @customer.inquiries.where(received_at: (@now - INQUIRY_PERIOD)..@now).group(:category).count
      category, count = counts.max_by(&:last)
      return [ :clear, "28日以内の問い合わせはありません" ] unless category

      facts = { "種類" => Inquiry::CATEGORY_LABELS.fetch(category), "28日間の件数" => "#{count}件" }
      return [ :clear, "同じ種類の問い合わせは#{count}件までです", facts ] if count < @thresholds.repeated_inquiries

      [ :found, "「#{Inquiry::CATEGORY_LABELS.fetch(category)}」の問い合わせが28日間で#{count}件あります", facts ]
    end

    def unresolved_inquiry
      overdue = @customer.inquiries.unfinished.where(received_at: ..(@now - @thresholds.unresolved_days.days)).order(:received_at).to_a
      return [ :clear, "#{@thresholds.unresolved_days}日以上解決していない問い合わせはありません" ] if overdue.empty?

      oldest = overdue.first
      days = ((@now - oldest.received_at) / 1.day).floor
      [ :found, "「#{oldest.subject}」が#{days}日間解決していません",
        { "受付" => time(oldest.received_at), "解決していない問い合わせ" => "#{overdue.size}件" } ]
    end

    def current?
      @current ||= @customer.data_status(now: @now)
      @current == :fresh
    end

    def data_missing(facts = {})
      received = @customer.last_received_at
      [ :unknown, received ? "#{time(received)}から利用データが届いていません" : "利用データがまだ届いていません", facts ]
    end

    def day(date)
      date.strftime("%Y/%-m/%-d")
    end

    def time(value)
      value.in_time_zone.strftime("%Y/%-m/%-d %H:%M")
    end
  end
end
