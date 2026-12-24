class CreateDailyUsages < ActiveRecord::Migration[8.1]
  def change
    add_column :data_sources, :expected_interval_minutes, :integer, null: false, default: 60
    add_check_constraint :data_sources, "expected_interval_minutes > 0", name: "data_sources_interval_positive"

    create_table :customer_sources do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :data_source_id, null: false
      t.datetime :first_received_at, null: false

      t.index [ :customer_account_id, :data_source_id ], unique: true
    end

    create_table :daily_usages do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.date :date, null: false
      t.integer :login_count, null: false, default: 0
      t.integer :active_user_count, null: false, default: 0
      t.string :used_features, array: true, null: false, default: []
      t.integer :api_request_count, null: false, default: 0
      t.integer :api_failure_count, null: false, default: 0
      t.integer :error_count, null: false, default: 0
      t.integer :batch_count, null: false, default: 0
      t.integer :batch_failure_count, null: false, default: 0

      t.index [ :customer_account_id, :date ], unique: true
      t.index [ :organization_id, :date ]
    end

    within_organization :customer_sources, :customer_accounts, :customer_account_id
    within_organization :customer_sources, :data_sources, :data_source_id
    within_organization :daily_usages, :customer_accounts, :customer_account_id
  end

  private

  def within_organization(from, to, column)
    add_foreign_key from, to, column: [ :organization_id, column ], primary_key: [ :organization_id, :id ]
  end
end
