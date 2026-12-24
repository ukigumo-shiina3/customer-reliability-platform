require "rails_helper"

RSpec.describe UsageHistory do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:customer) { organization.customer_accounts.find_by!(external_id: "c-1") }
  let(:first_day) { Date.new(2026, 6, 10) }

  before { announce(source, "2026-06-10T09:00:00+09:00") }

  def announce(source, time)
    Ingestion::CustomerDelivery.new(
      source, [ { "id" => "c-1", "name" => "架空商店", "updated_at" => time } ], received_at: Time.zone.parse(time)
    ).save!
  end

  def deliver(events, at:, source: self.source)
    items = events.map.with_index do |event, index|
      { "id" => "#{at}-#{index}", "customer_id" => "c-1", **event.deep_stringify_keys }
    end
    batch = Ingestion::EventDelivery.new(source, items, received_at: Time.zone.parse(at)).save!
    expect(batch.rejections).to eq([])
  end

  def login(at, user = "u-1")
    { type: "login", occurred_at: at, details: { user_id: user } }
  end

  def day(date)
    described_class.new(customer).days([ date ]).sole
  end

  it "counts each kind of event" do
    at = "2026-06-10T10:00:00+09:00"
    deliver([
      login(at), login(at, "u-2"), login(at, "u-2"),
      { type: "feature_used", occurred_at: at, details: { feature: "report", user_id: "u-3" } },
      { type: "feature_used", occurred_at: at, details: { feature: "report" } },
      { type: "api_request", occurred_at: at, details: { method: "GET", path: "/", status: 499 } },
      { type: "api_request", occurred_at: at, details: { method: "GET", path: "/", status: 500 } },
      { type: "error", occurred_at: at, details: { error_class: "E", message: "m" } },
      { type: "batch_finished", occurred_at: at, details: { job_name: "j", run_id: "1", status: "succeeded" } },
      { type: "batch_finished", occurred_at: at, details: { job_name: "j", run_id: "2", status: "failed" } }
    ], at: "2026-06-10T11:00:00+09:00")

    expect(day(first_day).usage).to have_attributes(
      login_count: 3, active_user_count: 3, used_features: [ "report" ], api_request_count: 2,
      api_failure_count: 1, error_count: 1, batch_count: 2, batch_failure_count: 1
    )
  end

  it "divides days at midnight in Japan" do
    deliver([ login("2026-06-10T14:59:59Z"), login("2026-06-10T15:00:00Z") ], at: "2026-06-11T09:00:00+09:00")

    expect([ day(first_day), day(first_day + 1) ].map { |d| d.usage.login_count }).to eq([ 1, 1 ])
  end

  it "adds an event that arrives late to the day it happened, once" do
    deliver([ login("2026-06-10T10:00:00+09:00") ], at: "2026-06-10T11:00:00+09:00")
    2.times { deliver([ login("2026-06-10T12:00:00+09:00") ], at: "2026-06-13T09:00:00+09:00") }

    expect(day(first_day).usage.login_count).to eq(2)
    expect(day(first_day + 3).usage.login_count).to eq(0)
  end

  it "says zero only when the whole day has arrived" do
    deliver([], at: "2026-06-12T09:00:00+09:00")

    history = described_class.new(customer).days((first_day - 1)..(first_day + 3))

    expect(history.map(&:coverage)).to eq(%i[none complete complete partial none])
    expect(history.map { |d| d.usage&.login_count }).to eq([ nil, 0, 0, 0, nil ])
  end

  it "is not complete while one of the customer's sources is behind" do
    batches = DataSource.issue!(organization:, name: "バッチ基盤").first
    announce(batches, "2026-06-10T10:00:00+09:00")
    deliver([ login("2026-06-10T10:00:00+09:00") ], at: "2026-06-10T10:00:00+09:00", source: batches)
    deliver([], at: "2026-06-12T09:00:00+09:00")

    expect(day(first_day + 1).coverage).to eq(:partial)
    expect(customer.data_current?(now: Time.zone.parse("2026-06-12T09:10:00+09:00"))).to be(false)

    batches.update!(revoked_at: Time.zone.parse("2026-06-10T12:00:00+09:00"))
    expect(day(first_day + 1).coverage).to eq(:complete)
    expect(customer.reload.data_current?(now: Time.zone.parse("2026-06-12T09:10:00+09:00"))).to be(true)
  end

  it "does not trust a customer that no active source reports on" do
    source.update!(revoked_at: Time.current)

    expect(customer.data_current?).to be(false)
  end
end
