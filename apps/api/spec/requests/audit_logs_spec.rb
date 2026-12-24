require "rails_helper"

RSpec.describe "Audit logs" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:admin) { create_member(role: "admin", organization:) }
  let(:customer) { observe(DataSource.issue!(organization:, name: "本番環境").first) }
  let(:inquiry) do
    Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category: "defect", requester_name: "花子", body: "本文")
  end

  def reply(body)
    graphql(<<~GRAPHQL, as: admin, id: inquiry.id, body:)
      mutation($id: ID!, $body: String!) { replyToInquiry(inquiryId: $id, body: $body, internal: false) { id } }
    GRAPHQL
  end

  def logs(as:)
    graphql("{ auditLogs { nodes { action memberName subjectType subjectId details { label value } } } }", as:)
      .dig("data", "auditLogs", "nodes")
  end

  it "records who did what to which record, without what was written" do
    reply("花子さんへの回答")

    expect(logs(as: admin)).to eq([ {
      "action" => "reply_to_inquiry", "memberName" => admin.user.name, "subjectType" => "Inquiry", "subjectId" => inquiry.id.to_s,
      "details" => [ { "label" => "問い合わせの番号", "value" => inquiry.id.to_s }, { "label" => "社内メモ", "value" => "いいえ" } ]
    } ])
  end

  it "tells what a role was before, in words" do
    member = create_member(role: "cs", organization:)
    graphql("mutation($id: ID!) { updateMemberRole(memberId: $id, role: ADMIN) { id } }", as: admin, id: member.id)

    expect(logs(as: admin).sole["details"].to_h(&:values)).to match(
      "メンバー" => member.user.name, "変更前の役割" => a_string_including("カスタマーサポート"), "変更後の役割" => a_string_including("利用者の管理")
    )
  end

  it "has a label for everything it records" do
    mutations = Types::MutationType.fields.values.reject(&:public?).map(&:mutation)
    keys = mutations.flat_map { |mutation| mutation.auditable(mutation.arguments.values.to_h { |argument| [ argument.keyword, 1 ] }).keys }

    expect(keys.map(&:to_s) - Types::AuditLogType::LABELS.keys).to be_empty
  end

  it "has no record of a change that was refused, and no change without a record" do
    reply(" ")
    expect(AuditLog.count).to eq(0)

    allow(AuditLog).to receive(:create!).and_raise(ActiveRecord::StatementInvalid)
    expect { reply("回答") }.to raise_error(ActiveRecord::StatementInvalid)
    expect(inquiry.messages.count).to eq(1)
  end

  it "covers every mutation that a member can make" do
    mutations = Types::MutationType.fields.values.reject(&:public?).map(&:mutation)

    expect(mutations).to all(be < Mutations::BaseMutation)
    expect(mutations.reject { |mutation| mutation.instance_method(:resolve_with_support).owner == Mutations::BaseMutation }).to be_empty
  end

  it "is shown only to admins of the organization, and cannot be altered" do
    reply("回答")

    expect(logs(as: create_member(role: "admin", organization: Organization.create!(name: "別の会社")))).to eq([])
    logs(as: create_member(role: "cre", organization:))
    expect(error_codes).to eq([ "FORBIDDEN" ])
    expect { AuditLog.sole.destroy! }.to raise_error(ActiveRecord::ReadOnlyRecord)
  end
end
