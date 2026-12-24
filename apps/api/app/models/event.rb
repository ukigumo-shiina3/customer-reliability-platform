# Something that happened in the observed service. Never changed after it is received.
class Event < ApplicationRecord
  belongs_to :organization
  belongs_to :customer_account
  belongs_to :data_source
  belongs_to :ingestion_batch

  # What went wrong, as opposed to what was used.
  # A failed job usually reports an error too; the two are one trouble, shown as the job.
  scope :troubles, -> {
    failed_job = "kind = 'batch_finished' AND details->>'status' = 'failed'"
    # The first condition follows from the second. It is what lets the index of troubles be used.
    where("kind = 'error' OR (#{failed_job})").where(<<~SQL.squish)
      (#{failed_job}) OR (kind = 'error' AND NOT EXISTS (
        SELECT 1 FROM events jobs
        WHERE jobs.organization_id = events.organization_id AND jobs.request_id = events.request_id
          AND jobs.kind = 'batch_finished' AND jobs.details->>'status' = 'failed'
      ))
    SQL
  }

  def readonly?
    persisted?
  end
end
