module Types
  class InquiryCategoryType < GraphQL::Schema::Enum
    graphql_name "InquiryCategory"

    value "HOW_TO", "操作方法", value: "how_to"
    value "SETUP", "設定方法", value: "setup"
    value "DEFECT", "プロダクトの不具合", value: "defect"
    value "API", "API連携", value: "api"
    value "DATA", "データ不整合", value: "data"
    value "PERMISSION", "権限設定", value: "permission"
    value "REQUEST", "機能要望", value: "request"
    value "DOCUMENTATION", "ドキュメント不足", value: "documentation"
  end
end
