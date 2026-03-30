class CartItem < ApplicationRecord
  belongs_to :user
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }
  validates :duration, inclusion: { in: %w[day week month] }

  def unit_price
    product.price_for(duration)
  end

  def subtotal
    unit_price * quantity
  end

  def deposit_total
    product.deposit * quantity
  end

  def duration_label
    { "day" => "Journée", "week" => "Semaine", "month" => "Mois" }[duration] || duration
  end
end
