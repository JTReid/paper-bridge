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

ActiveRecord::Schema[8.1].define(version: 2026_12_18_145205) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"
  enable_extension "vector"

  create_table "account_memberships", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.string "role", default: "member", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["account_id", "user_id"], name: "index_account_memberships_on_account_id_and_user_id", unique: true
    t.index ["account_id"], name: "index_account_memberships_on_account_id"
    t.index ["user_id", "role"], name: "index_account_memberships_on_user_id_and_role"
    t.index ["user_id"], name: "index_account_memberships_on_user_id"
  end

  create_table "accounts", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.boolean "non_billable", default: false, null: false
    t.datetime "updated_at", null: false
  end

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

  create_table "agent_types", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "llm_id", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.index ["llm_id"], name: "index_agent_types_on_llm_id"
    t.index ["name"], name: "index_agent_types_on_name", unique: true
  end

  create_table "ai_assistant_queries", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.jsonb "answer", default: {}, null: false
    t.string "answer_job_id"
    t.datetime "completed_at"
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.text "draft_answer"
    t.datetime "enqueued_at"
    t.text "error_message"
    t.datetime "failed_at"
    t.text "question", null: false
    t.integer "result_count"
    t.datetime "started_at"
    t.string "state", default: "queued", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["account_id", "dependent_id", "created_at"], name: "idx_on_account_id_dependent_id_created_at_4ecc67b017"
    t.index ["account_id"], name: "index_ai_assistant_queries_on_account_id"
    t.index ["answer_job_id"], name: "index_ai_assistant_queries_on_answer_job_id"
    t.index ["dependent_id"], name: "index_ai_assistant_queries_on_dependent_id"
    t.index ["user_id", "created_at"], name: "index_ai_assistant_queries_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_ai_assistant_queries_on_user_id"
  end

  create_table "appointments", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.text "description", null: false
    t.datetime "scheduled_at", null: false
    t.datetime "updated_at", null: false
    t.index ["dependent_id", "scheduled_at"], name: "index_appointments_on_dependent_id_and_scheduled_at"
  end

  create_table "billing_subscriptions", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.boolean "cancel_at_period_end", default: false, null: false
    t.datetime "canceled_at"
    t.datetime "created_at", null: false
    t.datetime "current_period_end"
    t.string "latest_event_id"
    t.datetime "launch_trial_used_at"
    t.jsonb "metadata", default: {}, null: false
    t.integer "profile_limit"
    t.string "status", default: "incomplete", null: false
    t.string "stripe_customer_id"
    t.string "stripe_price_id"
    t.datetime "stripe_subscription_event_created_at"
    t.string "stripe_subscription_id"
    t.datetime "trial_end"
    t.datetime "updated_at", null: false
    t.index ["account_id"], name: "index_billing_subscriptions_on_account_id", unique: true
    t.index ["status", "current_period_end"], name: "index_billing_subscriptions_on_status_and_current_period_end"
    t.index ["stripe_customer_id"], name: "index_billing_subscriptions_on_stripe_customer_id", unique: true
    t.index ["stripe_subscription_id"], name: "index_billing_subscriptions_on_stripe_subscription_id", unique: true
    t.check_constraint "profile_limit IS NULL OR profile_limit >= 5", name: "billing_subscriptions_profile_limit_minimum"
  end

  create_table "care_team_memberships", force: :cascade do |t|
    t.datetime "accepted_at"
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.string "email", null: false
    t.datetime "invited_at"
    t.bigint "invited_by_id", null: false
    t.string "name", null: false
    t.jsonb "permissions", default: {}, null: false
    t.string "phone_number"
    t.datetime "revoked_at"
    t.string "role", null: false
    t.string "status"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["account_id", "status"], name: "index_care_team_memberships_on_account_id_and_status"
    t.index ["account_id"], name: "index_care_team_memberships_on_account_id"
    t.index ["dependent_id", "user_id"], name: "index_care_team_memberships_on_dependent_id_and_user_id", unique: true
    t.index ["dependent_id"], name: "index_care_team_memberships_on_dependent_id"
    t.index ["email"], name: "index_care_team_memberships_on_email"
    t.index ["invited_by_id"], name: "index_care_team_memberships_on_invited_by_id"
    t.index ["user_id"], name: "index_care_team_memberships_on_user_id"
  end

  create_table "dependents", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.string "avatar_url"
    t.datetime "created_at", null: false
    t.date "date_of_birth"
    t.string "first_name", null: false
    t.string "grade"
    t.string "last_name"
    t.text "notes"
    t.string "school"
    t.datetime "updated_at", null: false
    t.index ["account_id", "first_name", "last_name"], name: "index_dependents_on_account_id_and_first_name_and_last_name"
    t.index ["account_id"], name: "index_dependents_on_account_id"
  end

  create_table "document_chunks", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.integer "chunk_index", null: false
    t.text "content", null: false
    t.string "content_hash", null: false
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.bigint "document_page_id", null: false
    t.string "label", null: false
    t.jsonb "metadata", default: {}, null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "label"], name: "index_document_chunks_on_account_id_and_label"
    t.index ["account_id"], name: "index_document_chunks_on_account_id"
    t.index ["document_id", "chunk_index"], name: "index_document_chunks_on_document_id_and_chunk_index", unique: true
    t.index ["document_id", "content_hash"], name: "index_document_chunks_on_document_id_and_content_hash", unique: true
    t.index ["document_id"], name: "index_document_chunks_on_document_id"
    t.index ["document_page_id", "chunk_index"], name: "index_document_chunks_on_document_page_id_and_chunk_index"
    t.index ["document_page_id"], name: "index_document_chunks_on_document_page_id"
  end

  create_table "document_embeddings", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.integer "dimensions", null: false
    t.string "distance_metric", null: false
    t.bigint "document_chunk_id", null: false
    t.halfvec "embedding", limit: 3072, null: false
    t.jsonb "metadata", default: {}, null: false
    t.string "model", null: false
    t.string "provider", null: false
    t.datetime "updated_at", null: false
    t.index ["document_chunk_id", "provider", "model"], name: "idx_on_document_chunk_id_provider_model_d597da71f5", unique: true
    t.index ["document_chunk_id"], name: "index_document_embeddings_on_document_chunk_id"
    t.index ["provider", "model", "dimensions"], name: "index_document_embeddings_on_provider_and_model_and_dimensions"
  end

  create_table "document_pages", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.text "embedded_text"
    t.jsonb "metadata", default: {}, null: false
    t.text "ocr_text"
    t.integer "page_number", null: false
    t.string "status", default: "pending", null: false
    t.datetime "updated_at", null: false
    t.index ["account_id", "document_id"], name: "index_document_pages_on_account_id_and_document_id"
    t.index ["account_id"], name: "index_document_pages_on_account_id"
    t.index ["document_id", "page_number"], name: "index_document_pages_on_document_id_and_page_number", unique: true
    t.index ["document_id"], name: "index_document_pages_on_document_id"
    t.index ["status"], name: "index_document_pages_on_status"
  end

  create_table "documents", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "byte_size"
    t.string "category", default: "general", null: false
    t.string "content_type"
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.text "description"
    t.boolean "initial_metadata_pending", default: false, null: false
    t.string "original_filename"
    t.text "preparation_error"
    t.string "preparation_status", default: "unprepared", null: false
    t.datetime "prepared_at"
    t.jsonb "prepared_payload", default: {}, null: false
    t.bigint "processing_job_id"
    t.string "status", default: "uploaded", null: false
    t.datetime "summarized_at"
    t.jsonb "summary", default: {}, null: false
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["account_id", "category"], name: "index_documents_on_account_id_and_category"
    t.index ["account_id", "created_at"], name: "index_documents_on_account_id_and_created_at"
    t.index ["account_id", "status"], name: "index_documents_on_account_id_and_status"
    t.index ["account_id"], name: "index_documents_on_account_id"
    t.index ["dependent_id", "created_at"], name: "index_documents_on_dependent_id_and_created_at"
    t.index ["dependent_id"], name: "index_documents_on_dependent_id"
    t.index ["preparation_status"], name: "index_documents_on_preparation_status"
    t.index ["status"], name: "index_documents_on_status"
    t.index ["user_id", "created_at"], name: "index_documents_on_user_id_and_created_at"
    t.index ["user_id"], name: "index_documents_on_user_id"
  end

  create_table "json_schemas", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.jsonb "schema", default: {}, null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_json_schemas_on_name", unique: true
  end

  create_table "llms", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.string "provider_class", null: false
    t.datetime "updated_at", null: false
    t.index ["name"], name: "index_llms_on_name", unique: true
  end

  create_table "meeting_prep_answers", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "meeting_prep_id", null: false
    t.integer "position", null: false
    t.bigint "saved_answer_id", null: false
    t.datetime "updated_at", null: false
    t.index ["meeting_prep_id", "position"], name: "index_meeting_prep_answers_on_meeting_prep_id_and_position"
    t.index ["meeting_prep_id", "saved_answer_id"], name: "idx_on_meeting_prep_id_saved_answer_id_eee0f1fa79", unique: true
    t.index ["meeting_prep_id"], name: "index_meeting_prep_answers_on_meeting_prep_id"
    t.index ["saved_answer_id"], name: "index_meeting_prep_answers_on_saved_answer_id"
  end

  create_table "meeting_preps", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.string "name", null: false
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["account_id"], name: "index_meeting_preps_on_account_id"
    t.index ["dependent_id"], name: "index_meeting_preps_on_dependent_id"
    t.index ["user_id"], name: "index_meeting_preps_on_user_id"
  end

  create_table "pipeline_activities", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "entries", default: [], null: false
    t.bigint "pipeline_run_id", null: false
    t.datetime "updated_at", null: false
    t.index ["pipeline_run_id"], name: "index_pipeline_activities_on_pipeline_run_id"
  end

  create_table "pipeline_logs", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.jsonb "entries", default: [], null: false
    t.bigint "pipeline_run_id", null: false
    t.datetime "updated_at", null: false
    t.index ["pipeline_run_id"], name: "index_pipeline_logs_on_pipeline_run_id"
  end

  create_table "pipeline_runs", force: :cascade do |t|
    t.datetime "completed_at"
    t.jsonb "context", default: {}, null: false
    t.datetime "created_at", null: false
    t.datetime "failed_at"
    t.text "message"
    t.string "state", default: "pending", null: false
    t.bigint "subject_id"
    t.string "subject_type"
    t.datetime "updated_at", null: false
    t.bigint "user_id"
    t.index ["subject_type", "subject_id"], name: "index_pipeline_runs_on_subject"
    t.index ["user_id"], name: "index_pipeline_runs_on_user_id"
  end

  create_table "prompts", force: :cascade do |t|
    t.bigint "agent_type_id", null: false
    t.datetime "created_at", null: false
    t.boolean "is_active", default: true, null: false
    t.text "system_directive", null: false
    t.datetime "updated_at", null: false
    t.index ["agent_type_id"], name: "index_prompts_on_agent_type_id"
  end

  create_table "saved_answers", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.bigint "ai_assistant_query_id"
    t.jsonb "answer", default: {}, null: false
    t.datetime "created_at", null: false
    t.bigint "dependent_id", null: false
    t.datetime "generated_at", null: false
    t.text "notes"
    t.text "question", null: false
    t.string "title"
    t.datetime "updated_at", null: false
    t.bigint "user_id", null: false
    t.index ["account_id", "dependent_id", "user_id", "created_at"], name: "index_saved_answers_on_owner_and_created_at"
    t.index ["account_id"], name: "index_saved_answers_on_account_id"
    t.index ["ai_assistant_query_id"], name: "index_saved_answers_on_ai_assistant_query_id", unique: true, where: "(ai_assistant_query_id IS NOT NULL)"
    t.index ["dependent_id"], name: "index_saved_answers_on_dependent_id"
    t.index ["user_id"], name: "index_saved_answers_on_user_id"
  end

  create_table "share_events", force: :cascade do |t|
    t.bigint "account_id", null: false
    t.datetime "created_at", null: false
    t.text "error_message"
    t.text "message"
    t.string "recipient_email", null: false
    t.string "reply_to_email"
    t.bigint "sender_id", null: false
    t.datetime "sent_at"
    t.string "status", default: "pending", null: false
    t.string "subject"
    t.datetime "updated_at", null: false
    t.index ["account_id", "created_at"], name: "index_share_events_on_account_id_and_created_at"
    t.index ["account_id"], name: "index_share_events_on_account_id"
    t.index ["sender_id", "created_at"], name: "index_share_events_on_sender_id_and_created_at"
    t.index ["sender_id"], name: "index_share_events_on_sender_id"
    t.index ["status", "created_at"], name: "index_share_events_on_status_and_created_at"
  end

  create_table "shared_documents", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.bigint "document_id", null: false
    t.bigint "share_event_id", null: false
    t.datetime "updated_at", null: false
    t.index ["document_id"], name: "index_shared_documents_on_document_id"
    t.index ["share_event_id", "document_id"], name: "index_shared_documents_on_share_event_id_and_document_id", unique: true
    t.index ["share_event_id"], name: "index_shared_documents_on_share_event_id"
  end

  create_table "timeline_events", force: :cascade do |t|
    t.string "content_hash", null: false
    t.datetime "created_at", null: false
    t.string "date_precision", null: false
    t.string "date_source", null: false
    t.text "description", null: false
    t.bigint "document_chunk_id", null: false
    t.date "ended_on"
    t.string "event_type", null: false
    t.jsonb "metadata", default: {}, null: false
    t.date "occurred_on"
    t.text "source_quote", null: false
    t.date "started_on"
    t.string "title", null: false
    t.datetime "updated_at", null: false
    t.index ["date_source", "date_precision"], name: "index_timeline_events_on_date_source_and_date_precision"
    t.index ["document_chunk_id", "content_hash"], name: "index_timeline_events_on_document_chunk_id_and_content_hash", unique: true
    t.index ["document_chunk_id"], name: "index_timeline_events_on_document_chunk_id"
    t.index ["event_type", "occurred_on"], name: "index_timeline_events_on_event_type_and_occurred_on"
  end

  create_table "users", force: :cascade do |t|
    t.datetime "created_at", null: false
    t.string "email", default: "", null: false
    t.string "encrypted_password", default: "", null: false
    t.string "name"
    t.datetime "remember_created_at"
    t.datetime "reset_password_sent_at"
    t.string "reset_password_token"
    t.string "site_role", default: "user", null: false
    t.datetime "updated_at", null: false
    t.index ["email"], name: "index_users_on_email", unique: true
    t.index ["reset_password_token"], name: "index_users_on_reset_password_token", unique: true
    t.index ["site_role"], name: "index_users_on_site_role"
  end

  add_foreign_key "account_memberships", "accounts"
  add_foreign_key "account_memberships", "users"
  add_foreign_key "active_storage_attachments", "active_storage_blobs", column: "blob_id"
  add_foreign_key "active_storage_variant_records", "active_storage_blobs", column: "blob_id"
  add_foreign_key "agent_types", "llms"
  add_foreign_key "ai_assistant_queries", "accounts"
  add_foreign_key "ai_assistant_queries", "dependents"
  add_foreign_key "ai_assistant_queries", "users"
  add_foreign_key "appointments", "dependents"
  add_foreign_key "billing_subscriptions", "accounts"
  add_foreign_key "care_team_memberships", "accounts"
  add_foreign_key "care_team_memberships", "dependents"
  add_foreign_key "care_team_memberships", "users"
  add_foreign_key "care_team_memberships", "users", column: "invited_by_id"
  add_foreign_key "dependents", "accounts"
  add_foreign_key "document_chunks", "accounts"
  add_foreign_key "document_chunks", "document_pages"
  add_foreign_key "document_chunks", "documents"
  add_foreign_key "document_embeddings", "document_chunks"
  add_foreign_key "document_pages", "accounts"
  add_foreign_key "document_pages", "documents"
  add_foreign_key "documents", "accounts"
  add_foreign_key "documents", "dependents"
  add_foreign_key "documents", "users"
  add_foreign_key "meeting_prep_answers", "meeting_preps"
  add_foreign_key "meeting_prep_answers", "saved_answers"
  add_foreign_key "meeting_preps", "accounts"
  add_foreign_key "meeting_preps", "dependents"
  add_foreign_key "meeting_preps", "users"
  add_foreign_key "pipeline_activities", "pipeline_runs"
  add_foreign_key "pipeline_logs", "pipeline_runs"
  add_foreign_key "pipeline_runs", "users"
  add_foreign_key "prompts", "agent_types"
  add_foreign_key "saved_answers", "accounts"
  add_foreign_key "saved_answers", "ai_assistant_queries", on_delete: :nullify
  add_foreign_key "saved_answers", "dependents"
  add_foreign_key "saved_answers", "users"
  add_foreign_key "share_events", "accounts"
  add_foreign_key "share_events", "users", column: "sender_id"
  add_foreign_key "shared_documents", "documents"
  add_foreign_key "shared_documents", "share_events"
  add_foreign_key "timeline_events", "document_chunks"
end
