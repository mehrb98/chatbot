Rails.application.routes.draw do
  get "health", to: "health#show"
  get "metrics", to: "api/v1/metrics#show"

  namespace :api do
    namespace :v1 do
      post "auth/register", to: "auth#register"
      post "auth/login", to: "auth#login"
      post "auth/refresh", to: "auth#refresh"
      post "auth/logout", to: "auth#logout"
      get "me", to: "me#show"

      resources :conversations, only: %i[index show create] do
        resources :messages, only: %i[create] do
          collection do
            get :stream
          end
        end
      end

      resources :orders, only: %i[show create]

      namespace :internal do
        namespace :ai do
          post "tool_calls", to: "tool_calls#create"
        end
      end
    end
  end

  if Rails.env.development?
    require "sidekiq/web"
    mount Sidekiq::Web => "/sidekiq"
  end

  mount Rswag::Ui::Engine => "/api-docs"
  mount Rswag::Api::Engine => "/api-docs"
end
