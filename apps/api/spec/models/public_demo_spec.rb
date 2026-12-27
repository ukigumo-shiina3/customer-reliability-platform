require "rails_helper"

RSpec.describe PublicDemo do
  before do
    allow(ENV).to receive(:[]).and_call_original
    allow(ENV).to receive(:[]).with("PUBLIC_DEMO").and_return("1")
    allow(ENV).to receive(:fetch).and_call_original
    allow(ENV).to receive(:fetch).with("AI_PROVIDER", "mock").and_return("gemini")
  end

  it "never reaches a real model, whatever else is set" do
    expect(Ai.provider).to be_a(Ai::Mock)
  end

  it "keeps visitors from locking each other out" do
    admin = create_member(role: "admin")
    expect(admin.can?(:manage_members)).to be(false)
    expect(admin.can?(:handle_inquiries)).to be(true)

    User::MAX_FAILED_LOGINS.times { User.log_in(email_address: admin.user.email_address, password: "wrong") }
    expect(User.log_in(email_address: admin.user.email_address, password: AccountHelpers::PASSWORD)).to eq(admin.user)
  end

  it "replaces the data when it slept through the last reset, and only then" do
    now = Time.utc(2026, 6, 18, 0, 0) # 09:00 in Japan
    loader = instance_double(Demo::Loader, reset!: nil, catch_up: nil)
    allow(Demo::Loader).to receive(:new).and_return(loader)
    allow(Rails.application).to receive(:load_seed)

    allow(loader).to receive(:loaded_at).and_return(Time.utc(2026, 6, 17, 19, 0))
    described_class.refresh!(now:)
    expect(loader).not_to have_received(:reset!)
    expect(loader).to have_received(:catch_up)

    [ nil, Time.utc(2026, 6, 17, 18, 59) ].each { |time| allow(loader).to receive(:loaded_at).and_return(time); described_class.refresh!(now:) }
    expect(loader).to have_received(:reset!).twice
  end

  it "lets visitors in at once only while the data is of today and not about to be delayed" do
    now = Time.utc(2026, 6, 18, 6, 0) # 15:00 in Japan
    loader = instance_double(Demo::Loader)
    allow(Demo::Loader).to receive(:new).and_return(loader)
    presentable = ->(loaded_at, newest) do
      allow(loader).to receive_messages(loaded_at:, newest:)
      described_class.presentable?(now:)
    end

    expect(presentable.(now - 9.hours, now - 9.hours)).to be(true)
    expect(presentable.(now - 9.hours, now - 11.hours)).to be(false)
    expect(presentable.(now - 1.day, now - 1.hour)).to be(false)
    expect(presentable.(nil, nil)).to be(false)
  end

  it "does not give the sources the key that is published" do
    source = Demo::Loader.new.send(:source, Organization.create!(name: "架空の会社"), "本番環境", key: Demo::Loader::LOCAL_KEY)
    expect(source).to be_persisted
    expect(DataSource.authenticate(Demo::Loader::LOCAL_KEY)).to be_nil
  end
end
