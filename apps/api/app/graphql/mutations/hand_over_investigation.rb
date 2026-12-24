module Mutations
  class HandOverInvestigation < BaseMutation
    argument :investigation_id, ID, required: true
    argument :to_member_id, ID, required: true
    argument :body, String, required: true, description: "ここまでにわかったことと、次にしてほしいこと"

    type Types::InvestigationType, null: false

    def resolve(investigation_id:, to_member_id:, body:)
      to = current_organization.memberships.active.find(to_member_id)
      raise ApiError.new(:not_allowed, "調査できる役割の人を選んでください。") unless to.can?(:investigate)

      current_organization.investigations.find(investigation_id).tap { |found| found.hand_over!(current_membership, to:, body:) }
    end
  end
end
