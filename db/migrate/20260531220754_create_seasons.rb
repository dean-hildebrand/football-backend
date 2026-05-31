class CreateSeasons < ActiveRecord::Migration[8.1]
  def change
    create_table :seasons do |t|
      t.references :league, null: false, foreign_key: true
      t.integer    :year,   null: false
      t.date       :start_date
      t.date       :end_date
      t.boolean    :current, null: false, default: false
      t.timestamps
    end
    add_index :seasons, [ :league_id, :year ], unique: true
  end
end
