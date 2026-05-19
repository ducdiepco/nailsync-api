class CreateTicketServices < ActiveRecord::Migration[8.1]
  def change
    create_table :ticket_services do |t|
      t.references :ticket,           null: false, foreign_key: { on_delete: :cascade }
      t.references :catalog_service,  null: true,  foreign_key: true
      t.string     :service_name,     null: false
      t.references :technician,       null: true,  foreign_key: true
      t.string     :technician_name
      t.decimal    :price,            null: false, precision: 8, scale: 2
      t.integer    :duration_minutes, null: false
      t.timestamps
    end
  end
end
