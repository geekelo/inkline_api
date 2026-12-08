class PrayerState < ApplicationRecord
  belongs_to :user

  DEFAULT_PAYLOAD = {
    "prayers" => []
  }.freeze

  STATUSES = %w[idle praying done].freeze

  def as_api_json
    self.class.normalize_payload(payload)
  end

  def self.normalize_payload(raw)
    data = (raw.is_a?(Hash) ? raw : {}).deep_stringify_keys
    prayers = Array(data["prayers"]).map { |item| normalize_prayer(item) }.compact
    {
      "prayers" => sort_praying_first(prayers)
    }
  end

  def self.normalize_prayer(prayer)
    return nil unless prayer.is_a?(Hash)

    item = prayer.deep_stringify_keys
    status = STATUSES.include?(item["status"].to_s) ? item["status"].to_s : "idle"
    times = if item.key?("timesPrayed")
              item["timesPrayed"]
            else
              item["times_prayed"]
            end

    {
      "id" => item["id"].presence || SecureRandom.uuid,
      "title" => item["title"].to_s.strip.presence || "Untitled prayer",
      "status" => status,
      "timesPrayed" => [times.to_i, 0].max,
      "pageId" => item["pageId"].presence || item["page_id"],
      "padId" => item["padId"].presence || item["pad_id"],
      "createdAt" => item["createdAt"].presence || item["created_at"] || Time.current.iso8601(3),
      "updatedAt" => item["updatedAt"].presence || item["updated_at"] || Time.current.iso8601(3)
    }
  end

  def self.sort_praying_first(prayers)
    praying, rest = prayers.partition { |prayer| prayer["status"] == "praying" }
    praying + rest
  end
end
