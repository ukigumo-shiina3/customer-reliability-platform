module Types
  class RequestTraceType < BaseObject
    graphql_name "RequestTrace"

    class EventType < BaseObject
      graphql_name "Event"

      field :id, ID, null: false
      field :occurred_at, GraphQL::Types::ISO8601DateTime, null: false
      field :title, String, null: false
      field :failed, Boolean, null: false, resolver_method: :failed?
      field :facts, [ FactType ], null: false
      field :error_group_key, String, description: "同じエラーのまとまり。エラーでないときと、古いときはnull"

      delegate :title, :facts, to: :description

      def error_group_key
        ErrorGroup.key_for(object) if object.kind == "error" || (object.kind == "batch_finished" && failed?)
      end

      def failed?
        description.failed?
      end

      private

      def description
        @description ||= EventDescription.new(object)
      end
    end

    class JobRunType < BaseObject
      graphql_name "JobRun"

      field :id, ID, null: false
      field :occurred_at, GraphQL::Types::ISO8601DateTime, null: false
      field :job_label, String, null: false
      field :succeeded, Boolean, null: false
      field :rerun, Boolean, null: false, description: "失敗した処理の再実行か"
      field :message, String
      field :request_id, String

      def job_label
        object.organization.label_for(object.details["job_name"])
      end

      def succeeded
        object.details["status"] == "succeeded"
      end

      def rerun
        object.details["retry_of_run_id"].present?
      end

      def message
        object.details["message"]
      end
    end

    field :id, String, null: false
    field :customers, [ CustomerType ], null: false
    field :events, [ EventType ], null: false, description: "起きた順"
    field :inquiries, [ InquiryType ], null: false, description: "このリクエストIDが書かれた問い合わせ"
    field :investigations, [ InvestigationType ], null: false, description: "このリクエストの調査"
    field :failed_job, FailedJobType, description: "失敗したバッチ処理"
    field :job_runs, [ JobRunType ], null: false, description: "同じ顧客の、同じ処理の最近の実行（新しい順）"
  end
end
