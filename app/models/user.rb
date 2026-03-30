class User < ApplicationRecord
  # Include default devise modules. Others available are:
  # :confirmable, :lockable, :timeoutable, :trackable and :omniauthable
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :validatable,
         :trackable

  has_many :cart_items, dependent: :destroy
  has_many :orders, dependent: :destroy

  def admin?
    is_admin
  end

  def full_name
    "#{first_name} #{last_name}".strip.presence || email
  end

  def cart_count
    cart_items.sum(:quantity)
  end
end
