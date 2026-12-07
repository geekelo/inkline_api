module Api
  module V1
    class HabitsController < ApplicationController
      def show
        state = current_user.habit_state || current_user.create_habit_state!(payload: HabitState::DEFAULT_PAYLOAD)
        render json: { habits: state.as_api_json }
      end

      def update
        state = current_user.habit_state || current_user.build_habit_state
        incoming = params.require(:habits).permit!.to_h
        # Never persist API keys from clients into shared backend by default unless explicitly allowed.
        incoming = incoming.except("aiKey") unless ActiveModel::Type::Boolean.new.cast(ENV["ALLOW_AI_KEY_SYNC"])
        state.payload = HabitState::DEFAULT_PAYLOAD.merge(incoming)
        state.save!
        render json: { habits: state.as_api_json }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end
