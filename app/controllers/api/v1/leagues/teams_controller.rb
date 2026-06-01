module Api
  module V1
    module Leagues
      class TeamsController < BaseController
        def index
          league = League.find(params[:league_id])
          scope  = league.teams.order(:name)
          render json: {
            data: TeamSerializer.collection(paginate(scope)),
            meta: pagination_meta(scope, league.teams)
          }
        end
      end
    end
  end
end
