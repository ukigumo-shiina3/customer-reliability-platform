# Fictional accounts for local development. Safe to run repeatedly.
# Specs create their own data.
return if Rails.env.test?

# The password is public, so these must never exist on a reachable server.
abort "Seeds contain a public password and are for local use only." unless Rails.env.local?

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
    organization.memberships.create_with(role:).find_or_create_by!(user:)
  end
end

# Lets a local script send observations. See docs/ingestion-api.md.
hinata = Organization.find_by!(name: "ひなた勤怠クラウド（架空）")
unless hinata.data_sources.exists?(name: "ひなた勤怠クラウド 本番")
  DataSource.issue!(organization: hinata, name: "ひなた勤怠クラウド 本番", key: "crp_ingest_local_demo_key")
end
