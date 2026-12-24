module Mutations
  class CreateInquiry < BaseMutation
    argument :customer_id, ID, required: true
    argument :subject, String, required: true
    argument :category, Types::InquiryCategoryType, required: true
    argument :requester_name, String, required: true
    argument :body, String, required: true
    argument :request_id, String, required: false

    type Types::InquiryType, null: false

    def resolve(customer_id:, request_id: nil, **attributes)
      customer_account = current_organization.customer_accounts.find(customer_id)
      Inquiry.receive!(organization: current_organization, customer_account:, request_id: request_id.presence, **attributes)
    end
  end
end
