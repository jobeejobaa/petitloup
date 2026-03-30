class Product < ApplicationRecord
  has_many :cart_items, dependent: :destroy
  has_many :order_items, dependent: :destroy

  CATEGORIES = %w[lits chaises tapis jeux-bois plage plein-air].freeze

  CATEGORY_LABELS = {
    "lits"       => "Lits parapluie",
    "chaises"    => "Chaises hautes",
    "tapis"      => "Tapis",
    "jeux-bois"  => "Jeux en bois",
    "plage"      => "Jeux de plage",
    "plein-air"  => "Plein air"
  }.freeze

  CATEGORY_ICONS = {
    "lits"       => "🛏️",
    "chaises"    => "🪑",
    "tapis"      => "🧸",
    "jeux-bois"  => "🚂",
    "plage"      => "🏖️",
    "plein-air"  => "🌳"
  }.freeze

  CATEGORY_COLORS = {
    "lits"       => "#4ECDC4",
    "chaises"    => "#FF6B9D",
    "tapis"      => "#95E1D3",
    "jeux-bois"  => "#FFA07A",
    "plage"      => "#FFD93D",
    "plein-air"  => "#C7CEEA"
  }.freeze

  validates :name, presence: true
  validates :category, inclusion: { in: CATEGORIES }

  scope :available, -> { where(available: true) }
  scope :by_category, ->(cat) { where(category: cat) if cat.present? && cat != "all" }

  def price_for(duration)
    case duration.to_s
    when "day"   then price_day
    when "week"  then price_week
    when "month" then price_month
    else price_day
    end
  end

  def category_label
    CATEGORY_LABELS[category] || category
  end

  def category_icon
    CATEGORY_ICONS[category] || "📦"
  end

  def category_color
    CATEGORY_COLORS[category] || "#4ECDC4"
  end
end
