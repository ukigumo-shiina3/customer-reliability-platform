module Mutations
  class EraseInvestigationEntry < BaseMutation
    description "誤って書かれた個人情報などを消す。元に戻せない"

    argument :entry_id, ID, required: true

    type Types::InvestigationType, null: false

    def resolve(entry_id:)
      entry = InvestigationEntry.where(organization_id: current_organization.id).find(entry_id)
      Erasure.entry!(entry)
      entry.investigation.reload
    end
  end
end
