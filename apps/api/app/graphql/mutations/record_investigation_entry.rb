module Mutations
  class RecordInvestigationEntry < BaseMutation
    class RecordableKind < GraphQL::Schema::Enum
      graphql_name "RecordableEntryKind"

      value "FACT", value: "fact"
      value "HYPOTHESIS", value: "hypothesis"
      value "CHECK", value: "check"
    end

    argument :investigation_id, ID, required: true
    argument :kind, RecordableKind, required: true
    argument :body, String, required: true

    type Types::InvestigationType, null: false

    def resolve(investigation_id:, kind:, body:)
      current_organization.investigations.find(investigation_id).tap { |found| found.record!(current_membership, kind, body) }
    end
  end
end
