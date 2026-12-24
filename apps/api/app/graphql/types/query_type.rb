module Types
  class QueryType < BaseObject
    graphql_name "Query"

    field :system_status, SystemStatusType, null: false,
      description: "このプラットフォーム自身の稼働状態"

    def system_status
      SystemStatus.current
    end
  end
end
