class Player < ApplicationRecord
  belongs_to :team

  validates :external_id, presence: true, uniqueness: true
  validates :name, presence: true

  def age
    return unless date_of_birth
    ((Date.current - date_of_birth) / 365.25).floor
  end
end
