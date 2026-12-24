module Demo
  # Replays the simulated history through the same code as the ingestion API, so the demo
  # data obeys the rules that real data must obey.
  class Loader
    # The service sends what it has every six hours, even when there is nothing to report.
    DELIVERY_INTERVAL = 6.hours
    HISTORY = (Service::HISTORY_DAYS + 1).days
    # The organization whose records the evaluation cases refer to.
    EVALUATED = "ひなた勤怠クラウド（架空）"
    # Public, and accepted only on a local machine. See docs/ingestion-api.md.
    LOCAL_KEY = "crp_ingest_local_demo_key"

    def initialize(now: Time.current)
      raise "Demo data is for local use and the public demo only" unless PublicDemo.demo_data_allowed?

      @now = now.floor
    end

    # Without this, every demo source would count as stopped a day after setup.
    def catch_up
      replay_all(loaded_at || @now)
    end

    def reset!
      ApplicationRecord.transaction do
        organizations.each do |organization|
          [ Improvement, AgentRun, AuditLog, JobRerun, Article, InvestigationEntry, Investigation, Issue, InquiryMessage, Inquiry, DailyUsage, CustomerSource, Event, IngestionBatch, CustomerAccount ].each do |model|
            model.where(organization:).delete_all
          end
          organization.data_sources.update_all(last_received_at: nil)
        end
        replay_all(@now)
      end
    end

    private

    # The moment the stories are placed around, found from the first delivery.
    def loaded_at
      first = IngestionBatch.where(organization: organizations).minimum(:received_at)
      first && first + HISTORY
    end

    def replay_all(loaded_at)
      @loaded_at = loaded_at
      @service = Service.new(now: loaded_at, until_time: @now)
      hinata, minamo = organizations
      shared, dedicated = Catalog::HINATA.partition { |customer| customer.source == :shared }

      replay(source(hinata, Catalog::SOURCES.fetch(:shared), key: LOCAL_KEY), shared, until_time: @now)
      replay(source(hinata, Catalog::SOURCES.fetch(:dedicated)), dedicated, until_time: loaded_at - Catalog::DEDICATED_STOPPED)
      replay(source(minamo, "みなも請求サービス 本番"), Catalog::MINAMO, until_time: @now)
      organizations.each do |organization|
        Inquiries.new(organization, now: loaded_at).create
        Detection::Recorder.run(organization, now: @now)
      end
    end

    def replay(source, customers, until_time:)
      times = delivery_times(until_time) - IngestionBatch.where(data_source: source).distinct.pluck(:received_at)
      return if times.empty?

      # Each customer is announced when its contract begins, before any of its events.
      announcements = customers.map { |customer| @service.customer_state(customer) }
        .group_by { |state| delivery_time(state["updated_at"]) }
      events = customers.flat_map { |customer| @service.events_for(customer) }
        .group_by { |event| delivery_time(event["occurred_at"]) }

      times.each do |time|
        deliver(Ingestion::CustomerDelivery, source, announcements[time], time) if announcements.key?(time)
        deliver(Ingestion::EventDelivery, source, events.fetch(time, []), time)
      end
    end

    def delivery_times(until_time)
      count = ((until_time - start) / DELIVERY_INTERVAL).floor
      (0..count).map { |index| start + index * DELIVERY_INTERVAL }
    end

    # The first delivery after the given time. The very first one carries all earlier history.
    def delivery_time(timestamp)
      waited = Time.zone.parse(timestamp) - start
      start + [ (waited / DELIVERY_INTERVAL).ceil, 0 ].max * DELIVERY_INTERVAL
    end

    def start
      @loaded_at - HISTORY
    end

    def deliver(delivery_class, source, items, received_at)
      batches = items.empty? ? [ [] ] : items.each_slice(Ingestion::Delivery::MAX_ITEMS)
      batches.each do |batch_items|
        batch = delivery_class.new(source, batch_items, received_at:).save!
        raise "Demo data was refused: #{batch.rejections.first}" if batch.rejected_count.positive?
      end
    end

    def source(organization, name, **key)
      key = {} if PublicDemo.on?
      source = organization.data_sources.find_by(name:) ||
        DataSource.issue!(organization:, name:, expected_interval_minutes: DELIVERY_INTERVAL.in_minutes.to_i, **key).first
      source.tap { source.update!(rerun_adapter: "simulated") }
    end

    def organizations
      @organizations ||= [ EVALUATED, "みなも請求サービス（架空）" ]
        .map do |name|
          Organization.find_or_create_by!(name:).tap do |organization|
            organization.update!(onboarding_steps: Service::ONBOARDING_STEPS, labels: Service::LABELS, fictional_data: true)
          end
        end
    end
  end
end
