module Mutations
  class RerunJob < BaseMutation
    argument :event_id, ID, required: true, description: "失敗した処理の記録"
    argument :reason, String, required: true

    type Types::JobRerunType, null: false

    def resolve(event_id:, reason:)
      event = current_organization.events.where(kind: "batch_finished").where("details->>'status' = 'failed'").find(event_id)
      JobRerun.request!(event, membership: current_membership, reason:)
    end
  end
end
