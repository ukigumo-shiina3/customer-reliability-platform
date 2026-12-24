module Types
  class IssueType < BaseObject
    graphql_name "Issue"

    field :id, ID, null: false
    field :kind, IssueKindType, null: false
    field :title, String, null: false
    field :condition, String, null: false, description: "いまの設定での、見つける条件"
    field :status, IssueStatusType, null: false
    field :summary, String, null: false
    field :facts, [ FactType ], null: false
    field :outcome, String
    field :detected_at, GraphQL::Types::ISO8601DateTime, null: false
    field :last_found_at, GraphQL::Types::ISO8601DateTime, null: false, description: "当てはまることを最後に確認した日時"
    field :cleared_at, GraphQL::Types::ISO8601DateTime, description: "当てはまらなくなった日時"
    field :finished_at, GraphQL::Types::ISO8601DateTime
    field :customer, "Types::CustomerType", null: false, method: :customer_account
    field :assignee, MemberType

    def title
      Detection.title(object.kind)
    end

    def condition
      Detection.condition(object.kind, context[:membership].organization.thresholds)
    end
  end
end
