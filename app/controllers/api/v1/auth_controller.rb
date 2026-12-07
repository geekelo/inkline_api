module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: :google

      def google
        identity = GoogleAuthService.verify!(params.require(:credential))
        user = User.find_or_initialize_by(google_uid: identity[:google_uid])
        user.assign_attributes(
          email: identity[:email],
          name: identity[:name],
          avatar_url: identity[:avatar_url]
        )
        user.save!
        user.create_habit_state!(payload: HabitState::DEFAULT_PAYLOAD) unless user.habit_state

        render json: {
          token: JwtService.encode(user),
          user: user.as_api_json
        }
      rescue GoogleAuthService::Error => e
        render json: { error: e.message }, status: :unauthorized
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end

      def me
        render json: { user: current_user.as_api_json }
      end
    end
  end
end
