module Api
  module V1
    class TeamsController < BaseController
      def show
        team = Team.find(params[:id])
        render json: { data: TeamSerializer.new(team).as_json }
      end
    end
  end
end
