module Ingestion
  class EventDelivery < Delivery
    RESOURCE = "events"
    ITEM = EventItem

    private

    def store(items)
      items = with_known_customers(items)
      # A fixed order keeps two overlapping deliveries from deadlocking on the unique index.
      first_of_each_id = items.uniq { |_, item| item.external_id }.sort_by { |_, item| item.external_id }
      return 0 if first_of_each_id.empty?

      inserted = Event.insert_all(
        first_of_each_id.map { |_, item| row(item) },
        unique_by: %i[data_source_id external_id], returning: :external_id
      ).rows.size
      # Usually everything is new, and then no id can have been used before.
      reject_reused_ids(items) if inserted < items.size
      inserted
    end

    def with_known_customers(items)
      @customer_ids = CustomerAccount
        .where(organization_id:, external_id: items.map { |_, item| item.customer_external_id }.uniq)
        .pluck(:external_id, :id).to_h

      items.select do |index, item|
        next true if @customer_ids.key?(item.customer_external_id)

        reject(index, item.external_id, "unknown_customer", "send this customer first, then resend the event")
        false
      end
    end

    def reject_reused_ids(items)
      stored = Event
        .where(data_source_id: @data_source.id, external_id: items.map { |_, item| item.external_id })
        .pluck(:external_id, :content_digest).to_h

      items.each do |index, item|
        next if stored[item.external_id] == item.content_digest

        reject(index, item.external_id, "id_conflict", "this id was already used for an event with different content")
      end
    end

    def row(item)
      item.attributes.merge(
        organization_id:, data_source_id: @data_source.id, ingestion_batch_id: @batch.id,
        customer_account_id: @customer_ids.fetch(item.customer_external_id), received_at: @received_at
      )
    end
  end
end
