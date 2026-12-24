require "rails_helper"

RSpec.describe User do
  let(:user) { create_member.user }

  def log_in(password)
    described_class.log_in(email_address: user.email_address, password:)
  end

  it "locks after repeated failures, even for the right password, then unlocks" do
    described_class::MAX_FAILED_LOGINS.times { log_in("wrong-password") }
    expect(log_in(AccountHelpers::PASSWORD)).to be_nil

    travel described_class::LOGIN_LOCK_DURATION + 1.second
    expect(log_in(AccountHelpers::PASSWORD)).to eq(user)
  end

  it "forgets earlier failures after a successful login" do
    (described_class::MAX_FAILED_LOGINS - 1).times { log_in("wrong-password") }
    log_in(AccountHelpers::PASSWORD)
    log_in("wrong-password")

    expect(log_in(AccountHelpers::PASSWORD)).to eq(user)
  end
end
