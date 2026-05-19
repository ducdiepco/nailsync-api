class CreateTickets < ActiveRecord::Migration[8.1]
  def change
    create_table :tickets do |t|
      t.string     :customer_name, null: false
      t.string     :status,        null: false, default: "WAITING"
      t.decimal    :tip,           precision: 8, scale: 2, default: "0.0"
      t.references :customer,      foreign_key: true, null: true
      t.timestamps
    end
  end
end
