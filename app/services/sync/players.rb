module Sync
  class Players < Base
    # Syncs the squad for a single team. Run once per team

    def call(team)
      data = client.team(team.external_id)
      squad = data["squad"] || []

      rows = squad.map do |p|
        {
          team_id: team.id,
          external_id: p["id"],
          name: p["name"],
          position: p["position"],
          date_of_birth: p["dateOfBirth"],
          nationality: p["nationality"],
          created_at: Time.current,
          updated_at: Time.current
        }
      end

      Player.upsert_all(rows, unique_by: :external_id) if rows.any?
      team.update!(last_synced_at: Time.current)
      rows.size
    end
  end
end
