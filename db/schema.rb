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

ActiveRecord::Schema[8.1].define(version: 2026_05_24_085110) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "active_storage_attachments", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.bigint "record_id", null: false
    t.string "record_type", null: false
    t.index ["blob_id"], name: "index_active_storage_attachments_on_blob_id"
    t.index ["record_type", "record_id", "name", "blob_id"], name: "index_active_storage_attachments_uniqueness", unique: true
  end

  create_table "active_storage_blobs", force: :cascade do |t|
    t.bigint "byte_size", null: false
    t.string "checksum"
    t.string "content_type"
    t.datetime "created_at", null: false
    t.string "filename", null: false
    t.string "key", null: false
    t.text "metadata"
    t.string "service_name", null: false
    t.index ["key"], name: "index_active_storage_blobs_on_key", unique: true
  end

  create_table "active_storage_variant_records", force: :cascade do |t|
    t.bigint "blob_id", null: false
    t.string "variation_digest", null: false
    t.index ["blob_id", "variation_digest"], name: "index_active_storage_variant_records_uniqueness", unique: true
  end

  create_table "job_descriptions", force: :cascade do |t|
    t.text "content"
    t.datetime "created_at", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_job_descriptions_on_user_id"
  end

  create_table "match_reports", force: :cascade do |t|
    t.jsonb "ai_tailoring_suggestions"
    t.datetime "created_at", null: false
    t.bigint "job_description_id", null: false
    t.integer "match_percentage"
    t.jsonb "matching_skills"
    t.jsonb "missing_skills"
    t.jsonb "recommended_keywords"
    t.bigint "resume_id", null: false
    t.datetime "updated_at", null: false
    t.index ["job_description_id"], name: "index_match_reports_on_job_description_id"
    t.index ["resume_id"], name: "index_match_reports_on_resume_id"
  end

  create_table "resume_analyses", force: :cascade do |t|
    t.integer "ats_score"
    t.datetime "created_at", null: false
    t.jsonb "grammar_suggestions"
    t.jsonb "improvement_suggestions"
    t.jsonb "job_role_recommendations"
    t.bigint "resume_id", null: false
    t.jsonb "skills_matched"
    t.jsonb "skills_missing"
    t.text "summary"
    t.datetime "updated_at", null: false
    t.index ["resume_id"], name: "index_resume_analyses_on_resume_id"
  end

  create_table "resumes", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_resumes_on_user_id"
  end

  create_table "sessions", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "ip_address"
    t.datetime "updated_at", null: false
    t.string "user_agent"
    t.bigint "user_id", null: false
    t.index ["user_id"], name: "index_sessions_on_user_id"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email_address", null: false
    t.string "name"
    t.string "password_digest", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
  end

  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "job_descriptions", "users"
  add_foreign_key "match_reports", "job_descriptions"
  add_foreign_key "match_reports", "resumes"
  add_foreign_key "resume_analyses", "resumes"
  add_foreign_key "resumes", "users"
  add_foreign_key "sessions", "users"
end
