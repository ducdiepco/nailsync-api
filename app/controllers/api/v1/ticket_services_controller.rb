module Api
  module V1
    class TicketServicesController < BaseController
      before_action :set_ticket
      before_action :set_ticket_service, only: %i[destroy update_technician]

      def create
        catalog = CatalogService.find_by(id: params[:catalog_service_id])
        unless catalog
          return render json: { error: "Catalog service not found" }, status: :not_found
        end

        ts = @ticket.ticket_services.build(
          catalog_service_id: catalog.id,
          service_name: catalog.name,
          price: catalog.price,
          duration_minutes: catalog.duration_minutes
        )
        if ts.save
          render json: TicketServiceSerializer.new(ts).as_json, status: :created
        else
          render json: { errors: ts.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def destroy
        @ticket_service.destroy
        head :no_content
      end

      def update_technician
        technician_id = params[:technician_id]

        if technician_id.present?
          technician = Technician.find_by(id: technician_id)
          unless technician
            return render json: { error: "Technician not found" }, status: :not_found
          end
          @ticket_service.update!(technician_id: technician.id, technician_name: technician.name)
        else
          @ticket_service.update!(technician_id: nil, technician_name: nil)
        end

        render json: TicketServiceSerializer.new(@ticket_service).as_json
      end

      private

      def set_ticket
        @ticket = Ticket.find(params[:ticket_id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Ticket not found" }, status: :not_found
      end

      def set_ticket_service
        @ticket_service = @ticket.ticket_services.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Service not found" }, status: :not_found
      end
    end
  end
end
