module Types
  class FeatureUsageType < BaseObject
    graphql_name "FeatureUsage"

    field :key, String, null: false
    field :label, String, null: false
    field :last_used_on, GraphQL::Types::ISO8601Date
    field :days_used, Integer, null: false, description: "今日までの28日間で使われた日数"
  end
end
