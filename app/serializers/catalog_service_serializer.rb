class CatalogServiceSerializer
  def initialize(service)
    @service = service
  end

  def as_json(*)
    {
      id: @service.id,
      name: @service.name,
      price: @service.price.to_f,
      duration_minutes: @service.duration_minutes,
      category: @service.category
    }
  end
end
