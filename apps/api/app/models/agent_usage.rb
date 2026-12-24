# How much the agent was used, by day and model.
class AgentUsage
  DAYS = 28
  # US dollars for a million tokens on the paid tier, checked on 2026-12-24. The free tier
  # costs nothing: this only tells what it would cost otherwise.
  PRICES = { "gemini-4-hydrogen" => [ 1.5, 7.5 ], "gemini-helium" => [ 1.5, 7.5 ] }.freeze

  Row = Data.define(:model, :runs, :model_calls, :input_tokens, :output_tokens, :troubled) do
    # nil when there is no price, as for the mock.
    def paid_tier_dollars
      input, output = PRICES[model]
      (input_tokens * input + output_tokens * output) / 1_000_000 if input
    end
  end

  def initialize(organization, now: Time.current)
    @runs = organization.agent_runs
    @now = now
  end

  def rows
    @runs.where(created_at: (@now.to_date - DAYS + 1).in_time_zone..).group(:model).order(:model)
      .pluck(:model, Arel.sql("COUNT(*)"), Arel.sql("SUM(model_calls)"), Arel.sql("SUM(input_tokens)"), Arel.sql("SUM(output_tokens)"),
        Arel.sql("COUNT(problem)")).map { |values| Row.new(*values) }
  end

  def runs_today
    @runs.where(created_at: @now.beginning_of_day..).count
  end
end
