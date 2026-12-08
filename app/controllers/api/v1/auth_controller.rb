module Api
  module V1
    class AuthController < ApplicationController
      skip_before_action :authenticate_user!, only: %i[signup signin forgot_password reset_password]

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

      def forgot_password
        email = params.require(:email).to_s.strip.downcase
        user = User.find_by(email: email)
        reset_url = nil

        if user
          raw_token = user.generate_password_reset_token!
          reset_url = password_reset_url(raw_token)
          begin
            PasswordResetDelivery.deliver!(user: user, reset_url: reset_url)
          rescue StandardError => error
            Rails.logger.error("[password_reset] delivery failed for user=#{user.id}: #{error.message}")
          end
        end

        payload = {
          message: "If an account exists for that email, a reset link is on its way."
        }
        if reset_url && ActiveModel::Type::Boolean.new.cast(ENV["EXPOSE_RESET_URL"])
          payload[:resetUrl] = reset_url
        end

        render json: payload
      end

      def reset_password
        token = params.require(:token).to_s
        password = params.require(:password).to_s
        user = User.find_by_valid_password_reset_token(token)

        unless user
          return render json: { error: "Reset link is invalid or expired" }, status: :unprocessable_entity
        end

        if password.length < 8
          return render json: { error: "Password must be at least 8 characters" }, status: :unprocessable_entity
        end

        if user.update(password: password)
          user.clear_password_reset!
          ensure_defaults!(user)
          render json: auth_payload(user)
        else
          render json: { error: user.errors.full_messages.to_sentence }, status: :unprocessable_entity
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
        user.create_expense_state!(payload: ExpenseState::DEFAULT_PAYLOAD) unless user.expense_state
        user.create_prayer_state!(payload: PrayerState::DEFAULT_PAYLOAD) unless user.prayer_state
      end

      def auth_payload(user)
        {
          token: JwtService.encode(user),
          user: user.as_api_json
        }
      end

      def password_reset_url(raw_token)
        base = ENV.fetch("FRONTEND_URL", "http://localhost:5180").to_s.sub(%r{/$}, "")
        "#{base}/?reset_token=#{CGI.escape(raw_token)}"
      end
    end
  end
end
