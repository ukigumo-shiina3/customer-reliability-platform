# A service that sends observations. Each one has its own API key, so that it can be
# revoked alone and gaps can be traced to it.
class DataSource < ApplicationRecord
  KEY_PREFIX = "crp_ingest_"

  # Counted in expected intervals since the last delivery. Two, because a delivery that
  # is merely a little late says nothing.
  DELAYED_AFTER = 2
  STOPPED_AFTER = 4

  belongs_to :organization
  has_many :ingestion_batches
  has_many :events

  scope :active, -> { where(revoked_at: nil) }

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

  # :waiting (nothing has arrived yet), :fresh, :delayed or :stopped
  def freshness(now: Time.current)
    return :waiting unless last_received_at

    missed = (now - last_received_at) / expected_interval_minutes.minutes
    if missed >= STOPPED_AFTER then :stopped
    elsif missed >= DELAYED_AFTER then :delayed
    else :fresh
    end
  end
end
