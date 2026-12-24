# A service that sends observations. Each one has its own API key, so that it can be
# revoked alone and gaps can be traced to it.
class DataSource < ApplicationRecord
  KEY_PREFIX = "crp_ingest_"

  belongs_to :organization
  has_many :ingestion_batches
  has_many :events

  validates :name, presence: true, uniqueness: { scope: :organization_id }

  # Returns the source and its key. The key cannot be shown again.
  def self.issue!(organization:, name:, key: KEY_PREFIX + SecureRandom.urlsafe_base64(32))
    [ create!(organization:, name:, key_digest: digest(key)), key ]
  end

  def self.authenticate(key)
    find_by(key_digest: digest(key), revoked_at: nil) if key.present?
  end

  def self.digest(key)
    Digest::SHA256.hexdigest(key)
  end
  private_class_method :digest
end
