module Mutations
  class HandleIssue < BaseMutation
    class HandlingStatus < GraphQL::Schema::Enum
      graphql_name "IssueHandlingStatus"
      description "担当者が選べる状況"

      value "OPEN", "未対応", value: "open"
      value "IN_PROGRESS", "対応中", value: "in_progress"
      value "DONE", "対応済み", value: "done"
      value "DISMISSED", "対応不要", value: "dismissed"
    end

    argument :issue_id, ID, required: true
    argument :status, HandlingStatus, required: true
    argument :assignee_id, ID, required: false, description: "省略すると担当者なし"
    argument :outcome, String, required: false, description: "対応の結果。対応済みと対応不要では必須"

    type Types::IssueType, null: false

    def resolve(issue_id:, status:, assignee_id: nil, outcome: nil)
      assignee = current_organization.memberships.active.find(assignee_id) if assignee_id
      current_organization.issues.find(issue_id).tap { |issue| issue.handle!(status:, assignee:, outcome:) }
    rescue ActiveRecord::RecordNotUnique
      raise ApiError.new(:not_allowed, "同じ課題が新しく見つかっているため、再開できません。新しい課題で対応してください。")
    end
  end
end
