require "rails_helper"

# The scenarios in docs/demo-scenarios.md depend on these facts.
RSpec.describe Demo::Loader do
  # A Thursday morning; loading once keeps the suite fast.
  before(:all) do
    @now = Time.zone.local(2026, 6, 18, 9, 30)
    ApplicationRecord.connection.begin_transaction(joinable: false)
    described_class.new(now: @now).reset!
  end
  after(:all) { ApplicationRecord.connection.rollback_transaction }

  let(:hinata) { Organization.find_by!(name: "ひなた勤怠クラウド（架空）") }

  def events(id, kind = nil)
    scope = hinata.customer_accounts.find_by!(external_id: id).events.order(:occurred_at)
    kind ? scope.where(kind:) : scope
  end

  def logins_between(id, from, to)
    events(id, "login").where(occurred_at: (@now - from)..(@now - to)).count
  end

  it "resets to the same data, leaving other organizations alone" do
    # Two customers are enough here, and much faster than all of them.
    stub_const("Demo::Catalog::HINATA", Demo::Catalog::HINATA.select { |customer| customer.id == "hinata-101" })
    stub_const("Demo::Catalog::MINAMO", Demo::Catalog::MINAMO.first(1))
    content = -> { Event.pluck(:data_source_id, :external_id, :content_digest).sort }
    described_class.new(now: @now).reset!
    before = content.call
    other = Organization.create!(name: "利用者の会社")
    other.customer_accounts.create!(external_id: "x", name: "X", source_updated_at: @now)

    described_class.new(now: @now).reset!

    expect(content.call).to eq(before)
    expect(other.customer_accounts.count).to eq(1)
  end

  it "adds nothing when setup runs again" do
    expect { described_class.new(now: @now + 1.day).load_if_empty }.not_to change(IngestionBatch, :count)
  end

  it "gives healthy customers steady use, finished onboarding and no failures" do
    healthy = Demo::Catalog::HINATA.first(Demo::Catalog::HEALTHY_NAMES.size).map(&:id)

    healthy.each do |id|
      expect(events(id, "onboarding_step_completed").count).to eq(5), id
      expect(logins_between(id, 7.days, 0.days)).to be_positive, id
    end
    ids = hinata.customer_accounts.where(external_id: healthy).select(:id)
    failures = Event.where(customer_account_id: ids).where("kind = 'error' OR details->>'status' IN ('failed', '500')")
    expect(failures).to be_empty
  end

  it "case 1: onboarding has stopped and use is fading" do
    expect(events("hinata-101", "onboarding_step_completed").count).to eq(2)
    recent = logins_between("hinata-101", 28.days, 0.days)
    expect(recent).to be_positive
    # The contract is 45 days old, so only 17 days of normal use precede the decline.
    expect(recent / 28.0).to be < logins_between("hinata-101", 45.days, 28.days) / 17.0 * 0.6
  end

  it "case 2: a request leads to the cause, and the rerun failed the same way" do
    runs = events("hinata-102", "batch_finished").where("details->>'job_name' = 'employee_csv_import'")
    expect(runs.map { |run| run.details["status"] }.uniq).to eq([ "failed" ])
    expect(runs.second.details["retry_of_run_id"]).to eq(runs.first.details["run_id"])

    trace = events("hinata-102").where(request_id: runs.last.request_id)
    expect(trace.map(&:kind)).to eq(%w[api_request error batch_finished])
    detected = trace.second.details.dig("context", "detected_encoding")
    expect(detected).not_to eq(runs.last.customer_account.settings["csv_encoding"])
  end

  it "case 4: the earlier lock timeout was fixed by a rerun, the latest is still open" do
    runs = events("hinata-103", "batch_finished").where("details->>'job_name' = 'monthly_closing'").map(&:details)

    expect(runs.map { |run| run["status"] }).to eq(%w[failed succeeded failed])
    expect(runs.second["retry_of_run_id"]).to eq(runs.first["run_id"])
  end

  it "separates a customer who left from one whose data stopped arriving" do
    expect(logins_between("hinata-104", 30.days, 0.days)).to eq(0)
    expect(events("hinata-104").last.data_source.last_received_at).to eq(@now)

    expect(logins_between("hinata-106", 2.days, 0.days)).to eq(0)
    expect(events("hinata-106").last.data_source.last_received_at).to be_within(6.hours).of(@now - 3.days)
  end

  it "has API failures only in the last hours" do
    failures = events("hinata-105", "api_request").where("details->>'status' = '500'")

    expect(failures.count).to be > 10
    expect(failures.first.occurred_at).to be > @now - 10.hours
  end

  it "gives each organization its own customer for a shared external id" do
    names = CustomerAccount.where(external_id: "hinata-001").pluck(:name)

    expect(names).to contain_exactly("ソラミミ商会", "ナミマクラ旅館")
  end

  it "records every event as received after it happened, within one delivery" do
    recent = Event.where(occurred_at: (@now - 59.days)..)

    expect(recent.where("received_at < occurred_at")).to be_empty
    expect(recent.where("received_at - occurred_at > interval '6 hours'")).to be_empty
    expect(Event.where("occurred_at > ?", @now)).to be_empty
  end
end
