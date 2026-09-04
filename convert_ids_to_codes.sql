BEGIN;

-- backups
DROP TABLE IF EXISTS prof_backup;
CREATE TABLE prof_backup AS TABLE prof;
DROP TABLE IF EXISTS salle_backup;
CREATE TABLE salle_backup AS TABLE salle;
DROP TABLE IF EXISTS occuper_backup;
CREATE TABLE occuper_backup AS TABLE occuper;

-- drop constraints
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_pkey;
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_codeprof_fkey;
ALTER TABLE occuper DROP CONSTRAINT IF EXISTS occuper_codesal_fkey;

ALTER TABLE prof DROP CONSTRAINT IF EXISTS prof_pkey;
ALTER TABLE salle DROP CONSTRAINT IF EXISTS salle_pkey;

-- drop defaults and sequences if any
ALTER TABLE prof ALTER COLUMN codeprof DROP DEFAULT;
ALTER TABLE salle ALTER COLUMN codesal DROP DEFAULT;
DROP SEQUENCE IF EXISTS prof_codeprof_seq;
DROP SEQUENCE IF EXISTS salle_codesal_seq;

-- convert prof and salle id columns to varchar then format with prefix
ALTER TABLE prof ALTER COLUMN codeprof TYPE varchar(20) USING codeprof::text;
UPDATE prof SET codeprof = 'PROF-' || lpad(codeprof,3,'0');

ALTER TABLE salle ALTER COLUMN codesal TYPE varchar(20) USING codesal::text;
UPDATE salle SET codesal = 'SALL-' || lpad(codesal,3,'0');

-- convert occuper columns and update to match new formatted ids
ALTER TABLE occuper ALTER COLUMN codeprof TYPE varchar(20) USING codeprof::text;
ALTER TABLE occuper ALTER COLUMN codesal TYPE varchar(20) USING codesal::text;
UPDATE occuper SET codeprof = 'PROF-' || lpad(codeprof,3,'0');
UPDATE occuper SET codesal = 'SALL-' || lpad(codesal,3,'0');

-- recreate primary keys and foreign keys
ALTER TABLE prof ADD CONSTRAINT prof_pkey PRIMARY KEY (codeprof);
ALTER TABLE salle ADD CONSTRAINT salle_pkey PRIMARY KEY (codesal);
ALTER TABLE occuper ADD CONSTRAINT occuper_pkey PRIMARY KEY (codeprof, codesal, date);
ALTER TABLE occuper ADD CONSTRAINT occuper_codeprof_fkey FOREIGN KEY (codeprof) REFERENCES prof(codeprof) ON DELETE CASCADE ON UPDATE CASCADE;
ALTER TABLE occuper ADD CONSTRAINT occuper_codesal_fkey FOREIGN KEY (codesal) REFERENCES salle(codesal) ON DELETE CASCADE ON UPDATE CASCADE;

COMMIT;

-- show new types
SELECT table_name, column_name, data_type FROM information_schema.columns WHERE table_name IN ('prof','salle','occuper') ORDER BY table_name, column_name;

-- show occuper constraints
SELECT conname, pg_get_constraintdef(oid) FROM pg_constraint WHERE conrelid = 'occuper'::regclass;
