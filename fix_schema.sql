BEGIN;

-- Backups
DROP TABLE IF EXISTS prof_backup;
CREATE TABLE prof_backup AS TABLE prof;
DROP TABLE IF EXISTS salle_backup;
CREATE TABLE salle_backup AS TABLE salle;
DROP TABLE IF EXISTS occuper_backup;
CREATE TABLE occuper_backup AS TABLE occuper;

-- Drop occuper constraints to allow type changes
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_pkey;
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_codeprof_fkey;
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_codesal_fkey;

-- Convert prof.codeprof to integer and make it PK with sequence default
ALTER TABLE prof ALTER COLUMN codeprof TYPE integer USING (NULLIF(codeprof,'')::integer);
CREATE SEQUENCE IF NOT EXISTS prof_codeprof_seq;
SELECT setval('prof_codeprof_seq', COALESCE((SELECT MAX(codeprof) FROM prof),0)+1, false);
ALTER TABLE prof ALTER COLUMN codeprof SET DEFAULT nextval('prof_codeprof_seq');
ALTER TABLE prof ALTER COLUMN codeprof SET NOT NULL;
ALTER TABLE prof DROP CONSTRAINT IF EXISTS prof_pkey;
ALTER TABLE prof ADD CONSTRAINT prof_pkey PRIMARY KEY (codeprof);

-- Convert salle.codesal to integer and make it PK with sequence default
ALTER TABLE salle ALTER COLUMN codesal TYPE integer USING (NULLIF(codesal,'')::integer);
CREATE SEQUENCE IF NOT EXISTS salle_codesal_seq;
SELECT setval('salle_codesal_seq', COALESCE((SELECT MAX(codesal) FROM salle),0)+1, false);
ALTER TABLE salle ALTER COLUMN codesal SET DEFAULT nextval('salle_codesal_seq');
ALTER TABLE salle ALTER COLUMN codesal SET NOT NULL;
ALTER TABLE salle DROP CONSTRAINT IF EXISTS salle_pkey;
ALTER TABLE salle ADD CONSTRAINT salle_pkey PRIMARY KEY (codesal);

-- Convert occuper columns
ALTER TABLE occuper ALTER COLUMN codeprof TYPE integer USING (NULLIF(codeprof,'')::integer);
ALTER TABLE occuper ALTER COLUMN codesal TYPE integer USING (NULLIF(codesal,'')::integer);

-- Recreate occuper PK and FKs
ALTER TABLE occuper ADD CONSTRAINT occuper_pkey PRIMARY KEY (codeprof, codesal, date);
ALTER TABLE occuper ADD CONSTRAINT occuper_codeprof_fkey FOREIGN KEY (codeprof) REFERENCES prof(codeprof) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE occuper ADD CONSTRAINT occuper_codesal_fkey FOREIGN KEY (codesal) REFERENCES salle(codesal) ON DELETE CASCADE ON UPDATE CASCADE;

COMMIT;

-- Show resulting column types
\x
SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_name IN ('prof','salle','occuper') ORDER BY table_name, column_name;

-- Show constraints on occuper
SELECT conname, pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid = 'occuper'::regclass;
