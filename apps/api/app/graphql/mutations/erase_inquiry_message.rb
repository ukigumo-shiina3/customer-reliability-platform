module Mutations
  class EraseInquiryMessage < BaseMutation
    description "誤って書かれた個人情報などを消す。元に戻せない"

    argument :message_id, ID, required: true

    type Types::InquiryType, null: false

    def resolve(message_id:)
      message = InquiryMessage.where(organization_id: current_organization.id).find(message_id)
      Erasure.message!(message)
      message.inquiry.reload
    end
  end
end
