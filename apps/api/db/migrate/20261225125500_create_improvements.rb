class CreateImprovements < ActiveRecord::Migration[8.1]
  def change
    create_table :improvements do |t|
      t.bigint :organization_id, null: false
      t.bigint :assignee_id
      t.string :title, null: false
      t.string :kind, null: false
      t.string :priority, null: false
      t.string :status, null: false, default: "planned"
      # The inquiries that it should reduce: of a category, and with a word if there is one.
      t.string :category, null: false
      t.string :keyword
      t.text :expected_effect, null: false
      t.text :result
      t.date :done_on
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :organization_id, :status ]
      t.check_constraint "status IN ('planned', 'in_progress', 'done', 'dropped')", name: "improvements_status_known"
      t.check_constraint "(status = 'done') = (done_on IS NOT NULL)", name: "improvements_done_on_matches_status"
    end
    add_foreign_key :improvements, :organizations
    add_foreign_key :improvements, :memberships, column: [ :organization_id, :assignee_id ], primary_key: [ :organization_id, :id ]

    add_column :agent_runs, :helpful, :boolean
    add_column :agent_runs, :unhelpful_cause, :string
    add_check_constraint :agent_runs, "(helpful IS FALSE) = (unhelpful_cause IS NOT NULL)", name: "agent_runs_cause_when_unhelpful"
  end
end
