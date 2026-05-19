Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/login", to: "auth#login"

      resources :tickets, only: %i[index show create] do
        member do
          patch :status,   action: :update_status
          post  :checkout
          post  :combine
        end
        resources :services, controller: "ticket_services", only: %i[create destroy] do
          member do
            patch :technician, action: :update_technician
          end
        end
      end

      resources :customers, only: %i[index show create update]

      resources :catalog_services, only: [:index]

      resources :technicians, only: [:index] do
        member do
          patch :availability, action: :update_availability
        end
      end
    end
  end
end
