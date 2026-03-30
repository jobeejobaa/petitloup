module Admin
  class ProductsController < BaseController
    def index
      @products = Product.order(:category, :name)
    end

    def new
      @product = Product.new
    end

    def create
      @product = Product.new(product_params)
      if @product.save
        redirect_to admin_products_path, notice: "Produit créé avec succès !"
      else
        render :new, status: :unprocessable_entity
      end
    end

    def edit
      @product = Product.find(params[:id])
    end

    def update
      @product = Product.find(params[:id])
      if @product.update(product_params)
        redirect_to admin_products_path, notice: "Produit mis à jour !"
      else
        render :edit, status: :unprocessable_entity
      end
    end

    def destroy
      @product = Product.find(params[:id])
      @product.destroy
      redirect_to admin_products_path, notice: "Produit supprimé."
    end

    private

    def product_params
      params.require(:product).permit(
        :name, :description, :category, :age_range,
        :deposit, :price_day, :price_week, :price_month,
        :badge, :image_emoji, :pattern, :available, :stock
      )
    end
  end
end
