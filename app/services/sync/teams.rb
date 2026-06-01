module Sync
  class Teams < Base
    # Syncs all teams for a competition (no squads here — see Players).
    def call(code)
      league = League.find_by!(code: code)
      data   = client.teams(code)

      rows = data["teams"].map do |t|
        {
          league_id: league.id,
          external_id: t["id"],
          name: t["name"],
          short_name: t["shortName"],
          tla: t["tla"],
          crest_url: t["crest"],
          venue: t["venue"],
          founded: t["founded"],
          last_synced_at: Time.current,
          created_at: Time.current,
          updated_at: Time.current
        }
      end

      Team.upsert_all(rows, unique_by: :external_id) if rows.any?
      league.teams.count
    end
  end
end
