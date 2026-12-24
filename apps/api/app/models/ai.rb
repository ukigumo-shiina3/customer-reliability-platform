# The only way to a language model. Which one answers is decided by AI_PROVIDER, and
# without it nothing leaves this server.
module Ai
  # A passing trouble: trying again may help.
  class Unavailable < StandardError; end
  # Too many requests for now, or for today.
  class LimitReached < Unavailable
    # Seconds until it may work again, if the provider said so.
    attr_reader :retry_after

    def initialize(message = nil, retry_after: nil)
      super(message)
      @retry_after = retry_after
    end
  end
  # The request or the key is wrong: trying again does not help.
  class Rejected < StandardError; end
  # The model answered with something that cannot be used.
  class BadReply < StandardError; end

  # messages: { role: "user", text: }, { role: "model", raw: <that of the reply> }, { role: "tool", results: [ { id:, name:, result: } ] }
  # tools: { name:, description:, parameters: <JSON Schema> }
  # reply_schema: the JSON Schema of the final reply
  Request = Data.define(:system, :messages, :tools, :reply_schema)
  ToolCall = Data.define(:id, :name, :arguments)
  # Either tool_calls, or content (a Hash) when the model is done.
  # raw: what the provider wants to see again in the next turn
  Reply = Data.define(:tool_calls, :content, :input_tokens, :output_tokens, :raw) do
    def initialize(raw: nil, **rest) = super
  end

  # Whether what an organization holds may be sent to the model.
  def self.allowed_for?(organization)
    provider.is_a?(Mock) || organization.fictional_data?
  end

  def self.provider
    return Mock.new if PublicDemo.on?

    case name = ENV.fetch("AI_PROVIDER", "mock")
    when "mock" then Mock.new
    when "gemini" then Gemini.new
    else raise ArgumentError, "unknown AI_PROVIDER: #{name}"
    end
  end
end
