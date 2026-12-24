module Types
  class IssuePageType < BaseObject
    graphql_name "IssuePage"

    field :nodes, [ "Types::IssueType" ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
