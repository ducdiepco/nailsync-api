class TechnicianSerializer
  def initialize(technician)
    @technician = technician
  end

  def as_json(*)
    {
      id: @technician.id,
      name: @technician.name,
      is_available: @technician.is_available
    }
  end
end
