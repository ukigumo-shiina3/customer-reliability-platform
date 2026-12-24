module Types
  class IssueFilterType < GraphQL::Schema::Enum
    graphql_name "IssueFilter"

    value "UNFINISHED", "未対応または対応中", value: :unfinished
    value "OPEN", value: "open"
    value "IN_PROGRESS", value: "in_progress"
    value "DONE", value: "done"
    value "DISMISSED", value: "dismissed"
    value "CLEARED", value: "cleared"
  end
end
