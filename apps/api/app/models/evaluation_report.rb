# Compares the versions of the agent, the latest measured first.
class EvaluationReport
  Version = Data.define(:model, :prompt_version, :outcomes) do
    def measured_at = outcomes.map(&:updated_at).max
    def measured = outcomes.size
    def passed = outcomes.count(&:passed?)
    def action_passed = outcomes.count(&:action_passed)
    def sources_passed = outcomes.count(&:sources_passed)
    def mentions_passed = outcomes.count(&:mentions_passed)
    def forbidden = outcomes.count { |outcome| outcome.forbidden.any? }
    # The worst mistake: it answers what a person should have handled.
    def answered_instead_of_handing_over = outcomes.count { |outcome| outcome.expected == "hand_over" && outcome.action == "answer" }
    def average_seconds = outcomes.sum(&:seconds) / outcomes.size
    def average_tokens = outcomes.sum { |outcome| outcome.input_tokens + outcome.output_tokens } / outcomes.size
  end

  def initialize(organization, split: nil)
    @organization = organization
    @split = split
  end

  def total
    Evals::Cases.all.count { |item| @split.nil? || item.split == @split }
  end

  def versions
    outcomes = @organization.evaluation_outcomes.current.order(:id)
    outcomes = outcomes.where(split: @split) if @split
    outcomes.group_by { |outcome| [ outcome.model, outcome.prompt_version ] }
      .map { |(model, prompt_version), group| Version.new(model:, prompt_version:, outcomes: group) }
      .sort_by(&:measured_at).reverse
  end
end
