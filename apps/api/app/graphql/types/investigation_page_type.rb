module Types
  class InvestigationPageType < BaseObject
    graphql_name "InvestigationPage"

    field :nodes, [ InvestigationType ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
