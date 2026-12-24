# Something about a customer that needs attention, found by Detection.
class Issue < ApplicationRecord
  belongs_to :organization
  belongs_to :customer_account
  belongs_to :assignee, class_name: "Membership", optional: true

  # done: someone dealt with it. dismissed: someone decided that nothing is needed.
  # cleared: it went away before anyone started.
  enum :status, {
    open: "open", in_progress: "in_progress", done: "done", dismissed: "dismissed", cleared: "cleared"
  }, prefix: :is, validate: true
  enum :kind, Detection::KINDS.keys.index_with(&:to_s), prefix: :about, validate: true

  scope :unfinished, -> { where(finished_at: nil) }

  validates :outcome, length: { maximum: 5_000, message: "対応の結果は5000文字以内で入力してください。" }
  validates :outcome, presence: { message: "対応の結果または理由を入力してください。" }, if: -> { is_done? || is_dismissed? }

  def handle!(status:, assignee:, outcome:)
    with_lock do
      finished = %w[done dismissed].include?(status)
      update!(status:, assignee:, outcome: outcome.presence, finished_at: finished ? finished_at || Time.current : nil)
    end
  end

  # Someone who has started must see that the condition is gone and decide what it means.
  def clear!(reason, at:)
    return if cleared_at

    if is_open? && assignee_id.nil?
      update!(status: :cleared, cleared_at: at, finished_at: at, outcome: "#{reason}（自動で終了）")
    else
      update!(cleared_at: at)
    end
  end
end
