class HabitState < ApplicationRecord
  belongs_to :user

  DEFAULT_PAYLOAD = {
    "bible" => nil,
    "books" => [],
    "checkIns" => {},
    "productivityGoal" => 3,
    "aiKey" => "",
    "coachNotes" => []
  }.freeze

  def as_api_json
    DEFAULT_PAYLOAD.merge(payload || {})
  end
end
