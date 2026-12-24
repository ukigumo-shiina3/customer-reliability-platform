# The facts about a customer that the list shows. Loaded for a whole page at once.
class CustomerSummary
  PERIOD_DAYS = 28
  ERROR_DAYS = 7

  attr_reader :customer, :last_login_on, :login_count, :previous_login_count, :error_count, :onboarding_done, :issues

  delegate :id, :name, :external_id, :plan, to: :customer

  def self.for(customers, now: Time.current)
    ids = customers.map(&:id)
    ActiveRecord::Associations::Preloader.new(records: customers, associations: %i[organization data_sources]).call
    usage = usage_by_customer(ids, now.in_time_zone.to_date)
    onboarding = Event.where(customer_account_id: ids, kind: "onboarding_step_completed").distinct
      .pluck(:customer_account_id, Arel.sql("details->>'step'")).group_by(&:first)

    issues = Issue.unfinished.where(customer_account_id: ids).order(detected_at: :desc).group_by(&:customer_account_id)

    customers.map do |customer|
      steps = onboarding.fetch(customer.id, []).map(&:last) & customer.organization.onboarding_steps
      new(customer, usage[customer.id], onboarding_done: steps.size, issues: issues.fetch(customer.id, []), now:)
    end
  end

  # Both periods end yesterday, because today is not over.
  def self.usage_by_customer(ids, today)
    recent = (today - PERIOD_DAYS)..(today - 1)
    previous = (today - PERIOD_DAYS * 2)..(today - PERIOD_DAYS - 1)
    errors = (today - ERROR_DAYS + 1)..today
    DailyUsage.where(customer_account_id: ids).group(:customer_account_id).pluck(
      :customer_account_id,
      Arel.sql("MAX(date) FILTER (WHERE login_count > 0)"),
      sum_within("login_count", recent), sum_within("login_count", previous),
      sum_within("error_count", errors)
    ).to_h { |id, *facts| [ id, facts ] }
  end

  def self.sum_within(column, dates)
    Arel.sql(DailyUsage.sanitize_sql_array(
      [ "COALESCE(SUM(#{column}) FILTER (WHERE date BETWEEN ? AND ?), 0)", dates.first, dates.last ]
    ))
  end
  private_class_method :usage_by_customer, :sum_within

  def initialize(customer, usage, onboarding_done:, issues:, now:)
    @customer = customer
    @last_login_on, @login_count, @previous_login_count, @error_count = usage || [ nil, 0, 0, 0 ]
    @onboarding_done = onboarding_done
    @issues = issues
    @now = now
  end

  def onboarding_total
    customer.organization.onboarding_steps.size
  end

  def data_status
    customer.data_status(now: @now)
  end

  def last_received_at
    customer.last_received_at
  end

  def plan_label
    customer.plan && customer.organization.label_for(customer.plan)
  end
end
