# A service that sends observations. Each one has its own API key, so that it can be
# revoked alone and gaps can be traced to it.
class DataSource < ApplicationRecord
  KEY_PREFIX = "crp_ingest_"

  # Counted in expected intervals since the last delivery. Two, because a delivery that
  # is merely a little late says nothing.
  DELAYED_AFTER = 2
  STOPPED_AFTER = 4
  # From best to worst.
  FRESHNESS = %i[fresh delayed stopped waiting].freeze

  belongs_to :organization
  has_many :ingestion_batches
  has_many :events

  scope :active, -> { where(revoked_at: nil) }
  # The same rule as `freshness`, for searching.
  scope :fresh, ->(now: Time.current) {
    where("data_sources.last_received_at > ?::timestamp - data_sources.expected_interval_minutes * ? * interval '1 minute'",
      now, DELAYED_AFTER)
  }

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  # Returns the source and its key. The key cannot be shown again.
  def self.issue!(key: KEY_PREFIX + SecureRandom.urlsafe_base64(32), **attributes)
    [ create!(key_digest: digest(key), **attributes), key ]
  end

  def self.authenticate(key)
    active.find_by(key_digest: digest(key)) if key.present?
  end

  def self.digest(key)
    Digest::SHA256.hexdigest(key)
  end
  private_class_method :digest

  # One of FRESHNESS. :waiting (nothing has ever arrived) is as uninformative as it gets.
  def freshness(now: Time.current)
    return :waiting unless last_received_at

    missed = (now - last_received_at) / expected_interval_minutes.minutes
    if missed >= STOPPED_AFTER then :stopped
    elsif missed >= DELAYED_AFTER then :delayed
    else :fresh
    end
  end
end
