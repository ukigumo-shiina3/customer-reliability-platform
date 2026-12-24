module Types
  class TroubleType < BaseObject
    graphql_name "Trouble"

    field :id, ID, null: false
    field :occurred_at, GraphQL::Types::ISO8601DateTime, null: false
    field :job_label, String, description: "失敗したバッチ処理の名前。それ以外のエラーではnull"
    field :error_class, String
    field :message, String
    field :request_id, String
    field :customer, "Types::CustomerType", null: false, method: :customer_account

    def job_label
      job_name = object.details["job_name"]
      job_name && object.organization.label_for(job_name)
    end

    def error_class
      object.details["error_class"]
    end

    def message
      object.details["message"]
    end
  end
end
