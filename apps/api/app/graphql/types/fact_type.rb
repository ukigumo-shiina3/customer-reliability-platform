module Types
  class FactType < GraphQL::Schema::Object
    graphql_name "Fact"
    description "判定の根拠になった事実"

    field :label, String, null: false, hash_key: "label"
    field :value, String, null: false, hash_key: "value"
  end
end
