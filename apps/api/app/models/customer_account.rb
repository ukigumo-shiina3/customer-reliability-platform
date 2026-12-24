# A company that uses the observed service. It never logs in to this platform.
class CustomerAccount < ApplicationRecord
  belongs_to :organization
  has_many :events
  has_many :daily_usages
  has_many :customer_sources
  has_many :data_sources, through: :customer_sources

  # Whether recent silence can be believed. If not, checks must answer "unknown" (ADR 0003).
  def data_current?(now: Time.current)
    sources = data_sources.active.to_a
    sources.any? && sources.all? { |source| source.freshness(now:) == :fresh }
  end
end
