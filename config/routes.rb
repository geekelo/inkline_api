Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/google", to: "auth#google"
      get "auth/me", to: "auth#me"
      get "bootstrap", to: "bootstrap#show"
      get "pages", to: "pages#index"
      put "pages", to: "pages#sync"
      get "habits", to: "habits#show"
      put "habits", to: "habits#update"
    end
  end
end
