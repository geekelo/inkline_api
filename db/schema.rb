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

ActiveRecord::Schema[7.2].define(version: 2026_12_08_130002) do
  create_table "expense_states", force: :cascade do |t|
    t.integer "user_id", null: false
    t.json "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_expense_states_on_user_id", unique: true
  end

  create_table "habit_states", force: :cascade do |t|
    t.integer "user_id", null: false
    t.json "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_habit_states_on_user_id", unique: true
  end

  create_table "library_states", force: :cascade do |t|
    t.integer "user_id", null: false
    t.json "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_library_states_on_user_id", unique: true
  end

  create_table "pages", force: :cascade do |t|
    t.integer "user_id", null: false
    t.string "client_id", null: false
    t.string "title", default: "Untitled", null: false
    t.text "todo_description", default: ""
    t.json "pads", default: [], null: false
    t.json "todos", default: [], null: false
    t.datetime "client_created_at"
    t.datetime "client_updated_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.json "meta", default: {}, null: false
    t.index ["user_id", "client_id"], name: "index_pages_on_user_id_and_client_id", unique: true
    t.index ["user_id"], name: "index_pages_on_user_id"
  end

  create_table "prayer_states", force: :cascade do |t|
    t.integer "user_id", null: false
    t.json "payload", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["user_id"], name: "index_prayer_states_on_user_id", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "email", null: false
    t.string "name", null: false
    t.string "avatar_url"
    t.string "password_digest", null: false
    t.string "reset_password_digest"
    t.datetime "reset_password_sent_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_digest"], name: "index_users_on_reset_password_digest", unique: true
  end

  add_foreign_key "expense_states", "users"
  add_foreign_key "habit_states", "users"
  add_foreign_key "library_states", "users"
  add_foreign_key "pages", "users"
  add_foreign_key "prayer_states", "users"
end
