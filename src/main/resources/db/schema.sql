-- Schema for GestionSalleDeClasse
BEGIN;

DROP TABLE IF EXISTS occuper;
DROP TABLE IF EXISTS prof;
DROP TABLE IF EXISTS salle;

CREATE TABLE prof (
  codeprof VARCHAR(20) PRIMARY KEY,
  nom VARCHAR(100) NOT NULL,
  prenom VARCHAR(100),
  grade VARCHAR(50)
);

CREATE TABLE salle (
  codesal VARCHAR(20) PRIMARY KEY,
  designation VARCHAR(150) NOT NULL
);

CREATE TABLE occuper (
  codeprof VARCHAR(20) NOT NULL,
  codesal VARCHAR(20) NOT NULL,
  date DATE NOT NULL,
  heureDebut TIME NOT NULL,
  heureFin TIME NOT NULL,
  libere BOOLEAN DEFAULT FALSE,
  PRIMARY KEY (codeprof, codesal, date, heureDebut, heureFin),
  CONSTRAINT fk_occuper_prof FOREIGN KEY (codeprof) REFERENCES prof(codeprof) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_occuper_salle FOREIGN KEY (codesal) REFERENCES salle(codesal) ON DELETE CASCADE ON UPDATE CASCADE
);

CREATE INDEX idx_prof_nom ON prof(nom);

COMMIT;
