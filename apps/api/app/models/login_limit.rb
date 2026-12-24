# Slows down someone who tries many accounts from one place. Accounts are also locked one by one (User).
module LoginLimit
  ATTEMPTS = 50
  PERIOD = 15.minutes

  def self.hit!(ip)
    RateCounter.hit!("login:#{digest(ip)}", limit: ATTEMPTS, period: PERIOD)
  end

  # Addresses are personal data, so only a keyed digest is kept. One subscriber usually has a whole IPv6 /64.
  def self.digest(ip)
    address = IPAddr.new(ip)
    address = address.mask(64) if address.ipv6?
    OpenSSL::HMAC.hexdigest("SHA256", Rails.application.secret_key_base, address.to_s)
  end
  private_class_method :digest
end
