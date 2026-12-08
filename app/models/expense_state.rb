class ExpenseState < ApplicationRecord
  belongs_to :user

  DEFAULT_PAYLOAD = {
    "currency" => "NGN",
    "entries" => [],
    "budgets" => {
      "day" => nil,
      "month" => nil,
      "year" => nil
    },
    "categories" => %w[Food Transport Housing Utilities Health Work Fun Shopping Giving Other]
  }.freeze

  def as_api_json
    DEFAULT_PAYLOAD.merge(payload || {})
  end
end
