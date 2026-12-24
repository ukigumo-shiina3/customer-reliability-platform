module Types
  class ArticleType < BaseObject
    graphql_name "Article"

    field :id, ID, null: false
    field :title, String, null: false
    field :body, String, null: false
    field :category, InquiryCategoryType, null: false
    field :audience, ArticleAudienceType, null: false
    field :published_at, GraphQL::Types::ISO8601DateTime, description: "下書きではnull"
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :author, MemberType, null: false
    field :investigation, "Types::InvestigationType"
  end
end
