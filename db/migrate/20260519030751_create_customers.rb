class CreateCustomers < ActiveRecord::Migration[8.1]
  def change
    create_table :customers do |t|
      t.string :first_name, null: false
      t.string :last_name, null: false
      t.string :phone, default: ""
      t.string :email, default: ""
      t.string :date_of_birth, default: ""
      t.timestamps
    end
  end
end
