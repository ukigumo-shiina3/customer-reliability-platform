require "rails_helper"

RSpec.describe "Two deliveries for one customer at the same time" do
  # The two need separate connections, which cannot see each other's test transaction.
  self.use_transactional_tests = false

  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:now) { Time.current }

  before do
    Ingestion::CustomerDelivery.new(
      source, [ { "id" => "c-1", "name" => "架空商店", "updated_at" => now.iso8601 } ]
    ).save!
  end

  after do
    @second&.join
    [ DailyUsage, CustomerSource, Event, IngestionBatch, CustomerAccount, DataSource ].each do |model|
      model.where(organization:).delete_all
    end
    organization.delete
  end

  def deliver_login(id)
    event = { "id" => id, "type" => "login", "customer_id" => "c-1", "occurred_at" => now.iso8601,
              "details" => { "user_id" => id } }
    Ingestion::EventDelivery.new(source, [ event ]).save!
  end

  def waiting_for_lock?
    # Within a transaction PostgreSQL otherwise repeats the first answer.
    ApplicationRecord.connection.execute("SELECT pg_stat_clear_snapshot()")
    ApplicationRecord.connection.select_value(
      "SELECT COUNT(*) FROM pg_stat_activity WHERE datname = current_database() AND wait_event_type = 'Lock'"
    ).positive?
  end

  it "counts the events of both" do
    ApplicationRecord.transaction do
      deliver_login("first")
      @second = Thread.new { ApplicationRecord.connection_pool.with_connection { deliver_login("second") } }
      # Commit only once the second delivery has really run into the first.
      Timeout.timeout(5) { sleep 0.01 until waiting_for_lock? }
    end
    @second.join

    expect(DailyUsage.where(organization:).sole.login_count).to eq(2)
  end
end
