module Api
  module V1
    class ExpensesController < ApplicationController
      def show
        state = current_user.expense_state || current_user.create_expense_state!(payload: ExpenseState::DEFAULT_PAYLOAD)
        render json: { expenses: state.as_api_json }
      end

      def update
        state = current_user.expense_state || current_user.build_expense_state
        incoming = params.require(:expenses).permit!.to_h
        state.payload = ExpenseState::DEFAULT_PAYLOAD.merge(incoming)
        state.save!
        render json: { expenses: state.as_api_json }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      end
    end
  end
end
