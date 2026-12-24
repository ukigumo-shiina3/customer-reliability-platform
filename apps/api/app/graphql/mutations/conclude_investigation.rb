module Mutations
  class ConcludeInvestigation < BaseMutation
    argument :investigation_id, ID, required: true
    argument :cause, String, required: true
    argument :remedy, String, required: true
    argument :prevention, String, required: false

    type Types::InvestigationType, null: false

    def resolve(investigation_id:, **conclusion)
      current_organization.investigations.find(investigation_id).tap { |found| found.conclude!(current_membership, **conclusion) }
    end
  end
end
