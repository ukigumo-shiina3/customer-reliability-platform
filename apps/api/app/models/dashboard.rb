# The figures on the home page. docs/metrics.md defines each of them.
class Dashboard
  PERIOD = 28.days
  SETTLING_TIME = 7.days
  ONBOARDING_TIME = 14.days
  API_PERIOD = 24.hours
  BATCH_PERIOD = 7.days
  TREND_WEEKS = 8

  def initialize(organization, now: Time.current)
    @organization = organization
    @now = now
    @today = now.in_time_zone.to_date
  end

  def customer_count = customers.size
  def customers_without_data = customers.size - current.size
  def customers_needing_support = @organization.issues.unfinished.distinct.count(:customer_account_id)
  def unassigned_issues = @organization.issues.unfinished.where(assignee: nil).count
  def unfinished_inquiries = @organization.inquiries.unfinished.count
  def unanswered_inquiries = @organization.inquiries.unfinished.where(first_replied_at: nil).count

  def first_reply_time
    Metric.median_minutes(waiting_times(:first_replied_at))
  end

  def resolution_time
    Metric.median_minutes(waiting_times(:resolved_at))
  end

  def resolution_rate
    settled = settled_inquiries
    Metric.rate(settled.count(&:solved_for_good?), settled.size)
  end

  def categories
    recent = @organization.inquiries.where(received_at: period).group(:category).count
    settled = settled_inquiries.group_by(&:category)
    recent.sort_by { |category, count| [ -count, category ] }.map do |category, count|
      of_category = settled.fetch(category, [])
      { category:, count:, resolution_rate: Metric.rate(of_category.count(&:solved_for_good?), of_category.size) }
    end
  end

  # Whole weeks of seven days, the last of which ends today.
  def weekly_inquiries
    first = @today - (TREND_WEEKS * 7 - 1)
    counts = @organization.inquiries.where(received_at: first.in_time_zone..@now).pluck(:received_at)
      .map { |time| (time.in_time_zone.to_date - first).to_i / 7 }.tally
    Array.new(TREND_WEEKS) { |week| { starts_on: first + week * 7, ends_on: first + week * 7 + 6, count: counts.fetch(week, 0) } }
  end

  def onboarding_rate
    steps = @organization.onboarding_steps
    due = customers.select { |customer| customer.contract_started_on&.<=(@today - ONBOARDING_TIME.in_days.to_i) }
    known = due & current
    return Metric.rate(0, 0) if steps.empty?

    done = Event.where(customer_account_id: known.map(&:id), kind: "onboarding_step_completed")
      .where("details->>'step' IN (?)", steps).group(:customer_account_id)
      .having("COUNT(DISTINCT details->>'step') = ?", steps.size).pluck(:customer_account_id)
    Metric.rate(done.size, known.size, excluded: due.size - known.size)
  end

  def features
    used = DailyUsage.where(customer_account_id: current.map(&:id), date: (@today - PERIOD.in_days.to_i + 1)..@today)
      .joins("CROSS JOIN unnest(used_features) AS feature").distinct.pluck(:customer_account_id, Arel.sql("feature")).to_set
    customers.flat_map(&:features).uniq.map do |feature|
      entitled = customers.select { |customer| customer.features.include?(feature) }
      known = entitled & current
      rate = Metric.rate(known.count { |customer| used.include?([ customer.id, feature ]) }, known.size, excluded: entitled.size - known.size)
      { key: feature, label: @organization.label_for(feature), rate: }
    end.sort_by { |feature| [ feature[:rate].value || Float::INFINITY, feature[:key] ] }
  end

  def api_error_rate
    event_rate("api_request", API_PERIOD, "(details->>'status')::integer >= 500")
  end

  def batch_failure_rate
    event_rate("batch_finished", BATCH_PERIOD, "details->>'status' = 'failed'")
  end

  private

  def period
    (@now - PERIOD)..@now
  end

  def customers
    @customers ||= @organization.customer_accounts.includes(:data_sources).to_a
  end

  def current
    @current ||= customers.select { |customer| customer.data_current?(now: @now) }
  end

  def waiting_times(finished)
    @organization.inquiries.where(finished => period).pluck(finished, :received_at).map { |to, from| to - from }
  end

  # Old enough that the answer had time to work, or not.
  def settled_inquiries
    @settled_inquiries ||= @organization.inquiries.where(received_at: period.begin..(@now - SETTLING_TIME)).to_a
  end

  def event_rate(kind, length, failed)
    events = Event.where(customer_account_id: current.map(&:id), kind:, occurred_at: (@now - length)..@now)
    Metric.rate(events.where(failed).count, events.count, excluded: customers_without_data)
  end
end
