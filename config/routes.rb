Rails.application.routes.draw do
  namespace :api do
    namespace :v1 do
      get "status", to: "status#show"

      resources :leagues, only: [ :index, :show ] do
        resources :teams, only: [ :index ], module: :leagues
        resources :standings, only: [ :index ], module: :leagues
      end
      resources :teams, only: [ :show ] do
        resources :players, only: [ :index ], module: :teams
      end
    end
  end

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
