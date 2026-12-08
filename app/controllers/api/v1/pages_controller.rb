module Api
  module V1
    class PagesController < ApplicationController
      def index
        pages = current_user.pages.order(client_updated_at: :desc, updated_at: :desc)
        render json: { pages: pages.map(&:as_api_json) }
      end

      def show
        page = current_user.pages.find_by!(client_id: params[:id])
        render json: { page: page.as_api_json }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Page not found" }, status: :not_found
      end

      def show_pad
        page = current_user.pages.find_by!(client_id: params[:page_id])
        pads = Array(page.pads).map { |item| item.respond_to?(:deep_stringify_keys) ? item.deep_stringify_keys : item }
        pad = pads.find { |item| item.is_a?(Hash) && item["id"].to_s == params[:pad_id].to_s }
        raise ActiveRecord::RecordNotFound unless pad

        render json: { pageId: page.client_id, pad: pad }
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Pad not found" }, status: :not_found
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

      def upsert
        data = page_payload
        page = Page.upsert_from_client!(current_user, data)
        render json: { page: page.as_api_json }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
      end

      def upsert_pad
        page_id = params[:page_id].presence || params[:id].presence
        pad_data = pad_payload
        page = Page.upsert_pad_from_client!(current_user, page_id, pad_data)
        render json: { page: page.as_api_json, pad: pad_data }
      rescue ActionController::ParameterMissing => e
        render json: { error: e.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Page not found" }, status: :not_found
      rescue ArgumentError => e
        render json: { error: e.message }, status: :unprocessable_entity
      rescue ActiveRecord::RecordInvalid => e
        render json: { error: e.record.errors.full_messages }, status: :unprocessable_entity
      end

      private

      def page_payload
        raw = params[:page].presence || params
        data = raw.respond_to?(:to_unsafe_h) ? raw.to_unsafe_h : raw.to_h
        data = data["page"] || data[:page] || data
        id = params[:id].presence || data["id"] || data[:id]
        raise ActionController::ParameterMissing, "page" if id.blank?

        data.merge("id" => id)
      end

      def pad_payload
        raw = params.require(:pad)
        data = raw.respond_to?(:to_unsafe_h) ? raw.to_unsafe_h : raw.to_h
        id = params[:pad_id].presence || data["id"] || data[:id]
        raise ActionController::ParameterMissing, "pad" if id.blank?

        data.merge("id" => id)
      end
    end
  end
end
