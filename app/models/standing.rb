class Standing < ApplicationRecord
  belongs_to :season
  belongs_to :team

  validates :team_id, uniqueness: { scope: :season_id }

  scope :ordered, -> { order(:position) }
end
