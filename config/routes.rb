Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html
  #  post "/signup", to: "auth#signup"
  #   post "/login", to: "auth#login"

  resources :authentication do
      collection do
        post :signup
        post :login
      end
  end

   namespace :api do
    namespace :v1 do
      resources :category, only: [ :index, :show, :create ] do
        resources :sub_category, only: [ :create, :update, :show, :destory ]
      end
    end
  end

  namespace :api do
    namespace :v2 do
      resources :product, only: [ :index, :show, :create, :update ]
    end
  end

  namespace :api do
    namespace :v3 do
      resources :cart do
        collection do
          get :getCart
        end
      end
    end
  end

  namespace :api do
    namespace :v4 do
        resources :cart_items
    end
  end

  namespace :api do
    namespace :v4 do
        resources :order do
          collection do
            post :buy_now
          end
        end
    end
  end
  # Example protected routes
  get "/admin-only", to: "admin#index"
  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  # Defines the root path route ("/")
  # root "posts#index"
end
