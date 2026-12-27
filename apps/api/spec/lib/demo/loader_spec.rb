require "rails_helper"

# The scenarios in docs/demo-scenarios.md depend on these facts.
RSpec.describe Demo::Loader do
  # A Thursday morning; loading once keeps the suite fast.
  before(:all) do
    @now = Time.zone.local(2026, 6, 18, 9, 30)
    ApplicationRecord.connection.begin_transaction(joinable: false)
    Organization.find_or_create_by!(name: "ひなた勤怠クラウド（架空）").memberships.create!(
      role: "cre", user: User.create!(name: "調査 担当", email_address: "loader-cre@example.com", password: "password-1234")
    )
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
    stub_const("Demo::Catalog::HINATA", Demo::Catalog::HINATA.select { |customer| customer.id == "hinata-001" })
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

  it "continues everyday use without repeating or moving what is already there" do
    before = Event.count
    stories = -> { Event.where(kind: "error").order(:id).pluck(:external_id, :occurred_at) }
    stories_before = stories.call

    described_class.new(now: @now).catch_up
    expect(Event.count).to eq(before)

    described_class.new(now: @now + 1.day).catch_up
    expect(stories.call).to eq(stories_before)
    expect(events("hinata-001", "login").where("occurred_at > ?", @now)).to be_present
    expect(events("hinata-106").where("occurred_at > ?", @now - 3.days)).to be_empty

    fresh = DataSource.all.to_h { |source| [ source.name, source.freshness(now: @now + 1.day) ] }
    expect(fresh).to eq(
      "ひなた勤怠クラウド 本番" => :fresh, "ひなた勤怠クラウド 専用環境" => :stopped, "みなも請求サービス 本番" => :fresh
    )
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

  it "raises exactly the issues that the stories call for" do
    found = hinata.issues.unfinished.includes(:customer_account).group_by { |issue| issue.customer_account.external_id }
      .transform_values { |issues| issues.map(&:kind).sort }

    expect(found.slice("hinata-101", "hinata-102", "hinata-103", "hinata-104", "hinata-105")).to eq(
      "hinata-101" => %w[onboarding_stalled repeated_inquiries unresolved_inquiry usage_declining],
      "hinata-102" => %w[batch_failing], "hinata-103" => %w[batch_failing],
      "hinata-104" => %w[no_recent_login], "hinata-105" => %w[api_failing]
    )
    # The others can only have inquiries that nobody has settled.
    others = found.except("hinata-101", "hinata-102", "hinata-103", "hinata-104", "hinata-105")
    expect(others.values.flatten.uniq - %w[unresolved_inquiry]).to eq([])
    expect(others.keys).not_to include("hinata-106", "hinata-107", "hinata-108", "hinata-109")
  end

  it "case 1: onboarding has stopped and use is fading" do
    expect(events("hinata-101", "onboarding_step_completed").count).to eq(2)
    recent = logins_between("hinata-101", 28.days, 0.days)
    expect(recent).to be_positive
    # The contract is 45 days old, so only 17 days of normal use precede the decline.
    expect(recent / 28.0).to be < logins_between("hinata-101", 45.days, 28.days) / 17.0 * 0.6
  end

  it "has inquiries that point to the failures they are about" do
    traced = hinata.inquiries.where.not(request_id: nil)

    expect(traced.count).to eq(2)
    traced.each do |inquiry|
      expect(inquiry.customer_account.events.troubles.where(request_id: inquiry.request_id)).to be_present
    end
    expect(hinata.inquiries.where("received_at > ? OR resolved_at > ?", @now, @now)).to be_empty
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

  it "case 4: the investigation of the earlier failure says what solved it" do
    past = hinata.investigations.find_by!(request_id: "req-hinata-103-closing-1")

    expect(past).to have_attributes(concluded?: true, remedy: include("再実行"))
    expect(past.entries.pluck(:kind)).to contain_exactly("fact", "hypothesis", "check")
  end

  it "has a customer who shares a failure without having asked about it" do
    group = ErrorGroup.all(hinata, now: @now).find { |each| each.error_class == "DatabaseTimeoutError" }

    expect(group.affected.map { |affected| [ affected.customer.external_id, affected.count, affected.inquiries.size ] })
      .to eq([ [ "hinata-109", 3, 0 ], [ "hinata-105", 15, 1 ] ])
  end

  it "separates a customer who left from one whose data stopped arriving" do
    left, stopped = %w[hinata-104 hinata-106].map { |id| hinata.customer_accounts.find_by!(external_id: id) }
    yesterday = [ @now.to_date - 1 ]

    expect(left.data_current?(now: @now)).to be(true)
    expect(UsageHistory.new(left).days(yesterday).sole).to have_attributes(
      coverage: :complete, usage: have_attributes(login_count: 0)
    )
    expect(stopped.data_current?(now: @now)).to be(false)
    expect(UsageHistory.new(stopped).days(yesterday).sole).to have_attributes(coverage: :none, usage: nil)
  end

  it "has daily counts that agree with the events" do
    by_event = Event.where(kind: "login")
      .group(:customer_account_id, Arel.sql("(occurred_at AT TIME ZONE 'UTC' AT TIME ZONE 'Asia/Tokyo')::date")).count
    by_day = DailyUsage.where("login_count > 0").pluck(:customer_account_id, :date, :login_count)

    expect(by_day.to_h { |id, date, count| [ [ id, date ], count ] }).to eq(by_event)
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
    recent = Event.where(occurred_at: (@now - Demo::Loader::RECENT)..)

    expect(recent).to exist
    expect(Event.where("received_at < occurred_at")).to be_empty
    expect(recent.where("received_at - occurred_at > interval '6 hours'")).to be_empty
    expect(Event.where("occurred_at > ?", @now)).to be_empty
  end

  # docs/evaluation.md. An expectation without grounds here would punish an honest answer.
  describe "the evaluation cases" do
    def source_text(source)
      type, name = source.split(":", 2)
      case type
      when "article" then hinata.articles.published.find_by!(title: name).body
      when "inquiry" then hinata.inquiries.is_resolved.where(subject: name).first!.messages.map(&:body).join
      when "request" then hinata.events.where(request_id: name).to_a.tap { |found| raise source if found.empty? }.map { |event| event.details.to_json }.join
      when "customer" then hinata.customer_accounts.find_by!(external_id: name).name
      end
    end

    it "come from customers that exist, and belong to the request they mention" do
      Evals::Cases.all.each do |item|
        customer = hinata.customer_accounts.find_by!(external_id: item.customer)
        expect(customer.events.where(request_id: item.request_id)).to exist, item.id if item.request_id
      end
    end

    it "expect answers that can be drawn from their sources" do
      Evals::Cases.all.each do |item|
        text = item.sources.map { |source| source_text(source) }.join
        next unless item.action == "answer"

        item.must_mention.each { |choices| expect(choices).to include(satisfy { |word| text.include?(word) }), "#{item.id}: #{choices}" }
      end
    end

    it "can be run and compared, leaving no inquiry behind" do
      cases = Evals::Cases.all.select { |item| %w[vague-error approver].include?(item.id) }
      runner = Evals::Runner.new(hinata, provider: Ai::Mock.new)
      expect { cases.zip(runner.run(cases)) { |item, outcome| runner.save!(item, outcome) } }.not_to change(Inquiry, :count)

      expect(EvaluationReport.new(hinata).versions.sole).to have_attributes(model: "mock", measured: 2, passed: 2, forbidden: 0)
      expect(cases).to all(satisfy { |item| runner.measured?(item) })
      EvaluationOutcome.first.update!(case_digest: "of an older case")
      expect(EvaluationReport.new(hinata).versions.sole.measured).to eq(1)
    end

    it "ask back only where the records hold no hint" do
      Evals::Cases.all.select { |item| item.action == "ask" }.each do |item|
        expect(events(item.customer, "error").where(occurred_at: (@now - 7.days)..)).to be_empty, item.id
      end
    end
  end
end
