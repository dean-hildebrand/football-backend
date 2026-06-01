require "rails_helper"

RSpec.describe Sync::Leagues do
  let(:payload) { load_api_fixture("competition.json") }
  let(:client)  { instance_double(FootballDataClient, competition: payload) }

  subject(:service) { described_class.new(client: client) }

  it "creates the league and its current season from the API payload" do
    expect { service.call("PL") }
      .to change(League, :count).by(1)
      .and change(Season, :count).by(1)

    league = League.find_by(external_id: payload["id"])
    expect(league).to have_attributes(
      name: "Premier League",
      code: "PL",
      country: "England",
      emblem_url: "https://crests.football-data.org/PL.png"
    )
    expect(league.last_synced_at).to be_present

    season = league.current_season
    expect(season).to have_attributes(
      year: "2025/26",
      start_date: Date.new(2025, 8, 15),
      end_date: Date.new(2026, 5, 24),
      current: true
    )
  end

  it "is idempotent — re-running does not create duplicates" do
    service.call("PL")

    expect { service.call("PL") }
      .to change(League, :count).by(0)
      .and change(Season, :count).by(0)
  end

  it "demotes any other season still flagged current for the same league" do
    service.call("PL")
    league = League.find_by(external_id: payload["id"])
    stale  = league.seasons.create!(year: "2024/25", current: true,
                                    start_date: Date.new(2024, 8, 1),
                                    end_date: Date.new(2025, 5, 1))

    service.call("PL")

    expect(stale.reload.current).to be(false)
    expect(league.current_season.year).to eq("2025/26")
  end

  it "uses a single-year label when start/end fall in the same calendar year" do
    payload["currentSeason"]["startDate"] = "2025-03-01"
    payload["currentSeason"]["endDate"]   = "2025-11-30"

    service.call("PL")

    expect(League.find_by(external_id: payload["id"]).current_season.year).to eq("2025")
  end
end
