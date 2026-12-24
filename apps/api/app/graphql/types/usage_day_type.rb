module Types
  class UsageDayType < BaseObject
    graphql_name "UsageDay"

    class CoverageType < GraphQL::Schema::Enum
      graphql_name "Coverage"

      value "COMPLETE", "その日の終わりまで届いている", value: :complete
      value "PARTIAL", "まだ増える可能性がある", value: :partial
      value "NONE", "データがなく、わからない", value: :none
    end

    field :date, GraphQL::Types::ISO8601Date, null: false
    field :coverage, CoverageType, null: false
    field :login_count, Integer, description: "わからない日はnull"
    field :active_user_count, Integer, description: "わからない日はnull"

    def login_count
      object.usage&.login_count
    end

    def active_user_count
      object.usage&.active_user_count
    end
  end
end
