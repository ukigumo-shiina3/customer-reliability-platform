class CreateInquiries < ActiveRecord::Migration[8.1]
  def change
    create_table :inquiries do |t|
      t.bigint :organization_id, null: false
      t.bigint :customer_account_id, null: false
      t.bigint :assignee_id
      t.string :subject, null: false
      t.string :category, null: false
      t.string :status, null: false, default: "open"
      t.string :requester_name, null: false
      t.string :request_id
      t.datetime :received_at, null: false
      t.datetime :first_replied_at
      t.datetime :resolved_at
      t.datetime :reopened_at
      t.datetime :closed_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :organization_id, :status, :received_at ]
      t.index [ :customer_account_id, :received_at ]
      t.check_constraint "status IN ('open', 'in_progress', 'waiting', 'resolved', 'closed')", name: "inquiries_status_known"
      t.check_constraint "(status = 'resolved') = (resolved_at IS NOT NULL)", name: "inquiries_resolved_at_matches_status"
    end

    create_table :inquiry_messages do |t|
      t.bigint :organization_id, null: false
      t.bigint :inquiry_id, null: false
      t.bigint :membership_id
      t.string :author_kind, null: false
      t.boolean :internal, null: false, default: false
      t.text :body, null: false
      t.datetime :created_at, null: false

      t.index [ :inquiry_id, :created_at ]
      t.check_constraint "author_kind IN ('requester', 'staff')", name: "inquiry_messages_author_known"
      t.check_constraint "NOT internal OR author_kind = 'staff'", name: "inquiry_messages_only_staff_internal"
    end

    within_organization :inquiries, :customer_accounts, :customer_account_id
    within_organization :inquiries, :memberships, :assignee_id
    within_organization :inquiry_messages, :inquiries, :inquiry_id
    within_organization :inquiry_messages, :memberships, :membership_id
  end

  private

  def within_organization(from, to, column)
    add_foreign_key from, to, column: [ :organization_id, column ], primary_key: [ :organization_id, :id ]
  end
end
