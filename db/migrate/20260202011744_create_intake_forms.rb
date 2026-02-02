class CreateIntakeForms < ActiveRecord::Migration[7.0]
  def change
    create_table :intake_forms do |t|
      t.references :order, null: false, foreign_key: true
      t.string :full_name
      t.string :email
      t.string :phone
      t.string :location
      t.text :acting_goals
      t.text :special_skills
      t.text :current_representation
      t.boolean :union_status
      t.json :training_history
      t.json :physical_stats
      t.json :credits
      t.text :admin_notes

      t.timestamps
    end
  end
end
