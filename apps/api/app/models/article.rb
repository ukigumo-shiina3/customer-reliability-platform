# Something worth knowing the next time. "customer" articles are written so that they can
# be passed on; "internal" ones may hold details that must not be.
class Article < ApplicationRecord
  belongs_to :organization
  belongs_to :author, class_name: "Membership"
  belongs_to :investigation, optional: true

  enum :audience, { internal: "internal", customer: "customer" }, prefix: :for, validate: true
  enum :category, Inquiry.categories, prefix: :about, validate: true

  scope :published, -> { where.not(published_at: nil) }

  validates :title, presence: { message: "題名を入力してください。" }, length: { maximum: 200, message: "題名は200文字以内で入力してください。" }
  validates :body, presence: { message: "本文を入力してください。" }, length: { maximum: 20_000, message: "本文は20000文字以内で入力してください。" }
end
