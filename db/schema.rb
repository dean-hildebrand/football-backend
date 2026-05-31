# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_31_221758) do
  create_table "leagues", force: :cascade do |t|
    t.string "code", null: false
    t.string "country"
    t.datetime "created_at", null: false
    t.string "emblem_url"
    t.integer "external_id", null: false
    t.datetime "last_synced_at"
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["code"], name: "index_leagues_on_code", unique: true
    t.index ["external_id"], name: "index_leagues_on_external_id", unique: true
  end

  create_table "players", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.integer "external_id", null: false
    t.string "name", null: false
    t.string "nationality"
    t.string "position"
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.index ["external_id"], name: "index_players_on_external_id", unique: true
    t.index ["team_id"], name: "index_players_on_team_id"
  end

  create_table "seasons", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "current", default: false, null: false
    t.date "end_date"
    t.integer "league_id", null: false
    t.date "start_date"
    t.datetime "updated_at", null: false
    t.integer "year", null: false
    t.index ["league_id", "year"], name: "index_seasons_on_league_id_and_year", unique: true
    t.index ["league_id"], name: "index_seasons_on_league_id"
  end

  create_table "standings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "draw", default: 0
    t.integer "goals_against", default: 0
    t.integer "goals_for", default: 0
    t.integer "lost", default: 0
    t.integer "played", default: 0
    t.integer "points", default: 0
    t.integer "position"
    t.integer "season_id", null: false
    t.integer "team_id", null: false
    t.datetime "updated_at", null: false
    t.integer "won", default: 0
    t.index ["season_id", "team_id"], name: "index_standings_on_season_id_and_team_id", unique: true
    t.index ["season_id"], name: "index_standings_on_season_id"
    t.index ["team_id"], name: "index_standings_on_team_id"
  end

  create_table "teams", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "crest_url"
    t.integer "external_id", null: false
    t.integer "founded"
    t.datetime "last_synced_at"
    t.integer "league_id", null: false
    t.string "name", null: false
    t.string "short_name"
    t.string "tla"
    t.datetime "updated_at", null: false
    t.string "venue"
    t.index ["external_id"], name: "index_teams_on_external_id", unique: true
    t.index ["league_id"], name: "index_teams_on_league_id"
  end

  add_foreign_key "players", "teams"
  add_foreign_key "seasons", "leagues"
  add_foreign_key "standings", "seasons"
  add_foreign_key "standings", "teams"
  add_foreign_key "teams", "leagues"
end
