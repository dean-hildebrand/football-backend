class CreateLeagues < ActiveRecord::Migration[8.1]
  def change
    create_table :leagues do |t|
      t.integer  :external_id, null: false
      t.string   :name, null: false
      t.string   :code, null: false
      t.string   :country
      t.string   :emblem_url
      t.datetime :last_synced_at
      t.timestamps
    end
    add_index :leagues, :external_id, unique: true
    add_index :leagues, :code, unique: true
  end
end
