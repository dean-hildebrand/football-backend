class CreateTeams < ActiveRecord::Migration[8.1]
  def change
    create_table :teams do |t|
      t.references :league, null: false, foreign_key: true
      t.integer :external_id, null: false
      t.string :name, null: false
      t.string :short_name
      t.string :tla
      t.string :crest_url
      t.string :venue
      t.integer :founded
      t.datetime :last_synced_at
      t.timestamps
    end
    add_index :teams, :external_id, unique: true
  end
end
