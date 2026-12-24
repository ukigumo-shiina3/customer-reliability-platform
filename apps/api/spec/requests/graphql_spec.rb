require "rails_helper"

RSpec.describe "POST /graphql" do
  def execute(query, **params)
    post "/graphql", params: { query:, **params }, as: :json
    response.parsed_body
  end

  it "reports that the database is reachable" do
    body = execute("{ systemStatus { databaseConnected checkedAt } }")

    expect(response).to have_http_status(:ok)
    expect(body.dig("data", "systemStatus", "databaseConnected")).to be(true)
    expect(Time.zone.parse(body.dig("data", "systemStatus", "checkedAt"))).to be_within(1.minute).of(Time.current)
  end

  it "answers with a disconnected status instead of failing when the database is down" do
    allow(ActiveRecord::Base).to receive(:connection).and_raise(ActiveRecord::ConnectionNotEstablished)

    body = execute("{ systemStatus { databaseConnected } }")

    expect(body.dig("data", "systemStatus", "databaseConnected")).to be(false)
  end

  it "passes variables through to the query" do
    query = "query($skip: Boolean!) { systemStatus { databaseConnected @skip(if: $skip) checkedAt } }"

    body = execute(query, variables: { skip: true })

    expect(body.dig("data", "systemStatus").keys).to eq([ "checkedAt" ])
  end

  it "returns errors, not a server error, for an unknown field or a missing query" do
    expect(execute("{ nope }")["errors"]).to be_present
    expect(response).to have_http_status(:ok)

    expect(execute(nil)["errors"]).to be_present
    expect(response).to have_http_status(:ok)
  end
end
