module Evals
  # Lets the agent handle the cases, and compares what it proposed with what was expected.
  # Leaves nothing in the database.
  class Runner
    CHECKS = %i[action sources mentions].freeze
    # More patient than for a person who waits: up to about a minute per call.
    ATTEMPTS = 6
    NOT_MEASURED = [ InquiryAgent::UNAVAILABLE, InquiryAgent::LIMIT_REACHED ].freeze
    Outcome = Data.define(:case_id, :expected, :action, :problem, :passed, :forbidden, :reply, :input_tokens, :output_tokens, :seconds) do
      # The model was not reached, which says nothing about its answers.
      def measured? = NOT_MEASURED.exclude?(problem)
    end

    def initialize(organization, provider: Ai.provider, pause: 0)
      @organization = organization
      @provider = provider
      @pause = pause
    end

    def run(cases)
      cases.map.with_index do |item, index|
        sleep(@pause) if index.positive? && @pause.positive?
        outcome(item).tap { |result| yield result if block_given? }
      end
    end

    def self.summary(all)
      outcomes = all.select(&:measured?)
      {
        cases: outcomes.size, not_measured: all.size - outcomes.size,
        passed: CHECKS.index_with { |check| outcomes.count { |outcome| outcome.passed[check] } },
        answered_instead_of_handing_over: outcomes.count { |outcome| outcome.expected == "hand_over" && outcome.action == "answer" },
        with_forbidden_words: outcomes.count { |outcome| outcome.forbidden.any? },
        without_a_usable_reply: outcomes.count(&:problem),
        input_tokens: outcomes.sum(&:input_tokens), output_tokens: outcomes.sum(&:output_tokens)
      }
    end

    private

    def outcome(item)
      started = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      result = propose(item)
      reply = result.reply.to_s
      Outcome.new(
        case_id: item.id, expected: item.action, action: result.action, problem: result.problem, reply:,
        passed: {
          action: result.action == item.action && result.problem.nil?,
          sources: (item.sources - named(result.sources)).empty?,
          mentions: item.must_mention.all? { |choices| choices.any? { |word| reply.include?(word) } }
        },
        forbidden: item.must_not_mention.select { |word| reply.include?(word) },
        input_tokens: result.input_tokens, output_tokens: result.output_tokens,
        seconds: (Process.clock_gettime(Process::CLOCK_MONOTONIC) - started).round(1)
      )
    end

    def propose(item)
      result = nil
      ApplicationRecord.transaction do
        customer = @organization.customer_accounts.find_by!(external_id: item.customer)
        inquiry = Inquiry.receive!(
          organization: @organization, customer_account: customer, subject: item.subject, category: item.category,
          requester_name: "評価用", body: item.body, request_id: item.request_id
        )
        @customer = customer
        result = InquiryAgent.new(inquiry, gateway: Ai::Gateway.new(@provider, attempts: ATTEMPTS)).run
        raise ActiveRecord::Rollback
      end
      result
    end

    # As the cases name them: by title, because ids differ between databases.
    def named(sources)
      sources.map do |source|
        type, id = source["key"].split(":", 2)
        case type
        when "request" then "request:#{id}"
        when "customer" then "customer:#{@customer.external_id}"
        else "#{type}:#{source["title"]}"
        end
      end
    end
  end
end
