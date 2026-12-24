require "rails_helper"

RSpec.describe "Ingestion API" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:issued) { DataSource.issue!(organization:, name: "本番環境") }
  let(:source) { issued.first }
  let(:key) { issued.last }

  def deliver(resource, items, key: self.key)
    post "/ingest/v1/#{resource}", params: { resource => items }.to_json,
      headers: { "Authorization" => "Bearer #{key}", "Content-Type" => "application/json" }
    response.parsed_body
  end

  def customer(**overrides)
    { id: "c-1", name: "架空商店", updated_at: "2026-01-01T00:00:00Z" }.merge(overrides)
  end

  def event(**overrides)
    { id: "e-1", type: "login", customer_id: "c-1", occurred_at: "2026-01-02T09:00:00+09:00",
      details: { user_id: "u-1" } }.merge(overrides)
  end

  def codes
    response.parsed_body["rejected"].map { |rejection| rejection["code"] }
  end

  describe "access" do
    it "requires a key that is valid and not revoked" do
      deliver("events", [], key: "wrong")
      expect(response).to have_http_status(:unauthorized)

      source.update!(revoked_at: Time.current)
      deliver("events", [])
      expect(response).to have_http_status(:unauthorized)
    end

    it "does not accept a login token, nor a key on the admin API" do
      deliver("events", [], key: Session.start!(create_member).token)
      expect(response).to have_http_status(:unauthorized)

      graphql("{ members { id } }", token: key)
      expect(error_codes).to eq([ "UNAUTHENTICATED" ])
    end

    it "does not attach events to a customer of another organization" do
      other_source, other_key = DataSource.issue!(organization: Organization.create!(name: "別の会社"), name: "本番環境")
      deliver("customers", [ customer ], key: other_key)

      deliver("events", [ event ])

      expect(codes).to eq([ "unknown_customer" ])
      expect(other_source.organization.events).to be_empty
    end
  end

  describe "events" do
    before { deliver("customers", [ customer ]) }

    it "stores when the event happened and when it arrived separately" do
      expect(deliver("events", [ event(request_id: "r-1") ])).to eq(
        "received" => 1, "accepted" => 1, "unchanged" => 0, "rejected" => []
      )

      stored = organization.events.sole
      expect(stored).to have_attributes(
        kind: "login", request_id: "r-1", details: { "user_id" => "u-1" },
        occurred_at: Time.utc(2026, 1, 2), received_at: be_within(1.minute).of(Time.current)
      )
    end

    it "counts an event once however often it is sent" do
      deliver("events", [ event, event ])
      expect(response.parsed_body).to include("accepted" => 1, "unchanged" => 1)

      # The same moment and content, written differently.
      again = event(occurred_at: "2026-01-02T00:00:00.000Z")
      expect(deliver("events", [ again ])).to include("accepted" => 0, "unchanged" => 1, "rejected" => [])
      expect(Event.count).to eq(1)
    end

    it "refuses different content under a used id, and keeps the first" do
      deliver("events", [ event ])
      deliver("events", [ event(details: { user_id: "u-2" }), event(id: "e-2"), event(id: "e-2", type: "feature_used", details: { feature: "csv" }) ])

      expect(response.parsed_body).to include("accepted" => 1, "unchanged" => 0)
      expect(codes).to eq(%w[id_conflict id_conflict])
      expect(Event.find_by!(external_id: "e-1").details).to eq("user_id" => "u-1")
    end

    it "keeps the valid items and reports the position and reason of the others" do
      body = deliver("events", [ nil, event, event(id: "e-2", customer_id: "nobody"), event(id: "e-3", type: "unknown") ])

      expect(body).to include("received" => 4, "accepted" => 1)
      expect(body["rejected"].map { |rejection| rejection.slice("index", "id", "code") }).to eq([
        { "index" => 0, "id" => nil, "code" => "invalid" },
        { "index" => 2, "id" => "e-2", "code" => "unknown_customer" },
        { "index" => 3, "id" => "e-3", "code" => "invalid" }
      ])
      expect(source.ingestion_batches.last).to have_attributes(accepted_count: 1, rejected_count: 3, unchanged_count: 0)
    end

    it "accepts a refused event once its customer is known" do
      deliver("events", [ event(customer_id: "c-2") ])
      deliver("customers", [ customer(id: "c-2") ])

      expect(deliver("events", [ event(customer_id: "c-2") ])).to include("accepted" => 1)
    end

    it "takes an empty delivery as a sign that the source is alive" do
      travel_to 1.minute.from_now do
        deliver("events", [])

        expect(response).to have_http_status(:ok)
        expect(source.reload.last_received_at).to eq(Time.current)
      end
    end

    it "keeps the contents of deliveries out of the logs" do
      log_file = Rails.root.join("log/test.log")
      start = log_file.read.length

      deliver("events", [ event(type: "error", details: { error_class: "E", message: "private-detail" }) ])

      # SQL is logged only at debug level, which production does not use.
      written = log_file.read[start..].lines.grep(/Parameters/).join
      expect(written).to include("FILTERED")
      expect(written).not_to include("private-detail")
    end
  end

  describe "customers" do
    it "updates a customer, but never with an older state" do
      deliver("customers", [ customer(plan: "standard", updated_at: "2026-01-02T00:00:00Z") ])
      expect(deliver("customers", [ customer(plan: "free") ])).to include("accepted" => 0, "unchanged" => 1)
      expect(organization.customer_accounts.sole.plan).to eq("standard")

      deliver("customers", [ customer(plan: "premium", features: %w[csv], settings: { csv_encoding: "UTF-8" }, updated_at: "2026-01-03T00:00:00Z") ])
      expect(organization.customer_accounts.sole).to have_attributes(
        plan: "premium", features: [ "csv" ], settings: { "csv_encoding" => "UTF-8" }
      )
    end

    it "uses the newest when one delivery has several states of a customer" do
      deliver("customers", [ customer(name: "新", updated_at: "2026-01-03T00:00:00Z"), customer(name: "旧") ])

      expect(response.parsed_body).to include("accepted" => 1, "unchanged" => 1)
      expect(organization.customer_accounts.sole.name).to eq("新")
    end

    it "refuses an update from the future, which would block later ones" do
      deliver("customers", [ customer(updated_at: 1.day.from_now.iso8601) ])

      expect(codes).to eq([ "invalid" ])
    end
  end

  describe "a delivery that cannot be read" do
    def post_body(body)
      post "/ingest/v1/events", params: body,
        headers: { "Authorization" => "Bearer #{key}", "Content-Type" => "application/json" }
    end

    it "is refused as a whole" do
      [ "{}", '{"events": {}}', "[]" ].each do |body|
        post_body(body)
        expect(response).to have_http_status(:bad_request), body
      end

      post_body({ events: Array.new(501) { event } }.to_json)
      expect(response).to have_http_status(:content_too_large)

      post_body({ events: [], padding: "a" * 1.megabyte }.to_json)
      expect(response).to have_http_status(:content_too_large)
      expect(IngestionBatch.count).to eq(0)
    end
  end
end
