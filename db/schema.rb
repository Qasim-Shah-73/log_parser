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

ActiveRecord::Schema[8.0].define(version: 2025_04_05_040723) do
  create_table "log_entries", force: :cascade do |t|
    t.datetime "timestamp"
    t.string "request_uuid"
    t.string "remote_ip"
    t.string "client_ip"
    t.string "country"
    t.string "sticky_identifier"
    t.string "referer"
    t.string "path"
    t.string "http_method"
    t.string "controller"
    t.string "action"
    t.float "duration"
    t.float "view_duration"
    t.float "db_duration"
    t.string "format"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "pid"
    t.index ["country"], name: "index_log_entries_on_country"
    t.index ["request_uuid"], name: "index_log_entries_on_request_uuid", unique: true
  end
end
