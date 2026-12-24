# One attempt to run a failed job again, asked for by a person.
class JobRerun < ApplicationRecord
  class NotAllowed < StandardError; end

  belongs_to :organization
  belongs_to :customer_account
  belongs_to :requested_by, class_name: "Membership"
  belongs_to :event
  belongs_to :result_event, class_name: "Event", optional: true

  # unknown: the service was asked, but no answer could be read. It may have run.
  enum :status, {
    requested: "requested", running: "running", succeeded: "succeeded", failed: "failed", unknown: "unknown"
  }, prefix: :is, validate: true

  validates :reason, presence: { message: "再実行する理由を入力してください。" }, length: { maximum: 1_000, message: "理由は1000文字以内で入力してください。" }

  # Checks again under the customer's lock, because the page may have been open for a while.
  def self.request!(event, membership:, reason:)
    event.customer_account.with_lock("FOR NO KEY UPDATE") do
      raise NotAllowed, "この失敗は、すでに再実行しています。" if exists?(event:)

      check = RerunCheck.new(event)
      raise NotAllowed, check.blockers.join(" ") unless check.allowed?

      create!(
        organization_id: event.organization_id, customer_account_id: event.customer_account_id, event:,
        job_name: event.details["job_name"], requested_by: membership, reason:
      ).tap { |rerun| RerunJobJob.perform_later(rerun) }
    end
  end

  # Safe to call again after a crash: the service recognizes the key and does not run twice.
  def perform!
    return if finished_at

    is_running!
    result = RerunAdapter.for(event.data_source).rerun(event, key: "rerun-#{id}")
    finish!(result.details["status"], result)
  end

  def give_up!
    finish!("unknown", nil) unless finished_at
  end

  private

  def finish!(status, result_event)
    transaction do
      update!(status:, result_event:, finished_at: Time.current)
      AuditLog.record!(organization:, action: "job_rerun_finished", subject: self, details: { status: })
      DetectIssuesJob.perform_later(organization)
    end
  end
end
