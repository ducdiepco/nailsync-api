module Api
  module V1
    class TicketsController < BaseController
      before_action :set_ticket, only: %i[show update_status checkout combine]

      def index
        tickets = Ticket.includes(:ticket_services).order(created_at: :desc)
        render json: tickets.map { |t| TicketSerializer.new(t).as_json }
      end

      def show
        render json: TicketSerializer.new(@ticket).as_json
      end

      def create
        ticket = Ticket.new(
          customer_name: params[:customer_name],
          customer_id: params[:customer_id],
          status: "WAITING"
        )
        if ticket.save
          render json: TicketSerializer.new(ticket).as_json, status: :created
        else
          render json: { errors: ticket.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update_status
        new_status = params[:status]
        unless Ticket::STATUSES.include?(new_status)
          return render json: { error: "Invalid status" }, status: :unprocessable_entity
        end

        if @ticket.update(status: new_status)
          render json: TicketSerializer.new(@ticket).as_json
        else
          render json: { errors: @ticket.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def checkout
        tip = params[:tip].to_f
        if tip < 0
          return render json: { error: "Tip cannot be negative" }, status: :unprocessable_entity
        end

        @ticket.assign_attributes(tip: tip, status: "PAID")
        if @ticket.save
          render json: TicketSerializer.new(@ticket).as_json
        else
          render json: { errors: @ticket.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def combine
        source = Ticket.find_by(id: params[:source_ticket_id])
        unless source
          return render json: { error: "Source ticket not found" }, status: :not_found
        end

        unless Ticket::COMBINABLE_STATUSES.include?(source.status) &&
               Ticket::COMBINABLE_STATUSES.include?(@ticket.status)
          return render json: { error: "Both tickets must be active to combine" }, status: :unprocessable_entity
        end

        ActiveRecord::Base.transaction do
          source.ticket_services.update_all(ticket_id: @ticket.id)
          source.update!(status: "CANCELLED")
        end

        @ticket.reload
        render json: TicketSerializer.new(@ticket).as_json
      end

      private

      def set_ticket
        @ticket = Ticket.includes(:ticket_services).find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Ticket not found" }, status: :not_found
      end
    end
  end
end
