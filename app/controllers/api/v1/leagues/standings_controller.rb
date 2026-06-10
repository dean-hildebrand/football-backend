module Api
  module V1
    module Leagues
      class StandingsController < BaseController
        def index
          league  = League.find(params[:league_id])
          season  = league.current_season
          standings = season ? season.standings.ordered.includes(:team) : []
          render json: {
            data: StandingSerializer.collection(standings),
            meta: { season: season&.year }
          }
        end
      end
    end
  end
end
