require "zlib"

module Demo
  # Simulates the attendance service: the events that everyday use of it produces.
  # The same customer, day and `now` always give the same events. The stories are placed
  # around `now`; `until_time` lets everyday use continue after it.
  class Service
    HISTORY_DAYS = 60
    MAX_SIMULATED_USERS = 6
    ONBOARDING_STEPS = %w[company_profile employee_import work_rules approval_flow first_closing].freeze
    LABELS = {
      "company_profile" => "会社情報の登録", "employee_import" => "従業員の登録", "work_rules" => "勤務ルールの設定",
      "approval_flow" => "承認の流れの設定", "first_closing" => "初回の月次締め",
      "attendance" => "勤怠の打刻", "leave_request" => "休暇申請", "csv_import" => "CSV取り込み",
      "report" => "集計レポート", "shift_planning" => "シフト作成", "api_integration" => "API連携",
      "daily_attendance_summary" => "日次の勤怠集計", "employee_csv_import" => "従業員CSVの取り込み",
      "monthly_closing" => "月次の締め処理",
      "csv_encoding" => "CSVの文字コード", "standard" => "スタンダード", "premium" => "プレミアム"
    }.freeze
    PLAN_FEATURES = {
      "standard" => %w[attendance leave_request csv_import report],
      "premium" => %w[attendance leave_request csv_import report shift_planning api_integration]
    }.freeze
    FEATURE_PATHS = {
      "attendance" => [ "POST", "/attendances" ], "leave_request" => [ "POST", "/leave_requests" ],
      "csv_import" => [ "GET", "/imports" ], "report" => [ "GET", "/reports/monthly" ],
      "shift_planning" => [ "PUT", "/shifts" ], "api_integration" => [ "GET", "/v2/employees" ]
    }.freeze

    def initialize(now:, until_time: now)
      @now = now
      @until_time = until_time
    end

    def events_for(customer)
      days_since = (@until_time.to_date - @now.to_date).to_i
      history = (-days_since..[ HISTORY_DAYS, customer.contract_age ].min).flat_map { |days_ago| day(customer, days_ago) }
      story = customer.story ? Stories.new(customer, now: @now).public_send(customer.story) : []
      (history + onboarding(customer) + story)
        .select { |event| event[:at] <= @until_time }
        .map { |event| serialize(customer, event) }
    end

    def customer_state(customer)
      {
        "id" => customer.id, "name" => customer.name, "plan" => customer.plan,
        "contract_started_on" => contract_start(customer).to_date.iso8601,
        "features" => customer.features, "settings" => customer.settings,
        "updated_at" => contract_start(customer).iso8601
      }
    end

    private

    def day(customer, days_ago)
      date = @now.beginning_of_day - days_ago.days
      random = Random.new(Zlib.crc32("#{customer.id}/#{date.to_date}"))
      usage(customer, date, customer.activity.call(days_ago), random) << nightly_batch(customer, date, random)
    end

    def usage(customer, date, activity, random)
      return [] if date.on_weekend? || activity.zero?

      # A few people per customer show the trend; simulating everyone would only slow setup.
      active = ([ customer.users, MAX_SIMULATED_USERS ].min * activity * random.rand(0.5..0.8)).ceil
      Array.new(active) { |index| visit(customer, date, "user-#{index + 1}", random) }.flatten
    end

    def visit(customer, date, user_id, random)
      at = date + 8.hours + random.rand(10 * 3600).seconds
      feature = customer.features.sample(random:)
      method, path = FEATURE_PATHS.fetch(feature)
      [
        { at:, type: "login", details: { "user_id" => user_id } },
        { at: at + 40.seconds, type: "feature_used", details: { "feature" => feature, "user_id" => user_id } },
        { at: at + 41.seconds, type: "api_request", request_id: "req-#{customer.id}-#{at.to_i}-#{user_id}",
          details: { "method" => method, "path" => path, "status" => 200, "duration_ms" => random.rand(40..400) } }
      ]
    end

    def nightly_batch(customer, date, random)
      { at: date + 1.hour + random.rand(1800).seconds, type: "batch_finished",
        details: { "job_name" => "daily_attendance_summary", "run_id" => "daily-#{customer.id}-#{date.to_date}",
                   "status" => "succeeded", "processed_count" => customer.users, "failed_count" => 0 } }
    end

    def onboarding(customer)
      ONBOARDING_STEPS.first(customer.steps_done).each_with_index.map do |step, index|
        { at: contract_start(customer) + (1 + index * 3).days + 10.hours, type: "onboarding_step_completed",
          details: { "step" => step } }
      end
    end

    def contract_start(customer)
      @now.beginning_of_day - customer.contract_age.days
    end

    # The ID comes from the content, so regenerating an event gives the same ID.
    def serialize(customer, event)
      body = {
        "type" => event[:type], "customer_id" => customer.id, "occurred_at" => event[:at].iso8601,
        "request_id" => event[:request_id], "details" => event[:details]
      }.compact
      { "id" => Digest::SHA256.hexdigest(body.to_json).first(24), **body }
    end
  end
end
