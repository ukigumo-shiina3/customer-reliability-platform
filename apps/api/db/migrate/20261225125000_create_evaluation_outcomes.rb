class CreateEvaluationOutcomes < ActiveRecord::Migration[8.1]
  def change
    create_table :evaluation_outcomes do |t|
      t.references :organization, null: false, foreign_key: true, index: false
      t.string :model, null: false
      t.string :prompt_version, null: false
      t.string :case_id, null: false
      # Of the whole case: a changed case has to be measured again.
      t.string :case_digest, null: false
      t.string :split, null: false
      t.string :expected, null: false
      t.string :action, null: false
      t.boolean :action_passed, null: false
      t.boolean :sources_passed, null: false
      t.boolean :mentions_passed, null: false
      t.string :forbidden, array: true, null: false, default: []
      t.string :problem
      t.text :reply
      t.integer :input_tokens, null: false
      t.integer :output_tokens, null: false
      t.float :seconds, null: false
      t.timestamps

      t.index [ :organization_id, :model, :prompt_version, :case_id ], unique: true, name: "index_evaluation_outcomes_once_per_version"
    end
  end
end
