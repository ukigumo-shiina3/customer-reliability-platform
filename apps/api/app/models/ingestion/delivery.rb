module Ingestion
  # Stores one delivery. Valid items are kept even when others are refused, and sending
  # the same delivery again changes nothing, so a sender that got no answer can just resend.
  class Delivery
    MAX_ITEMS = 500

    # received_at is given only when replaying history, never from a request.
    def initialize(data_source, items, received_at: Time.current)
      @data_source = data_source
      @raw_items = items
      @received_at = received_at.floor(6)
      @rejections = []
    end

    # An empty delivery is valid: it reports "running, and nothing happened".
    def save!
      items = parse
      ApplicationRecord.transaction do
        @batch = IngestionBatch.create!(
          organization_id:, data_source: @data_source, resource: self.class::RESOURCE, received_at: @received_at,
          accepted_count: 0, unchanged_count: 0, rejected_count: 0
        )
        accepted = store(items)
        rejected = @rejections.sort_by { |rejection| rejection[:index] }
        @batch.update!(
          accepted_count: accepted, rejected_count: rejected.size, rejections: rejected,
          unchanged_count: @raw_items.size - accepted - rejected.size
        )
        # Last, because it makes other deliveries from this source wait for the commit.
        DataSource.where(id: @data_source.id)
          .update_all([ "last_received_at = GREATEST(last_received_at, ?)", @received_at ])
      end
      @batch
    end

    private

    # Returns [index, item] pairs and records the items that cannot be read.
    def parse
      @raw_items.each_with_index.filter_map do |raw, index|
        [ index, self.class::ITEM.new(raw, received_at: @received_at) ]
      rescue InvalidItem => e
        reject(index, raw.is_a?(Hash) ? raw["id"] : nil, e.code, e.message)
        nil
      end
    end

    def reject(index, id, code, message)
      id = id.is_a?(String) ? id.scrub.delete("\0")[0, Fields::MAX_STRING] : nil
      @rejections << { index:, id:, code:, message: }
    end

    # The caller must hold the customers' locks, or two deliveries could deadlock here.
    def link_to_source(customer_ids)
      CustomerSource.insert_all(
        customer_ids.map do |customer_account_id|
          { organization_id:, customer_account_id:, data_source_id: @data_source.id, first_received_at: @received_at }
        end,
        unique_by: %i[customer_account_id data_source_id]
      )
    end

    def organization_id
      @data_source.organization_id
    end
  end
end
