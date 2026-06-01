class League < ApplicationRecord
  has_many :seasons, dependent: :destroy
  has_many :teams, dependent: :destroy

  validates :external_id, presence: true, uniqueness: true
  validates :name, :code, presence: true
  validates :code, uniqueness: true

  def current_season
    seasons.find_by(current: true)
  end
end
