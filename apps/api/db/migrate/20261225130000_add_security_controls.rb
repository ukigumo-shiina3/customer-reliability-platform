class AddSecurityControls < ActiveRecord::Migration[8.1]
  def change
    # Shared by every server process, which memory would not be.
    create_table :rate_counters, id: false do |t|
      t.string :key, null: false, primary_key: true
      t.integer :count, null: false
      t.datetime :expires_at, null: false, index: true
    end

    add_column :memberships, :deactivated_at, :datetime
    # Raising it makes the links sent before useless.
    add_column :inquiries, :requester_link_version, :integer, null: false, default: 0
  end
end
