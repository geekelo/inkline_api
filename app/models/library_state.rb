class LibraryState < ApplicationRecord
  belongs_to :user

  DEFAULT_PAYLOAD = {
    "ebooks" => []
  }.freeze

  def as_api_json
    DEFAULT_PAYLOAD.merge(payload || {})
  end
end
