module Types
  class IssueStatusType < GraphQL::Schema::Enum
    graphql_name "IssueStatus"

    value "OPEN", "未対応", value: "open"
    value "IN_PROGRESS", "対応中", value: "in_progress"
    value "DONE", "対応済み", value: "done"
    value "DISMISSED", "対応不要と判断した", value: "dismissed"
    value "CLEARED", "対応する前に、条件に当てはまらなくなった", value: "cleared"
  end
end
