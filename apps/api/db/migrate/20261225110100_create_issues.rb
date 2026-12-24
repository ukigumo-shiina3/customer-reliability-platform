class CreateIssues < ActiveRecord::Migration[8.1]
  def change
    change_table :organizations, bulk: true do |t|
      # Only the values that differ from the defaults in Detection::Thresholds.
      t.jsonb :detection_thresholds, null: false, default: {}
      t.datetime :issues_checked_at
    end

    create_table :issues do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :assignee_id
      t.string :kind, null: false
      t.string :status, null: false, default: "open"
      t.string :summary, null: false
      t.jsonb :facts, null: false, default: []
      t.text :outcome
      t.datetime :detected_at, null: false
      t.datetime :last_found_at, null: false
      t.datetime :cleared_at
      t.datetime :finished_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :organization_id, :status, :detected_at ]
      t.index [ :customer_account_id, :kind ], unique: true, where: "finished_at IS NULL", name: "index_issues_one_active_per_kind"
      t.check_constraint "status IN ('open', 'in_progress', 'done', 'dismissed', 'cleared')", name: "issues_status_known"
      t.check_constraint "(status IN ('done', 'dismissed', 'cleared')) = (finished_at IS NOT NULL)", name: "issues_finished_at_matches_status"
    end

    add_foreign_key :issues, :customer_accounts, column: [ :organization_id, :customer_account_id ], primary_key: [ :organization_id, :id ]
    add_foreign_key :issues, :memberships, column: [ :organization_id, :assignee_id ], primary_key: [ :organization_id, :id ]
  end
end
