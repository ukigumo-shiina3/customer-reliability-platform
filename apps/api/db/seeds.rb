# Fictional accounts for local development. Safe to run repeatedly.
# Specs create their own data.
return if Rails.env.test?

# The password is public, so these must never exist next to real data.
abort "Seeds contain a public password. They are for local use and the public demo only." unless PublicDemo.demo_data_allowed?

DEMO_PASSWORD = "demo-password-1234"

{
  "ひなた勤怠クラウド（架空）" => {
    "admin@hinata.example" => [ "青木 管理", "admin" ],
    "cre@hinata.example" => [ "伊藤 調査", "cre" ],
    "cs@hinata.example" => [ "上田 支援", "cs" ],
    "viewer@hinata.example" => [ "江口 閲覧", "viewer" ]
  },
  # A second organization makes data isolation visible when switching logins.
  "みなも請求サービス（架空）" => {
    "admin@minamo.example" => [ "大野 管理", "admin" ]
  }
}.each do |organization_name, people|
  organization = Organization.find_or_create_by!(name: organization_name)
  people.each do |email_address, (name, role)|
    user = User.create_with(name:, password: DEMO_PASSWORD).find_or_create_by!(email_address:)
    user.update!(password: DEMO_PASSWORD) if BCrypt::Password.new(user.password_digest).cost != BCrypt::Engine.cost
    organization.memberships.create_with(role:).find_or_create_by!(user:)
  end
end

# Loads the demo customers, or continues their data up to now if they are there.
# The public demo replaces them itself, once a day (PublicDemo.refresh!).
Demo::Loader.new.catch_up unless PublicDemo.on?
