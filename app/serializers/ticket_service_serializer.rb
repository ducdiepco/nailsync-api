class TicketServiceSerializer
  def initialize(ticket_service)
    @ts = ticket_service
  end

  def as_json(*)
    {
      id: @ts.id,
      service_name: @ts.service_name,
      catalog_service_id: @ts.catalog_service_id,
      technician_id: @ts.technician_id,
      technician_name: @ts.technician_name,
      price: @ts.price.to_f,
      duration_minutes: @ts.duration_minutes
    }
  end
end
