module Mutations
  class StartInvestigation < BaseMutation
    description "調査を始める。問い合わせから始めるか、顧客を指定して始める"

    argument :inquiry_id, ID, required: false
    argument :customer_id, ID, required: false
    argument :title, String, required: false, description: "顧客を指定するときは必須"
    argument :request_id, String, required: false
    validates required: { one_of: [ :inquiry_id, :customer_id ] }

    type Types::InvestigationType, null: false

    def resolve(inquiry_id: nil, customer_id: nil, title: nil, request_id: nil)
      if inquiry_id
        return Investigation.start_for!(current_organization.inquiries.find(inquiry_id), assignee: current_membership)
      end

      current_organization.investigations.create!(
        customer_account: current_organization.customer_accounts.find(customer_id),
        assignee: current_membership, title:, request_id: request_id.presence
      )
    end
  end
end
