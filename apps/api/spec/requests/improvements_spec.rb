require "rails_helper"

RSpec.describe "Improvements" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:cs) { create_member(role: "cs", organization:) }
  let(:customer) { observe(DataSource.issue!(organization:, name: "本番環境").first) }

  def ask(days_ago, category: "setup", body: "本文")
    Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category:, requester_name: "花子", body:, at: days_ago.days.ago)
  end

  def improvement(**attributes)
    organization.improvements.create!(title: "施策", kind: "faq", priority: "high", category: "setup", expected_effect: "減る", **attributes)
  end

  def save(as: cs, **variables)
    graphql(<<~GRAPHQL, as:, **variables)
      mutation($status: ImprovementStatus!, $doneOn: ISO8601Date, $assignee: ID) {
        saveImprovement(title: "施策", kind: FAQ, priority: HIGH, category: SETUP, expectedEffect: "減る", status: $status, doneOn: $doneOn, assigneeId: $assignee) { id }
      }
    GRAPHQL
  end

  it "compares the same number of days before and after, without the day itself" do
    [ 25, 21, 20, 11, 10, 5 ].each { |days| ask(days) }
    ask(3, category: "how_to")

    expect(improvement(status: "done", done_on: 10.days.ago.to_date).comparison).to have_attributes(days: 10, before: 2, after: 1)
  end

  it "looks only at inquiries with the word, taken literally" do
    ask(15, body: "100%にならない")
    ask(15, body: "100件")
    ask(5, body: "関係ない").reply!(cs, "100%にするには")

    expect(improvement(status: "done", done_on: 10.days.ago.to_date, keyword: "100%").comparison).to have_attributes(before: 1, after: 0)
  end

  it "says nothing before a week has passed" do
    expect(improvement(status: "done", done_on: 6.days.ago.to_date).comparison).to be_nil
    expect(improvement(status: "planned").comparison).to be_nil
  end

  it "needs the day it was done, not in the future, and people of the organization" do
    save(status: "DONE")
    expect(error_codes).to eq([ "INVALID" ])
    save(status: "DONE", doneOn: 1.day.from_now.to_date.iso8601)
    expect(error_codes).to eq([ "INVALID" ])
    save(status: "PLANNED", assignee: create_member(organization: Organization.create!(name: "別の会社")).id)
    expect(error_codes).to eq([ "NOT_FOUND" ])
    save(status: "PLANNED", as: create_member(role: "viewer", organization:))
    expect(error_codes).to eq([ "FORBIDDEN" ])

    save(status: "DONE", doneOn: Date.current.iso8601)
    expect(Improvement.sole).to be_is_done
  end

  it "counts why the agent did not help, as people judged it" do
    run = ask(1).agent_runs.create!(organization:, requested_by: cs, status: "done", finished_at: Time.current, model: "mock", prompt_version: "1")
    rate = "mutation($id: ID!, $helpful: Boolean!, $cause: UnhelpfulCause) { rateAgentRun(agentRunId: $id, helpful: $helpful, unhelpfulCause: $cause) { helpful } }"
    graphql(rate, as: cs, id: run.id, helpful: false)
    expect(error_codes).to eq([ "INVALID" ])
    graphql(rate, as: cs, id: run.id, helpful: false, cause: "KNOWLEDGE")

    trends = graphql("{ inquiryTrends { ratedRuns helpfulRuns causes { cause count } categories { category count previousCount } } }", as: cs)
    expect(trends.dig("data", "inquiryTrends")).to eq(
      "ratedRuns" => 1, "helpfulRuns" => 0, "causes" => [ { "cause" => "KNOWLEDGE", "count" => 1 } ],
      "categories" => [ { "category" => "SETUP", "count" => 1, "previousCount" => 0 } ]
    )
  end
end
