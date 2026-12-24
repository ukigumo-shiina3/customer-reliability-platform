class AddServiceTermsToOrganizations < ActiveRecord::Migration[8.1]
  def change
    change_table :organizations, bulk: true do |t|
      # The onboarding steps every customer must finish, in order.
      t.string :onboarding_steps, array: true, null: false, default: []
      # Readable names for the identifiers that the observed service sends.
      t.jsonb :labels, null: false, default: {}
    end
  end
end
