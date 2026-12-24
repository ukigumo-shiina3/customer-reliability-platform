module Types
  class InquiryType < BaseObject
    graphql_name "Inquiry"

    field :id, ID, null: false
    field :subject, String, null: false
    field :category, InquiryCategoryType, null: false
    field :status, InquiryStatusType, null: false
    field :requester_name, String, null: false
    field :request_id, String
    field :received_at, GraphQL::Types::ISO8601DateTime, null: false
    field :first_replied_at, GraphQL::Types::ISO8601DateTime
    field :resolved_at, GraphQL::Types::ISO8601DateTime
    field :closed_at, GraphQL::Types::ISO8601DateTime
    field :customer, "Types::CustomerType", null: false, method: :customer_account
    field :assignee, MemberType
    field :investigation, InvestigationType
    field :latest_agent_run, AgentRunType, description: "AIが最後に作った下書き"
    field :related, RelatedKnowledgeType, null: false, description: "参考になりそうな記事と過去の対応"
    field :messages, [ InquiryMessageType ], null: false, description: "古い順"
    field :requester_token, String,
      description: "問い合わせた人の画面を開くためのトークン。本人として操作できるため、対応できる人にだけ返す"

    def latest_agent_run
      object.agent_runs.order(created_at: :desc, id: :desc).first
    end

    def related
      RelatedKnowledge.new(object)
    end

    def messages
      object.messages.includes(membership: :user).order(:created_at, :id)
    end

    def requester_token
      object.generate_token_for(:requester) if context[:membership].can?(:handle_inquiries)
    end
  end
end
