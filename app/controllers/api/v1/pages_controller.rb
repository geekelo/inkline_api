module Api
  module V1
    class PagesController < ApplicationController
      def index
        pages = current_user.pages.order(client_updated_at: :desc, updated_at: :desc)
        render json: { pages: pages.map(&:as_api_json) }
      end

      def sync
        incoming = Array(params.require(:pages))
        keep_ids = incoming.map { |page| page[:id] || page["id"] }.compact

        ActiveRecord::Base.transaction do
          incoming.each do |page|
            data = page.respond_to?(:to_unsafe_h) ? page.to_unsafe_h : page.to_h
            Page.upsert_from_client!(current_user, data)
          end
          current_user.pages.where.not(client_id: keep_ids).find_each(&:destroy!)
        end

        pages = current_user.pages.order(client_updated_at: :desc, updated_at: :desc)
        render json: { pages: pages.map(&:as_api_json) }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
      end
    end
  end
end
