require "rails_helper"

RSpec.describe "Investigations" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:cs) { create_member(role: "cs", organization:) }
  let(:cre) { create_member(role: "cre", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:customer) { observe(source) }
  let(:inquiry) do
    Inquiry.receive!(organization:, customer_account: customer, subject: "取り込めない", category: "defect",
      requester_name: "花子", body: "本文", request_id: "req-1")
  end
  let(:investigation) { Investigation.start_for!(inquiry, assignee: cs) }

  def start(as: cs, **arguments)
    graphql(<<~GRAPHQL, as:, **arguments)
      mutation($inquiry: ID, $customer: ID, $title: String) {
        startInvestigation(inquiryId: $inquiry, customerId: $customer, title: $title) { id title requestId assignee { id } }
      }
    GRAPHQL
  end

  def record(kind, body, as: cre)
    graphql(<<~GRAPHQL, as:, id: investigation.id, kind:, body:)
      mutation($id: ID!, $kind: RecordableEntryKind!, $body: String!) {
        recordInvestigationEntry(investigationId: $id, kind: $kind, body: $body) { entries { kind body authorName } }
      }
    GRAPHQL
  end

  def hand_over(to:, body: "設定は確認済み。原因を調べてほしい", as: cs)
    graphql(<<~GRAPHQL, as:, id: investigation.id, to: to.id, body:)
      mutation($id: ID!, $to: ID!, $body: String!) {
        handOverInvestigation(investigationId: $id, toMemberId: $to, body: $body) { assignee { id } entries { kind handedToName } }
      }
    GRAPHQL
  end

  def conclude(cause: "文字コードの違い", remedy: "設定の変更を案内した", as: cre)
    graphql(<<~GRAPHQL, as:, id: investigation.id, cause:, remedy:)
      mutation($id: ID!, $cause: String!, $remedy: String!) {
        concludeInvestigation(investigationId: $id, cause: $cause, remedy: $remedy) { concludedAt }
      }
    GRAPHQL
  end

  it "starts one investigation per inquiry, carrying over what is known" do
    first = start(inquiry: inquiry.id).dig("data", "startInvestigation")
    second = start(inquiry: inquiry.id, as: cre).dig("data", "startInvestigation")

    expect(first).to include("title" => "取り込めない", "requestId" => "req-1", "assignee" => { "id" => cs.id.to_s })
    expect(second).to eq(first)
  end

  it "starts without an inquiry when a customer and a title are given" do
    start(customer: customer.id, title: "失敗が続く理由")
    expect(Investigation.sole).to have_attributes(customer_account: customer, inquiry: nil, title: "失敗が続く理由")

    start(customer: customer.id, title: " ")
    expect(error_codes).to eq([ "INVALID" ])
    start(title: "顧客なし")
    expect(error_codes).to be_present
    expect(Investigation.count).to eq(1)
  end

  it "keeps facts apart from guesses, with who wrote them" do
    record("FACT", "文字コードが違う")
    entries = record("HYPOTHESIS", "書き出し設定が変わった").dig("data", "recordInvestigationEntry", "entries")

    expect(entries.map { |entry| entry["kind"] }).to eq(%w[FACT HYPOTHESIS])
    expect(entries.map { |entry| entry["authorName"] }).to eq([ cre.user.name ] * 2)
    expect { investigation.entries.first.update!(body: "変えた") }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end

  it "hands over with a note, to someone who can investigate" do
    hand_over(to: cre, body: " ")
    expect(error_codes).to eq([ "INVALID" ])
    hand_over(to: create_member(role: "viewer", organization:))
    expect(error_codes).to eq([ "NOT_ALLOWED" ])
    expect(investigation.reload.assignee).to eq(cs)

    result = hand_over(to: cre).dig("data", "handOverInvestigation")
    expect(result).to eq("assignee" => { "id" => cre.id.to_s }, "entries" => [ { "kind" => "HANDOVER", "handedToName" => cre.user.name } ])
  end

  it "needs a cause and a remedy to conclude, and then accepts no more entries until reopened" do
    conclude(cause: " ")
    expect(error_codes).to eq([ "INVALID" ])
    expect(investigation.reload).not_to be_concluded

    conclude
    record("FACT", "追加")
    expect(error_codes).to eq([ "NOT_ALLOWED" ])

    investigation.reload.reopen!(cre, "再発した")
    record("FACT", "追加")
    expect(investigation.reload.entries.order(:id).pluck(:kind)).to eq(%w[conclusion reopening fact])
  end

  it "refuses viewers and other organizations" do
    record("FACT", "x", as: create_member(role: "viewer", organization:))
    expect(error_codes).to eq([ "FORBIDDEN" ])

    outsider = create_member(organization: Organization.create!(name: "別の会社"))
    record("FACT", "x", as: outsider)
    expect(error_codes).to eq([ "NOT_FOUND" ])
    start(inquiry: inquiry.id, as: outsider)
    expect(error_codes).to eq([ "NOT_FOUND" ])
    hand_over(to: outsider)
    expect(error_codes).to eq([ "NOT_FOUND" ])
  end
end
