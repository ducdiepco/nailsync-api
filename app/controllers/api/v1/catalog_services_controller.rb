module Api
  module V1
    class CatalogServicesController < BaseController
      def index
        services = CatalogService.order(:category, :name)
        render json: services.map { |s| CatalogServiceSerializer.new(s).as_json }
      end
    end
  end
end
