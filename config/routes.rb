Rails.application.routes.draw do
  root "items#index"

  resource :lookup, only: :show
  resources :items, only: %i[ new create destroy ]

  # Returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check
end
