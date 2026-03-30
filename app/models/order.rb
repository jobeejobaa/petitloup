class Order < ApplicationRecord
  belongs_to :user
  has_many :order_items, dependent: :destroy
  has_many :products, through: :order_items

  STATUSES = %w[pending confirmed returned cancelled].freeze

  STATUS_LABELS = {
    "pending"   => "En attente",
    "confirmed" => "Confirmée",
    "returned"  => "Retournée",
    "cancelled" => "Annulée"
  }.freeze

  STATUS_COLORS = {
    "pending"   => "#FFD93D",
    "confirmed" => "#95E1D3",
    "returned"  => "#C7CEEA",
    "cancelled" => "#FF6B6B"
  }.freeze

  DURATION_LABELS = {
    "day"   => "Journée",
    "week"  => "Semaine",
    "month" => "Mois"
  }.freeze

  validates :duration, inclusion: { in: %w[day week month] }
  validates :status, inclusion: { in: STATUSES }

  scope :active,    -> { where(status: %w[pending confirmed]) }
  scope :completed, -> { where(status: "returned") }
  scope :recent,    -> { order(created_at: :desc) }

  def status_label
    STATUS_LABELS[status] || status
  end

  def status_color
    STATUS_COLORS[status] || "#ccc"
  end

  def duration_label
    DURATION_LABELS[duration] || duration
  end

  def reference
    "LOC-#{id.to_s.rjust(3, '0')}"
  end

  def paid?
    stripe_payment_status == "paid"
  end
end
