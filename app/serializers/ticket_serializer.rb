class TicketSerializer
  def initialize(ticket)
    @ticket = ticket
  end

  def as_json(*)
    {
      id: @ticket.id,
      customer_name: @ticket.customer_name,
      customer_id: @ticket.customer_id,
      status: @ticket.status,
      tip: @ticket.tip.to_f,
      subtotal: @ticket.subtotal,
      tax: @ticket.tax,
      total: @ticket.total,
      created_at: @ticket.created_at,
      services: @ticket.ticket_services.map { |ts| TicketServiceSerializer.new(ts).as_json }
    }
  end
end
