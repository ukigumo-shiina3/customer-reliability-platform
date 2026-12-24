# How one customer has set up and uses the service.
class CustomerProfile
  FEATURE_DAYS = 28

  def initialize(customer, today: Date.current)
    @customer = customer
    @organization = customer.organization
    @today = today
  end

  # Every required step in order; completed_at is nil for those not reported as done.
  def onboarding_steps
    completed = @customer.events.where(kind: "onboarding_step_completed")
      .group(Arel.sql("details->>'step'")).minimum(:occurred_at)
    @organization.onboarding_steps.map do |step|
      { key: step, label: @organization.label_for(step), completed_at: completed[step] }
    end
  end

  # Every feature in the contract, including the ones never used.
  def feature_usages
    period = (@today - FEATURE_DAYS + 1)..@today
    used = @customer.daily_usages.from("daily_usages, unnest(used_features) AS feature").group("feature")
      .pluck(Arel.sql("feature"), Arel.sql("MAX(date)"),
        Arel.sql(DailyUsage.sanitize_sql_array([ "COUNT(*) FILTER (WHERE date BETWEEN ? AND ?)", period.first, period.last ])))
      .to_h { |feature, *facts| [ feature, facts ] }
    @customer.features.map do |feature|
      last_used_on, days_used = used.fetch(feature, [ nil, 0 ])
      { key: feature, label: @organization.label_for(feature), last_used_on:, days_used: }
    end
  end

  def settings
    @customer.settings.map { |key, value| { label: @organization.label_for(key), value: value.to_s } }
  end
end
