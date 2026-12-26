require "rails_helper"

RSpec.describe "Security" do
  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:admin) { create_member(role: "admin", organization:) }
  let(:cs) { create_member(role: "cs", organization:) }
  let(:outsider) { create_member(role: "admin", organization: Organization.create!(name: "別の会社")) }
  let(:inquiry) do
    customer = observe(DataSource.issue!(organization:, name: "本番環境").first)
    Inquiry.receive!(organization:, customer_account: customer, subject: "件名", category: "setup", requester_name: "花子", body: "電話は000-0000")
  end

  describe "what is open" do
    def names(type) = type.fields.select { |_, field| yield field }.keys

    it "is only what needs no login on purpose" do
      expect(names(Types::QueryType, &:public?)).to contain_exactly("requesterInquiry")
      expect(names(Types::MutationType, &:public?)).to contain_exactly("login", "requesterReply", "requesterConfirm")
    end

    it "lets a viewer change nothing" do
      expect(names(Types::MutationType) { |field| !field.public? && field.permission.nil? }).to eq([ "logout" ])
      expect(Membership::PERMISSIONS.values.flatten).not_to include("viewer")
    end
  end

  describe "limits" do
    it "stops many logins from one address, whichever the account" do
      stub_const("LoginLimit::ATTEMPTS", 2)
      login = ->(ip) do
        post "/graphql", params: { query: 'mutation { login(emailAddress: "a@example.com", password: "x") { token } }' }, as: :json, headers: { "X-Forwarded-For" => ip }
        error_codes
      end

      expect(Array.new(3) { login.("203.0.113.1") }.flatten).to eq(%w[LOGIN_FAILED LOGIN_FAILED TOO_MANY_ATTEMPTS])
      expect(login.("203.0.113.2")).to eq([ "LOGIN_FAILED" ])
      expect(RateCounter.pluck(:key).join).not_to include("203.0.113")
    end

    it "answers only the web app when a token is set, and takes the visitor's address from it" do
      allow(ENV).to receive(:[]).and_call_original
      allow(ENV).to receive(:[]).with("WEB_TOKEN").and_return("t0ken")
      stub_const("LoginLimit::ATTEMPTS", 1)
      login = ->(headers) do
        post "/graphql", params: { query: 'mutation { login(emailAddress: "a@example.com", password: "x") { token } }' }, as: :json, headers:
      end

      [ {}, { "X-Web-Token" => "wrong" } ].each { |headers| login.(headers); expect(response).to have_http_status(:forbidden) }
      codes = [ "203.0.113.1", "203.0.113.1", "203.0.113.2" ].flat_map { |ip| login.({ "X-Web-Token" => "t0ken", "X-Client-IP" => ip }); error_codes }
      expect(codes).to eq(%w[LOGIN_FAILED TOO_MANY_ATTEMPTS LOGIN_FAILED])
    end

    it "starts again once the time has passed" do
      hit = -> { RateCounter.hit!("k", limit: 1, period: 1.minute) }
      hit.call
      expect(&hit).to raise_error(RateCounter::Exceeded)
      travel(61.seconds) { expect(&hit).not_to raise_error }
    end

    it "tells a sender of data when to come back" do
      stub_const("Ingest::V1::DeliveriesController::DELIVERIES_PER_MINUTE", 1)
      key = DataSource.issue!(organization:, name: "本番環境").last
      2.times { post "/ingest/v1/events", params: { events: [] }.to_json, headers: { "Authorization" => "Bearer #{key}", "Content-Type" => "application/json" } }

      expect(response).to have_http_status(:too_many_requests)
      expect(response.headers["Retry-After"].to_i).to be_between(1, 60)
    end

    it "refuses a request that is too large" do
      post "/graphql", params: { query: "a" * 1.megabyte }, as: :json
      expect(response).to have_http_status(:content_too_large)
    end
  end

  describe "stopping a member" do
    let(:change) { "mutation($id: ID!, $active: Boolean!) { updateMemberAccess(memberId: $id, active: $active) { active } }" }

    it "ends their logins at once and keeps them out until allowed again" do
      token = Session.start!(cs).token
      graphql(change, as: admin, id: cs.id, active: false)

      graphql("{ viewer { organizationName } }", token:)
      expect(error_codes).to eq([ "UNAUTHENTICATED" ])
      login = "mutation($email: String!, $password: String!) { login(emailAddress: $email, password: $password) { token } }"
      graphql(login, email: cs.user.email_address, password: AccountHelpers::PASSWORD)
      expect(error_codes).to eq([ "LOGIN_FAILED" ])
      expect(graphql("{ members { id } }", as: admin).dig("data", "members").pluck("id")).to eq([ admin.id.to_s ])

      graphql(change, as: admin, id: cs.id, active: true)
      expect(graphql(login, email: cs.user.email_address, password: AccountHelpers::PASSWORD).dig("data", "login")).to be_present
    end

    it "is not possible for oneself, for others' members, or without permission" do
      graphql(change, as: admin, id: admin.id, active: false)
      expect(error_codes).to eq([ "NOT_ALLOWED" ])
      graphql(change, as: outsider, id: cs.id, active: false)
      expect(error_codes).to eq([ "NOT_FOUND" ])
      graphql(change, as: cs, id: admin.id, active: false)
      expect(error_codes).to eq([ "FORBIDDEN" ])
    end

    it "does not count stopped admins as remaining ones" do
      create_member(role: "admin", organization:).change_access!(active: false)
      expect { admin.change_role!("cs") }.to raise_error(Membership::LastAdminError)
    end
  end

  it "makes the links sent before useless" do
    old = inquiry.generate_token_for(:requester)
    renewed = graphql("mutation($id: ID!) { renewRequesterLink(inquiryId: $id) { requesterToken } }", as: cs, id: inquiry.id)

    expect(Inquiry.find_by_token_for(:requester, old)).to be_nil
    expect(Inquiry.find_by_token_for(:requester, renewed.dig("data", "renewRequesterLink", "requesterToken"))).to eq(inquiry)
  end

  describe "erasing what was written" do
    let(:erase) { "mutation($id: ID!) { eraseInquiryMessage(messageId: $id) { messages { body } } }" }

    it "removes the message and what the agent repeated of it" do
      run = inquiry.agent_runs.create!(organization:, requested_by: cs, status: "done", finished_at: Time.current, model: "mock", prompt_version: "1",
        reply: "000-0000の方へ", handover: { "checked" => [ "000-0000" ] }, steps: [ "000-0000" ])

      graphql(erase, as: admin, id: inquiry.messages.sole.id)

      expect(inquiry.messages.reload.sole.body).to eq(Erasure::ERASED)
      expect(run.reload.attributes.to_json).not_to include("000-0000")
      expect(AuditLog.last).to have_attributes(action: "erase_inquiry_message", membership: admin)
    end

    it "is for admins of the same organization" do
      graphql(erase, as: cs, id: inquiry.messages.sole.id)
      expect(error_codes).to eq([ "FORBIDDEN" ])
      graphql(erase, as: outsider, id: inquiry.messages.sole.id)
      expect(error_codes).to eq([ "NOT_FOUND" ])
    end

    it "removes a conclusion from the investigation too" do
      investigation = Investigation.start_for!(inquiry, assignee: cs)
      investigation.conclude!(cs, cause: "000-0000", remedy: "済")
      graphql("mutation($id: ID!) { eraseInvestigationEntry(entryId: $id) { id } }", as: admin, id: investigation.entries.sole.id)

      expect([ investigation.reload.attributes, investigation.entries.reload.map(&:body) ].to_json).not_to include("000-0000")
    end
  end
end
