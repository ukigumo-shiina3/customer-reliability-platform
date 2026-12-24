class RunAgentJob < ApplicationJob
  # Not tried again: the gateway has done so, and every try can cost money.
  rescue_from(StandardError) do |error|
    arguments.first.fail!
    Rails.logger.error("agent run #{arguments.first.id} failed: #{error.class}")
  end

  def perform(run)
    run.perform!
  end
end
