module Types
  class InquiryPageType < BaseObject
    graphql_name "InquiryPage"

    field :nodes, [ "Types::InquiryType" ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
