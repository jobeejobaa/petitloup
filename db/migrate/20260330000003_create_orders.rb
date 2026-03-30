class CreateOrders < ActiveRecord::Migration[8.1]
  def change
    create_table :orders do |t|
      t.references :user, null: false, foreign_key: true
      t.string  :status,          default: "pending"  # pending, confirmed, returned, cancelled
      t.string  :duration,        null: false          # day, week, month
      t.integer :subtotal,        default: 0           # location total en centimes
      t.integer :deposit_total,   default: 0           # cautions en centimes
      t.integer :total,           default: 0           # subtotal + deposit
      t.string  :stripe_session_id
      t.string  :stripe_payment_intent_id
      t.string  :stripe_payment_status                # unpaid, paid, refunded

      t.timestamps
    end
  end
end
