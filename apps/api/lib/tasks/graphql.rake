namespace :graphql do
  desc "Write the schema file that the web app generates its types from"
  task dump: :environment do
    Rails.root.join("schema.graphql").write(CrpSchema.to_definition)
  end
end
