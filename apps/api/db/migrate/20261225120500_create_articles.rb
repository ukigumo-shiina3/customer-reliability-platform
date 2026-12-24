class CreateArticles < ActiveRecord::Migration[8.1]
  def change
    create_table :articles do |t|
      t.bigint :organization_id, null: false
      t.bigint :author_id, null: false
      t.bigint :investigation_id
      t.string :title, null: false
      t.text :body, null: false
      t.string :category, null: false
      t.string :audience, null: false, default: "internal"
      t.datetime :published_at
      t.timestamps

      t.index [ :organization_id, :id ], unique: true
      t.index [ :organization_id, :published_at ]
      t.index :investigation_id
      t.check_constraint "audience IN ('internal', 'customer')", name: "articles_audience_known"
    end

    add_foreign_key :articles, :memberships, column: [ :organization_id, :author_id ], primary_key: [ :organization_id, :id ]
    add_foreign_key :articles, :investigations, column: [ :organization_id, :investigation_id ], primary_key: [ :organization_id, :id ]
  end
end
