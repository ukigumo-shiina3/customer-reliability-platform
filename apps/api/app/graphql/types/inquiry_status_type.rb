module Types
  class InquiryStatusType < GraphQL::Schema::Enum
    graphql_name "InquiryStatus"

    value "OPEN", "未対応", value: "open"
    value "IN_PROGRESS", "対応中", value: "in_progress"
    value "WAITING", "回答済みで、問い合わせた人の確認を待っている", value: "waiting"
    value "RESOLVED", "問い合わせた人が解決を確認した", value: "resolved"
    value "CLOSED", "確認がないまま担当者が終了した", value: "closed"
  end
end
