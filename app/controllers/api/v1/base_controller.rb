module Api
  module V1
    class BaseController < ApplicationController
      before_action :authenticate!

      private

      def authenticate!
        header = request.headers["Authorization"]
        token = header&.split(" ")&.last
        raise JWT::DecodeError, "Missing token" if token.blank?

        decoded = JsonWebToken.decode(token)
        @current_owner = Owner.find(decoded[:owner_id])
      rescue JWT::DecodeError => e
        render json: { error: e.message }, status: :unauthorized
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Unauthorized" }, status: :unauthorized
      end
    end
  end
end
