# One proposal by the agent for an inquiry. Kept even when it was of no use, to be evaluated.
class AgentRun < ApplicationRecord
  class NotAllowed < StandardError; end

  # A worker that was stopped leaves its run behind; after this time it counts as failed.
  TIME_LIMIT = 10.minutes

  # For each organization. A free tier has its own limit, which is shared by all of them.
  RUNS_PER_DAY = 50
  # The records may have changed after this time even if the inquiry has not.
  REUSE_FOR = 1.hour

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
      digest = InquiryAgent.new(inquiry).question_digest
      if reusable?(inquiry, digest)
        raise NotAllowed, "問い合わせの内容が、前回の調査から変わっていません。前回の結果を使ってください。"
      end
      if where(organization_id: inquiry.organization_id, created_at: Time.current.beginning_of_day..).count >= runs_per_day
        raise NotAllowed, "AIに調べてもらえる1日の回数（#{runs_per_day}回）に達しました。"
      end

      inquiry.agent_runs.create!(
        question_digest: digest,
        organization_id: inquiry.organization_id, requested_by: membership, model: Ai.provider.model, prompt_version: InquiryAgent::PROMPT_VERSION
      ).tap { |run| RunAgentJob.perform_later(run) }
    end
  end

  def self.runs_per_day
    Integer(ENV["AI_RUNS_PER_DAY"].presence || RUNS_PER_DAY)
  end

  # Asking the same again would only use up the quota. A run with a problem may be repeated.
  def self.reusable?(inquiry, digest)
    inquiry.agent_runs.is_done.exists?(
      problem: nil, question_digest: digest, model: Ai.provider.model, prompt_version: InquiryAgent::PROMPT_VERSION, created_at: REUSE_FOR.ago..
    )
  end
  private_class_method :reusable?

  def perform!
    return unless is_running?

    result = InquiryAgent.new(inquiry).run
    with_lock { update!(**result.to_h, status: :done, finished_at: Time.current) if is_running? }
  end

  def fail!
    with_lock { update!(status: :failed, problem: "調べる途中で止まりました。", finished_at: Time.current) if is_running? }
  end
end
