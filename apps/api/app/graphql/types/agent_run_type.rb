module Types
  class AgentRunType < BaseObject
    graphql_name "AgentRun"

    class StatusType < GraphQL::Schema::Enum
      graphql_name "AgentRunStatus"

      value "RUNNING", "調べている", value: "running"
      value "DONE", "終わった", value: "done"
      value "FAILED", "途中で止まった", value: "failed"
    end

    class ActionType < GraphQL::Schema::Enum
      graphql_name "AgentAction"

      value "ANSWER", "答える", value: "answer"
      value "ASK", "聞き返す", value: "ask"
      value "HAND_OVER", "担当者が対応する", value: "hand_over"
    end

    class SourceType < GraphQL::Schema::Object
      graphql_name "AgentSource"

      field :key, String, null: false, hash_key: "key", description: "種類と番号。例：article:1"
      field :title, String, null: false, hash_key: "title"
    end

    field :id, ID, null: false
    field :status, StatusType, null: false
    field :action, ActionType
    field :reply, String, description: "相手への文面の下書き"
    field :sources, [ SourceType ], null: false
    field :facts, [ String ], null: false
    field :guesses, [ String ], null: false
    field :missing, [ String ], null: false
    field :next_steps, [ String ], null: false
    field :problem, String, description: "AIの判断を採用しなかった理由"
    field :helpful, Boolean, description: "担当者の評価。まだならnull"
    field :unhelpful_cause, UnhelpfulCauseType
    field :mock, Boolean, null: false, description: "AIではなく、決まった手順で作ったもの"
    field :created_at, GraphQL::Types::ISO8601DateTime, null: false

    InquiryAgent::HANDOVER_KEYS.each do |key|
      define_method(key) { object.handover.fetch(key, []) }
    end

    def mock
      object.model == "mock"
    end
  end
end
