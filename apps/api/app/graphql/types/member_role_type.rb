module Types
  class MemberRoleType < GraphQL::Schema::Enum
    graphql_name "MemberRole"

    value "VIEWER", "閲覧のみ", value: "viewer"
    value "CS", "カスタマーサポート・カスタマーサクセス", value: "cs"
    value "CRE", "技術調査と運用操作を行う担当者", value: "cre"
    value "ADMIN", "利用者の管理を含むすべての操作", value: "admin"
  end
end
