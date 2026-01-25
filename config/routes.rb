require "sidekiq/web"

Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  # Get , POST , PUT, Delete routes
  # Route: /products
  resources :products 
 
  resources :pricing_rules, only: [:index, :create, :update, :destroy] do
    collection do
      # Route: POST /pricing_rules/apply
      post :apply 
    end
  end

  # optional monitoring UI
  mount Sidekiq::Web => "/sidekiq"
end
