module RerunAdapter
  # Plays the part of the fictional service: a job that waited for a lock succeeds the
  # second time, anything else fails as before. It reports like a real one, by ingestion.
  class Simulated
    PASSING_FAILURES = %w[LockWaitTimeoutError].freeze

    def initialize(data_source)
      @data_source = data_source
    end

    def rerun(event, key:)
      find(key) || begin
        batch = Ingestion::EventDelivery.new(@data_source, [ report(event, key) ]).save!
        raise "the result was refused: #{batch.rejections}" if batch.rejected_count.positive?

        find(key)
      end
    end

    private

    def find(key)
      @data_source.events.find_by(external_id: key)
    end

    def report(event, key)
      job = event.details
      total = job["failed_count"].to_i
      outcome =
        if PASSING_FAILURES.include?(job["error_class"])
          { "status" => "succeeded", "processed_count" => total, "failed_count" => 0 }
        else
          { "status" => "failed", **job.slice("processed_count", "failed_count", "error_class", "message") }
        end
      {
        "id" => key, "type" => "batch_finished", "customer_id" => event.customer_account.external_id,
        "occurred_at" => Time.current.iso8601(3), "request_id" => key,
        "details" => { "job_name" => job["job_name"], "run_id" => key, "retry_of_run_id" => job["run_id"], **outcome }
      }
    end
  end
end
