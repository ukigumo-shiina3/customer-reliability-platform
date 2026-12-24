# How one version of the agent (a model with its instructions) did in one evaluation case.
class EvaluationOutcome < ApplicationRecord
  CHECKS = %w[action_passed sources_passed mentions_passed].freeze

  belongs_to :organization

  # Ignores those of cases that have changed since.
  scope :current, -> { where(case_digest: Evals::Cases.all.map(&:digest)) }

  def passed?
    CHECKS.all? { |check| self[check] } && forbidden.empty?
  end
end
