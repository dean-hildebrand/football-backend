FactoryBot.define do
  factory :league do
    sequence(:external_id) { |n| 2000 + n }
    sequence(:code) { |n| "L#{n}" }
    name { "Premier League" }
    country { "England" }
    emblem_url { "https://crests.football-data.org/PL.png" }
    last_synced_at { Time.current }
  end
end
