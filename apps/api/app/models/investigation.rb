# The work of finding out why something happened to a customer. What was learned is kept
# as entries that never change; the conclusion states cause, remedy and prevention.
class Investigation < ApplicationRecord
  class NotAllowed < StandardError; end

  belongs_to :organization
  belongs_to :customer_account
  belongs_to :inquiry, optional: true
  belongs_to :assignee, class_name: "Membership", optional: true
  has_many :entries, class_name: "InvestigationEntry"
  has_many :articles

  scope :ongoing, -> { where(concluded_at: nil) }
  scope :concluded, -> { where.not(concluded_at: nil) }

  validates :title, presence: { message: "調べることを入力してください。" }, length: { maximum: 200, message: "調べることは200文字以内で入力してください。" }
  validates :request_id, length: { maximum: 255 }
  with_options if: :concluded_at do
    validates :cause, presence: { message: "原因を入力してください。" }
    validates :remedy, presence: { message: "対応を入力してください。" }
  end
  validates :cause, :remedy, :prevention, length: { maximum: 5_000, message: "それぞれ5000文字以内で入力してください。" }

  # An inquiry has one investigation, so starting twice leads to the same one.
  def self.start_for!(inquiry, assignee:)
    inquiry.with_lock do
      find_by(inquiry:) || create!(
        organization_id: inquiry.organization_id, customer_account_id: inquiry.customer_account_id,
        inquiry:, assignee:, request_id: inquiry.request_id, title: inquiry.subject
      )
    end
  end

  def concluded? = concluded_at.present?

  def record!(membership, kind, body)
    while_ongoing { add_entry!(membership, kind, body) }
  end

  # The note is required: whoever receives it should not have to start over.
  def hand_over!(membership, to:, body:)
    while_ongoing do
      raise NotAllowed, "すでに担当している人には引き継げません。" if to.id == assignee_id

      add_entry!(membership, :handover, body, handed_to: to)
      update!(assignee: to)
    end
  end

  def conclude!(membership, cause:, remedy:, prevention: nil)
    while_ongoing do
      update!(cause: cause.strip.presence, remedy: remedy.strip.presence, prevention: prevention&.strip.presence, concluded_at: Time.current)
      add_entry!(membership, :conclusion, "原因：#{self.cause}\n対応：#{self.remedy}")
    end
  end

  # The former conclusion stays in the entries.
  def reopen!(membership, reason)
    with_lock do
      raise NotAllowed, "この調査は終わっていません。" unless concluded?

      add_entry!(membership, :reopening, reason)
      update!(concluded_at: nil)
    end
  end

  private

  def while_ongoing
    with_lock do
      raise NotAllowed, "この調査は終わっています。続けるには、調査を再開してください。" if concluded?

      yield
    end
  end

  def add_entry!(membership, kind, body, handed_to: nil)
    entries.create!(organization_id:, membership:, kind:, body:, handed_to:)
    touch
  end
end
