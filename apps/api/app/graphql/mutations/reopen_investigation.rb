module Mutations
  class ReopenInvestigation < BaseMutation
    argument :investigation_id, ID, required: true
    argument :reason, String, required: true

    type Types::InvestigationType, null: false

    def resolve(investigation_id:, reason:)
      current_organization.investigations.find(investigation_id).tap { |found| found.reopen!(current_membership, reason) }
    end
  end
end
