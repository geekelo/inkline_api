module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: %i[signup signin]

      def signup
        user = User.new(signup_params)
        if user.save
          ensure_defaults!(user)
          render json: auth_payload(user), status: :created
        else
          render json: { error: user.errors.full_messages.to_sentence }, status: :unprocessable_entity
        end
      end

      def signin
        user = User.find_by(email: params.require(:email).to_s.strip.downcase)
        if user&.authenticate(params.require(:password))
          ensure_defaults!(user)
          render json: auth_payload(user)
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end

      def me
        render json: { user: current_user.as_api_json }
      end

      private

      def signup_params
        params.permit(:name, :email, :password, :password_confirmation)
      end

      def ensure_defaults!(user)
        user.create_habit_state!(payload: HabitState::DEFAULT_PAYLOAD) unless user.habit_state
        user.create_library_state!(payload: LibraryState::DEFAULT_PAYLOAD) unless user.library_state
      end

      def auth_payload(user)
        {
          token: JwtService.encode(user),
          user: user.as_api_json
        }
      end
    end
  end
end
