module Api
  module V1
    class BootstrapController < ApplicationController
      def show
        pages = current_user.pages.order(client_updated_at: :desc, updated_at: :desc)
        habits = current_user.habit_state || current_user.create_habit_state!(payload: HabitState::DEFAULT_PAYLOAD)
        library = current_user.library_state || current_user.create_library_state!(payload: LibraryState::DEFAULT_PAYLOAD)
        expenses = current_user.expense_state || current_user.create_expense_state!(payload: ExpenseState::DEFAULT_PAYLOAD)
        prayers = current_user.prayer_state || current_user.create_prayer_state!(payload: PrayerState::DEFAULT_PAYLOAD)

        render json: {
          user: current_user.as_api_json,
          pages: pages.map(&:as_api_json),
          habits: habits.as_api_json,
          library: library.as_api_json,
          expenses: expenses.as_api_json,
          prayers: prayers.as_api_json
        }
      end
    end
  end
end
