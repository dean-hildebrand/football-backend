FactoryBot.define do
  factory :player do
    team
    sequence(:external_id) { |n| 9000 + n }
    sequence(:name) { |n| "Player #{n}" }
    position { "Midfield" }
    date_of_birth { Date.new(2000, 1, 1) }
    nationality { "England" }
  end
end
