module Types
  class SearchType < BaseObject
    graphql_name "Search"

    class CustomerMatchesType < BaseObject
      graphql_name "CustomerMatches"

      field :nodes, [ CustomerType ], null: false
      field :total_count, Integer, null: false
    end

    class InquiryMatchesType < BaseObject
      graphql_name "InquiryMatches"

      field :nodes, [ InquiryType ], null: false
      field :total_count, Integer, null: false
    end

    class TroubleMatchesType < BaseObject
      graphql_name "TroubleMatches"

      field :nodes, [ TroubleType ], null: false
      field :total_count, Integer, null: false
    end

    field :customers, CustomerMatchesType, null: false
    field :inquiries, InquiryMatchesType, null: false
    field :troubles, TroubleMatchesType, null: false
    field :request_id, String, description: "検索した言葉がリクエストIDと一致したときの、そのID"
  end
end
