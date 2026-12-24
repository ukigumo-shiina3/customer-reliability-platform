module Types
  class InvestigationEntryType < BaseObject
    graphql_name "InvestigationEntry"

    class KindType < GraphQL::Schema::Enum
      graphql_name "InvestigationEntryKind"

      value "FACT", "わかった事実", value: "fact"
      value "HYPOTHESIS", "まだ確かめていない仮説", value: "hypothesis"
      value "CHECK", "確認した方法と結果", value: "check"
      value "HANDOVER", "引き継ぎ", value: "handover"
      value "CONCLUSION", "結論", value: "conclusion"
      value "REOPENING", "再開", value: "reopening"
    end

    field :id, ID, null: false
    field :kind, KindType, null: false
    field :body, String, null: false
    field :author_name, String, null: false
    field :handed_to_name, String
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false

    def author_name
      object.membership.user.name
    end

    def handed_to_name
      object.handed_to&.user&.name
    end
  end
end
