-- Migration: add libere boolean to occuper
BEGIN;

ALTER TABLE occuper ADD COLUMN IF NOT EXISTS libere BOOLEAN DEFAULT FALSE;
UPDATE occuper SET libere = FALSE WHERE libere IS NULL;

COMMIT;

-- Run with:
-- psql -h ::1 -U postgres -d gestionsalle -f src/main/resources/db/migrations/add_libere_to_occuper.sql
