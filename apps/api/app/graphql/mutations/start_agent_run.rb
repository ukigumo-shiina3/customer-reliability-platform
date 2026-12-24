module Mutations
  class StartAgentRun < BaseMutation
    description "AIに問い合わせを調べさせ、下書きを作らせる。相手には何も送らない"

    argument :inquiry_id, ID, required: true

    type Types::AgentRunType, null: false

    def resolve(inquiry_id:)
      AgentRun.start!(current_organization.inquiries.find(inquiry_id), membership: current_membership)
    end
  end
end
