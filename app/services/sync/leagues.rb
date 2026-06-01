module Sync
  class Leagues < Base
    # Syncs one competition's metadata + current season
    def call(code)
      data = client.competition(code)

      league = League.find_or_initialize_by(external_id: data["id"])
      league.update!(
        name: data["name"],
        code: data["code"],
        country: data["area"]["name"],
        emblem_url: data["emblem"],
        last_synced_at: Time.current
      )

      sync_current_season(league, data["currentSeason"])
      league
    end

    private

    def sync_current_season(league, season_data)
      return if season_data.blank?

      start_year = Date.parse(season_data["startDate"]).year
      end_year   = Date.parse(season_data["endDate"]).year
      year = start_year == end_year ? start_year.to_s : "#{start_year}/#{end_year.to_s.last(2)}"

      season = league.seasons.find_or_initialize_by(year: year)
      season.update!(
        start_date: season_data["startDate"],
        end_date: season_data["endDate"],
        current: true
      )

      # Demote any other season still flagged current.
      league.seasons.where.not(id: season.id).update_all(current: false)
      season
    end
  end
end
