# Something done so that fewer people have to ask.
class Improvement < ApplicationRecord
  PERIOD = 28
  # Fewer days say too little.
  MIN_PERIOD = 7

  Comparison = Data.define(:days, :before, :after)

  belongs_to :organization
  belongs_to :assignee, class_name: "Membership", optional: true

  enum :kind, {
    faq: "faq", help_page: "help_page", ui: "ui", feature: "feature", prompt: "prompt", search: "search", alert: "alert", automation: "automation"
  }, prefix: :improves, validate: true
  enum :priority, { high: "high", medium: "medium", low: "low" }, prefix: :has, suffix: :priority, validate: true
  enum :status, { planned: "planned", in_progress: "in_progress", done: "done", dropped: "dropped" }, prefix: :is, validate: true
  enum :category, Inquiry.categories, prefix: :about, validate: true

  normalizes :keyword, with: ->(keyword) { keyword.strip.presence }

  validates :title, presence: { message: "題名を入力してください。" }, length: { maximum: 200, message: "題名は200文字以内で入力してください。" }
  validates :expected_effect, presence: { message: "期待する効果を入力してください。" }, length: { maximum: 2_000, message: "期待する効果は2000文字以内で入力してください。" }
  validates :result, length: { maximum: 2_000, message: "結果は2000文字以内で入力してください。" }
  validates :keyword, length: { maximum: 100, message: "語は100文字以内で入力してください。" }
  validate :done_on_is_a_day_in_the_past

  before_validation { self.done_on = nil unless is_done? }

  # What the improvement is about, judged by what the requester wrote first.
  def inquiries
    scope = organization.inquiries.where(category:)
    return scope unless keyword

    pattern = "%#{self.class.sanitize_sql_like(keyword)}%"
    scope.where("subject ILIKE :pattern OR EXISTS (SELECT 1 FROM inquiry_messages m WHERE m.inquiry_id = inquiries.id AND " \
      "m.author_kind = 'requester' AND m.body ILIKE :pattern)", pattern:)
  end

  # The same number of days on both sides of the day it was done, which belongs to neither.
  # nil while there is nothing to compare.
  def comparison(today: Date.current)
    return unless is_done?

    days = [ (today - done_on).to_i, PERIOD ].min
    return if days < MIN_PERIOD

    Comparison.new(days:, before: count((done_on - days)..(done_on - 1)), after: count((done_on + 1)..(done_on + days)))
  end

  private

  def count(dates)
    inquiries.where(received_at: dates.first.beginning_of_day..dates.last.end_of_day).count
  end

  def done_on_is_a_day_in_the_past
    errors.add(:done_on, "行った日を入力してください。") if is_done? && done_on.nil?
    errors.add(:done_on, "行った日は、今日までの日付にしてください。") if done_on&.future?
  end
end
