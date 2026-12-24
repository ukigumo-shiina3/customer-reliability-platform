require "rails_helper"

RSpec.describe "POST /graphql" do
  it "returns errors, not a server error, for an unknown field or a missing query" do
    expect(graphql("{ nope }")["errors"]).to be_present
    expect(response).to have_http_status(:ok)

    expect(graphql(nil)["errors"]).to be_present
    expect(response).to have_http_status(:ok)
  end

  # New fields are closed by default; opening one must be a deliberate change here.
  it "leaves only login and the requester's page open to people who are not logged in" do
    root_fields = CrpSchema.query.fields.values + CrpSchema.mutation.fields.values

    expect(root_fields).to all(be_a(Types::RootField))
    expect(root_fields.select(&:public?).map(&:name))
      .to contain_exactly("login", "requesterInquiry", "requesterReply", "requesterConfirm")
  end

  it "rejects a request without a login, or with an invalid token" do
    expect(graphql("{ members { id } }")["data"]).to be_nil
    expect(error_codes).to eq([ "UNAUTHENTICATED" ])

    graphql("{ members { id } }", token: "invalid")
    expect(error_codes).to eq([ "UNAUTHENTICATED" ])
  end
end
