class League < ApplicationRecord
  has_many :seasons, dependent: :destroy
  has_many :teams, dependent: :destroy

  validates :external_id, presence: true, uniqueness: true
  validates :name, :code, presence: true
  validates :code, uniqueness: true
end
