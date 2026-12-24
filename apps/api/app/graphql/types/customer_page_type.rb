module Types
  class CustomerPageType < BaseObject
    graphql_name "CustomerPage"

    field :nodes, [ CustomerSummaryType ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
