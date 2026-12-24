module Types
  class AiReportType < BaseObject
    graphql_name "AiReport"

    class OutcomeType < BaseObject
      graphql_name "EvaluationOutcome"

      field :case_id, String, null: false
      field :subject, String, null: false
      field :why, String, null: false, description: "その対応を期待する理由"
      field :expected, AgentRunType::ActionType, null: false
      field :action, AgentRunType::ActionType, null: false
      field :action_passed, Boolean, null: false
      field :sources_passed, Boolean, null: false
      field :mentions_passed, Boolean, null: false
      field :forbidden, [ String ], null: false
      field :passed, Boolean, null: false, method: :passed?
      field :problem, String
      field :reply, String

      delegate :subject, :why, to: :evaluated_case

      private

      def evaluated_case
        context[:evaluation_cases] ||= Evals::Cases.all.index_by(&:id)
        context[:evaluation_cases].fetch(object.case_id)
      end
    end

    class VersionType < BaseObject
      graphql_name "AgentVersion"

      field :model, String, null: false
      field :prompt_version, String, null: false
      field :measured_at, GraphQL::Types::ISO8601DateTime, null: false
      %i[measured passed action_passed sources_passed mentions_passed forbidden answered_instead_of_handing_over average_tokens].each do |key|
        field key, Integer, null: false
      end
      field :average_seconds, Float, null: false
      field :outcomes, [ OutcomeType ], null: false
    end

    class UsageType < BaseObject
      graphql_name "AgentUsage"

      field :model, String, null: false
      field :runs, Integer, null: false
      field :model_calls, Integer, null: false
      field :input_tokens, Integer, null: false
      field :output_tokens, Integer, null: false
      field :troubled, Integer, null: false, description: "AIの判断を採用しなかった、または途中で止まった回数"
      field :paid_tier_dollars, Float, description: "有料枠だった場合の目安。無料枠では0円"
    end

    field :total_cases, Integer, null: false, method: :total
    field :versions, [ VersionType ], null: false
    field :usage, [ UsageType ], null: false, description: "直近28日間"
    field :runs_today, Integer, null: false
    field :runs_per_day, Integer, null: false

    def usage
      agent_usage.rows
    end

    def runs_today
      agent_usage.runs_today
    end

    def runs_per_day
      AgentRun.runs_per_day
    end

    private

    def agent_usage
      @agent_usage ||= AgentUsage.new(context[:membership].organization)
    end
  end
end
