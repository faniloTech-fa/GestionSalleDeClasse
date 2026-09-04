-- Migration: add heureDebut and heureFin to occuper
BEGIN;

ALTER TABLE occuper ADD COLUMN IF NOT EXISTS heureDebut TIME;
ALTER TABLE occuper ADD COLUMN IF NOT EXISTS heureFin TIME;

-- Set default times for existing rows to avoid nulls
UPDATE occuper SET heureDebut = '00:00:00' WHERE heureDebut IS NULL;
UPDATE occuper SET heureFin = '23:59:59' WHERE heureFin IS NULL;

-- Drop old primary key constraint if exists and add new composite PK including times
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_pkey;
ALTER TABLE occuper ADD PRIMARY KEY (codeprof, codesal, date, heureDebut, heureFin);

COMMIT;

-- NOTE: Run this script against the database with psql, for example:
-- psql -h ::1 -U postgres -d gestionsalle -f src/main/resources/db/migrations/add_time_columns_to_occuper.sql
