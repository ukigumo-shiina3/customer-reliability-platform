require "rails_helper"

RSpec.describe "Agent runs" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:cs) { create_member(role: "cs", organization:) }
  let(:customer) { observe(DataSource.issue!(organization:, name: "本番環境").first) }
  let(:inquiry) do
    Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category: "defect", requester_name: "花子", body: "本文")
  end

  def start(as: cs)
    graphql("mutation($id: ID!) { startAgentRun(inquiryId: $id) { status mock } }", as:, id: inquiry.id)
  end

  def latest
    graphql("query($id: ID!) { inquiry(id: $id) { latestAgentRun { status action reply problem } } }", as: cs, id: inquiry.id)
      .dig("data", "inquiry", "latestAgentRun")
  end

  it "proposes a reply without sending it" do
    expect { perform_enqueued_jobs(only: RunAgentJob) { start } }.not_to change { inquiry.messages.count }

    expect(latest).to include("status" => "DONE", "action" => "ASK", "reply" => be_present, "problem" => nil)
    expect(inquiry.reload).to be_is_open
  end

  it "looks into an inquiry once at a time, and gives up on a run that was left behind" do
    start
    start
    expect(error_codes).to eq([ "NOT_ALLOWED" ])

    AgentRun.sole.update!(created_at: 1.hour.ago)
    start
    expect(error_codes).to be_empty
    expect(AgentRun.order(:id).map(&:status)).to eq(%w[failed running])
  end

  it "says so when something unexpected happens" do
    allow_any_instance_of(InquiryAgent).to receive(:run).and_raise("boom")
    perform_enqueued_jobs(only: RunAgentJob) { start }

    expect(latest).to include("status" => "FAILED", "problem" => be_present, "reply" => nil)
  end

  it "sends only fictional data to a model outside this server" do
    allow(Ai).to receive(:provider).and_return(Ai::Gemini.new(key: "dummy"))
    start
    expect(error_codes).to eq([ "NOT_ALLOWED" ])

    organization.update!(fictional_data: true)
    start
    expect(error_codes).to be_empty
  end

  it "does not ask the same twice, until something new is written" do
    perform_enqueued_jobs(only: RunAgentJob) { start }
    start
    expect(error_codes).to eq([ "NOT_ALLOWED" ])

    inquiry.requester_reply!("追加の情報")
    start
    expect(error_codes).to be_empty
  end

  it "stops at the number of runs for a day, counted for each organization" do
    stub_const("ENV", ENV.to_h.merge("AI_RUNS_PER_DAY" => "1"))
    perform_enqueued_jobs(only: RunAgentJob) { start }
    inquiry.requester_reply!("追加の情報")
    start
    expect(response.parsed_body["errors"].sole["message"]).to include("1回")

    AgentRun.sole.update!(created_at: 1.day.ago)
    start
    expect(error_codes).to be_empty
  end

  it "is refused to viewers, to other organizations and for a finished inquiry" do
    start(as: create_member(role: "viewer", organization:))
    expect(error_codes).to eq([ "FORBIDDEN" ])
    start(as: create_member(organization: Organization.create!(name: "別の会社")))
    expect(error_codes).to eq([ "NOT_FOUND" ])
    inquiry.close!(cs, "連絡がない")
    start
    expect(error_codes).to eq([ "NOT_ALLOWED" ])
    expect(AgentRun.count).to eq(0)
  end
end
