class CreateStandings < ActiveRecord::Migration[8.1]
  def change
    create_table :standings do |t|
      t.references :season, null: false, foreign_key: true
      t.references :team, null: false, foreign_key: true
      t.integer :position
      t.integer :played, default: 0
      t.integer :won, default: 0
      t.integer :draw, default: 0
      t.integer :lost, default: 0
      t.integer :points, default: 0
      t.integer :goals_for, default: 0
      t.integer :goals_against, default: 0
      t.timestamps
    end
    add_index :standings, [ :season_id, :team_id ], unique: true
  end
end
