require "rails_helper"

RSpec.describe DataSource do
  let(:now) { Time.zone.local(2026, 6, 18, 12) }
  let(:source) { described_class.new(expected_interval_minutes: 60) }

  {
    nil => :waiting,
    119.minutes => :fresh,
    120.minutes => :delayed,
    239.minutes => :delayed,
    240.minutes => :stopped
  }.each do |ago, expected|
    it "is #{expected} when the last delivery was #{ago&.inspect || 'never'} ago" do
      source.last_received_at = ago && now - ago

      expect(source.freshness(now:)).to eq(expected)
    end
  end
end
