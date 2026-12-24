require "rails_helper"

RSpec.describe "Search and request tracing" do
  let(:organization) { Organization.create!(name: "架空の会社", labels: { "import" => "従業員の取り込み" }) }
  let(:member) { create_member(role: "viewer", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:at) { 1.hour.ago.floor }

  let!(:customer) do
    observe(source, name: "架空商店", events: [
      batch_event(at - 1.day, "failed", message: "読み取れません", request_id: nil).except(:request_id),
      batch_event(at + 7.seconds, "failed", message: "読み取れません", error_class: "CsvError", retry_of_run_id: "r-1").merge(request_id: "req-1"),
      error_event(at + 6.seconds, message: "読み取れません", request_id: "req-1").deep_merge(details: { context: { row: 3 } }),
      { type: "api_request", occurred_at: at.iso8601, request_id: "req-1", details: { method: "POST", path: "/imports", status: 202 } },
      { type: "api_request", occurred_at: at.iso8601, request_id: "req-ok", details: { method: "GET", path: "/x", status: 200 } }
    ].map { |event| event[:details].compact!; event })
  end
  let!(:inquiry) do
    Inquiry.receive!(organization:, customer_account: customer, subject: "取り込めない", category: "defect",
      requester_name: "花子", body: "100%失敗します", request_id: "req-1")
  end

  def search(term, as: member)
    graphql(<<~GRAPHQL, as:, term:).dig("data", "search")
      query($term: String!) {
        search(term: $term) {
          requestId
          customers { totalCount nodes { name } }
          inquiries { totalCount nodes { subject } }
          troubles { totalCount nodes { message requestId customer { name } } }
        }
      }
    GRAPHQL
  end

  def counts(term, **)
    search(term, **).values_at("customers", "inquiries", "troubles").map { |matches| matches["totalCount"] }
  end

  def trace(id, as: member)
    graphql(<<~GRAPHQL, as:, id:).dig("data", "requestTrace")
      query($id: String!) {
        requestTrace(id: $id) {
          customers { name } inquiries { subject }
          events { title failed facts { label value } }
          jobRuns { succeeded rerun requestId }
        }
      }
    GRAPHQL
  end

  it "finds each kind of record by what is written in it" do
    expect(counts("架空商")).to eq([ 1, 0, 0 ])
    expect(counts("取り込め")).to eq([ 0, 1, 0 ])
    expect(counts("読み取れ")).to eq([ 0, 0, 2 ])
    expect(counts(" csverror ")).to eq([ 0, 0, 1 ])
    expect(counts("req-1")).to eq([ 0, 1, 1 ])
  end

  it "takes the term literally, and finds nothing for an empty one" do
    expect(counts("100%失敗")).to eq([ 0, 1, 0 ])
    expect(counts("1%失敗")).to eq([ 0, 0, 0 ])
    expect(counts("  ")).to eq([ 0, 0, 0 ])
  end

  it "recognizes the id of a request that went well" do
    expect(search("req-ok")["requestId"]).to eq("req-ok")
    expect(search("req-")["requestId"]).to be_nil
  end

  it "tells the story of a request in order" do
    story = trace("req-1")

    expect(story["events"].map { |event| event.values_at("title", "failed") }).to eq([
      [ "APIの呼び出し：POST /imports", false ], [ "エラー：読み取れません", true ], [ "「従業員の取り込み」が失敗した", true ]
    ])
    expect(story["events"].second["facts"]).to include("label" => "行", "value" => "3")
    expect(story["inquiries"]).to eq([ { "subject" => "取り込めない" } ])
    expect(story["jobRuns"]).to eq([
      { "succeeded" => false, "rerun" => true, "requestId" => "req-1" },
      { "succeeded" => false, "rerun" => false, "requestId" => nil }
    ])
  end

  it "shows nothing to other organizations" do
    outsider = create_member(organization: Organization.create!(name: "別の会社"))

    expect(counts("req-1", as: outsider)).to eq([ 0, 0, 0 ])
    expect(search("req-1", as: outsider)["requestId"]).to be_nil
    trace("req-1", as: outsider)
    expect(error_codes).to eq([ "NOT_FOUND" ])
  end
end
