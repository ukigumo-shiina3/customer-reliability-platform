module Types
  class UnhelpfulCauseType < GraphQL::Schema::Enum
    graphql_name "UnhelpfulCause"

    value "KNOWLEDGE", "ナレッジがない", value: "knowledge"
    value "SEARCH", "記録はあるのに見つけていない", value: "search"
    value "CUSTOMER_DATA", "顧客の情報が足りない", value: "customer_data"
    value "INQUIRY", "問い合わせの内容が足りない", value: "inquiry"
    value "JUDGEMENT", "AIの判断が間違っている", value: "judgement"
    value "HUMAN_NEEDED", "人による対応が必要", value: "human_needed"
  end
end
