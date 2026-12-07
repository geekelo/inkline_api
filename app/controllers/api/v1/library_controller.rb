module Api
  module V1
    class LibraryController < ApplicationController
      def show
        state = current_user.library_state || current_user.create_library_state!(payload: LibraryState::DEFAULT_PAYLOAD)
        render json: { library: state.as_api_json }
      end

      def update
        state = current_user.library_state || current_user.build_library_state
        incoming = params.require(:library).permit!.to_h
        state.payload = LibraryState::DEFAULT_PAYLOAD.merge(incoming)
        state.save!
        render json: { library: state.as_api_json }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end
