require "rails_helper"

RSpec.describe "Tenant isolation in the database" do
  it "refuses an event that links records of two organizations" do
    ours, theirs = %w[自社 他社].map { |name| Organization.create!(name:) }
    source, = DataSource.issue!(organization: ours, name: "本番環境")
    batch = IngestionBatch.create!(organization: ours, data_source: source, resource: "events", received_at: Time.current,
      accepted_count: 0, unchanged_count: 0, rejected_count: 0)
    their_customer = theirs.customer_accounts.create!(external_id: "c-1", name: "架空商店", source_updated_at: Time.current)

    link = lambda do
      Event.create!(organization: ours, data_source: source, ingestion_batch: batch, customer_account: their_customer,
        external_id: "e-1", kind: "login", details: {}, content_digest: "x", occurred_at: Time.current, received_at: Time.current)
    end

    expect(&link).to raise_error(ActiveRecord::InvalidForeignKey)
  end
end
