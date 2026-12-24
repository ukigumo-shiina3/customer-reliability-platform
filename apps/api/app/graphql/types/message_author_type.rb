module Types
  class MessageAuthorType < GraphQL::Schema::Enum
    graphql_name "MessageAuthor"

    value "REQUESTER", "問い合わせた人", value: "requester"
    value "STAFF", "担当者", value: "staff"
  end
end
