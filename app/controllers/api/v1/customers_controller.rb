module Api
  module V1
    class CustomersController < BaseController
      before_action :set_customer, only: %i[show update]

      def index
        customers = Customer.order(:last_name, :first_name)
        render json: customers.map { |c| CustomerSerializer.new(c).as_json }
      end

      def show
        render json: CustomerSerializer.new(@customer).as_json
      end

      def create
        customer = Customer.new(customer_params)
        if customer.save
          render json: CustomerSerializer.new(customer).as_json, status: :created
        else
          render json: { errors: customer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      def update
        if @customer.update(customer_params)
          render json: CustomerSerializer.new(@customer).as_json
        else
          render json: { errors: @customer.errors.full_messages }, status: :unprocessable_entity
        end
      end

      private

      def set_customer
        @customer = Customer.find(params[:id])
      rescue ActiveRecord::RecordNotFound
        render json: { error: "Customer not found" }, status: :not_found
      end

      def customer_params
        params.permit(:first_name, :last_name, :phone, :email, :date_of_birth)
      end
    end
  end
end
