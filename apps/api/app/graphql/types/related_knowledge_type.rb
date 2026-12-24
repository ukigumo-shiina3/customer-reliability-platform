module Types
  class RelatedKnowledgeType < BaseObject
    graphql_name "RelatedKnowledge"

    field :articles, [ ArticleType ], null: false
    field :inquiries, [ "Types::InquiryType" ], null: false, description: "解決した、似た問い合わせ"
    field :investigations, [ "Types::InvestigationType" ], null: false, description: "終わった、似た調査"
  end
end
