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

ActiveRecord::Schema[8.1].define(version: 2026_12_25_131000) do
  # These are extensions that must be enabled in order to support this database
  enable_extension "pg_catalog.plpgsql"

  create_table "agent_runs", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "inquiry_id", null: false
    t.bigint "requested_by_id", null: false
    t.string "status", default: "running", null: false
    t.string "action"
    t.string "category"
    t.text "reply"
    t.jsonb "sources", default: [], null: false
    t.jsonb "handover", default: {}, null: false
    t.jsonb "steps", default: [], null: false
    t.string "problem"
    t.string "model", null: false
    t.string "prompt_version", null: false
    t.integer "input_tokens", default: 0, null: false
    t.integer "output_tokens", default: 0, null: false
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "model_calls", default: 0, null: false
    t.string "question_digest"
    t.boolean "helpful"
    t.string "unhelpful_cause"
    t.index ["inquiry_id", "created_at"], name: "index_agent_runs_on_inquiry_id_and_created_at"
    t.index ["inquiry_id"], name: "index_agent_runs_one_at_a_time", unique: true, where: "((status)::text = 'running'::text)"
    t.index ["organization_id", "created_at"], name: "index_agent_runs_on_organization_id_and_created_at"
    t.index ["organization_id", "id"], name: "index_agent_runs_on_organization_id_and_id", unique: true
    t.check_constraint "(helpful IS FALSE) = (unhelpful_cause IS NOT NULL)", name: "agent_runs_cause_when_unhelpful"
    t.check_constraint "(status::text = 'running'::text) = (finished_at IS NULL)", name: "agent_runs_finished_at_matches_status"
    t.check_constraint "action::text = ANY (ARRAY['answer'::character varying, 'ask'::character varying, 'hand_over'::character varying]::text[])", name: "agent_runs_action_known"
    t.check_constraint "status::text = ANY (ARRAY['running'::character varying, 'done'::character varying, 'failed'::character varying]::text[])", name: "agent_runs_status_known"
  end

  create_table "articles", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "author_id", null: false
    t.bigint "investigation_id"
    t.string "title", null: false
    t.text "body", null: false
    t.string "category", null: false
    t.string "audience", default: "internal", null: false
    t.datetime "published_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["investigation_id"], name: "index_articles_on_investigation_id"
    t.index ["organization_id", "id"], name: "index_articles_on_organization_id_and_id", unique: true
    t.index ["organization_id", "published_at"], name: "index_articles_on_organization_id_and_published_at"
    t.check_constraint "audience::text = ANY (ARRAY['internal'::character varying, 'customer'::character varying]::text[])", name: "articles_audience_known"
  end

  create_table "audit_logs", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "membership_id"
    t.string "action", null: false
    t.string "subject_type"
    t.bigint "subject_id"
    t.jsonb "details", default: {}, null: false
    t.datetime "created_at", null: false
    t.index ["organization_id", "created_at"], name: "index_audit_logs_on_organization_id_and_created_at"
  end

  create_table "customer_accounts", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "external_id", null: false
    t.string "name", null: false
    t.string "plan"
    t.date "contract_started_on"
    t.string "features", default: [], null: false, array: true
    t.jsonb "settings", default: {}, null: false
    t.datetime "source_updated_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "external_id"], name: "index_customer_accounts_on_organization_id_and_external_id", unique: true
    t.index ["organization_id", "id"], name: "index_customer_accounts_on_organization_id_and_id", unique: true
  end

  create_table "customer_sources", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "data_source_id", null: false
    t.datetime "first_received_at", null: false
    t.index ["customer_account_id", "data_source_id"], name: "idx_on_customer_account_id_data_source_id_35b3c21aa7", unique: true
  end

  create_table "daily_usages", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.date "date", null: false
    t.integer "login_count", default: 0, null: false
    t.integer "active_user_count", default: 0, null: false
    t.string "used_features", default: [], null: false, array: true
    t.integer "api_request_count", default: 0, null: false
    t.integer "api_failure_count", default: 0, null: false
    t.integer "error_count", default: 0, null: false
    t.integer "batch_count", default: 0, null: false
    t.integer "batch_failure_count", default: 0, null: false
    t.index ["customer_account_id", "date"], name: "index_daily_usages_on_customer_account_id_and_date", unique: true
    t.index ["organization_id", "date"], name: "index_daily_usages_on_organization_id_and_date"
  end

  create_table "data_sources", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "name", null: false
    t.string "key_digest", null: false
    t.datetime "last_received_at"
    t.datetime "revoked_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "expected_interval_minutes", default: 60, null: false
    t.string "rerun_adapter"
    t.index ["key_digest"], name: "index_data_sources_on_key_digest", unique: true
    t.index ["organization_id", "id"], name: "index_data_sources_on_organization_id_and_id", unique: true
    t.index ["organization_id", "name"], name: "index_data_sources_on_organization_id_and_name", unique: true
    t.check_constraint "expected_interval_minutes > 0", name: "data_sources_interval_positive"
  end

  create_table "evaluation_outcomes", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.string "model", null: false
    t.string "prompt_version", null: false
    t.string "case_id", null: false
    t.string "case_digest", null: false
    t.string "split", null: false
    t.string "expected", null: false
    t.string "action", null: false
    t.boolean "action_passed", null: false
    t.boolean "sources_passed", null: false
    t.boolean "mentions_passed", null: false
    t.string "forbidden", default: [], null: false, array: true
    t.string "problem"
    t.text "reply"
    t.integer "input_tokens", null: false
    t.integer "output_tokens", null: false
    t.float "seconds", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "model", "prompt_version", "case_id"], name: "index_evaluation_outcomes_once_per_version", unique: true
  end

  create_table "events", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "data_source_id", null: false
    t.bigint "ingestion_batch_id", null: false
    t.string "external_id", null: false
    t.string "kind", null: false
    t.string "request_id"
    t.jsonb "details", null: false
    t.string "content_digest", null: false
    t.datetime "occurred_at", null: false
    t.datetime "received_at", null: false
    t.index ["customer_account_id", "kind", "occurred_at"], name: "index_events_on_customer_account_id_and_kind_and_occurred_at"
    t.index ["data_source_id", "external_id"], name: "index_events_on_data_source_id_and_external_id", unique: true
    t.index ["ingestion_batch_id"], name: "index_events_on_ingestion_batch_id"
    t.index ["organization_id", "kind", "occurred_at"], name: "index_events_on_organization_id_and_kind_and_occurred_at"
    t.index ["organization_id", "occurred_at"], name: "index_events_on_troubles", where: "(((kind)::text = 'error'::text) OR (((kind)::text = 'batch_finished'::text) AND ((details ->> 'status'::text) = 'failed'::text)))"
    t.index ["organization_id", "request_id"], name: "index_events_on_organization_id_and_request_id", where: "(request_id IS NOT NULL)"
  end

  create_table "improvements", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "assignee_id"
    t.string "title", null: false
    t.string "kind", null: false
    t.string "priority", null: false
    t.string "status", default: "planned", null: false
    t.string "category", null: false
    t.string "keyword"
    t.text "expected_effect", null: false
    t.text "result"
    t.date "done_on"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["organization_id", "id"], name: "index_improvements_on_organization_id_and_id", unique: true
    t.index ["organization_id", "status"], name: "index_improvements_on_organization_id_and_status"
    t.check_constraint "(status::text = 'done'::text) = (done_on IS NOT NULL)", name: "improvements_done_on_matches_status"
    t.check_constraint "status::text = ANY (ARRAY['planned'::character varying, 'in_progress'::character varying, 'done'::character varying, 'dropped'::character varying]::text[])", name: "improvements_status_known"
  end

  create_table "ingestion_batches", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "data_source_id", null: false
    t.string "resource", null: false
    t.integer "accepted_count", null: false
    t.integer "unchanged_count", null: false
    t.integer "rejected_count", null: false
    t.jsonb "rejections", default: [], null: false
    t.datetime "received_at", null: false
    t.index ["data_source_id", "received_at"], name: "index_ingestion_batches_on_data_source_id_and_received_at"
    t.index ["organization_id", "id"], name: "index_ingestion_batches_on_organization_id_and_id", unique: true
    t.check_constraint "resource::text = ANY (ARRAY['events'::character varying::text, 'customers'::character varying::text])", name: "ingestion_batches_resource_known"
  end

  create_table "inquiries", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "assignee_id"
    t.string "subject", null: false
    t.string "category", null: false
    t.string "status", default: "open", null: false
    t.string "requester_name", null: false
    t.string "request_id"
    t.datetime "received_at", null: false
    t.datetime "first_replied_at"
    t.datetime "resolved_at"
    t.datetime "reopened_at"
    t.datetime "closed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.integer "requester_link_version", default: 0, null: false
    t.index ["customer_account_id", "received_at"], name: "index_inquiries_on_customer_account_id_and_received_at"
    t.index ["organization_id", "id"], name: "index_inquiries_on_organization_id_and_id", unique: true
    t.index ["organization_id", "status", "received_at"], name: "index_inquiries_on_organization_id_and_status_and_received_at"
    t.check_constraint "(status::text = 'resolved'::text) = (resolved_at IS NOT NULL)", name: "inquiries_resolved_at_matches_status"
    t.check_constraint "status::text = ANY (ARRAY['open'::character varying::text, 'in_progress'::character varying::text, 'waiting'::character varying::text, 'resolved'::character varying::text, 'closed'::character varying::text])", name: "inquiries_status_known"
  end

  create_table "inquiry_messages", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "inquiry_id", null: false
    t.bigint "membership_id"
    t.string "author_kind", null: false
    t.boolean "internal", default: false, null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.index ["inquiry_id", "created_at"], name: "index_inquiry_messages_on_inquiry_id_and_created_at"
    t.check_constraint "NOT internal OR author_kind::text = 'staff'::text", name: "inquiry_messages_only_staff_internal"
    t.check_constraint "author_kind::text = ANY (ARRAY['requester'::character varying::text, 'staff'::character varying::text])", name: "inquiry_messages_author_known"
  end

  create_table "investigation_entries", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "investigation_id", null: false
    t.bigint "membership_id", null: false
    t.bigint "handed_to_id"
    t.string "kind", null: false
    t.text "body", null: false
    t.datetime "created_at", null: false
    t.index ["investigation_id", "created_at"], name: "index_investigation_entries_on_investigation_id_and_created_at"
    t.check_constraint "(kind::text = 'handover'::text) = (handed_to_id IS NOT NULL)", name: "investigation_entries_handover_has_receiver"
    t.check_constraint "kind::text = ANY (ARRAY['fact'::character varying, 'hypothesis'::character varying, 'check'::character varying, 'handover'::character varying, 'conclusion'::character varying, 'reopening'::character varying]::text[])", name: "investigation_entries_kind_known"
  end

  create_table "investigations", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "inquiry_id"
    t.bigint "assignee_id"
    t.string "request_id"
    t.string "title", null: false
    t.text "cause"
    t.text "remedy"
    t.text "prevention"
    t.datetime "concluded_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_account_id"], name: "index_investigations_on_customer_account_id"
    t.index ["inquiry_id"], name: "index_investigations_on_inquiry_id", unique: true
    t.index ["organization_id", "concluded_at", "updated_at"], name: "idx_on_organization_id_concluded_at_updated_at_53c60b450c"
    t.index ["organization_id", "id"], name: "index_investigations_on_organization_id_and_id", unique: true
    t.check_constraint "concluded_at IS NULL OR cause IS NOT NULL AND remedy IS NOT NULL", name: "investigations_conclusion_complete"
  end

  create_table "issues", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "assignee_id"
    t.string "kind", null: false
    t.string "status", default: "open", null: false
    t.string "summary", null: false
    t.jsonb "facts", default: [], null: false
    t.text "outcome"
    t.datetime "detected_at", null: false
    t.datetime "last_found_at", null: false
    t.datetime "cleared_at"
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_account_id", "kind"], name: "index_issues_one_active_per_kind", unique: true, where: "(finished_at IS NULL)"
    t.index ["organization_id", "id"], name: "index_issues_on_organization_id_and_id", unique: true
    t.index ["organization_id", "status", "detected_at"], name: "index_issues_on_organization_id_and_status_and_detected_at"
    t.check_constraint "(status::text = ANY (ARRAY['done'::character varying::text, 'dismissed'::character varying::text, 'cleared'::character varying::text])) = (finished_at IS NOT NULL)", name: "issues_finished_at_matches_status"
    t.check_constraint "status::text = ANY (ARRAY['open'::character varying::text, 'in_progress'::character varying::text, 'done'::character varying::text, 'dismissed'::character varying::text, 'cleared'::character varying::text])", name: "issues_status_known"
  end

  create_table "job_reruns", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "customer_account_id", null: false
    t.bigint "requested_by_id", null: false
    t.bigint "event_id", null: false
    t.bigint "result_event_id"
    t.string "job_name", null: false
    t.string "status", default: "requested", null: false
    t.text "reason", null: false
    t.datetime "finished_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["customer_account_id", "job_name"], name: "index_job_reruns_one_at_a_time", unique: true, where: "(finished_at IS NULL)"
    t.index ["event_id"], name: "index_job_reruns_on_event_id", unique: true
    t.index ["organization_id", "id"], name: "index_job_reruns_on_organization_id_and_id", unique: true
    t.index ["result_event_id"], name: "index_job_reruns_on_result_event_id"
    t.check_constraint "(status::text = ANY (ARRAY['requested'::character varying, 'running'::character varying]::text[])) = (finished_at IS NULL)", name: "job_reruns_finished_at_matches_status"
    t.check_constraint "status::text = ANY (ARRAY['requested'::character varying, 'running'::character varying, 'succeeded'::character varying, 'failed'::character varying, 'unknown'::character varying]::text[])", name: "job_reruns_status_known"
  end

  create_table "memberships", force: :cascade do |t|
    t.bigint "organization_id", null: false
    t.bigint "user_id", null: false
    t.string "role", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.datetime "deactivated_at"
    t.index ["organization_id", "id"], name: "index_memberships_on_organization_id_and_id", unique: true
    t.index ["organization_id", "user_id"], name: "index_memberships_on_organization_id_and_user_id", unique: true
    t.index ["user_id"], name: "index_memberships_on_user_id"
    t.check_constraint "role::text = ANY (ARRAY['viewer'::character varying::text, 'cs'::character varying::text, 'cre'::character varying::text, 'admin'::character varying::text])", name: "memberships_role_known"
  end

  create_table "organizations", force: :cascade do |t|
    t.string "name", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.string "onboarding_steps", default: [], null: false, array: true
    t.jsonb "labels", default: {}, null: false
    t.jsonb "detection_thresholds", default: {}, null: false
    t.datetime "issues_checked_at"
    t.boolean "fictional_data", default: false, null: false
  end

  create_table "rate_counters", primary_key: "key", id: :string, force: :cascade do |t|
    t.integer "count", null: false
    t.datetime "expires_at", null: false
    t.index ["expires_at"], name: "index_rate_counters_on_expires_at"
  end

  create_table "sessions", force: :cascade do |t|
    t.bigint "membership_id", null: false
    t.string "token_digest", null: false
    t.datetime "last_used_at", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["membership_id"], name: "index_sessions_on_membership_id"
    t.index ["token_digest"], name: "index_sessions_on_token_digest", unique: true
  end

  create_table "solid_queue_batch_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "batch_id", null: false
    t.datetime "created_at", null: false
    t.index ["batch_id"], name: "index_solid_queue_batch_executions_on_batch_id"
    t.index ["job_id"], name: "index_solid_queue_batch_executions_on_job_id", unique: true
  end

  create_table "solid_queue_batches", force: :cascade do |t|
    t.string "active_job_batch_id"
    t.string "description"
    t.text "on_finish"
    t.text "on_success"
    t.text "on_failure"
    t.text "metadata"
    t.integer "total_jobs", default: 0, null: false
    t.integer "completed_jobs", default: 0, null: false
    t.integer "failed_jobs", default: 0, null: false
    t.datetime "enqueued_at"
    t.datetime "finished_at"
    t.datetime "failed_at"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["active_job_batch_id"], name: "index_solid_queue_batches_on_active_job_batch_id", unique: true
    t.index ["finished_at"], name: "index_solid_queue_batches_on_finished_at"
  end

  create_table "solid_queue_blocked_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.string "concurrency_key", null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.index ["concurrency_key", "priority", "job_id"], name: "index_solid_queue_blocked_executions_for_release"
    t.index ["expires_at", "concurrency_key"], name: "index_solid_queue_blocked_executions_for_maintenance"
    t.index ["job_id"], name: "index_solid_queue_blocked_executions_on_job_id", unique: true
  end

  create_table "solid_queue_claimed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.bigint "process_id"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_claimed_executions_on_job_id", unique: true
    t.index ["process_id", "job_id"], name: "index_solid_queue_claimed_executions_on_process_id_and_job_id"
  end

  create_table "solid_queue_failed_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.text "error"
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_failed_executions_on_job_id", unique: true
  end

  create_table "solid_queue_jobs", force: :cascade do |t|
    t.string "queue_name", null: false
    t.string "class_name", null: false
    t.text "arguments"
    t.integer "priority", default: 0, null: false
    t.string "active_job_id"
    t.datetime "scheduled_at"
    t.datetime "finished_at"
    t.string "concurrency_key"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.bigint "batch_id"
    t.index ["active_job_id"], name: "index_solid_queue_jobs_on_active_job_id"
    t.index ["batch_id"], name: "index_solid_queue_jobs_on_batch_id"
    t.index ["class_name"], name: "index_solid_queue_jobs_on_class_name"
    t.index ["finished_at"], name: "index_solid_queue_jobs_on_finished_at"
    t.index ["queue_name", "finished_at"], name: "index_solid_queue_jobs_for_filtering"
    t.index ["scheduled_at", "finished_at"], name: "index_solid_queue_jobs_for_alerting"
  end

  create_table "solid_queue_pauses", force: :cascade do |t|
    t.string "queue_name", null: false
    t.datetime "created_at", null: false
    t.index ["queue_name"], name: "index_solid_queue_pauses_on_queue_name", unique: true
  end

  create_table "solid_queue_processes", force: :cascade do |t|
    t.string "kind", null: false
    t.datetime "last_heartbeat_at", null: false
    t.bigint "supervisor_id"
    t.integer "pid", null: false
    t.string "hostname"
    t.text "metadata"
    t.datetime "created_at", null: false
    t.string "name", null: false
    t.index ["last_heartbeat_at"], name: "index_solid_queue_processes_on_last_heartbeat_at"
    t.index ["name", "supervisor_id"], name: "index_solid_queue_processes_on_name_and_supervisor_id", unique: true
    t.index ["supervisor_id"], name: "index_solid_queue_processes_on_supervisor_id"
  end

  create_table "solid_queue_ready_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_ready_executions_on_job_id", unique: true
    t.index ["priority", "job_id"], name: "index_solid_queue_poll_all"
    t.index ["queue_name", "priority", "job_id"], name: "index_solid_queue_poll_by_queue"
  end

  create_table "solid_queue_recurring_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "task_key", null: false
    t.datetime "run_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_recurring_executions_on_job_id", unique: true
    t.index ["task_key", "run_at"], name: "index_solid_queue_recurring_executions_on_task_key_and_run_at", unique: true
  end

  create_table "solid_queue_recurring_tasks", force: :cascade do |t|
    t.string "key", null: false
    t.string "schedule", null: false
    t.string "command", limit: 2048
    t.string "class_name"
    t.text "arguments"
    t.string "queue_name"
    t.integer "priority", default: 0
    t.boolean "static", default: true, null: false
    t.text "description"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["key"], name: "index_solid_queue_recurring_tasks_on_key", unique: true
    t.index ["static"], name: "index_solid_queue_recurring_tasks_on_static"
  end

  create_table "solid_queue_scheduled_executions", force: :cascade do |t|
    t.bigint "job_id", null: false
    t.string "queue_name", null: false
    t.integer "priority", default: 0, null: false
    t.datetime "scheduled_at", null: false
    t.datetime "created_at", null: false
    t.index ["job_id"], name: "index_solid_queue_scheduled_executions_on_job_id", unique: true
    t.index ["scheduled_at", "priority", "job_id"], name: "index_solid_queue_dispatch_all"
  end

  create_table "solid_queue_semaphores", force: :cascade do |t|
    t.string "key", null: false
    t.integer "value", default: 1, null: false
    t.datetime "expires_at", null: false
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["expires_at"], name: "index_solid_queue_semaphores_on_expires_at"
    t.index ["key", "value"], name: "index_solid_queue_semaphores_on_key_and_value"
    t.index ["key"], name: "index_solid_queue_semaphores_on_key", unique: true
  end

  create_table "users", force: :cascade do |t|
    t.string "name", null: false
    t.string "email_address", null: false
    t.string "password_digest", null: false
    t.integer "failed_login_count", default: 0, null: false
    t.datetime "login_locked_until"
    t.datetime "created_at", null: false
    t.datetime "updated_at", null: false
    t.index ["email_address"], name: "index_users_on_email_address", unique: true
    t.check_constraint "email_address::text = lower(email_address::text)", name: "users_email_address_lowercase"
  end

  add_foreign_key "agent_runs", "inquiries", column: ["organization_id", "inquiry_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "agent_runs", "memberships", column: ["organization_id", "requested_by_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "articles", "investigations", column: ["organization_id", "investigation_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "articles", "memberships", column: ["organization_id", "author_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "audit_logs", "memberships", column: ["organization_id", "membership_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "audit_logs", "organizations"
  add_foreign_key "customer_accounts", "organizations"
  add_foreign_key "customer_sources", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "customer_sources", "data_sources", column: ["organization_id", "data_source_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "daily_usages", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "data_sources", "organizations"
  add_foreign_key "evaluation_outcomes", "organizations"
  add_foreign_key "events", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "events", "data_sources", column: ["organization_id", "data_source_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "events", "ingestion_batches", column: ["organization_id", "ingestion_batch_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "improvements", "memberships", column: ["organization_id", "assignee_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "improvements", "organizations"
  add_foreign_key "ingestion_batches", "data_sources", column: ["organization_id", "data_source_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "inquiries", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "inquiries", "memberships", column: ["organization_id", "assignee_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "inquiry_messages", "inquiries", column: ["organization_id", "inquiry_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "inquiry_messages", "memberships", column: ["organization_id", "membership_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigation_entries", "investigations", column: ["organization_id", "investigation_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigation_entries", "memberships", column: ["organization_id", "handed_to_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigation_entries", "memberships", column: ["organization_id", "membership_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigations", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigations", "inquiries", column: ["organization_id", "inquiry_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "investigations", "memberships", column: ["organization_id", "assignee_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "issues", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "issues", "memberships", column: ["organization_id", "assignee_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "job_reruns", "customer_accounts", column: ["organization_id", "customer_account_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "job_reruns", "events"
  add_foreign_key "job_reruns", "events", column: "result_event_id"
  add_foreign_key "job_reruns", "memberships", column: ["organization_id", "requested_by_id"], primary_key: ["organization_id", "id"]
  add_foreign_key "memberships", "organizations"
  add_foreign_key "memberships", "users"
  add_foreign_key "sessions", "memberships", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_batches", column: "batch_id", on_delete: :cascade
  add_foreign_key "solid_queue_batch_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_blocked_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_claimed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_failed_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_ready_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_recurring_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
  add_foreign_key "solid_queue_scheduled_executions", "solid_queue_jobs", column: "job_id", on_delete: :cascade
end
