class CreateCatalogServices < ActiveRecord::Migration[8.1]
  def change
    create_table :catalog_services do |t|
      t.string   :name,             null: false
      t.decimal  :price,            null: false, precision: 8, scale: 2
      t.integer  :duration_minutes, null: false
      t.string   :category,         null: false, default: "NAILS"
      t.timestamps
    end
  end
end
