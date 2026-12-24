module Types
  class ErrorGroupType < BaseObject
    graphql_name "ErrorGroup"
    description "種類と内容が同じエラーのまとまり（直近28日間）"

    class AffectedCustomerType < BaseObject
      graphql_name "AffectedCustomer"

      field :customer, CustomerType, null: false
      field :count, Integer, null: false
      field :first_at, GraphQL::Types::ISO8601DateTime, null: false
      field :last_at, GraphQL::Types::ISO8601DateTime, null: false
      field :request_id, String, description: "最後に起きたときのリクエストID"
      field :inquiries, [ InquiryType ], null: false, description: "この顧客で最初に起きた後の問い合わせ"
    end

    field :key, String, null: false
    field :error_class, String
    field :message, String, description: "最後に起きたときの内容"
    field :count, Integer, null: false
    field :customer_count, Integer, null: false
    field :first_at, GraphQL::Types::ISO8601DateTime, null: false
    field :last_at, GraphQL::Types::ISO8601DateTime, null: false
    field :affected, [ AffectedCustomerType ], null: false, description: "影響を受けた顧客（問い合わせのない顧客が先）"
  end
end
