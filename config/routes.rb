Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"

  devise_for :users, 
  skip: :all, # Don't create any default routes
  controllers: {
    sessions: 'api/v1/auth/sessions',
    registrations: 'api/v1/auth/registrations'
  }

  # 2. DEFINE YOUR API ROUTES
  namespace :api do
    namespace :v1 do
      
      resources :entries, only: [:create, :index]
      resources :users, only: [:show], param: :uuid
      
      # 3. USE DEVISE_SCOPE TO ATTACH ROUTES
      # This block will now find the global ':user' mapping
      # created by devise_for above.
      devise_scope :user do
        namespace :auth do
          # These routes now correctly map to the controllers defined in devise_for
          post 'signup', to: 'registrations#create'
          post 'login', to: 'sessions#create'
          delete 'logout', to: 'sessions#destroy'
        end
      end
      
      # Outside devise_scope 
      namespace :auth do
        get 'current_user', to: 'current_users#show'
      end
    end
  end
end
