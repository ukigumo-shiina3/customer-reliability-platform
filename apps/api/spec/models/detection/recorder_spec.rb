require "rails_helper"

RSpec.describe Detection::Recorder do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:member) { create_member(organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:now) { Time.current.floor }
  let(:customer) { observe(source, at: now, events: [ login_event(now - 20.days) ]) }
  let(:issue) { customer.issues.find_by!(kind: "no_recent_login") }

  def run(at)
    described_class.new(customer.reload, now: at).record
  end

  # Keeps the data current without any login.
  def still_silent(at)
    observe(source, at:)
    run(at)
  end

  before { run(now) }

  it "records an issue once and keeps its evidence up to date" do
    expect(issue.summary).to eq("20日間ログインがありません")

    still_silent(now + 1.day)

    expect(customer.issues.count).to eq(1)
    expect(issue.reload).to have_attributes(summary: "21日間ログインがありません", detected_at: now, last_found_at: now + 1.day)
  end

  it "leaves an issue as it is when the data stops" do
    expect { run(now + 2.days) }.not_to change { issue.reload.attributes }
  end

  it "ends an issue that nobody has started once the customer is back" do
    observe(source, at: now + 1.hour, events: [ login_event(now) ])
    run(now + 1.hour)

    expect(issue.reload).to have_attributes(status: "cleared", finished_at: now + 1.hour)
  end

  it "tells the person working on an issue that it is gone, without ending it" do
    issue.handle!(status: "in_progress", assignee: member, outcome: nil)
    observe(source, at: now + 1.hour, events: [ login_event(now) ])
    run(now + 1.hour)

    expect(issue.reload).to have_attributes(status: "in_progress", cleared_at: now + 1.hour, finished_at: nil)
  end

  { "done" => 7.days, "dismissed" => 28.days }.each do |status, period|
    it "waits #{period.inspect} before raising an issue again that was #{status}" do
      travel_to(now) { issue.handle!(status:, assignee: member, outcome: "電話で確認した") }

      still_silent(now + period - 1.hour)
      expect(customer.issues.unfinished).to be_empty

      still_silent(now + period + 1.hour)
      expect(customer.issues.unfinished.count).to eq(1)
    end
  end
end
