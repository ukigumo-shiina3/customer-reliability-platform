class CreateInvestigations < ActiveRecord::Migration[8.1]
  def change
    create_table :investigations do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :inquiry_id
      t.bigint :assignee_id
      t.string :request_id
      t.string :title, null: false
      t.text :cause
      t.text :remedy
      t.text :prevention
      t.datetime :concluded_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :organization_id, :concluded_at, :updated_at ]
      t.index :customer_account_id
      t.index :inquiry_id, unique: true
      t.check_constraint "concluded_at IS NULL OR (cause IS NOT NULL AND remedy IS NOT NULL)", name: "investigations_conclusion_complete"
    end

    create_table :investigation_entries do |t|
      t.bigint :organization_id, null: false
      t.bigint :investigation_id, null: false
      t.bigint :membership_id, null: false
      t.bigint :handed_to_id
      t.string :kind, null: false
      t.text :body, null: false
      t.datetime :created_at, null: false

      t.index [ :investigation_id, :created_at ]
      t.check_constraint "kind IN ('fact', 'hypothesis', 'check', 'handover', 'conclusion', 'reopening')", name: "investigation_entries_kind_known"
      t.check_constraint "(kind = 'handover') = (handed_to_id IS NOT NULL)", name: "investigation_entries_handover_has_receiver"
    end

    within_organization :investigations, :customer_accounts, :customer_account_id
    within_organization :investigations, :inquiries, :inquiry_id
    within_organization :investigations, :memberships, :assignee_id
    within_organization :investigation_entries, :investigations, :investigation_id
    within_organization :investigation_entries, :memberships, :membership_id
    within_organization :investigation_entries, :memberships, :handed_to_id
  end

  private

  def within_organization(from, to, column)
    add_foreign_key from, to, column: [ :organization_id, column ], primary_key: [ :organization_id, :id ]
  end
end
