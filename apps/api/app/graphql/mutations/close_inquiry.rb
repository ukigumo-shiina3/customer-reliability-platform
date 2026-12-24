module Mutations
  class CloseInquiry < BaseMutation
    argument :inquiry_id, ID, required: true
    argument :reason, String, required: true, description: "社内メモとして残る"

    type Types::InquiryType, null: false

    def resolve(inquiry_id:, reason:)
      current_organization.inquiries.find(inquiry_id).tap { |inquiry| inquiry.close!(current_membership, reason) }
    rescue Inquiry::NotAllowed => e
      raise ApiError.new(:not_allowed, e.message)
    end
  end
end
