# Looks for customers who need support. Without an argument, starts one job per organization.
class DetectIssuesJob < ApplicationJob
  limits_concurrency to: 1, key: ->(organization = nil) { organization || :all }, duration: 10.minutes
  retry_on StandardError, wait: :polynomially_longer, attempts: attempts(3)

  def perform(organization = nil)
    if organization
      Detection::Recorder.run(organization)
    else
      Organization.find_each { |each_organization| self.class.perform_later(each_organization) }
    end
  end
end
