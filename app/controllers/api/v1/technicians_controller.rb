module Api
  module V1
    class TechniciansController < BaseController
      before_action :set_technician, only: [:update_availability]

      def index
        render json: Technician.order(:name).map { |t| TechnicianSerializer.new(t).as_json }
      end

      def update_availability
        if @technician.update(is_available: params[:is_available])
          render json: TechnicianSerializer.new(@technician).as_json
        else
          render json: { errors: @technician.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_technician
        @technician = Technician.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Technician not found" }, status: :not_found
      end
    end
  end
end
