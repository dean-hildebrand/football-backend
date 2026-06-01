FactoryBot.define do
  factory :standing do
    season
    team
    position { 1 }
    played { 10 }
    won { 7 }
    draw { 2 }
    lost { 1 }
    points { 23 }
    goals_for { 20 }
    goals_against { 8 }
  end
end
