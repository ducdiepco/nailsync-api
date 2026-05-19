# This file is auto-generated from the current state of the database. Instead
# of editing this file, please use the migrations feature of Active Record to
# incrementally modify your database, and then regenerate this schema definition.
#
# This file is the source Rails uses to define your schema when running `bin/rails
# db:schema:load`. When creating a new database, `bin/rails db:schema:load` tends to
# be faster and is potentially less error prone than running all of your
# migrations from scratch. Old migrations may fail to apply correctly if those
# migrations use external dependencies or application code.
#
# It's strongly recommended that you check this file into your version control system.

ActiveRecord::Schema[8.1].define(version: 2026_05_19_030755) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "catalog_services", force: :cascade do |t|
    t.string "category", default: "NAILS", null: false
    t.datetime "created_at", null: false
    t.integer "duration_minutes", null: false
    t.string "name", null: false
    t.decimal "price", precision: 8, scale: 2, null: false
    t.datetime "updated_at", null: false
  end

  create_table "customers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "date_of_birth", default: ""
    t.string "email", default: ""
    t.string "first_name", null: false
    t.string "last_name", null: false
    t.string "phone", default: ""
    t.datetime "updated_at", null: false
  end

  create_table "owners", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", null: false
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_owners_on_email", unique: true
  end

  create_table "technicians", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.boolean "is_available", default: true, null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
  end

  create_table "ticket_services", force: :cascade do |t|
    t.bigint "catalog_service_id"
    t.datetime "created_at", null: false
    t.integer "duration_minutes", null: false
    t.decimal "price", precision: 8, scale: 2, null: false
    t.string "service_name", null: false
    t.bigint "technician_id"
    t.string "technician_name"
    t.bigint "ticket_id", null: false
    t.datetime "updated_at", null: false
    t.index ["catalog_service_id"], name: "index_ticket_services_on_catalog_service_id"
    t.index ["technician_id"], name: "index_ticket_services_on_technician_id"
    t.index ["ticket_id"], name: "index_ticket_services_on_ticket_id"
  end

  create_table "tickets", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "customer_id"
    t.string "customer_name", null: false
    t.string "status", default: "WAITING", null: false
    t.decimal "tip", precision: 8, scale: 2, default: "0.0"
    t.datetime "updated_at", null: false
    t.index ["customer_id"], name: "index_tickets_on_customer_id"
  end

  add_foreign_key "ticket_services", "catalog_services"
  add_foreign_key "ticket_services", "technicians"
  add_foreign_key "ticket_services", "tickets", on_delete: :cascade
  add_foreign_key "tickets", "customers"
end
