module Api
  module V1
    class StatusController < BaseController
      def show
        leagues     = League.order(:code)
        teams_count = Team.group(:league_id).count

        now = Time.current

        render json: {
          data: {
            current_time: now.iso8601,
            leagues: leagues.map { |l|
              {
                code:                 l.code,
                name:                 l.name,
                teams_count:          teams_count.fetch(l.id, 0),
                last_synced_at:       l.last_synced_at&.iso8601,
                seconds_since_sync:   l.last_synced_at ? (now - l.last_synced_at).to_i : nil
              }
            }
          }
        }
      end
    end
  end
end
