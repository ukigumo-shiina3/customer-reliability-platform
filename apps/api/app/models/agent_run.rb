# One proposal by the agent for an inquiry. Kept even when it was of no use, to be evaluated.
class AgentRun < ApplicationRecord
  class NotAllowed < StandardError; end

  # A worker that was stopped leaves its run behind; after this time it counts as failed.
  TIME_LIMIT = 10.minutes

  belongs_to :organization
  belongs_to :inquiry
  belongs_to :requested_by, class_name: "Membership"

  enum :status, { running: "running", done: "done", failed: "failed" }, prefix: :is, validate: true
  enum :action, { answer: "answer", ask: "ask", hand_over: "hand_over" }, prefix: :proposes, validate: { allow_nil: true }

  def self.start!(inquiry, membership:)
    raise NotAllowed, "この組織の記録は、外部のAIに送れません。" unless Ai.allowed_for?(inquiry.organization)

    inquiry.with_lock do
      raise NotAllowed, "終了した問い合わせです。" if inquiry.is_resolved? || inquiry.is_closed?

      if (running = inquiry.agent_runs.is_running.first)
        raise NotAllowed, "AIがすでに調べています。" if running.created_at > TIME_LIMIT.ago

        running.fail!
      end
      inquiry.agent_runs.create!(
        organization_id: inquiry.organization_id, requested_by: membership, model: Ai.provider.model, prompt_version: InquiryAgent::PROMPT_VERSION
      ).tap { |run| RunAgentJob.perform_later(run) }
    end
  end

  def perform!
    return unless is_running?

    result = InquiryAgent.new(inquiry).run
    with_lock { update!(**result.to_h, status: :done, finished_at: Time.current) if is_running? }
  end

  def fail!
    with_lock { update!(status: :failed, problem: "調べる途中で止まりました。", finished_at: Time.current) if is_running? }
  end
end
