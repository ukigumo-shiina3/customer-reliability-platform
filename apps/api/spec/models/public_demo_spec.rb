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

  it "does not give the sources the key that is published" do
    source = Demo::Loader.new.send(:source, Organization.create!(name: "架空の会社"), "本番環境", key: Demo::Loader::LOCAL_KEY)
    expect(source).to be_persisted
    expect(DataSource.authenticate(Demo::Loader::LOCAL_KEY)).to be_nil
  end
end
