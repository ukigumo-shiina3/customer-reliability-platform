module Mutations
  class RateAgentRun < BaseMutation
    argument :agent_run_id, ID, required: true
    argument :helpful, Boolean, required: true
    argument :unhelpful_cause, Types::UnhelpfulCauseType, required: false, description: "役立たなかったときは必須"

    type Types::AgentRunType, null: false

    def resolve(agent_run_id:, helpful:, unhelpful_cause: nil)
      raise ApiError.new(:invalid, "役立たなかった原因を選んでください。") if !helpful && unhelpful_cause.nil?

      run = current_organization.agent_runs.where.not(status: "running").find(agent_run_id)
      run.update!(helpful:, unhelpful_cause: (unhelpful_cause unless helpful))
      run
    end
  end
end
