class CatalogService < ApplicationRecord
  VALID_CATEGORIES = %w[NAILS WAXING FACIAL MASSAGE].freeze

  has_many :ticket_services

  validates :name, :price, :duration_minutes, :category, presence: true
  validates :category, inclusion: { in: VALID_CATEGORIES }
  validates :price, numericality: { greater_than: 0 }
  validates :duration_minutes, numericality: { greater_than: 0 }
end
