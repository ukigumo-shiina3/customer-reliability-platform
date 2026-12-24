module Types
  class InvestigationType < BaseObject
    graphql_name "Investigation"

    field :id, ID, null: false
    field :title, String, null: false
    field :request_id, String
    field :cause, String
    field :remedy, String, description: "行った対応"
    field :prevention, String, description: "再発を防ぐ案"
    field :concluded_at, GraphQL::Types::ISO8601DateTime
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :updated_at, GraphQL::Types::ISO8601DateTime, null: false
    field :customer, "Types::CustomerType", null: false, method: :customer_account
    field :inquiry, "Types::InquiryType"
    field :assignee, MemberType
    field :articles, [ ArticleType ], null: false, description: "この調査から作った記事"
    field :entries, [ InvestigationEntryType ], null: false, description: "古い順"

    def entries
      object.entries.includes(membership: :user, handed_to: :user).order(:created_at, :id)
    end
  end
end
