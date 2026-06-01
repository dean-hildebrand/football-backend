module Api
  module V1
    module Teams
      class PlayersController < BaseController
        def index
          team  = Team.find(params[:team_id])
          scope = team.players.order(:name)
          render json: {
            data: PlayerSerializer.collection(paginate(scope)),
            meta: pagination_meta(scope, team.players)
          }
        end
      end
    end
  end
end
