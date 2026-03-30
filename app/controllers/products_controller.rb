class ProductsController < ApplicationController
  def index
    @products = Product.available

    # Filtrage par catégorie
    if params[:category].present? && params[:category] != "all"
      @products = @products.where(category: params[:category])
    end

    # Filtrage par tranche d'âge
    if params[:age].present? && params[:age] != "all"
      @products = @products.where(age_range: params[:age])
    end

    # Filtrage par prix maximum
    if params[:max_price].present?
      duration = params[:duration] || "day"
      price_col = { "day" => :price_day, "week" => :price_week, "month" => :price_month }[duration] || :price_day
      @products = @products.where("#{price_col} <= ?", params[:max_price].to_i)
    end

    # Tri
    case params[:sort]
    when "price-asc"
      duration = params[:duration] || "day"
      price_col = { "day" => "price_day", "week" => "price_week", "month" => "price_month" }[duration] || "price_day"
      @products = @products.order(price_col => :asc)
    when "price-desc"
      duration = params[:duration] || "day"
      price_col = { "day" => "price_day", "week" => "price_week", "month" => "price_month" }[duration] || "price_day"
      @products = @products.order(price_col => :desc)
    when "name"
      @products = @products.order(:name)
    else
      @products = @products.order(:id)
    end

    @current_duration = params[:duration] || "day"
    @current_category = params[:category] || "all"
    @current_age      = params[:age] || "all"
    @current_sort     = params[:sort] || "newest"
    @max_price        = params[:max_price]&.to_i || 200

    # Panier de l'utilisateur connecté
    @cart_items = current_user ? current_user.cart_items.includes(:product) : []
    @cart_count = @cart_items.sum(:quantity)

    respond_to do |format|
      format.html
      format.turbo_stream
    end
  end
end
