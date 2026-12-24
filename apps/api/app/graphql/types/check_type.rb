module Types
  class CheckType < BaseObject
    graphql_name "Check"

    class CheckStateType < GraphQL::Schema::Enum
      graphql_name "CheckState"

      value "FOUND", "当てはまる", value: :found
      value "CLEAR", "当てはまらない", value: :clear
      value "UNKNOWN", "データが足りず、判定できない", value: :unknown
    end

    field :kind, IssueKindType, null: false
    field :title, String, null: false
    field :state, CheckStateType, null: false
    field :summary, String, null: false, description: "判定の理由"
    field :facts, [ FactType ], null: false

    def kind
      object.kind.to_s
    end

    def title
      Detection.title(object.kind)
    end
  end
end
