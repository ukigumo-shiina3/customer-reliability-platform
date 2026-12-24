module Demo
  # Replays the simulated history through the same code as the ingestion API, so the demo
  # data obeys the rules that real data must obey.
  class Loader
    # The service sends what it has every six hours, even when there is nothing to report.
    DELIVERY_INTERVAL = 6.hours
    # Public, and accepted only on a local machine. See docs/ingestion-api.md.
    LOCAL_KEY = "crp_ingest_local_demo_key"

    def initialize(now: Time.current)
      raise "Demo data is for local use only" unless Rails.env.local?

      @now = now.floor
      @service = Service.new(now: @now)
    end

    def load_if_empty
      load unless organizations.any? { |organization| organization.events.exists? }
    end

    def reset!
      ApplicationRecord.transaction do
        organizations.each do |organization|
          [ Event, IngestionBatch, CustomerAccount ].each { |model| model.where(organization:).delete_all }
          organization.data_sources.update_all(last_received_at: nil)
        end
        load
      end
    end

    private

    def load
      hinata, minamo = organizations
      Catalog::HINATA.group_by(&:source).each do |key, customers|
        stopped = key == :dedicated ? @now - Catalog::DEDICATED_STOPPED : @now
        replay(source(hinata, Catalog::SOURCES.fetch(key), key: key == :shared ? LOCAL_KEY : nil), customers, until_time: stopped)
      end
      replay(source(minamo, "みなも請求サービス 本番"), Catalog::MINAMO, until_time: @now)
    end

    def replay(source, customers, until_time:)
      # Each customer is announced when its contract begins, before any of its events.
      customers.map { |customer| @service.customer_state(customer) }
        .group_by { |state| [ start, delivery_time(Time.zone.parse(state["updated_at"])) ].max }
        .each { |time, states| deliver(Ingestion::CustomerDelivery, source, states, time) }

      by_delivery = customers.flat_map { |customer| @service.events_for(customer) }
        .group_by { |event| delivery_time(Time.zone.parse(event["occurred_at"])) }
      # Onboarding of older customers happened before the replayed period.
      earlier, by_delivery = by_delivery.partition { |time, _| time <= start }.map(&:to_h)
      deliver(Ingestion::EventDelivery, source, earlier.values.flatten, start)

      time = start + DELIVERY_INTERVAL
      while time <= until_time
        deliver(Ingestion::EventDelivery, source, by_delivery.fetch(time, []), time)
        time += DELIVERY_INTERVAL
      end
    end

    # Deliveries are counted back from now, so the newest one has just arrived.
    def delivery_time(occurred_at)
      @now - ((@now - occurred_at) / DELIVERY_INTERVAL).floor * DELIVERY_INTERVAL
    end

    def start
      @now - (Service::HISTORY_DAYS + 1).days
    end

    def deliver(delivery_class, source, items, received_at)
      batches = items.empty? ? [ [] ] : items.each_slice(Ingestion::Delivery::MAX_ITEMS)
      batches.each do |batch_items|
        batch = delivery_class.new(source, batch_items, received_at:).save!
        raise "Demo data was refused: #{batch.rejections.first}" if batch.rejected_count.positive?
      end
    end

    def source(organization, name, key: nil)
      organization.data_sources.find_by(name:) ||
        DataSource.issue!(**{ organization:, name:, key: }.compact).first
    end

    def organizations
      @organizations ||= [ "ひなた勤怠クラウド（架空）", "みなも請求サービス（架空）" ]
        .map { |name| Organization.find_or_create_by!(name:) }
    end
  end
end
