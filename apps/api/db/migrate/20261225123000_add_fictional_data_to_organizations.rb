class AddFictionalDataToOrganizations < ActiveRecord::Migration[8.1]
  def change
    # Only such organizations may use a model outside this server: what is sent to the free
    # tier can be read by people and used to improve products.
    add_column :organizations, :fictional_data, :boolean, null: false, default: false
  end
end
