# A question from someone at a customer.
#
#   open -> in_progress -> waiting (for the requester to confirm) -> resolved
#
# Only the requester can make it resolved: an answer is not a solution until it worked.
# Staff can end one that got no confirmation as closed, which does not count as resolved.
class Inquiry < ApplicationRecord
  class NotAllowed < StandardError; end

  REQUESTER_LINK_LIFETIME = 90.days
  REQUESTER_MESSAGES_PER_HOUR = 20

  belongs_to :organization
  belongs_to :customer_account
  belongs_to :assignee, class_name: "Membership", optional: true
  has_many :messages, class_name: "InquiryMessage"
  has_one :investigation
  has_many :agent_runs

  enum :status, {
    open: "open", in_progress: "in_progress", waiting: "waiting", resolved: "resolved", closed: "closed"
  }, prefix: :is, validate: true
  enum :category, {
    how_to: "how_to", setup: "setup", defect: "defect", api: "api", data: "data",
    permission: "permission", request: "request", documentation: "documentation"
  }, prefix: :about, validate: true

  CATEGORY_LABELS = {
    "how_to" => "操作方法", "setup" => "設定方法", "defect" => "不具合", "api" => "API連携", "data" => "データの不一致",
    "permission" => "権限の設定", "request" => "機能の要望", "documentation" => "説明書・ヘルプ"
  }.freeze

  scope :unfinished, -> { where(status: %w[open in_progress waiting]) }

  validates :subject, presence: { message: "件名を入力してください。" }, length: { maximum: 200, message: "件名は200文字以内で入力してください。" }
  validates :requester_name, presence: { message: "問い合わせた方の名前を入力してください。" },
    length: { maximum: 100, message: "名前は100文字以内で入力してください。" }
  validates :request_id, length: { maximum: 255, message: "リクエストIDは255文字以内で入力してください。" }

  # Lets the requester in without an account. Signed, not stored.
  # Links made before the version was raised no longer work.
  generates_token_for :requester, expires_in: REQUESTER_LINK_LIFETIME do
    requester_link_version
  end

  def self.receive!(body:, at: Time.current, **attributes)
    transaction do
      create!(received_at: at, **attributes).tap { |inquiry| inquiry.add_message!(:requester, body, at:) }
    end
  end

  def reply!(membership, body, at: Time.current)
    with_lock do
      add_message!(:staff, body, membership:, at:)
      update!(status: :waiting, resolved_at: nil, closed_at: nil, first_replied_at: first_replied_at || at)
    end
  end

  def add_note!(membership, body, at: Time.current)
    add_message!(:staff, body, membership:, internal: true, at:)
  end

  def requester_reply!(body, at: Time.current)
    with_lock do
      if messages.from_requester.where(created_at: (at - 1.hour)..).count >= REQUESTER_MESSAGES_PER_HOUR
        raise NotAllowed, "短い時間に多くの連絡をいただいています。しばらくしてからもう一度お試しください。"
      end

      add_message!(:requester, body, at:)
      reopen(at) if is_resolved? || is_closed?
      update!(status: first_replied_at ? :in_progress : status)
    end
  end

  def confirm_resolved!(at: Time.current)
    with_lock do
      next if is_resolved?
      raise NotAllowed, "まだ回答がないため、解決にできません。" unless confirmable?

      update!(status: :resolved, resolved_at: at)
    end
  end

  # The requester confirmed it and has not come back since.
  def solved_for_good?
    is_resolved? && reopened_at.nil?
  end

  def confirmable?
    first_replied_at.present? && !is_resolved? && !is_closed?
  end

  def close!(membership, reason, at: Time.current)
    with_lock do
      raise NotAllowed, "すでに終了している問い合わせです。" if is_resolved? || is_closed?

      add_message!(:staff, reason, membership:, internal: true, at:)
      update!(status: :closed, closed_at: at)
    end
  end

  # nil assignee means that nobody is in charge.
  def organize!(assignee:, category:)
    with_lock do
      update!(assignee:, category:, status: assignee && is_open? ? :in_progress : status)
    end
  end

  def add_message!(author_kind, body, at:, membership: nil, internal: false)
    messages.create!(organization_id:, author_kind:, membership:, internal:, body:, created_at: at)
  end

  private

  def reopen(at)
    assign_attributes(resolved_at: nil, closed_at: nil, reopened_at: at)
  end
end
