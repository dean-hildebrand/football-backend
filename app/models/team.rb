class Team < ApplicationRecord
  belongs_to :league
  has_many :players,   dependent: :destroy
  has_many :standings, dependent: :destroy

  validates :external_id, presence: true, uniqueness: true
  validates :name, presence: true
end
