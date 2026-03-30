class OrderItem < ApplicationRecord
  belongs_to :order
  belongs_to :product

  validates :quantity, numericality: { greater_than: 0 }

  def total_price
    unit_price * quantity
  end

  def total_deposit
    deposit * quantity
  end

  def duration_label
    { "day" => "Journée", "week" => "Semaine", "month" => "Mois" }[duration] || duration
  end
end
