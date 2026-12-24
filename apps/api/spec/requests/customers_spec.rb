require "rails_helper"

RSpec.describe "Customers" do
  let(:organization) { Organization.create!(name: "架空の会社", onboarding_steps: %w[profile import], labels: { "import" => "取り込み" }) }
  let(:member) { create_member(role: "viewer", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:now) { Time.current }

  def list(**variables)
    graphql(<<~GRAPHQL, as: member, **variables).dig("data", "customers")
      query($search: String, $dataStatus: CustomerDataFilter, $sort: CustomerSort, $page: Int) {
        customers(search: $search, dataStatus: $dataStatus, sort: $sort, page: $page) {
          totalCount page pageCount
          nodes { name dataStatus lastLoginOn loginCount previousLoginCount errorCount onboardingDone onboardingTotal }
        }
      }
    GRAPHQL
  end

  def names(...)
    list(...)["nodes"].pluck("name")
  end

  it "summarizes each customer" do
    step = { type: "onboarding_step_completed", occurred_at: (now - 50.days).iso8601 }
    observe(source, events: [
      login_event(now - 40.days), login_event(now - 3.days), login_event(now - 2.days),
      error_event(now - 1.day), batch_event(now - 1.day, "failed"), batch_event(now - 1.day, "succeeded"),
      { **step, details: { step: "import" } }, { **step, details: { step: "not-required" } }
    ])

    expect(list["nodes"]).to eq([ {
      "name" => "架空商店", "dataStatus" => "FRESH", "lastLoginOn" => (now - 2.days).to_date.iso8601,
      "loginCount" => 2, "previousLoginCount" => 1, "errorCount" => 1, "onboardingDone" => 1, "onboardingTotal" => 2
    } ])
  end

  it "searches by part of the name or id, taking wildcards literally" do
    observe(source, id: "alpha-1", name: "青空商店")
    observe(source, id: "beta-2", name: "100%果汁")

    expect(names(search: "青空")).to eq([ "青空商店" ])
    expect(names(search: "BETA")).to eq([ "100%果汁" ])
    expect(names(search: "%")).to eq([ "100%果汁" ])
  end

  it "separates customers whose state is unknown, agreeing with the status shown" do
    late = DataSource.issue!(organization:, name: "止まった環境").first
    observe(source, id: "1", name: "届いている")
    observe(late, id: "2", name: "遅れている", at: now - 2.hours)
    observe(late, id: "3", name: "片方だけ遅れている", at: now - 2.hours)
    observe(source, id: "3", name: "片方だけ遅れている")
    organization.customer_accounts.create!(external_id: "4", name: "未受信", source_updated_at: now)

    expect(names(dataStatus: "CURRENT")).to eq([ "届いている" ])
    expect(names(dataStatus: "NOT_CURRENT")).to contain_exactly("遅れている", "片方だけ遅れている", "未受信")
    expect(list["nodes"].to_h { |node| node.values_at("name", "dataStatus") }).to eq(
      "届いている" => "FRESH", "遅れている" => "DELAYED", "片方だけ遅れている" => "DELAYED", "未受信" => "WAITING"
    )
  end

  it "puts customers who have been away longest first" do
    observe(source, id: "1", name: "最近", events: [ login_event(now - 1.day) ])
    observe(source, id: "2", name: "以前", events: [ login_event(now - 9.days) ])
    observe(source, id: "3", name: "なし")

    expect(names(sort: "LAST_LOGIN")).to eq(%w[なし 以前 最近])
  end

  it "divides the list into pages and treats a page out of range as the nearest one" do
    stub_const("CustomerSearch::PAGE_SIZE", 2)
    3.times { |index| observe(source, id: index.to_s, name: "顧客#{index}") }

    expect(list(page: 2)).to include("totalCount" => 3, "page" => 2, "pageCount" => 2)
    expect(names(page: 99)).to eq([ "顧客2" ])
    expect(list(page: -1)["page"]).to eq(1)
    expect(list(search: "該当なし", page: 5)).to include("totalCount" => 0, "page" => 1, "pageCount" => 1, "nodes" => [])
  end

  it "takes the same number of queries for more customers" do
    count = lambda do
      queries = 0
      counter = ->(*, payload) { queries += 1 unless payload[:name] == "SCHEMA" || payload[:cached] }
      ActiveSupport::Notifications.subscribed(counter, "sql.active_record") { list }
      queries
    end
    observe(source, id: "1", events: [ login_event(now) ])
    count.call
    one = count.call
    5.times { |index| observe(source, id: "more-#{index}", events: [ login_event(now) ]) }

    expect(count.call).to eq(one)
  end

  describe "one customer" do
    let(:detail) do
      <<~GRAPHQL
        query($id: ID!) {
          customer(id: $id) {
            name settings { label value }
            onboardingSteps { label completedAt }
            featureUsages { key daysUsed lastUsedOn }
            usageDays(days: 3) { date coverage loginCount }
            recentTroubles { jobLabel message }
          }
        }
      GRAPHQL
    end

    it "shows what was used, what never was, and which days are unknown" do
      use = { type: "feature_used", details: { feature: "csv" } }
      customer = observe(source, features: %w[csv report], settings: { encoding: "UTF-8" }, at: now - 1.day, events: [
        { **use, occurred_at: (now - 1.day).iso8601 }, { **use, occurred_at: (now - 40.days).iso8601 },
        error_event(now - 1.day, message: "読み取れません", request_id: "r-1"),
        { **batch_event(now - 1.day, "failed", job: "import", message: "読み取れません"), request_id: "r-1" },
        error_event(now - 2.days, message: "別のエラー", request_id: "r-2"), batch_event(now - 1.day, "succeeded")
      ])

      result = graphql(detail, as: member, id: customer.id).dig("data", "customer")

      expect(result["featureUsages"]).to eq([
        { "key" => "csv", "daysUsed" => 1, "lastUsedOn" => (now - 1.day).to_date.iso8601 },
        { "key" => "report", "daysUsed" => 0, "lastUsedOn" => nil }
      ])
      expect(result["onboardingSteps"]).to eq([
        { "label" => "profile", "completedAt" => nil }, { "label" => "取り込み", "completedAt" => nil }
      ])
      expect(result["settings"]).to eq([ { "label" => "encoding", "value" => "UTF-8" } ])
      expect(result["usageDays"].last).to eq("date" => Date.current.iso8601, "coverage" => "NONE", "loginCount" => nil)
      expect(result["recentTroubles"]).to eq([
        { "jobLabel" => "取り込み", "message" => "読み取れません" }, { "jobLabel" => nil, "message" => "別のエラー" }
      ])
    end

    it "does not exist for other organizations, in the list or by id" do
      customer = observe(source)
      outsider = create_member(organization: Organization.create!(name: "別の会社"), email_address: "other@example.com")

      graphql(detail, as: outsider, id: customer.id)

      expect(error_codes).to eq([ "NOT_FOUND" ])
      expect(graphql("{ customers { totalCount } }", as: outsider).dig("data", "customers", "totalCount")).to eq(0)
    end
  end
end
