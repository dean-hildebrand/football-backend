class Season < ApplicationRecord
  belongs_to :league
  has_many :standings, dependent: :destroy

  validates :year, presence: true,
            uniqueness: { scope: :league_id }
end
