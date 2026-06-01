require "rails_helper"

RSpec.describe Sync::Players do
  let(:payload) { load_api_fixture("team.json") }
  let(:client)  { instance_double(FootballDataClient, team: payload) }
  let!(:team)   { create(:team, external_id: 57) }

  subject(:service) { described_class.new(client: client) }

  it "upserts every player in the squad onto the team" do
    expect { service.call(team) }.to change { team.players.count }.from(0).to(3)

    saka = team.players.find_by(external_id: 3262)
    expect(saka).to have_attributes(
      name: "Bukayo Saka",
      position: "Offence",
      nationality: "England",
      date_of_birth: Date.new(2001, 9, 5)
    )
  end

  it "stamps the team's last_synced_at" do
    freeze_time = Time.zone.local(2026, 6, 1, 12, 0, 0)
    travel_to(freeze_time) do
      service.call(team)
      expect(team.reload.last_synced_at).to be_within(1.second).of(freeze_time)
    end
  end

  it "returns the number of squad rows written" do
    expect(service.call(team)).to eq(3)
  end

  it "is idempotent — re-running does not duplicate squad rows" do
    service.call(team)

    expect { service.call(team) }.not_to change { Player.count }
  end

  it "handles an empty squad without writing rows" do
    payload["squad"] = []

    expect { service.call(team) }.not_to change { Player.count }
    expect(service.call(team)).to eq(0)
  end
end
