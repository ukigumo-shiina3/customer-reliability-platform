module AccountHelpers
  PASSWORD = "correct-password"

  def create_member(role: "admin", organization: Organization.create!(name: "架空の会社"), email_address: nil)
    email_address ||= "user#{User.count + 1}@example.com"
    user = User.create!(name: "架空 太郎", email_address:, password: PASSWORD)
    organization.memberships.create!(user:, role:)
  end
end
