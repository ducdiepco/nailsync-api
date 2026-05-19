class Ticket < ApplicationRecord
  TAX_RATE = 0.085

  STATUSES = %w[WAITING ASSIGNED IN_PROGRESS READY_FOR_PAYMENT PAID CANCELLED].freeze
  COMBINABLE_STATUSES = %w[WAITING ASSIGNED IN_PROGRESS READY_FOR_PAYMENT].freeze

  belongs_to :customer, optional: true
  has_many :ticket_services, dependent: :destroy

  validates :customer_name, presence: true
  validates :status, inclusion: { in: STATUSES }
  validates :tip, numericality: { greater_than_or_equal_to: 0 }

  def subtotal
    ticket_services.sum(&:price).to_f
  end

  def tax
    (subtotal * TAX_RATE).round(2)
  end

  def total
    (subtotal + tax + tip.to_f).round(2)
  end
end
