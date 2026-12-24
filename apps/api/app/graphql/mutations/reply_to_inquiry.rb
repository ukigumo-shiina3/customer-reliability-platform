module Mutations
  class ReplyToInquiry < BaseMutation
    argument :inquiry_id, ID, required: true
    argument :body, String, required: true
    argument :internal, Boolean, required: true, description: "trueなら社内メモとし、問い合わせた人には見せない"

    type Types::InquiryType, null: false

    def resolve(inquiry_id:, body:, internal:)
      inquiry = current_organization.inquiries.find(inquiry_id)
      internal ? inquiry.add_note!(current_membership, body) : inquiry.reply!(current_membership, body)
      inquiry
    end
  end
end
