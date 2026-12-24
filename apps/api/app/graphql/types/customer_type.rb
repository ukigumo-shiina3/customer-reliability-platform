module Types
  class CustomerType < BaseObject
    graphql_name "Customer"

    TROUBLES = 10
    RECENT_INQUIRIES = 5
    MAX_USAGE_DAYS = 60

    field :id, ID, null: false
    field :name, String, null: false
    field :external_id, String, null: false
    field :plan_label, String
    field :contract_started_on, GraphQL::Types::ISO8601Date
    field :data_status, DataStatusType, null: false
    field :last_received_at, GraphQL::Types::ISO8601DateTime
    field :settings, [ SettingType ], null: false
    field :onboarding_steps, [ OnboardingStepType ], null: false
    field :feature_usages, [ FeatureUsageType ], null: false
    field :usage_days, [ UsageDayType ], null: false, description: "今日までの日ごとの利用状況" do
      argument :days, Integer, required: false, default_value: 28
    end
    field :recent_troubles, [ TroubleType ], null: false, description: "最近のエラーと失敗したバッチ処理"

    field :recent_inquiries, [ InquiryType ], null: false

    field :checks, [ CheckType ], null: false, description: "支援が必要かどうかの、現在の判定結果"
    field :open_issues, [ IssueType ], null: false

    delegate :settings, :onboarding_steps, :feature_usages, to: :profile

    def plan_label
      object.plan && object.organization.label_for(object.plan)
    end

    def usage_days(days:)
      today = Date.current
      UsageHistory.new(object).days((today - days.clamp(1, MAX_USAGE_DAYS) + 1)..today)
    end

    def recent_troubles
      object.events.troubles.order(occurred_at: :desc, id: :desc).limit(TROUBLES)
    end

    def checks
      Detection::Checks.new(object).results
    end

    def open_issues
      object.issues.unfinished.includes(assignee: :user).order(detected_at: :desc, id: :desc)
    end

    def recent_inquiries
      object.inquiries.includes(assignee: :user).order(received_at: :desc, id: :desc).limit(RECENT_INQUIRIES)
    end

    private

    def profile
      @profile ||= CustomerProfile.new(object)
    end
  end
end
