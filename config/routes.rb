Rails.application.routes.draw do
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      post "auth/signup", to: "auth#signup"
      post "auth/signin", to: "auth#signin"
      post "auth/forgot_password", to: "auth#forgot_password"
      post "auth/reset_password", to: "auth#reset_password"
      get "auth/me", to: "auth#me"
      get "bootstrap", to: "bootstrap#show"
      get "pages", to: "pages#index"
      put "pages", to: "pages#sync"
      get "habits", to: "habits#show"
      put "habits", to: "habits#update"
      get "library", to: "library#show"
      put "library", to: "library#update"
      get "expenses", to: "expenses#show"
      put "expenses", to: "expenses#update"
      get "prayers", to: "prayers#show"
      put "prayers", to: "prayers#update"
    end
  end
end
