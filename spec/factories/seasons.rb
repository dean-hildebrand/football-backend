FactoryBot.define do
  factory :season do
    league
    year { "2025/26" }
    start_date { Date.new(2025, 8, 15) }
    end_date { Date.new(2026, 5, 24) }
    current { true }
  end
end
