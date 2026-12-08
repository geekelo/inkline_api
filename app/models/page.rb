class Page < ApplicationRecord
  belongs_to :user

  validates :client_id, presence: true, uniqueness: { scope: :user_id }
  validates :title, presence: true

  def as_api_json
    flags = meta.is_a?(Hash) ? meta : {}
    json = {
      id: client_id,
      title: title,
      todoDescription: todo_description,
      pads: pads || [],
      todos: todos || [],
      createdAt: (client_created_at || created_at)&.iso8601(3),
      updatedAt: (client_updated_at || updated_at)&.iso8601(3)
    }
    json[:libraryPage] = true if truthy?(flags["libraryPage"] || flags[:libraryPage])
    json[:prayersPage] = true if truthy?(flags["prayersPage"] || flags[:prayersPage])
    json
  end

  def self.upsert_from_client!(user, payload)
    page = user.pages.find_or_initialize_by(client_id: payload["id"].presence || payload[:id])
    page.title = payload["title"].presence || payload[:title].presence || "Untitled"
    page.todo_description = payload["todoDescription"] || payload["todo_description"] || payload[:todoDescription] || ""
    page.pads = payload["pads"] || payload[:pads] || []
    page.todos = payload["todos"] || payload[:todos] || []
    page.meta = extract_meta(payload)
    page.client_created_at = parse_time(payload["createdAt"] || payload[:createdAt]) || page.client_created_at || Time.current
    page.client_updated_at = parse_time(payload["updatedAt"] || payload[:updatedAt]) || Time.current
    page.save!
    page
  end

  def self.upsert_pad_from_client!(user, page_client_id, pad_payload)
    page = user.pages.find_by!(client_id: page_client_id)
    pad = stringify_keys(pad_payload)
    pad_id = pad["id"].presence
    raise ArgumentError, "pad id is required" if pad_id.blank?

    pads = Array(page.pads).map { |item| stringify_keys(item) }
    index = pads.find_index { |item| item["id"].to_s == pad_id.to_s }
    if index
      pads[index] = pads[index].merge(pad)
    else
      pads << pad
    end

    page.pads = pads
    page.client_updated_at = Time.current
    page.save!
    page
  end

  def self.extract_meta(payload)
    meta = {}
    meta["libraryPage"] = true if truthy?(payload["libraryPage"] || payload[:libraryPage])
    meta["prayersPage"] = true if truthy?(payload["prayersPage"] || payload[:prayersPage])
    meta
  end

  def self.truthy?(value)
    ActiveModel::Type::Boolean.new.cast(value)
  end

  def self.parse_time(value)
    return if value.blank?

    Time.iso8601(value.to_s)
  rescue ArgumentError
    nil
  end

  def self.stringify_keys(value)
    return {} unless value.is_a?(Hash)

    value.respond_to?(:deep_stringify_keys) ? value.deep_stringify_keys : value.transform_keys(&:to_s)
  end

  private

  def truthy?(value)
    self.class.truthy?(value)
  end
end
