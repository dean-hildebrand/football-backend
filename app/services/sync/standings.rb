module Sync
  class Standings < Base
    # Syncs the TOTAL standings table for a competition's current season.
    def call(code)
      league = League.find_by!(code: code)
      season = league.current_season
      raise "No current season for #{code}" unless season

      data  = client.standings(code)
      table = total_table(data)

      table.each do |entry|
        team = Team.find_by(external_id: entry.dig("team", "id"))
        next unless team

        standing = Standing.find_or_initialize_by(
          season_id: season.id, team_id: team.id
        )
        standing.update!(
          position: entry["position"],
          played: entry["playedGames"],
          won: entry["won"],
          draw: entry["draw"],
          lost: entry["lost"],
          points: entry["points"],
          goals_for: entry["goalsFor"],
          goals_against: entry["goalsAgainst"]
        )
      end
      season.standings.count
    end

    private

    # football-data returns HOME / AWAY / TOTAL tables; we want TOTAL.
    def total_table(data)
      group = data["standings"].find { |s| s["type"] == "TOTAL" }
      group ? group["table"] : []
    end
  end
end
