class CreateProducts < ActiveRecord::Migration[8.1]
  def change
    create_table :products do |t|
      t.string  :name,        null: false
      t.text    :description
      t.string  :category,    null: false  # lits, chaises, tapis, jeux-bois, plage, plein-air
      t.string  :age_range               # "0-1", "0-2", "0-3", "1-3", "3-6", "1-6"
      t.integer :deposit,     default: 0  # Caution en euros
      t.integer :price_day,   default: 0  # Prix à la journée
      t.integer :price_week,  default: 0  # Prix à la semaine
      t.integer :price_month, default: 0  # Prix au mois
      t.string  :badge                   # "POPULAIRE", "NOUVEAU", "TOP", nil
      t.string  :image_emoji             # emoji de l'image
      t.string  :pattern                 # bg-pattern-1 à 6
      t.boolean :available,   default: true
      t.integer :stock,       default: 1

      t.timestamps
    end
  end
end
