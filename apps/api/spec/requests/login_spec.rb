require "rails_helper"

RSpec.describe "Login" do
  let(:login) do
    <<~GRAPHQL
      mutation($email: String!, $password: String!) {
        login(emailAddress: $email, password: $password) { token expiresAt }
      }
    GRAPHQL
  end
  let(:whoami) { "{ viewer { organizationName canManageMembers member { emailAddress role } } }" }
  let!(:member) { create_member(role: "cs", email_address: "cs@example.com") }

  def log_in(email: "cs@example.com", password: AccountHelpers::PASSWORD)
    graphql(login, email:, password:).dig("data", "login")
  end

  it "gives a token that identifies the user" do
    token = log_in(email: " CS@example.com ")["token"]

    expect(graphql(whoami, token:).dig("data", "viewer")).to eq(
      "organizationName" => "架空の会社",
      "canManageMembers" => false,
      "member" => { "emailAddress" => "cs@example.com", "role" => "CS" }
    )
  end

  it "does not store the token itself" do
    token = log_in["token"]

    expect(Session.last.attributes.values).not_to include(token)
  end

  it "answers alike for a wrong password, an unknown address and a locked account" do
    log_in(password: "wrong-password")
    wrong_password = response.parsed_body
    log_in(email: "nobody@example.com")
    unknown = response.parsed_body
    member.user.update!(login_locked_until: 1.minute.from_now)
    log_in
    locked = response.parsed_body

    expect(error_codes).to eq([ "LOGIN_FAILED" ])
    expect([ unknown, locked ]).to all(eq(wrong_password))
  end

  it "rejects someone who no longer belongs to any organization" do
    member.destroy!

    expect(log_in).to be_nil
    expect(error_codes).to eq([ "LOGIN_FAILED" ])
  end

  it "refuses several password guesses in one request" do
    guesses = %w[a b].map { |name| %(#{name}: login(emailAddress: "cs@example.com", password: "x") { token }) }

    body = graphql("mutation { #{guesses.join(' ')} }")

    expect(body["errors"].first["message"]).to include("complexity")
    expect(member.user.reload.failed_login_count).to eq(0)
  end

  it "ends the session on logout" do
    token = log_in["token"]

    expect(graphql("mutation { logout }", token:).dig("data", "logout")).to be(true)

    graphql(whoami, token:)
    expect(error_codes).to eq([ "UNAUTHENTICATED" ])
  end

  it "keeps passwords, tokens and addresses out of the logs" do
    log_file = Rails.root.join("log/test.log")
    start = log_file.read.length

    token = log_in["token"]
    graphql(whoami, token:)

    written = log_file.read[start..]
    expect(written).to include("POST \"/graphql\"")
    expect(written).not_to include(AccountHelpers::PASSWORD)
    expect(written).not_to include(token)
    expect(written).not_to include("cs@example.com")
  end
end
