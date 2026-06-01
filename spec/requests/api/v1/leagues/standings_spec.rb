require "rails_helper"

RSpec.describe "Api::V1::Leagues::Standings", type: :request do
  describe "GET /api/v1/leagues/:league_id/standings" do
    let(:league) { create(:league) }
    let(:season) { create(:season, league: league, current: true) }
    let(:arsenal) { create(:team, league: league, name: "Arsenal FC") }
    let(:chelsea) { create(:team, league: league, name: "Chelsea FC") }

    it "returns standings for the current season ordered by position" do
      create(:standing, season: season, team: chelsea, position: 2, points: 27)
      create(:standing, season: season, team: arsenal, position: 1, points: 30)

      get "/api/v1/leagues/#{league.id}/standings"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.keys).to contain_exactly("data")
      expect(body["data"].map { |s| s["position"] }).to eq([1, 2])
      expect(body["data"].first).to include(
        "position" => 1,
        "points" => 30,
        "team" => include("id" => arsenal.id, "name" => "Arsenal FC")
      )
    end

    it "returns 200 with an empty list when there is no current season" do
      get "/api/v1/leagues/#{league.id}/standings"

      expect(response).to have_http_status(:ok)
      expect(response.parsed_body).to eq("data" => [])
    end

    it "returns 404 with a JSON error body when the league is missing" do
      get "/api/v1/leagues/999999/standings"

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["error"]).to match(/Couldn't find League/)
    end
  end
end
