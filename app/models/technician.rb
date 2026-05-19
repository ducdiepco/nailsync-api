class Technician < ApplicationRecord
  has_many :ticket_services

  validates :name, presence: true
end
