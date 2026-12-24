module Types
  class InquiryMessageType < BaseObject
    graphql_name "InquiryMessage"

    field :id, ID, null: false
    field :author_kind, MessageAuthorType, null: false
    field :author_name, String, description: "担当者の名前"
    field :internal, Boolean, null: false, description: "社内だけで共有するメモか"
    field :body, String, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false

    def author_name
      object.membership&.user&.name
    end
  end
end
