require "rails_helper"

RSpec.describe "Api::V1::Teams", type: :request do
  describe "GET /api/v1/teams/:id" do
    let(:team) { create(:team, name: "Arsenal FC", tla: "ARS") }

    it "returns 200 with the serialised team under data" do
      get "/api/v1/teams/#{team.id}"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.keys).to contain_exactly("data")
      expect(body["data"]).to include(
        "id" => team.id,
        "name" => "Arsenal FC",
        "tla" => "ARS",
        "league_id" => team.league_id
      )
    end

    it "returns 404 with a JSON error body when the team is missing" do
      get "/api/v1/teams/999999"

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["error"]).to match(/Couldn't find Team/)
    end
  end
end
