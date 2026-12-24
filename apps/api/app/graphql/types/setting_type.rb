module Types
  class SettingType < BaseObject
    graphql_name "Setting"

    field :label, String, null: false
    field :value, String, null: false
  end
end
