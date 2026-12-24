require "rails_helper"

RSpec.describe Dashboard do
  subject(:dashboard) { described_class.new(organization, now:) }

  let(:organization) { Organization.create!(name: "架空の会社", onboarding_steps: %w[profile import]) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:stopped_source) { DataSource.issue!(organization:, name: "専用環境").first }
  let(:now) { Time.zone.local(2026, 6, 18, 12) }

  def inquiry(received:, replied: nil, resolved: nil, category: "setup")
    @asking ||= observe(source, id: "asking", at: now)
    Inquiry.receive!(organization:, customer_account: @asking, subject: "件名", category:, requester_name: "花子", body: "本文", at: received)
      .tap do |inquiry|
        inquiry.reply!(nil, "回答", at: replied) if replied
        inquiry.confirm_resolved!(at: resolved) if resolved
      end
  end

  def step(name)
    { type: "onboarding_step_completed", occurred_at: (now - 1.day).iso8601, details: { step: name } }
  end

  def request(status)
    { type: "api_request", occurred_at: (now - 5.days).iso8601, details: { method: "GET", path: "/x", status: } }
  end

  it "has no value, rather than zero, when there is nothing to measure" do
    metrics = %i[first_reply_time resolution_time resolution_rate onboarding_rate api_error_rate batch_failure_rate]

    expect(metrics.map { |name| dashboard.public_send(name).value }).to all(be_nil)
  end

  it "uses the median, so that one long case does not hide the usual wait" do
    [ 1.hour, 2.hours, 20.days ].each { |wait| inquiry(received: now - 21.days, replied: now - 21.days + wait) }
    inquiry(received: now - 40.days, replied: now - 29.days)
    inquiry(received: now - 1.day)

    expect(dashboard.first_reply_time).to have_attributes(value: 120, total: 3)
  end

  it "counts as resolved only what the requester confirmed and did not raise again" do
    at = now - 10.days
    inquiry(received: at, replied: at + 1.hour, resolved: at + 2.hours)
    inquiry(received: at, replied: at + 1.hour)
    inquiry(received: at, replied: at + 1.hour, resolved: at + 2.hours).tap do |again|
      again.requester_reply!("また起きた", at: at + 1.day)
      again.reply!(nil, "回答", at: at + 2.days)
      again.confirm_resolved!(at: at + 3.days)
    end
    inquiry(received: at, replied: at + 1.hour, category: "api").close!(nil, "返事がない", at: at + 5.days)
    inquiry(received: now - 6.days, replied: now - 6.days, resolved: now - 5.days)

    expect(dashboard.resolution_rate).to have_attributes(value: 25, count: 1, total: 4)
    expect(dashboard.categories.map { |row| [ row[:category], row[:count], row[:resolution_rate].total ] })
      .to eq([ [ "setup", 4, 3 ], [ "api", 1, 1 ] ])
  end

  it "groups inquiries into weeks that end today" do
    inquiry(received: now - 1.hour)
    inquiry(received: (now - 6.days).beginning_of_day)
    inquiry(received: (now - 6.days).beginning_of_day - 1.second)

    weeks = dashboard.weekly_inquiries

    expect(weeks.size).to eq(8)
    expect(weeks.last(2)).to eq([
      { starts_on: Date.new(2026, 6, 5), ends_on: Date.new(2026, 6, 11), count: 1 },
      { starts_on: Date.new(2026, 6, 12), ends_on: Date.new(2026, 6, 18), count: 2 }
    ])
  end

  it "leaves out customers whose data has stopped, and says how many" do
    contract = { contract_started_on: "2026-01-01", features: %w[report] }
    used = { type: "feature_used", occurred_at: (now - 1.day).iso8601, details: { user_id: "u-1", feature: "report" } }
    observe(source, id: "done", at: now, events: [ step("profile"), step("import"), used ], **contract)
    observe(source, id: "halfway", at: now, events: [ step("profile"), step("profile") ], **contract)
    observe(source, id: "new", at: now, contract_started_on: "2026-06-10")
    observe(stopped_source, id: "silent", at: now - 4.days, events: [ request(500) ], **contract)

    expect(dashboard).to have_attributes(customer_count: 4, customers_without_data: 1)
    expect(dashboard.onboarding_rate).to have_attributes(value: 50, count: 1, total: 2, excluded: 1)
    expect(dashboard.features.sole).to include(key: "report", rate: have_attributes(value: 50, count: 1, total: 2, excluded: 1))
  end

  it "measures failures of requests and jobs within their periods" do
    recent = ->(status) { request(status).merge(occurred_at: (now - 1.hour).iso8601) }
    observe(source, at: now, events: [
      recent[200], recent[404], recent[200], recent[503], request(500),
      batch_event(now - 6.days, "failed"), batch_event(now - 1.day, "succeeded"), batch_event(now - 8.days, "failed")
    ])

    expect(dashboard.api_error_rate).to have_attributes(value: 25, count: 1, total: 4)
    expect(dashboard.batch_failure_rate).to have_attributes(value: 50, count: 1, total: 2)
  end

  it "does not count other organizations" do
    other = DataSource.issue!(organization: Organization.create!(name: "別の会社"), name: "x").first
    observe(other, at: now)

    expect(dashboard.customer_count).to eq(0)
  end
end
