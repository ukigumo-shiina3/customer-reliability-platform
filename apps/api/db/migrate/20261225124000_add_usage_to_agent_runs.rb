class AddUsageToAgentRuns < ActiveRecord::Migration[8.1]
  def change
    add_column :agent_runs, :model_calls, :integer, null: false, default: 0
    # What the agent was asked, to notice that nothing has changed since.
    add_column :agent_runs, :question_digest, :string
    add_index :agent_runs, [ :organization_id, :created_at ]
  end
end
