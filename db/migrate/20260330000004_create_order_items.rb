class CreateOrderItems < ActiveRecord::Migration[8.1]
  def change
    create_table :order_items do |t|
      t.references :order,   null: false, foreign_key: true
      t.references :product, null: false, foreign_key: true
      t.integer :quantity,   null: false, default: 1
      t.integer :unit_price, null: false, default: 0  # prix unitaire en euros (selon durée)
      t.integer :deposit,    null: false, default: 0  # caution unitaire
      t.string  :duration,   null: false               # day, week, month

      t.timestamps
    end
  end
end
