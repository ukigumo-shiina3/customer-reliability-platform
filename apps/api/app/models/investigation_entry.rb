# Facts and guesses are different kinds, so that a guess is not read as established.
class InvestigationEntry < ApplicationRecord
  belongs_to :organization
  belongs_to :investigation
  belongs_to :membership
  belongs_to :handed_to, class_name: "Membership", optional: true

  enum :kind, {
    fact: "fact", hypothesis: "hypothesis", check: "check",
    handover: "handover", conclusion: "conclusion", reopening: "reopening"
  }, prefix: :is, validate: true

  validates :body, presence: { message: "内容を入力してください。" }
  # A conclusion repeats two texts that have limits of their own.
  validates :body, length: { maximum: 5_000, message: "内容は5000文字以内で入力してください。" }, unless: :is_conclusion?

  def readonly?
    persisted?
  end
end
