class User < ApplicationRecord
  MAX_FAILED_LOGINS = 10
  LOGIN_LOCK_DURATION = 15.minutes

  has_secure_password
  has_many :memberships, dependent: :destroy

  normalizes :email_address, with: ->(value) { value.strip.downcase }

  validates :name, presence: true
  validates :email_address, presence: true, uniqueness: true, format: { with: URI::MailTo::EMAIL_REGEXP }
  validates :password, length: { minimum: 12 }, allow_nil: true

  # Returns the user, or nil for every kind of failure so callers cannot reveal
  # whether an address is registered or locked.
  def self.log_in(email_address:, password:)
    # Hashes the password even for an unknown address, which keeps the timing alike.
    authenticated = authenticate_by(email_address:, password:)
    user = authenticated || find_by(email_address:)
    return if user.nil? || user.login_locked?

    if authenticated
      user.update!(failed_login_count: 0, login_locked_until: nil)
      user
    else
      user.record_failed_login
      nil
    end
  end

  def login_locked?
    login_locked_until.present? && login_locked_until.future?
  end

  # In the public demo everyone shares the accounts, so one visitor could lock out all others.
  def record_failed_login
    return if PublicDemo.on?

    with_lock do
      if failed_login_count + 1 >= MAX_FAILED_LOGINS
        update!(failed_login_count: 0, login_locked_until: LOGIN_LOCK_DURATION.from_now)
      else
        update!(failed_login_count: failed_login_count + 1)
      end
    end
  end
end
