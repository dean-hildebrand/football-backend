class Player < ApplicationRecord
  belongs_to :team

  validates :external_id, presence: true, uniqueness: true
  validates :name, presence: true
end
