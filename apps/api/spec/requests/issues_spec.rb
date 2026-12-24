require "rails_helper"

RSpec.describe "Issues" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:member) { create_member(role: "cs", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let!(:customer) { observe(source, events: [ login_event(20.days.ago) ]) }
  let(:issue) { organization.issues.sole }

  before { DetectIssuesJob.perform_now(organization) }

  def handle(status, as: member, **variables)
    graphql(<<~GRAPHQL, as:, id: issue.id, status:, **variables)
      mutation($id: ID!, $status: IssueHandlingStatus!, $assignee: ID, $outcome: String) {
        handleIssue(issueId: $id, status: $status, assigneeId: $assignee, outcome: $outcome) { status }
      }
    GRAPHQL
    issue.reload
  end

  it "shows the evidence and the condition behind an issue" do
    result = graphql("{ issues(status: UNFINISHED) { nodes { title condition summary facts { label value } customer { name } } } }", as: member)

    expect(result.dig("data", "issues", "nodes").sole).to include(
      "title" => "ログインが途絶えている", "condition" => "14日以上ログインがない", "summary" => "20日間ログインがありません",
      "facts" => [ { "label" => "最後のログイン", "value" => 20.days.ago.to_date.strftime("%Y/%-m/%-d") } ],
      "customer" => { "name" => "架空商店" }
    )
  end

  it "needs a result to finish an issue, and can take it up again" do
    handle("DONE", outcome: " ")
    expect(error_codes).to eq([ "INVALID" ])
    expect(issue).to be_is_open

    expect(handle("DONE", assignee: member.id, outcome: "利用を再開した")).to have_attributes(
      status: "done", assignee: member, finished_at: be_present
    )
    expect(handle("IN_PROGRESS")).to have_attributes(status: "in_progress", finished_at: nil)
  end

  it "marks the customers who need support in the list" do
    observe(source, id: "c-2", name: "元気な会社", events: [ login_event(1.day.ago) ])

    found = graphql("{ customers(needsSupport: true) { nodes { name issues { title } } } }", as: member)

    expect(found.dig("data", "customers", "nodes")).to eq([ { "name" => "架空商店", "issues" => [ { "title" => "ログインが途絶えている" } ] } ])
  end

  it "refuses viewers and other organizations" do
    handle("DONE", as: create_member(role: "viewer", organization:), outcome: "x")
    expect(error_codes).to eq([ "FORBIDDEN" ])

    handle("DONE", as: create_member(organization: Organization.create!(name: "別の会社")), outcome: "x")
    expect(error_codes).to eq([ "NOT_FOUND" ])
  end

  describe "limits" do
    let(:admin) { create_member(role: "admin", organization:) }
    let(:defaults) { Detection::Thresholds::DEFINITIONS.to_h { |key, definition| [ key.to_s.camelize(:lower), definition.default ] } }

    def change(as: admin, **values)
      arguments = defaults.merge(values.stringify_keys).map { |key, value| "#{key}: #{value}" }.join(", ")
      graphql("mutation { changeDetectionThresholds(#{arguments}) { conditions { condition } } }", as:)
    end

    it "change the condition shown and start a new check" do
      result = nil
      expect { result = change(noLoginDays: 30) }.to have_enqueued_job(DetectIssuesJob).with(organization)

      expect(result.dig("data", "changeDetectionThresholds", "conditions").first["condition"]).to eq("30日以上ログインがない")
      expect(organization.reload.detection_thresholds).to eq("no_login_days" => 30)
    end

    it "must be within range, and are only for admins" do
      change(noLoginDays: 0)
      expect(error_codes).to eq([ "INVALID" ])

      change(as: member, noLoginDays: 30)
      expect(error_codes).to eq([ "FORBIDDEN" ])
      expect(organization.reload.detection_thresholds).to eq({})
    end
  end
end
