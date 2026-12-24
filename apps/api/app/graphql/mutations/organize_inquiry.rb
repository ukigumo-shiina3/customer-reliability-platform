module Mutations
  class OrganizeInquiry < BaseMutation
    argument :inquiry_id, ID, required: true
    argument :assignee_id, ID, required: false, description: "省略すると担当者なし"
    argument :category, Types::InquiryCategoryType, required: true

    type Types::InquiryType, null: false

    def resolve(inquiry_id:, category:, assignee_id: nil)
      assignee = current_organization.memberships.active.find(assignee_id) if assignee_id
      current_organization.inquiries.find(inquiry_id).tap { |inquiry| inquiry.organize!(assignee:, category:) }
    end
  end
end
