module Admin
  class OrdersController < BaseController
    def index
      @orders = Order.includes(:user, :order_items, :products).recent

      # Stats pour le dashboard
      @stat_active    = Order.where(status: "confirmed").count
      @stat_completed = Order.where(status: "returned").count
      @stat_items     = OrderItem.joins(:order).where(orders: { status: %w[pending confirmed] }).sum(:quantity)

      # Chiffre du mois
      start_of_month = Time.current.beginning_of_month
      @stat_revenue   = Order.where(status: %w[confirmed returned], created_at: start_of_month..)
                             .sum(:subtotal)
    end

    def update
      @order = Order.find(params[:id])

      if @order.update(status: params[:status])
        respond_to do |format|
          format.turbo_stream do
            render turbo_stream: turbo_stream.replace(
              "order-row-#{@order.id}",
              partial: "admin/orders/order_row",
              locals: { order: @order }
            )
          end
          format.html { redirect_to admin_orders_path, notice: "Statut mis à jour." }
        end
      else
        redirect_to admin_orders_path, alert: "Erreur lors de la mise à jour."
      end
    end
  end
end
