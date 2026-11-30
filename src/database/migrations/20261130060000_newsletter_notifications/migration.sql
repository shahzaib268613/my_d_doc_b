-- Adds tables that existed only via scripts/push-*.mjs. Idempotent and additive: safe on DBs where they already exist.
DO $$ BEGIN CREATE TYPE "subscriber_status" AS ENUM('active', 'unsubscribed'); EXCEPTION WHEN duplicate_object THEN null; END $$;--> statement-breakpoint
DO $$ BEGIN CREATE TYPE "subscriber_source" AS ENUM('homepage', 'admin', 'import'); EXCEPTION WHEN duplicate_object THEN null; END $$;--> statement-breakpoint
DO $$ BEGIN CREATE TYPE "email_log_status" AS ENUM('sent', 'failed', 'pending'); EXCEPTION WHEN duplicate_object THEN null; END $$;--> statement-breakpoint
DO $$ BEGIN CREATE TYPE "newsletter_batch_status" AS ENUM('pending', 'processing', 'completed', 'failed'); EXCEPTION WHEN duplicate_object THEN null; END $$;--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "admin_notifications" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"type" text NOT NULL,
	"title" text NOT NULL,
	"body" text NOT NULL,
	"href" text,
	"is_read" boolean DEFAULT false NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "newsletter_subscribers" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"name" text,
	"email" text NOT NULL UNIQUE,
	"status" "subscriber_status" DEFAULT 'active' NOT NULL,
	"source" "subscriber_source" DEFAULT 'homepage' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "newsletter_batches" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"subject" text NOT NULL,
	"html" text,
	"total" integer DEFAULT 0 NOT NULL,
	"sent" integer DEFAULT 0 NOT NULL,
	"failed" integer DEFAULT 0 NOT NULL,
	"status" "newsletter_batch_status" DEFAULT 'pending' NOT NULL,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL,
	"updated_at" timestamp with time zone DEFAULT now() NOT NULL
);--> statement-breakpoint
CREATE TABLE IF NOT EXISTS "newsletter_email_logs" (
	"id" uuid PRIMARY KEY DEFAULT gen_random_uuid() NOT NULL,
	"batch_id" uuid REFERENCES "newsletter_batches"("id") ON DELETE SET NULL,
	"subscriber_id" uuid REFERENCES "newsletter_subscribers"("id") ON DELETE SET NULL,
	"recipient" text NOT NULL,
	"subject" text NOT NULL,
	"message" text,
	"status" "email_log_status" DEFAULT 'pending' NOT NULL,
	"error" text,
	"created_at" timestamp with time zone DEFAULT now() NOT NULL
);--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "admin_notifications_created_at_idx" ON "admin_notifications" ("created_at" DESC);--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "admin_notifications_is_read_created_at_idx" ON "admin_notifications" ("is_read","created_at" DESC);--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "newsletter_subscribers_status_created_at_idx" ON "newsletter_subscribers" ("status","created_at");--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "newsletter_subscribers_email_idx" ON "newsletter_subscribers" ("email");--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "newsletter_email_logs_batch_id_idx" ON "newsletter_email_logs" ("batch_id");--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "newsletter_email_logs_created_at_idx" ON "newsletter_email_logs" ("created_at");--> statement-breakpoint
CREATE INDEX IF NOT EXISTS "newsletter_email_logs_recipient_idx" ON "newsletter_email_logs" ("recipient");
