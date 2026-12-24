module Types
  class CustomerDataFilterType < GraphQL::Schema::Enum
    graphql_name "CustomerDataFilter"

    value "CURRENT", "データが届いている", value: :current
    value "NOT_CURRENT", "データが届いておらず、状態を判断できない", value: :not_current
  end
end
