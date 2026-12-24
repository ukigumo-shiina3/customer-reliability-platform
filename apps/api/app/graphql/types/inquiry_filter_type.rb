module Types
  class InquiryFilterType < GraphQL::Schema::Enum
    graphql_name "InquiryFilter"

    value "UNFINISHED", "解決も終了もしていない", value: :unfinished
    value "OPEN", value: "open"
    value "IN_PROGRESS", value: "in_progress"
    value "WAITING", value: "waiting"
    value "RESOLVED", value: "resolved"
    value "CLOSED", value: "closed"
  end
end
