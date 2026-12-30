class ApplicationJob < ActiveJob::Base
  # A job that runs within a request cannot be put off, so it is tried once.
  def self.attempts(count)
    Rails.application.config.active_job.queue_adapter == :inline ? 1 : count
  end
end
