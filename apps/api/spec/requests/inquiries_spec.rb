require "rails_helper"

RSpec.describe "Inquiries" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:staff) { create_member(role: "cs", organization:) }
  let(:customer) { organization.customer_accounts.create!(external_id: "c-1", name: "架空商店", source_updated_at: Time.current) }
  let(:inquiry) { receive }
  let(:token) { inquiry.generate_token_for(:requester) }

  def receive(subject: "取り込めません", category: "defect", organization: self.organization, customer_account: customer)
    Inquiry.receive!(organization:, customer_account:, subject:, category:, requester_name: "架空 花子", body: "助けてください")
  end

  def reply(body = "お試しください", internal: false, as: staff)
    graphql(<<~GRAPHQL, as:, id: inquiry.id, body:, internal:)
      mutation($id: ID!, $body: String!, $internal: Boolean!) {
        replyToInquiry(inquiryId: $id, body: $body, internal: $internal) { status }
      }
    GRAPHQL
    inquiry.reload
  end

  def requester_reply(body = "まだ直りません")
    graphql("mutation($t: String!, $b: String!) { requesterReply(token: $t, body: $b) { status } }", t: token, b: body)
    inquiry.reload
  end

  def confirm
    graphql("mutation($t: String!) { requesterConfirm(token: $t) { status } }", t: token)
    inquiry.reload
  end

  def close(reason)
    graphql("mutation($id: ID!, $r: String!) { closeInquiry(inquiryId: $id, reason: $r) { status } }", as: staff, id: inquiry.id, r: reason)
    inquiry.reload
  end

  it "is registered and organized by staff" do
    created = graphql(<<~GRAPHQL, as: staff, customer: customer.id).dig("data", "createInquiry")
      mutation($customer: ID!) {
        createInquiry(customerId: $customer, subject: "件名", category: SETUP, requesterName: "花子", body: "本文", requestId: "") {
          id status messages { body authorKind }
        }
      }
    GRAPHQL
    expect(created).to include("status" => "OPEN", "messages" => [ { "body" => "本文", "authorKind" => "REQUESTER" } ])

    graphql(<<~GRAPHQL, as: staff, id: created["id"], assignee: staff.id)
      mutation($id: ID!, $assignee: ID) { organizeInquiry(inquiryId: $id, assigneeId: $assignee, category: API) { id } }
    GRAPHQL
    expect(organization.inquiries.sole).to have_attributes(
      status: "in_progress", category: "api", assignee: staff, request_id: nil
    )
  end

  it "is resolved when the requester confirms the answer" do
    expect(reply).to be_is_waiting
    expect(confirm).to have_attributes(status: "resolved", resolved_at: be_present)
  end

  it "does not count an answer as a solution, nor accept a confirmation before any answer" do
    confirm

    expect(error_codes).to eq([ "NOT_ALLOWED" ])
    expect(inquiry).to be_is_open
  end

  it "keeps the time of the first answer, ignoring notes" do
    reply("調査中", internal: true)
    expect(inquiry).to have_attributes(status: "open", first_replied_at: nil)

    first = reply.first_replied_at
    travel 1.hour
    expect(reply.first_replied_at).to eq(first)
  end

  it "reopens when the requester writes again" do
    reply
    confirm

    expect(requester_reply).to have_attributes(status: "in_progress", resolved_at: nil, reopened_at: be_present)
  end

  it "can be closed without confirmation only with a reason, and not as resolved" do
    expect(close(" ")).to be_is_open
    expect(error_codes).to eq([ "INVALID" ])

    expect(close("返信がないため")).to have_attributes(status: "closed", resolved_at: nil)
    expect(inquiry.messages.last).to have_attributes(internal: true, body: "返信がないため")
  end

  describe "the requester's page" do
    let(:query) do
      "query($t: String!) { requesterInquiry(token: $t) { subject confirmable messages { body authorKind } } }"
    end

    it "shows the conversation but never the notes" do
      reply("社内の相談", internal: true)
      reply("回答です")

      page = graphql(query, t: token).dig("data", "requesterInquiry")

      expect(page["messages"].pluck("body")).to eq([ "助けてください", "回答です" ])
      expect(page["confirmable"]).to be(true)
    end

    it "opens only with an unaltered link that has not expired" do
      graphql(query, t: "#{token}x")
      expect(error_codes).to eq([ "NOT_FOUND" ])

      graphql(query, t: inquiry.id.to_s)
      expect(error_codes).to eq([ "NOT_FOUND" ])

      valid = token
      travel Inquiry::REQUESTER_LINK_LIFETIME + 1.minute
      graphql(query, t: valid)
      expect(error_codes).to eq([ "NOT_FOUND" ])
    end

    it "limits how much can be sent in a short time" do
      stub_const("Inquiry::REQUESTER_MESSAGES_PER_HOUR", 2)
      requester_reply
      expect(error_codes).to eq([])
      requester_reply
      expect(error_codes).to eq([ "NOT_ALLOWED" ])
    end
  end

  it "lets viewers read but not act, and does not give them the requester's link" do
    viewer = create_member(role: "viewer", organization:)

    seen = graphql("query($id: ID!) { inquiry(id: $id) { subject requesterToken } }", as: viewer, id: inquiry.id)
    expect(seen.dig("data", "inquiry")).to eq("subject" => "取り込めません", "requesterToken" => nil)

    reply(as: viewer)
    expect(error_codes).to eq([ "FORBIDDEN" ])
  end

  it "keeps organizations apart" do
    other = Organization.create!(name: "別の会社")
    outsider = create_member(role: "admin", organization: other)

    graphql("query($id: ID!) { inquiry(id: $id) { subject } }", as: outsider, id: inquiry.id)
    expect(error_codes).to eq([ "NOT_FOUND" ])
    reply(as: outsider)
    expect(error_codes).to eq([ "NOT_FOUND" ])

    graphql(<<~GRAPHQL, as: staff, id: inquiry.id, assignee: outsider.id)
      mutation($id: ID!, $assignee: ID) { organizeInquiry(inquiryId: $id, assigneeId: $assignee, category: API) { id } }
    GRAPHQL
    expect(error_codes).to eq([ "NOT_FOUND" ])
  end

  it "keeps what people wrote out of the logs" do
    log_file = Rails.root.join("log/test.log")
    start = log_file.read.length

    requester_reply("private-text")

    written = log_file.read[start..].lines.grep(/Parameters/).join
    expect(written).to include("FILTERED")
    expect(written).not_to include("private-text")
  end

  it "filters the list" do
    receive(subject: "解決済み").then { |done| done.reply!(staff, "回答"); done.confirm_resolved! }
    receive(subject: "自分の担当", category: "api").organize!(assignee: staff, category: "api")
    receive(subject: "取り込めません")

    list = lambda do |arguments|
      graphql("{ inquiries(#{arguments}) { nodes { subject customer { name } } } }", as: staff)
        .dig("data", "inquiries", "nodes").pluck("subject")
    end

    expect(list.("status: UNFINISHED")).to eq(%w[取り込めません 自分の担当])
    expect(list.("status: RESOLVED")).to eq(%w[解決済み])
    expect(list.("mine: true")).to eq(%w[自分の担当])
    expect(list.("category: DEFECT, search: \"取り込\"")).to eq(%w[取り込めません])
    expect(list.("search: \"架空商店\"").size).to eq(3)
  end
end
