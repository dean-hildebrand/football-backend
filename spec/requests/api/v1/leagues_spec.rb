require "rails_helper"

RSpec.describe "Api::V1::Leagues", type: :request do
  describe "GET /api/v1/leagues" do
    let!(:premier) { create(:league, name: "Premier League", code: "PL") }
    let!(:la_liga) { create(:league, name: "La Liga", code: "PD") }

    it "returns 200 with a { data: [...] } envelope, alphabetised by name" do
      get "/api/v1/leagues"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body.keys).to contain_exactly("data")

      names = body["data"].map { |l| l["name"] }
      expect(names).to eq(["La Liga", "Premier League"])

      expect(body["data"].first).to include(
        "id", "name", "code", "country", "emblem_url", "updated_at"
      )
    end
  end

  describe "GET /api/v1/leagues/:id" do
    let(:league) { create(:league, name: "Premier League", code: "PL") }

    it "returns 200 with the serialised league under data" do
      get "/api/v1/leagues/#{league.id}"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["data"]).to include(
        "id" => league.id,
        "name" => "Premier League",
        "code" => "PL"
      )
    end

    it "returns 404 with a JSON error body when the league is missing" do
      get "/api/v1/leagues/999999"

      expect(response).to have_http_status(:not_found)
      expect(response.content_type).to start_with("application/json")

      body = response.parsed_body
      expect(body).to have_key("error")
      expect(body["error"]).to match(/Couldn't find League/)
    end
  end
end
