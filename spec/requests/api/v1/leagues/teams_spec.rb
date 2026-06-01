require "rails_helper"

RSpec.describe "Api::V1::Leagues::Teams", type: :request do
  describe "GET /api/v1/leagues/:league_id/teams" do
    let(:league) { create(:league) }

    before do
      # 30 teams so pagination kicks in at the default per_page of 25.
      30.times { |i| create(:team, league: league, name: format("Team %02d", i)) }
    end

    it "returns 200, paginates with sensible defaults, and includes a meta block" do
      get "/api/v1/leagues/#{league.id}/teams"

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
    end

    it "honours page and per_page query params" do
      get "/api/v1/leagues/#{league.id}/teams", params: { page: 2, per_page: 10 }

      body = response.parsed_body
      expect(body["data"].size).to eq(10)
      expect(body["meta"]).to include(
        "page" => 2,
        "per_page" => 10,
        "total_count" => 30,
        "total_pages" => 3
      )
    end

    it "returns 404 with a JSON error body when the league is missing" do
      get "/api/v1/leagues/999999/teams"

      expect(response).to have_http_status(:not_found)
      expect(response.parsed_body["error"]).to match(/Couldn't find League/)
    end
  end
end
