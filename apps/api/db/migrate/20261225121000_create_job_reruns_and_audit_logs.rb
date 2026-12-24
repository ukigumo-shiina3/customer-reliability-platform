class CreateJobRerunsAndAuditLogs < ActiveRecord::Migration[8.1]
  def change
    # How to ask the service to run a job again. Empty when it offers no way to.
    add_column :data_sources, :rerun_adapter, :string

    create_table :job_reruns do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :requested_by_id, null: false
      # The failed run. Unique, so that one failure is never rerun twice.
      t.references :event, null: false, foreign_key: true, index: { unique: true }
      t.references :result_event, foreign_key: { to_table: :events }
      t.string :job_name, null: false
      t.string :status, null: false, default: "requested"
      t.text :reason, null: false
      t.datetime :finished_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :customer_account_id, :job_name ], unique: true, where: "finished_at IS NULL", name: "index_job_reruns_one_at_a_time"
      t.check_constraint "status IN ('requested', 'running', 'succeeded', 'failed', 'unknown')", name: "job_reruns_status_known"
      t.check_constraint "(status IN ('requested', 'running')) = (finished_at IS NULL)", name: "job_reruns_finished_at_matches_status"
    end
    within_organization :job_reruns, :customer_accounts, :customer_account_id
    within_organization :job_reruns, :memberships, :requested_by_id

    create_table :audit_logs do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      # Empty when the system did it.
      t.bigint :membership_id
      t.string :action, null: false
      t.string :subject_type
      t.bigint :subject_id
      t.jsonb :details, null: false, default: {}
      t.datetime :created_at, null: false

      t.index [ :organization_id, :created_at ]
    end
    within_organization :audit_logs, :memberships, :membership_id
  end

  private

  def within_organization(from, to, column)
    add_foreign_key from, to, column: [ :organization_id, column ], primary_key: [ :organization_id, :id ]
  end
end
