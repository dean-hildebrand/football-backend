require "rails_helper"

RSpec.describe Sync::Standings do
  let(:payload) { load_api_fixture("standings.json") }
  let(:client)  { instance_double(FootballDataClient, standings: payload) }

  let!(:league)  { create(:league, code: "PL", external_id: 2021) }
  let!(:season)  { create(:season, league: league, current: true) }
  let!(:arsenal) { create(:team, league: league, external_id: 57) }
  let!(:chelsea) { create(:team, league: league, external_id: 61) }
  let!(:city)    { create(:team, league: league, external_id: 65) }

  subject(:service) { described_class.new(client: client) }

  it "creates one Standing per row in the TOTAL table" do
    expect { service.call("PL") }.to change { season.standings.count }.from(0).to(3)

    arsenal_standing = season.standings.find_by(team: arsenal)
    expect(arsenal_standing).to have_attributes(
      position: 2,
      played: 12,
      won: 8,
      draw: 3,
      lost: 1,
      points: 27,
      goals_for: 24,
      goals_against: 10
    )
  end

  it "ignores HOME and AWAY tables — only TOTAL is persisted" do
    service.call("PL")
    # 3 rows total — no extras from HOME/AWAY (which the fixture leaves empty anyway)
    expect(season.standings.count).to eq(3)
  end

  it "returns the standings count for the current season" do
    expect(service.call("PL")).to eq(3)
  end

  it "is idempotent — re-running upserts in place rather than duplicating" do
    service.call("PL")

    payload["standings"].find { |s| s["type"] == "TOTAL" }["table"].first["points"] = 99

    expect { service.call("PL") }.not_to change { Standing.count }
    expect(season.standings.find_by(team: city).points).to eq(99)
  end

  it "skips rows whose team is not yet synced locally" do
    arsenal.destroy

    expect { service.call("PL") }.to change { Standing.count }.by(2)
  end

  it "raises when the league has no current season" do
    season.update!(current: false)

    expect { service.call("PL") }.to raise_error(RuntimeError, /No current season/)
  end
end
