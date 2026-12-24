# A company that uses the observed service. It never logs in to this platform.
class CustomerAccount < ApplicationRecord
  belongs_to :organization
  has_many :events
  has_many :inquiries
  has_many :issues
  has_many :investigations
  has_many :daily_usages
  has_many :customer_sources
  has_many :data_sources, through: :customer_sources

  # Whether recent silence can be believed. If not, checks must answer "unknown" (ADR 0003).
  def data_current?(now: Time.current)
    data_status(now:) == :fresh
  end

  # The worst freshness among the sources that report on this customer.
  def data_status(now: Time.current)
    data_sources.reject(&:revoked_at).map { |source| source.freshness(now:) }
      .max_by { |freshness| DataSource::FRESHNESS.index(freshness) } || :waiting
  end

  def last_received_at
    data_sources.reject(&:revoked_at).filter_map(&:last_received_at).min
  end
end
