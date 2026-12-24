require "rails_helper"

RSpec.describe Ai::Gateway do
  let(:provider) { instance_double(Ai::Mock) }
  let(:pauses) { [] }
  let(:gateway) { described_class.new(provider, pause: ->(seconds) { pauses << seconds }) }

  it "tries again after a passing trouble, waiting longer each time, but not forever" do
    answers = [ -> { raise Ai::Unavailable }, -> { :reply } ]
    allow(provider).to receive(:call) { answers.shift.call }
    expect(gateway.call(:request)).to eq(:reply)

    allow(provider).to receive(:call).and_raise(Ai::Unavailable)
    expect { gateway.call(:request) }.to raise_error(Ai::Unavailable)
    expect(pauses).to eq([ 2, 2, 4 ])
  end

  it "waits as long as it is told to, but not for the next day" do
    allow(provider).to receive(:call).and_raise(Ai::LimitReached.new(retry_after: 30))
    expect { gateway.call(:request) }.to raise_error(Ai::LimitReached)
    allow(provider).to receive(:call).and_raise(Ai::LimitReached.new(retry_after: 60_000))
    expect { gateway.call(:request) }.to raise_error(Ai::LimitReached)
    expect(pauses).to eq([ 30, 30 ])
  end

  it "uses the mock unless told otherwise, and refuses a provider it does not know" do
    expect(Ai.provider).to be_a(Ai::Mock)
    stub_const("ENV", ENV.to_h.merge("AI_PROVIDER" => "something"))
    expect { Ai.provider }.to raise_error(ArgumentError)
  end
end
