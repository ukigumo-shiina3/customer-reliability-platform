module Mutations
  class RequesterConfirm < BaseMutation
    argument :token, String, required: true

    type Types::RequesterInquiryType, null: false

    def resolve(token:)
      RequesterAccess.find(token).tap(&:confirm_resolved!)
    rescue Inquiry::NotAllowed => e
      raise ApiError.new(:not_allowed, e.message)
    end
  end
end
