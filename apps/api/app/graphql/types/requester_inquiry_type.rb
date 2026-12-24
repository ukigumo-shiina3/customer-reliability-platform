module Types
  # Only what the person who asked may see: no notes, names of staff or customer data.
  class RequesterInquiryType < BaseObject
    graphql_name "RequesterInquiry"

    class RequesterMessageType < BaseObject
      graphql_name "RequesterMessage"

      field :id, ID, null: false
      field :author_kind, MessageAuthorType, null: false
      field :body, String, null: false
      field :created_at, GraphQL::Types::ISO8601DateTime, null: false
    end

    field :subject, String, null: false
    field :status, InquiryStatusType, null: false
    field :organization_name, String, null: false
    field :received_at, GraphQL::Types::ISO8601DateTime, null: false
    field :confirmable, Boolean, null: false, method: :confirmable?
    field :messages, [ RequesterMessageType ], null: false

    def organization_name
      object.organization.name
    end

    def messages
      object.messages.shared.order(:created_at, :id)
    end
  end
end
