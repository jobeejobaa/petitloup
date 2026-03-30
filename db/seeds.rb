# This file should ensure the existence of records required to run the application in every environment (production,
# development, test). The code here should be idempotent so that it can be executed at any point in every environment.
# The data can then be loaded with the bin/rails db:seed command (or created alongside the database with db:setup).
#
Product.destroy_all

products = [
  {
    name: "Lit parapluie Confort",
    category: "lits",
    age_range: "0-3 ans",
    description: "Lit compact, matelas inclus, montage rapide.",
    price_day: 8,
    price_week: 35,
    price_month: 90,
    deposit: 50,
    badge: "Best seller"
  },
  {
    name: "Chaise haute Evolutive",
    category: "chaises",
    age_range: "6-36 mois",
    description: "Harnais 5 points, plateau amovible.",
    price_day: 6,
    price_week: 28,
    price_month: 70,
    deposit: 40
  },
  {
    name: "Tapis d'eveil",
    category: "tapis",
    age_range: "0-12 mois",
    description: "Tapis molletonne avec arches et jouets.",
    price_day: 5,
    price_week: 22,
    price_month: 55,
    deposit: 25
  },
  {
    name: "Train en bois",
    category: "jeux-bois",
    age_range: "2-5 ans",
    description: "Coffret complet, pieces aimantees.",
    price_day: 4,
    price_week: 18,
    price_month: 45,
    deposit: 20
  },
  {
    name: "Set plage enfants",
    category: "plage",
    age_range: "2-6 ans",
    description: "Seau, pelles, moules et arrosoir.",
    price_day: 3,
    price_week: 12,
    price_month: 30,
    deposit: 15
  },
  {
    name: "Porte-bebe rando",
    category: "plein-air",
    age_range: "6-36 mois",
    description: "Porte-bebe ergonomique, pare-soleil inclus.",
    price_day: 10,
    price_week: 45,
    price_month: 110,
    deposit: 70
  }
]

products.each do |attrs|
  Product.create!(attrs)
end

puts "Seeded #{Product.count} products."
