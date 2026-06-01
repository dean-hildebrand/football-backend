require "rails_helper"

RSpec.describe "Api::V1::Status", type: :request do
  describe "GET /api/v1/status" do
    it "returns 200 with a current_time and an empty leagues list when nothing is synced" do
      get "/api/v1/status"

      expect(response).to have_http_status(:ok)
      body = response.parsed_body
      expect(body["data"].keys).to contain_exactly("current_time", "leagues")
      expect(body["data"]["leagues"]).to eq([])
    end

    it "reports per-league sync freshness, team counts, and seconds since sync" do
      freeze_time do
        premier = create(:league, code: "PL", name: "Premier League", last_synced_at: 5.minutes.ago)
        la_liga = create(:league, code: "PD", name: "La Liga", last_synced_at: nil)
        create_list(:team, 3, league: premier)

        get "/api/v1/status"

        expect(response).to have_http_status(:ok)
        leagues = response.parsed_body["data"]["leagues"]
        expect(leagues.map { |l| l["code"] }).to eq([ "PD", "PL" ])

        pl = leagues.find { |l| l["code"] == "PL" }
        expect(pl).to include(
          "name"               => "Premier League",
          "teams_count"        => 3,
          "seconds_since_sync" => 300
        )
        expect(pl["last_synced_at"]).to eq(5.minutes.ago.iso8601)

        pd = leagues.find { |l| l["code"] == "PD" }
        expect(pd).to include(
          "teams_count"        => 0,
          "last_synced_at"     => nil,
          "seconds_since_sync" => nil
        )
      end
    end
  end
end
