module Mutations
  class RenewRequesterLink < BaseMutation
    description "問い合わせた人に送ったURLを使えなくし、新しいURLにする"

    argument :inquiry_id, ID, required: true

    type Types::InquiryType, null: false

    def resolve(inquiry_id:)
      current_organization.inquiries.find(inquiry_id).tap { |inquiry| inquiry.increment!(:requester_link_version) }
    end
  end
end
