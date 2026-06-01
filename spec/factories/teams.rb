FactoryBot.define do
  factory :team do
    league
    sequence(:external_id) { |n| 500 + n }
    sequence(:name) { |n| "Team #{n}" }
    short_name { "Team" }
    tla { "TM1" }
    crest_url { "https://crests.football-data.org/1.png" }
    venue { "Test Stadium" }
    founded { 1900 }
    last_synced_at { Time.current }
  end
end
