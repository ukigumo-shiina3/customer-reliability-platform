module Types
  class ImprovementType < BaseObject
    graphql_name "Improvement"

    class KindType < GraphQL::Schema::Enum
      graphql_name "ImprovementKind"

      { faq: "FAQの追加", help_page: "ヘルプページの改善", ui: "画面の改善", feature: "機能の改善", prompt: "AIの指示文の改善",
        search: "検索の改善", alert: "監視・通知の追加", automation: "定型業務の自動化" }.each do |key, label|
        value key.to_s.upcase, label, value: key.to_s
      end
    end

    class PriorityType < GraphQL::Schema::Enum
      graphql_name "ImprovementPriority"

      value "HIGH", "高", value: "high"
      value "MEDIUM", "中", value: "medium"
      value "LOW", "低", value: "low"
    end

    class StatusType < GraphQL::Schema::Enum
      graphql_name "ImprovementStatus"

      value "PLANNED", "予定", value: "planned"
      value "IN_PROGRESS", "進行中", value: "in_progress"
      value "DONE", "実施済み", value: "done"
      value "DROPPED", "取りやめ", value: "dropped"
    end

    class ComparisonType < GraphQL::Schema::Object
      graphql_name "ImprovementComparison"

      field :days, Integer, null: false, description: "前後それぞれの日数"
      field :before, Integer, null: false
      field :after, Integer, null: false
    end

    field :id, ID, null: false
    field :title, String, null: false
    field :kind, KindType, null: false
    field :priority, PriorityType, null: false
    field :status, StatusType, null: false
    field :category, InquiryCategoryType, null: false
    field :keyword, String
    field :expected_effect, String, null: false
    field :result, String
    field :done_on, GraphQL::Types::ISO8601Date
    field :assignee, MemberType
    field :comparison, ComparisonType, description: "行った日の前後の件数。まだ比べられないときはnull"
    field :recent_inquiries, [ InquiryType ], null: false, description: "対象の問い合わせ（新しい順に5件）"

    def recent_inquiries
      object.inquiries.includes(:customer_account).order(received_at: :desc, id: :desc).limit(5)
    end
  end
end
