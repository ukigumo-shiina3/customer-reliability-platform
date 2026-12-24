class CreateAccounts < ActiveRecord::Migration[8.1]
  def change
    create_table :organizations do |t|
      t.string :name, null: false
      t.timestamps
    end

    create_table :users do |t|
      t.string :name, null: false
      t.string :email_address, null: false, index: { unique: true }
      t.string :password_digest, null: false
      t.integer :failed_login_count, null: false, default: 0
      t.datetime :login_locked_until
      t.timestamps

      t.check_constraint "email_address = lower(email_address)", name: "users_email_address_lowercase"
    end

    create_table :memberships do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      t.references :user, null: false, foreign_key: true
      t.string :role, null: false
      t.timestamps

      t.index [ :organization_id, :user_id ], unique: true
      # Target for composite foreign keys, so a record can only be assigned to
      # a member of its own organization (ADR 0002).
      t.index [ :organization_id, :id ], unique: true
      t.check_constraint "role IN ('viewer', 'cs', 'cre', 'admin')", name: "memberships_role_known"
    end

    create_table :sessions do |t|
      t.references :membership, null: false, foreign_key: { on_delete: :cascade }
      t.string :token_digest, null: false, index: { unique: true }
      t.datetime :last_used_at, null: false
      t.datetime :expires_at, null: false
      t.timestamps
    end
  end
end
