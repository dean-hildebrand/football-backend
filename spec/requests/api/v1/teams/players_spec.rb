require "rails_helper"

RSpec.describe "Api::V1::Teams::Players", type: :request do
  describe "GET /api/v1/teams/:team_id/players" do
    let(:team) { create(:team) }

    before do
      30.times { |i| create(:player, team: team, name: format("Player %02d", i)) }
    end

    it "returns 200 with a paginated { data, meta } envelope" do
      get "/api/v1/teams/#{team.id}/players"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.keys).to contain_exactly("data", "meta")
      expect(body["data"].size).to eq(25)
      expect(body["meta"]).to eq(
        "page" => 1,
        "per_page" => 25,
        "total_count" => 30,
        "total_pages" => 2
      )
      expect(body["data"].first).to include(
        "id", "name", "position", "nationality", "age", "team_id"
      )
    end

    it "honours page and per_page query params" do
      get "/api/v1/teams/#{team.id}/players", params: { page: 3, per_page: 10 }

      body = response.parsed_body
      expect(body["data"].size).to eq(10)
      expect(body["meta"]).to include(
        "page" => 3,
        "per_page" => 10,
        "total_count" => 30,
        "total_pages" => 3
      )
    end

    it "returns 404 with a JSON error body when the team is missing" do
      get "/api/v1/teams/999999/players"

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["error"]).to match(/Couldn't find Team/)
    end
  end
end
