require "rails_helper"

RSpec.describe Session do
  let(:session) { described_class.start!(create_member) }

  it "expires when unused for the idle timeout" do
    session
    travel described_class::IDLE_TIMEOUT + 1.second

    expect(described_class.authenticate(session.token)).to be_nil
  end

  it "stays alive while used, but not past its lifetime" do
    session
    8.times do
      travel 20.hours
      expect(described_class.authenticate(session.token)).to eq(session)
    end
    travel 20.hours

    expect(described_class.authenticate(session.token)).to be_nil
  end

  it "does not accept a blank token" do
    expect([ described_class.authenticate(nil), described_class.authenticate("") ]).to all(be_nil)
  end
end
