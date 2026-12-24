require "rails_helper"

RSpec.describe Ai::Gemini do
  let(:gemini) { described_class.new(key: "dummy") }
  let(:request) do
    Ai::Request.new(system: "指示", messages:, tools: [ { name: "look", description: "見る", parameters: { type: "object", properties: {} } } ], reply_schema: { type: "object" })
  end
  let(:messages) { [ { role: "user", text: "質問" } ] }

  def respond(status, body = {})
    response = instance_double(Net::HTTPResponse, code: status.to_s, body: body.is_a?(String) ? body : body.to_json, :[] => nil)
    allow_any_instance_of(Net::HTTP).to receive(:post) { |_, _, sent, headers| @sent = JSON.parse(sent); @headers = headers; response }
  end

  it "asks for a tool, and hands the model's own steps back unchanged with the result" do
    steps = [ { "type" => "thought", "signature" => "abc" }, { "type" => "function_call", "id" => "7", "name" => "look", "arguments" => { "a" => 1 } } ]
    respond(200, status: "requires_action", steps:, usage: { total_input_tokens: 5, total_output_tokens: 2, total_thought_tokens: 3 })
    reply = gemini.call(request)

    expect(reply).to have_attributes(tool_calls: [ Ai::ToolCall.new(id: "7", name: "look", arguments: { "a" => 1 }) ], content: nil, input_tokens: 5, output_tokens: 5)
    messages.push({ role: "model", raw: reply.raw }, { role: "tool", results: [ { id: "7", name: "look", result: { "found" => 1 } } ] })
    respond(200, status: "completed", steps: [ { type: "model_output", content: [ { type: "text", text: '{"action":"ask"}' } ] } ])

    expect(gemini.call(request).content).to eq("action" => "ask")
    expect(@sent).to include("store" => false, "model" => "gemini-4-hydrogen")
    expect(@sent["input"]).to match([ include("type" => "user_input"), *steps, include("type" => "function_result", "call_id" => "7") ])
    expect(@headers).to include("x-goog-api-key" => "dummy")
  end

  it "tells troubles that pass from those that do not" do
    { 429 => Ai::LimitReached, 503 => Ai::Unavailable, 400 => Ai::Rejected, 403 => Ai::Rejected }.each do |status, error|
      respond(status, error: { message: "質問" })
      expect { gemini.call(request) }.to raise_error(error) { |raised| expect(raised.message).not_to include("質問") }
    end
    allow_any_instance_of(Net::HTTP).to receive(:post).and_raise(Net::ReadTimeout)
    expect { gemini.call(request) }.to raise_error(Ai::Unavailable)
  end

  it "does not take a cut-off or broken reply for an answer" do
    respond(200, status: "incomplete", steps: [ { type: "model_output", content: [ { type: "text", text: "{}" } ] } ])
    expect { gemini.call(request) }.to raise_error(Ai::BadReply)
    respond(200, status: "completed", steps: [ { type: "model_output", content: [ { type: "text", text: "{" } ] } ])
    expect { gemini.call(request) }.to raise_error(Ai::BadReply)
  end

  it "refuses models without a free tier, and to start without a key" do
    expect { described_class.new(key: "dummy", model: "gemini-4-carbon") }.to raise_error(ArgumentError)
    expect { described_class.new(key: nil) }.to raise_error(ArgumentError)
  end
end
