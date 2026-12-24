module Types
  class FailedJobType < BaseObject
    graphql_name "FailedJob"

    field :event_id, ID, null: false, method: :id
    field :job_label, String, null: false
    field :blockers, [ String ], null: false, description: "再実行してはいけない理由。空なら再実行できる"
    field :reasons, [ String ], null: false, description: "再実行してよいと考えられる材料"
    field :rerun, JobRerunType, description: "すでに行った再実行"

    delegate :blockers, :reasons, to: :check

    def job_label
      object.organization.label_for(object.details["job_name"])
    end

    def rerun
      JobRerun.includes(:result_event, requested_by: :user).find_by(event: object)
    end

    private

    def check
      @check ||= RerunCheck.new(object)
    end
  end
end
