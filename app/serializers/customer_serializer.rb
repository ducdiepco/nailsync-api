class CustomerSerializer
  def initialize(customer)
    @customer = customer
  end

  def as_json(*)
    {
      id: @customer.id,
      first_name: @customer.first_name,
      last_name: @customer.last_name,
      full_name: @customer.full_name,
      phone: @customer.phone,
      email: @customer.email,
      date_of_birth: @customer.date_of_birth,
      created_at: @customer.created_at
    }
  end
end
