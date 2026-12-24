require "rails_helper"

RSpec.describe CrpSchema do
  it "matches the committed schema file used by the web app" do
    committed = Rails.root.join("schema.graphql").read

    expect(described_class.to_definition).to eq(committed), "run bin/codegen and commit the result"
  end
end
