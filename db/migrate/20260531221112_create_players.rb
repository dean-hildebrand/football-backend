class CreatePlayers < ActiveRecord::Migration[8.1]
  def change
    create_table :players do |t|
      t.references :team, null: false, foreign_key: true
      t.integer :external_id, null: false
      t.string :name, null: false
      t.string :position
      t.date :date_of_birth
      t.string :nationality
      t.timestamps
    end
    add_index :players, :external_id, unique: true
  end
end
