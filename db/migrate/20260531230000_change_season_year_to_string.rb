class ChangeSeasonYearToString < ActiveRecord::Migration[8.1]
  def up
    change_column :seasons, :year, :string, null: false
  end

  def down
    change_column :seasons, :year, :integer, null: false
  end
end
