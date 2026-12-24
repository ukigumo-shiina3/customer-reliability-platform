module Mutations
  class SaveImprovement < BaseMutation
    description "改善施策を作る。IDを渡すと、その施策を書き換える"

    argument :improvement_id, ID, required: false
    argument :title, String, required: true
    argument :kind, Types::ImprovementType::KindType, required: true
    argument :priority, Types::ImprovementType::PriorityType, required: true
    argument :status, Types::ImprovementType::StatusType, required: true
    argument :category, Types::InquiryCategoryType, required: true
    argument :keyword, String, required: false
    argument :expected_effect, String, required: true
    argument :result, String, required: false
    argument :done_on, GraphQL::Types::ISO8601Date, required: false
    argument :assignee_id, ID, required: false

    type Types::ImprovementType, null: false

    def resolve(improvement_id: nil, assignee_id: nil, **attributes)
      improvements = current_organization.improvements
      improvement = improvement_id ? improvements.find(improvement_id) : improvements.new
      improvement.update!(assignee: (current_organization.memberships.active.find(assignee_id) if assignee_id), **attributes)
      improvement
    end
  end
end
