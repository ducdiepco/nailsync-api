class TicketService < ApplicationRecord
  belongs_to :ticket
  belongs_to :catalog_service, optional: true
  belongs_to :technician, optional: true

  validates :service_name, :price, :duration_minutes, presence: true
end
