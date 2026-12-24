# A login. Only a digest of the token is stored, so a leaked database cannot be used to log in.
class Session < ApplicationRecord
  LIFETIME = 7.days
  IDLE_TIMEOUT = 24.hours
  USE_RECORDED_EVERY = 5.minutes

  belongs_to :membership

  scope :active, -> { where(expires_at: Time.current.., last_used_at: IDLE_TIMEOUT.ago..) }

  # Only the instance returned by start! knows the token.
  attr_reader :token

  def self.start!(membership)
    membership.sessions.where.not(id: active).delete_all

    token = SecureRandom.urlsafe_base64(32)
    create!(membership:, token_digest: digest(token), last_used_at: Time.current, expires_at: LIFETIME.from_now)
      .tap { |session| session.instance_variable_set(:@token, token) }
  end

  def self.authenticate(token)
    return if token.blank?

    session = active.includes(membership: %i[organization user]).find_by(token_digest: digest(token))
    return unless session&.membership&.active?

    session.record_use
    session
  end

  def self.digest(token)
    Digest::SHA256.hexdigest(token)
  end
  private_class_method :digest

  def record_use
    update_column(:last_used_at, Time.current) if last_used_at < USE_RECORDED_EVERY.ago
  end
end
