module Types
  class DashboardType < BaseObject
    graphql_name "Dashboard"

    class CategoryType < BaseObject
      graphql_name "DashboardCategory"

      field :category, InquiryCategoryType, null: false
      field :count, Integer, null: false
      field :resolution_rate, MetricType, null: false
    end

    class WeekType < BaseObject
      graphql_name "DashboardWeek"

      field :starts_on, GraphQL::Types::ISO8601Date, null: false
      field :ends_on, GraphQL::Types::ISO8601Date, null: false
      field :count, Integer, null: false
    end

    class FeatureType < BaseObject
      graphql_name "DashboardFeature"

      field :key, String, null: false
      field :label, String, null: false
      field :rate, MetricType, null: false
    end

    field :customer_count, Integer, null: false
    field :customers_without_data, Integer, null: false, description: "データが届いておらず、状態を判定できない顧客"
    field :customers_needing_support, Integer, null: false
    field :unassigned_issues, Integer, null: false
    field :unfinished_inquiries, Integer, null: false
    field :unanswered_inquiries, Integer, null: false

    field :first_reply_time, MetricType, null: false
    field :resolution_time, MetricType, null: false
    field :resolution_rate, MetricType, null: false
    field :onboarding_rate, MetricType, null: false
    field :api_error_rate, MetricType, null: false
    field :batch_failure_rate, MetricType, null: false

    field :categories, [ CategoryType ], null: false
    field :weekly_inquiries, [ WeekType ], null: false
    field :features, [ FeatureType ], null: false
  end
end
