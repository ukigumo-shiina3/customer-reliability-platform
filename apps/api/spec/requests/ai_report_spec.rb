require "rails_helper"

RSpec.describe "AI report" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:member) { create_member(role: "viewer", organization:) }
  let(:item) { Evals::Cases.all.find { |candidate| candidate.action == "hand_over" } }

  def outcome(version, action:, **rest)
    organization.evaluation_outcomes.create!(
      model: "m", prompt_version: version, case_id: item.id, case_digest: item.digest, split: item.split, expected: item.action, action:,
      action_passed: action == item.action, sources_passed: true, mentions_passed: true, input_tokens: 10, output_tokens: 5, seconds: 2, **rest
    )
  end

  def report(as: member, **variables)
    graphql(<<~GRAPHQL, as:, **variables).dig("data", "aiReport")
      query($split: String) { aiReport(split: $split) { totalCases runsToday
        versions { promptVersion measured passed forbidden answeredInsteadOfHandingOver averageTokens outcomes { subject passed } }
        usage { model runs modelCalls paidTierDollars } } }
    GRAPHQL
  end

  it "compares versions, and counts a forbidden word as a failure" do
    outcome("1", action: "answer", updated_at: 1.day.ago)
    outcome("2", action: "hand_over", forbidden: [ "言葉" ])

    expect(report["versions"]).to match([
      include("promptVersion" => "2", "measured" => 1, "passed" => 0, "forbidden" => 1, "answeredInsteadOfHandingOver" => 0),
      include("promptVersion" => "1", "passed" => 0, "answeredInsteadOfHandingOver" => 1, "averageTokens" => 15,
        "outcomes" => [ { "subject" => item.subject, "passed" => false } ])
    ])
    expect(report(split: Evals::Cases::SPLITS.without(item.split).first)["versions"]).to be_empty
    expect(report(as: create_member(organization: Organization.create!(name: "別の会社")))["versions"]).to be_empty
  end

  it "adds up what was used, with a price only where there is one" do
    customer = observe(DataSource.issue!(organization:, name: "本番環境").first)
    inquiry = Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category: "defect", requester_name: "花子", body: "本文")
    %w[mock gemini-helium gemini-helium].each do |model|
      organization.agent_runs.create!(inquiry:, requested_by: member, status: "done", finished_at: Time.current, model:, prompt_version: "1",
        model_calls: 1, input_tokens: 1_000_000, output_tokens: 0)
    end

    expect(report).to include("runsToday" => 3, "usage" => [
      { "model" => "gemini-helium", "runs" => 2, "modelCalls" => 2, "paidTierDollars" => 3.0 },
      { "model" => "mock", "runs" => 1, "modelCalls" => 1, "paidTierDollars" => nil }
    ])
  end
end
