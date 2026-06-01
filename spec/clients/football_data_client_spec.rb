require "rails_helper"

RSpec.describe FootballDataClient do
  subject(:client) { described_class.new(token: "test-token") }

  let(:base_url) { "https://api.football-data.org/v4" }

  before do
    # Faraday's retry middleware sleeps between retries; skip those waits in specs.
    allow_any_instance_of(Faraday::Retry::Middleware).to receive(:sleep)
  end

  describe "#initialize" do
    it "raises when no token is supplied" do
      expect { described_class.new(token: nil) }
        .to raise_error(FootballDataClient::Error, /Missing FOOTBALL_DATA_TOKEN/)
    end
  end

  describe "#competition" do
    it "parses the JSON body into a hash and sends the auth token" do
      payload = load_api_fixture("competition.json")
      stub = stub_request(:get, "#{base_url}/competitions/PL")
        .with(headers: { "X-Auth-Token" => "test-token" })
        .to_return(
          status: 200,
          body: payload.to_json,
          headers: { "Content-Type" => "application/json" }
        )

      result = client.competition("PL")

      expect(stub).to have_been_requested
      expect(result).to be_a(Hash)
      expect(result["code"]).to eq("PL")
      expect(result["currentSeason"]["startDate"]).to eq("2025-08-15")
    end
  end

  describe "#teams" do
    it "returns the parsed teams payload" do
      payload = load_api_fixture("teams.json")
      stub_request(:get, "#{base_url}/competitions/PL/teams")
        .to_return(status: 200, body: payload.to_json,
                   headers: { "Content-Type" => "application/json" })

      result = client.teams("PL")

      expect(result["teams"].size).to eq(3)
      expect(result["teams"].first["tla"]).to eq("ARS")
    end
  end

  describe "#team" do
    it "returns the parsed team payload including the squad" do
      payload = load_api_fixture("team.json")
      stub_request(:get, "#{base_url}/teams/57")
        .to_return(status: 200, body: payload.to_json,
                   headers: { "Content-Type" => "application/json" })

      result = client.team(57)

      expect(result["id"]).to eq(57)
      expect(result["squad"].map { |p| p["name"] }).to include("Bukayo Saka")
    end
  end

  describe "#standings" do
    it "returns the parsed standings payload" do
      payload = load_api_fixture("standings.json")
      stub_request(:get, "#{base_url}/competitions/PL/standings")
        .to_return(status: 200, body: payload.to_json,
                   headers: { "Content-Type" => "application/json" })

      result = client.standings("PL")

      expect(result["standings"].map { |s| s["type"] }).to include("TOTAL")
    end
  end

  describe "error handling" do
    it "raises NotFoundError on 404" do
      stub_request(:get, "#{base_url}/competitions/ZZ")
        .to_return(status: 404, body: { error: "Not found" }.to_json,
                   headers: { "Content-Type" => "application/json" })

      expect { client.competition("ZZ") }
        .to raise_error(FootballDataClient::NotFoundError, /Not found/)
    end

    it "raises RateLimitError on 429 after retries are exhausted" do
      stub_request(:get, "#{base_url}/competitions/PL")
        .to_return(status: 429, body: "")

      expect { client.competition("PL") }
        .to raise_error(FootballDataClient::RateLimitError, /Rate limited/)
    end

    it "raises the base Error for other non-success statuses" do
      stub_request(:get, "#{base_url}/competitions/PL")
        .to_return(status: 500, body: "boom")

      expect { client.competition("PL") }
        .to raise_error(FootballDataClient::Error, /football-data 500/)
    end
  end
end
