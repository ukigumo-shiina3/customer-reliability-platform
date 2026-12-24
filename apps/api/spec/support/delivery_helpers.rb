module DeliveryHelpers
  # Sends one customer and its events the way an observed service does.
  def observe(source, id: "c-1", name: "架空商店", events: [], at: Time.current, **customer)
    Ingestion::CustomerDelivery.new(
      source, [ { id:, name:, updated_at: (at - 1.minute).iso8601, **customer }.deep_stringify_keys ], received_at: at
    ).save!
    items = events.map { |event| { "id" => SecureRandom.uuid, "customer_id" => id, **event.deep_stringify_keys } }
    batch = Ingestion::EventDelivery.new(source, items, received_at: at).save!
    raise "refused: #{batch.rejections}" if batch.rejected_count.positive?

    source.organization.customer_accounts.find_by!(external_id: id)
  end

  def login_event(at, user: "u-1")
    { type: "login", occurred_at: at.iso8601, details: { user_id: user } }
  end

  def error_event(at, message: "失敗しました", **event)
    { type: "error", occurred_at: at.iso8601, details: { error_class: "CsvError", message: }, **event }
  end

  def batch_event(at, status, job: "import", run: SecureRandom.uuid, **details)
    { type: "batch_finished", occurred_at: at.iso8601, details: { job_name: job, run_id: run, status:, **details } }
  end
end
