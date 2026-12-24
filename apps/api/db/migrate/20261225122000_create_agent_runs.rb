class CreateAgentRuns < ActiveRecord::Migration[8.1]
  def change
    create_table :agent_runs do |t|
      t.bigint :organization_id, null: false
      t.bigint :inquiry_id, null: false
      t.bigint :requested_by_id, null: false
      t.string :status, null: false, default: "running"
      t.string :action
      t.string :category
      t.text :reply
      t.jsonb :sources, null: false, default: []
      t.jsonb :handover, null: false, default: {}
      # Which tools were used, in order, without what they returned.
      t.jsonb :steps, null: false, default: []
      # Why the platform did not accept the model's own decision, or why there is none.
      t.string :problem
      t.string :model, null: false
      t.string :prompt_version, null: false
      t.integer :input_tokens, null: false, default: 0
      t.integer :output_tokens, null: false, default: 0
      t.datetime :finished_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index :inquiry_id, unique: true, where: "status = 'running'", name: "index_agent_runs_one_at_a_time"
      t.index [ :inquiry_id, :created_at ]
      t.check_constraint "status IN ('running', 'done', 'failed')", name: "agent_runs_status_known"
      t.check_constraint "action IN ('answer', 'ask', 'hand_over')", name: "agent_runs_action_known"
      t.check_constraint "(status = 'running') = (finished_at IS NULL)", name: "agent_runs_finished_at_matches_status"
    end
    add_foreign_key :agent_runs, :inquiries, column: [ :organization_id, :inquiry_id ], primary_key: [ :organization_id, :id ]
    add_foreign_key :agent_runs, :memberships, column: [ :organization_id, :requested_by_id ], primary_key: [ :organization_id, :id ]
  end
end
