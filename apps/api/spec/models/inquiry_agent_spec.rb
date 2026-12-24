require "rails_helper"

RSpec.describe InquiryAgent do
  # Plays back a conversation, and keeps what it was sent.
  class ScriptedProvider
    attr_reader :requests

    def initialize(*script)
      @script = script
      @requests = []
    end

    def model = "scripted"

    def call(request)
      @requests << request
      step = @script.size > 1 ? @script.shift : @script.first
      raise step if step.is_a?(Class)

      calls = step.is_a?(Array) ? step.map { |name, arguments| Ai::ToolCall.new(id: "1", name:, arguments:) } : []
      Ai::Reply.new(tool_calls: calls, content: (step if calls.empty?), input_tokens: 10, output_tokens: 1)
    end
  end

  let(:organization) { Organization.create!(name: "架空の会社") }
  let(:staff) { create_member(role: "cs", organization:) }
  let(:source) { DataSource.issue!(organization:, name: "本番環境").first }
  let(:customer) { observe(source, events: [ error_event(1.hour.ago, request_id: "req-1") ]) }
  let(:inquiry) { ask(customer, "従業員のCSVを取り込めない") }

  def ask(customer_account, subject, body: "従業員のCSVを取り込めません", **attributes)
    Inquiry.receive!(organization: customer_account.organization, customer_account:, subject:, category: "defect", requester_name: "花子", body:, **attributes)
  end

  def article(audience, title: "従業員のCSVを取り込めないとき")
    organization.articles.create!(author: staff, title:, body: "従業員のCSVの本文", category: "defect", audience:, published_at: Time.current)
  end

  def run(*script, for_inquiry: inquiry)
    @provider = ScriptedProvider.new(*script)
    described_class.new(for_inquiry, gateway: Ai::Gateway.new(@provider, pause: ->(_) { })).run
  end

  def proposal(action, *sources, **rest)
    { "action" => action, "reply" => "文面", "sources" => sources, "handover" => {}, **rest.stringify_keys }
  end

  # What the model was told by the tools it used.
  def tool_results
    @provider.requests.last.messages.last[:results].map { |result| result[:result] }
  end

  it "accepts an answer that rests on what it has seen" do
    found = article("customer")
    result = run([ [ "search_articles", { "query" => "従業員のCSV" } ] ], proposal("answer", "article:#{found.id}"))

    expect(result).to have_attributes(
      action: "answer", reply: "文面", problem: nil, input_tokens: 20, output_tokens: 2,
      sources: [ { "key" => "article:#{found.id}", "title" => found.title } ], model_calls: 2,
      steps: %w[search_articles search_past_inquiries customer_status search_articles].map { |tool| { "tool" => tool, "ok" => true } }
    )
  end

  it "gives the model what is usually needed at once, to do with a single call" do
    found = article("customer")

    expect(run(proposal("answer", "article:#{found.id}"))).to have_attributes(action: "answer", model_calls: 1)
  end

  it "leaves it to a person when the answer has no grounds or invented ones" do
    article("customer")
    expect(run(proposal("answer"))).to have_attributes(action: "hand_over", reply: nil, problem: include("根拠がありません"))
    expect(run(proposal("answer", "article:999"))).to have_attributes(action: "hand_over", reply: nil, problem: include("見ていない"))
  end

  it "leaves it to a person when the model fails, talks nonsense or never finishes" do
    expect(run(Ai::Unavailable)).to have_attributes(action: "hand_over", problem: include("利用できません"))
    expect(run(Ai::BadReply)).to have_attributes(action: "hand_over", problem: include("読み取れません"))
    expect(run(proposal("delete"))).to have_attributes(action: "hand_over", problem: include("読み取れません"))
    expect(run([ [ "customer_status", {} ] ])).to have_attributes(action: "hand_over", problem: include("上限"))
    expect(@provider.requests.size).to eq(described_class::MAX_TURNS)
  end

  it "stops when an inquiry takes far more than usual" do
    stub_const("InquiryAgent::MAX_TOKENS", 20)
    result = run([ [ "customer_status", {} ] ])

    expect(result).to have_attributes(action: "hand_over", problem: include("上限"), model_calls: 2)
  end

  it "never shows the model an internal article, an internal note or another customer" do
    article("internal")
    inquiry.add_note!(staff, "社内だけのメモ")
    other = observe(source, id: "c-2", name: "別の商店", events: [ error_event(1.hour.ago, request_id: "req-2", message: "別の失敗") ])
    ask(other, "従業員のCSVを取り込めない", body: "秘密の質問").tap { |past| past.reply!(staff, "過去の回答") }.confirm_resolved!
    run([ [ "search_articles", { "query" => "従業員のCSV" } ], [ "search_past_inquiries", { "query" => "従業員のCSV" } ],
      [ "request_events", { "request_id" => "req-2" } ], [ "customer_status", { "customer_id" => other.id } ] ], proposal("ask"))

    shown = @provider.requests.last.messages.to_s
    expect(shown).to include("従業員のCSVを取り込めないとき", "過去の回答")
    expect(shown).not_to include("従業員のCSVの本文")
    expect(shown).not_to include("社内だけのメモ")
    expect(shown).not_to match(/別の商店|別の失敗|秘密の質問/)
  end

  it "tells the model about its mistakes instead of failing" do
    run([ [ "drop_tables", {} ], [ "request_events", { "request_id" => { "a" => 1 } } ], [ "instance_eval", { "query" => "x" } ] ], proposal("ask"))

    expect(tool_results).to all(have_key("error"))
  end

  it "offers no tool that takes a customer, an organization or a change" do
    arguments = AgentTools::DEFINITIONS.flat_map { |tool| tool[:parameters][:properties].keys }

    expect(arguments.uniq).to contain_exactly(:query, :request_id)
  end

  describe "with the mock" do
    def mocked(target) = described_class.new(target).run

    it "goes through the same steps to each of the three actions" do
      expect(mocked(ask(customer, "動きません", body: "困っています"))).to have_attributes(action: "ask", problem: nil)
      expect(mocked(ask(customer, "失敗した", request_id: "req-1"))).to have_attributes(
        action: "hand_over", problem: nil, handover: include("facts" => [ include("失敗しました") ])
      )
      article("customer")
      expect(mocked(inquiry)).to have_attributes(action: "answer", problem: nil, reply: include("従業員のCSVの本文"))
    end
  end
end
