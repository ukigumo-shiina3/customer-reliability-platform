module Mutations
  class RequesterReply < BaseMutation
    argument :token, String, required: true
    argument :body, String, required: true

    type Types::RequesterInquiryType, null: false

    def resolve(token:, body:)
      RequesterAccess.find(token).tap { |inquiry| inquiry.requester_reply!(body) }
    rescue Inquiry::NotAllowed => e
      raise ApiError.new(:not_allowed, e.message)
    end
  end
end
