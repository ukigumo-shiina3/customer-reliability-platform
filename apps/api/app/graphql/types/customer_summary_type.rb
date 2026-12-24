module Types
  class CustomerSummaryType < BaseObject
    graphql_name "CustomerSummary"

    field :id, ID, null: false
    field :name, String, null: false
    field :external_id, String, null: false
    field :plan_label, String
    field :data_status, DataStatusType, null: false
    field :last_received_at, GraphQL::Types::ISO8601DateTime
    field :last_login_on, GraphQL::Types::ISO8601Date
    field :login_count, Integer, null: false, description: "昨日までの28日間のログイン回数"
    field :previous_login_count, Integer, null: false, description: "その前の28日間のログイン回数"
    field :error_count, Integer, null: false, description: "直近7日間のエラーの件数"
    field :issues, [ "Types::IssueType" ], null: false, description: "終わっていない課題"
    field :onboarding_done, Integer, null: false
    field :onboarding_total, Integer, null: false
  end
end
