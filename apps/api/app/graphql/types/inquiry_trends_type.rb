module Types
  class InquiryTrendsType < BaseObject
    graphql_name "InquiryTrends"

    class CategoryCountType < GraphQL::Schema::Object
      graphql_name "CategoryCount"

      field :category, InquiryCategoryType, null: false
      field :count, Integer, null: false, description: "直近28日間"
      field :previous_count, Integer, null: false, description: "その前の28日間"
    end

    class CauseCountType < GraphQL::Schema::Object
      graphql_name "CauseCount"

      field :cause, UnhelpfulCauseType, null: false
      field :count, Integer, null: false
    end

    field :categories, [ CategoryCountType ], null: false
    field :rated_runs, Integer, null: false
    field :helpful_runs, Integer, null: false
    field :causes, [ CauseCountType ], null: false
  end
end
