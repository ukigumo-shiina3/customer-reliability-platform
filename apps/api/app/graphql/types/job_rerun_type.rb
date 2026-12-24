module Types
  class JobRerunType < BaseObject
    graphql_name "JobRerun"

    class StatusType < GraphQL::Schema::Enum
      graphql_name "JobRerunStatus"

      value "REQUESTED", "受け付けた", value: "requested"
      value "RUNNING", "実行中", value: "running"
      value "SUCCEEDED", "成功", value: "succeeded"
      value "FAILED", "失敗", value: "failed"
      value "UNKNOWN", "結果を確認できなかった。実行された可能性がある", value: "unknown"
    end

    field :id, ID, null: false
    field :status, StatusType, null: false
    field :reason, String, null: false
    field :requested_by_name, String, null: false
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    field :finished_at, GraphQL::Types::ISO8601DateTime
    field :result_request_id, String

    def requested_by_name
      object.requested_by.user.name
    end

    def result_request_id
      object.result_event&.request_id
    end
  end
end
