require "rails_helper"

RSpec.describe Detection::Checks do
  let(:organization) { Organization.create!(name: "架空の会社", onboarding_steps: %w[profile import]) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:now) { Time.zone.local(2026, 6, 18, 12) }
  let(:contract) { { contract_started_on: "2026-01-01" } }

  # Observed from day one until now, so that the whole period is covered.
  def customer(events: [], at: now, since: now - 60.days, **attributes)
    observe(source, at: since, **contract, **attributes)
    observe(source, at:, events:, **contract, **attributes)
  end

  def check(kind, customer, now: self.now)
    described_class.new(customer.reload, now:).results.find { |result| result.kind == kind }
  end

  def state(kind, customer, **options)
    check(kind, customer, **options).state
  end

  it "answers every question for every customer, even one without any data" do
    silent = organization.customer_accounts.create!(external_id: "x", name: "X", source_updated_at: now)

    results = described_class.new(silent, now:).results

    expect(results.map(&:kind)).to eq(Detection::KINDS.keys)
    expect(results.reject { |r| r.state == :unknown }.map(&:kind)).to eq(%i[repeated_inquiries unresolved_inquiry])
    expect(results.map(&:summary)).to all(be_present)
  end

  describe "no recent login" do
    it "depends on the days since the last login" do
      expect(state(:no_recent_login, customer(events: [ login_event(now - 13.days) ]))).to eq(:clear)
      gone = customer(id: "c-2", events: [ login_event(now - 14.days) ])
      expect(check(:no_recent_login, gone)).to have_attributes(state: :found, summary: "14日間ログインがありません")
    end

    it "is unknown, not found, when the data has stopped" do
      gone = customer(events: [ login_event(now - 20.days) ], at: now - 3.days)

      expect(state(:no_recent_login, gone)).to eq(:unknown)
    end

    it "gives a new customer time for the first login" do
      expect(state(:no_recent_login, customer(contract_started_on: "2026-06-10"))).to eq(:clear)
      expect(state(:no_recent_login, customer(id: "c-2", contract_started_on: "2026-06-01"))).to eq(:found)
    end
  end

  describe "onboarding" do
    def step(name)
      { type: "onboarding_step_completed", occurred_at: (now - 1.day).iso8601, details: { step: name } }
    end

    it "is found when steps remain after the time allowed" do
      result = check(:onboarding_stalled, customer(events: [ step("profile") ]))

      expect(result.state).to eq(:found)
      expect(result.facts).to include("label" => "残っている設定", "value" => "import")
    end

    it "is clear for a new contract, and for one that has finished even if its data stopped" do
      expect(state(:onboarding_stalled, customer(contract_started_on: "2026-06-10"))).to eq(:clear)
      finished = customer(id: "c-2", events: [ step("profile"), step("import") ], at: now - 5.days + 4.days, since: now - 50.days)
      expect(state(:onboarding_stalled, finished)).to eq(:clear)
    end
  end

  describe "declining use" do
    def logins(days_ago, count)
      Array.new(count) { login_event(now - days_ago.days) }
    end

    it "compares two periods against the limit" do
      expect(state(:usage_declining, customer(events: logins(20, 10) + logins(3, 6)))).to eq(:clear)
      half = customer(id: "c-2", events: logins(20, 10) + logins(3, 5))
      expect(check(:usage_declining, half)).to have_attributes(state: :found, summary: "ログインが50%減っています")
    end

    it "does not count today, which is not over" do
      expect(state(:usage_declining, customer(events: logins(20, 10) + logins(0, 10)))).to eq(:found)
    end

    it "ignores customers who never used it much" do
      expect(state(:usage_declining, customer(events: logins(20, 9)))).to eq(:clear)
    end

    it "is unknown until there are two whole periods to compare" do
      expect(state(:usage_declining, customer(events: logins(3, 5), since: now - 20.days))).to eq(:unknown)
    end
  end

  describe "failing API" do
    def requests(ok:, failed:)
      ([ 200 ] * ok + [ 500 ] * failed).map do |status|
        { type: "api_request", occurred_at: (now - 1.hour).iso8601, details: { method: "GET", path: "/x", status: } }
      end
    end

    it "needs both enough failures and a high enough share" do
      expect(state(:api_failing, customer(events: requests(ok: 0, failed: 4)))).to eq(:clear)
      expect(state(:api_failing, customer(id: "c-2", events: requests(ok: 96, failed: 5)))).to eq(:clear)
      expect(state(:api_failing, customer(id: "c-3", events: requests(ok: 95, failed: 5)))).to eq(:found)
    end
  end

  describe "failing jobs" do
    it "looks only at the latest run of each job" do
      fixed = customer(events: [ batch_event(now - 2.hours, "failed"), batch_event(now - 1.hour, "succeeded") ])
      expect(state(:batch_failing, fixed)).to eq(:clear)

      other_job = customer(id: "c-2", events: [
        batch_event(now - 2.hours, "failed", message: "読み取れません"), batch_event(now - 1.hour, "succeeded", job: "another")
      ])
      result = check(:batch_failing, other_job)
      expect(result.state).to eq(:found)
      expect(result.facts).to include("label" => "内容", "value" => "読み取れません")
    end
  end

  describe "inquiries" do
    def inquiry(customer, at:, category: "setup")
      Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category:, requester_name: "花子", body: "本文", at:)
    end

    it "counts the same kind within the period, whether solved or not" do
      asking = customer
      inquiry(asking, at: now - 29.days)
      inquiry(asking, at: now - 3.days, category: "api")
      2.times { inquiry(asking, at: now - 2.days) }
      expect(state(:repeated_inquiries, asking)).to eq(:clear)

      inquiry(asking, at: now - 1.day)
      expect(state(:repeated_inquiries, asking)).to eq(:found)
    end

    it "finds one that has waited too long, even when it was answered" do
      waiting = customer
      question = inquiry(waiting, at: now - 7.days)
      question.reply!(nil, "回答", at: now - 6.days)
      expect(state(:unresolved_inquiry, waiting)).to eq(:found)

      question.confirm_resolved!(at: now)
      expect(state(:unresolved_inquiry, waiting)).to eq(:clear)
    end
  end

  it "uses the limits that the organization chose" do
    organization.change_thresholds!(no_login_days: 3)

    expect(state(:no_recent_login, customer(events: [ login_event(now - 4.days) ]))).to eq(:found)
  end
end
