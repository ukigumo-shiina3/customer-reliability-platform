class InquiryMessage < ApplicationRecord
  MAX_LENGTH = 5_000

  belongs_to :organization
  belongs_to :inquiry
  belongs_to :membership, optional: true

  enum :author_kind, { requester: "requester", staff: "staff" }, prefix: :from, validate: true

  validates :body, presence: { message: "本文を入力してください。" },
    length: { maximum: MAX_LENGTH, message: "本文は#{MAX_LENGTH}文字以内で入力してください。" }

  # What the person who asked may read.
  scope :shared, -> { where(internal: false) }

  def readonly?
    persisted?
  end
end
