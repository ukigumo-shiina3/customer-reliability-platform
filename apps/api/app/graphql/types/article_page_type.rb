module Types
  class ArticlePageType < BaseObject
    graphql_name "ArticlePage"

    field :nodes, [ ArticleType ], null: false
    field :total_count, Integer, null: false
    field :page, Integer, null: false
    field :page_count, Integer, null: false
  end
end
