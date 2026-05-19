module Api
  module V1
    class AuthController < ApplicationController
      def login
        owner = Owner.find_by(email: params[:email])
        if owner&.authenticate(params[:password])
          token = JsonWebToken.encode(owner_id: owner.id)
          render json: { token: token }
        else
          render json: { error: "Invalid email or password" }, status: :unauthorized
        end
      end
    end
  end
end
