require "rails_helper"

RSpec.describe Sync::Teams do
  let(:payload) { load_api_fixture("teams.json") }
  let(:client)  { instance_double(FootballDataClient, teams: payload) }
  let!(:league) { create(:league, code: "PL", external_id: 2021) }

  subject(:service) { described_class.new(client: client) }

  it "upserts every team in the payload under the matching league" do
    expect { service.call("PL") }.to change { league.teams.count }.from(0).to(3)

    arsenal = league.teams.find_by(external_id: 57)
    expect(arsenal).to have_attributes(
      name: "Arsenal FC",
      short_name: "Arsenal",
      tla: "ARS",
      crest_url: "https://crests.football-data.org/57.png",
      venue: "Emirates Stadium",
      founded: 1886
    )
    expect(arsenal.last_synced_at).to be_present
  end

  it "returns the team count" do
    expect(service.call("PL")).to eq(3)
  end

  it "is idempotent — re-running does not duplicate rows and updates changed fields" do
    service.call("PL")

    payload["teams"].first["venue"] = "New Emirates"

    expect { service.call("PL") }.not_to change { Team.count }
    expect(Team.find_by(external_id: 57).venue).to eq("New Emirates")
  end

  it "raises if the league does not exist locally" do
    expect { service.call("ZZ") }.to raise_error(ActiveRecord::RecordNotFound)
  end
end
