class RerunJobJob < ApplicationJob
  retry_on(StandardError, wait: 5.seconds, attempts: attempts(3)) do |job, error|
    Rails.logger.error("rerun #{job.arguments.first.id} gave up: #{error.class}")
    job.arguments.first.give_up!
  end

  def perform(rerun)
    rerun.perform!
  end
end
