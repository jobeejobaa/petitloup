Rails.application.routes.draw do
  get "manifest"       => "rails/pwa#manifest",       as: :pwa_manifest
  get "service-worker" => "rails/pwa#service_worker", as: :pwa_service_worker

  devise_for :users

  root "products#index"

  resources :products, only: [:index, :show]

  resources :cart_items, only: [:create, :destroy]

  resources :orders, only: [:index, :show, :create] do
    collection do
      get :success
      get :cancel
    end
  end

  post "payments/webhook", to: "payments#webhook", as: :stripe_webhook

  namespace :admin do
    resources :orders,   only: [:index, :update]
    resources :products
  end

  get "up" => "rails/health#show", as: :rails_health_check
end
