module Types
  class ArticleAudienceType < GraphQL::Schema::Enum
    graphql_name "ArticleAudience"

    value "INTERNAL", "社内だけで使う", value: "internal"
    value "CUSTOMER", "顧客に伝えてよい", value: "customer"
  end
end
