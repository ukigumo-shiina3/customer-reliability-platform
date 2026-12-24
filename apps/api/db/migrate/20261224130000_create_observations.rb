class CreateObservations < ActiveRecord::Migration[8.1]
  def change
    create_table :customer_accounts do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      t.string :external_id, null: false
      t.string :name, null: false
      t.string :plan
      t.date :contract_started_on
      t.string :features, array: true, null: false, default: []
      t.jsonb :settings, null: false, default: {}
      t.datetime :source_updated_at, null: false
      t.timestamps

      t.index [ :organization_id, :external_id ], unique: true
      t.index [ :organization_id, :id ], unique: true
    end

    create_table :data_sources do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      t.string :name, null: false
      t.string :key_digest, null: false, index: { unique: true }
      t.datetime :last_received_at
      t.datetime :revoked_at
      t.timestamps

      t.index [ :organization_id, :name ], unique: true
      t.index [ :organization_id, :id ], unique: true
    end

    create_table :ingestion_batches do |t|
      t.bigint :organization_id, null: false
      t.bigint :data_source_id, null: false
      t.string :resource, null: false
      t.integer :accepted_count, null: false
      t.integer :unchanged_count, null: false
      t.integer :rejected_count, null: false
      t.jsonb :rejections, null: false, default: []
      t.datetime :received_at, null: false

      t.index [ :data_source_id, :received_at ]
      t.index [ :organization_id, :id ], unique: true
      t.check_constraint "resource IN ('events', 'customers')", name: "ingestion_batches_resource_known"
    end

    create_table :events do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :data_source_id, null: false
      t.bigint :ingestion_batch_id, null: false
      t.string :external_id, null: false
      t.string :kind, null: false
      t.string :request_id
      t.jsonb :details, null: false
      t.string :content_digest, null: false
      t.datetime :occurred_at, null: false
      t.datetime :received_at, null: false

      t.index [ :data_source_id, :external_id ], unique: true
      t.index [ :customer_account_id, :kind, :occurred_at ]
      t.index [ :organization_id, :kind, :occurred_at ]
      t.index [ :organization_id, :request_id ], where: "request_id IS NOT NULL"
      t.index :ingestion_batch_id
    end

    # Including organization_id makes the database refuse links between organizations (ADR 0002).
    within_organization :ingestion_batches, :data_sources, :data_source_id
    within_organization :events, :data_sources, :data_source_id
    within_organization :events, :customer_accounts, :customer_account_id
    within_organization :events, :ingestion_batches, :ingestion_batch_id
  end

  private

  def within_organization(from, to, column)
    add_foreign_key from, to, column: [ :organization_id, column ], primary_key: [ :organization_id, :id ]
  end
end
