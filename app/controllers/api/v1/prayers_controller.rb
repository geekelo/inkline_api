module Api
  module V1
    class PrayersController < ApplicationController
      def show
        state = current_user.prayer_state || current_user.create_prayer_state!(payload: PrayerState::DEFAULT_PAYLOAD)
        render json: { prayers: state.as_api_json }
      end

      def update
        state = current_user.prayer_state || current_user.build_prayer_state
        incoming = params.require(:prayers).permit!.to_h
        state.payload = PrayerState.normalize_payload(incoming)
        state.save!
        render json: { prayers: state.as_api_json }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end
