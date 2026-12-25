require "net/http"

module Ai
  # Google's Gemini, by its Interactions API without anything stored there
  # (https://aistudio.google.com/docs/interactions-overview).
  class Gemini
    URL = URI("https://generativelanguage.googleapis.com/v1beta/interactions")
    # Those with a free tier, checked on 2026-12-24. Whether a key is charged depends on its
    # project, which this cannot see: use one without a billing account (docs/ai-setup.md).
    MODELS = %w[gemini-4-hydrogen gemini-helium].freeze
    THINKING_LEVEL = "medium"
    # The free tier has taken almost two minutes for an answer. AI_TIMEOUT_SECONDS allows more,
    # which the evaluation needs: an answer given up on may still count towards the daily limit.
    TIMEOUT = 120

    attr_reader :model

    def initialize(key: ENV["GEMINI_API_KEY"], model: ENV["AI_MODEL"].presence || MODELS.first,
      timeout: Integer(ENV["AI_TIMEOUT_SECONDS"].presence || TIMEOUT))
      raise ArgumentError, "GEMINI_API_KEY is not set" if key.blank?
      raise ArgumentError, "AI_MODEL must be one of #{MODELS.join(", ")}" unless MODELS.include?(model)

      @key = key
      @model = model
      @timeout = timeout
    end

    def call(request)
      read(post(body(request)))
    end

    private

    def body(request)
      {
        model:, store: false, system_instruction: request.system,
        input: request.messages.flat_map { |message| steps(message) },
        tools: request.tools.map { |tool| { type: "function", **tool } },
        response_format: { type: "text", mime_type: "application/json", schema: request.reply_schema },
        generation_config: { thinking_level: THINKING_LEVEL }
      }
    end

    def steps(message)
      case message[:role]
      when "user" then [ { type: "user_input", content: message[:text] } ]
      # Exactly as received: they carry the model's own thoughts, signed.
      when "model" then message[:raw]
      when "tool"
        message[:results].map do |result|
          { type: "function_result", name: result[:name], call_id: result[:id],
            result: [ { type: "text", text: JSON.generate(result[:result]) } ] }
        end
      end
    end

    def post(body)
      # By itself Net::HTTP looks only at http_proxy, even for https.
      proxy = URL.find_proxy
      http = Net::HTTP.new(URL.host, URL.port, proxy&.host, proxy&.port, proxy&.user, proxy&.password)
      http.use_ssl = true
      http.open_timeout = 10
      http.read_timeout = @timeout
      # The gateway decides about trying again.
      http.max_retries = 0
      http.post(URL.path, JSON.generate(body), "Content-Type" => "application/json", "x-goog-api-key" => @key)
    rescue SocketError, SystemCallError, Timeout::Error, OpenSSL::SSL::SSLError, EOFError => e
      raise Unavailable, e.class.name
    end

    def read(response)
      status = response.code.to_i
      raise LimitReached.new(retry_after: response["Retry-After"]&.to_i) if status == 429
      raise Unavailable, "HTTP #{status}" if status == 408 || status >= 500
      raise Rejected, "HTTP #{status}" unless status == 200

      interaction = JSON.parse(response.body)
      steps = interaction.fetch("steps")
      calls = steps.select { |step| step["type"] == "function_call" }
        .map { |step| ToolCall.new(id: step["id"], name: step["name"], arguments: step["arguments"] || {}) }
      raise BadReply, interaction["status"] unless calls.any? || interaction["status"] == "completed"

      usage = interaction["usage"] || {}
      Reply.new(
        tool_calls: calls, content: (JSON.parse(text(steps)) if calls.empty?), raw: steps,
        input_tokens: usage["total_input_tokens"].to_i,
        # Thoughts are priced like output.
        output_tokens: usage["total_output_tokens"].to_i + usage["total_thought_tokens"].to_i
      )
    rescue JSON::ParserError, KeyError
      raise BadReply
    end

    def text(steps)
      content = steps.select { |step| step["type"] == "model_output" }.flat_map { |step| step["content"] }
      content.select { |part| part.is_a?(Hash) && part["type"] == "text" }.map { |part| part["text"] }.join
    end
  end
end
