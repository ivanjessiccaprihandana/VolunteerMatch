Rails.application.routes.draw do
  # Health check for the load balancer / container platform.
  get "up" => "rails/health#show", as: :rails_health_check

  root "pages#home"
  get "/search", to: "pages#search", as: :search
  get "/privacy", to: "pages#privacy", as: :privacy
  get "/terms", to: "pages#terms", as: :terms
  get "/photo-credits", to: "pages#photo_credits", as: :photo_credits

  resources :users, only: %i[new create]

  get "/login", to: "sessions#new", as: :login
  post "/login", to: "sessions#create"
  delete "/logout", to: "sessions#destroy", as: :logout

  # Email confirmation (link from the email) and resending it.
  get "/confirm-email", to: "email_confirmations#show", as: :email_confirmation
  get "/confirm-email/resend", to: "email_confirmations#new", as: :new_email_confirmation
  post "/confirm-email/resend", to: "email_confirmations#create"

  # Forgotten password.
  resource :password_reset, only: %i[new create edit update], path: "forgot-password"

  get "/dashboard", to: "dashboard#show", as: :dashboard
  resource :profile, only: %i[show edit update]
  resource :account, only: %i[edit destroy]

  resources :volunteer_events do
    resources :event_registrations, only: :create do
      member do
        patch :accept
        patch :reject
        patch :cancel
        patch :attendance
      end
    end
  end

  namespace :admin do
    root "organizations#index"
    resources :organizations, only: %i[index update]
    resources :registrations, only: :index, path: "sign-ups"
  end
end
