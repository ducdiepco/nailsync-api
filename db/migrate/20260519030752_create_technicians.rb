class CreateTechnicians < ActiveRecord::Migration[8.1]
  def change
    create_table :technicians do |t|
      t.string :name, null: false
      t.boolean :is_available, default: true, null: false
      t.timestamps
    end
  end
end
