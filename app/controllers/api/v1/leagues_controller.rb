module Api
  module V1
    class LeaguesController < BaseController
      def index
        leagues = League.order(:name)
        render json: { data: LeagueSerializer.collection(leagues) }
      end

      def show
        league = League.find(params[:id])
        render json: { data: LeagueSerializer.new(league).as_json }
      end
    end
  end
end
