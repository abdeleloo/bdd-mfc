-- ============================================================
-- BASE DE DONNEES : mfc (Maison de Formation Continue)
-- Projet BTS SIO SLAM - Java Swing + PHP MVC + MySQL
-- XAMPP / phpMyAdmin
-- Encodage : UTF-8 (utf8mb4)
-- ============================================================
-- ORDRE DE CREATION OBLIGATOIRE (respect des cles etrangeres) :
-- 1. utilisateurs
-- 2. categories
-- 3. formateurs
-- 4. formations     (FK -> categories, formateurs)
-- 5. apprenants
-- 6. sessions       (FK -> formations)
-- 7. inscriptions   (FK -> apprenants, sessions)
-- ============================================================

-- Suppression de la base si elle existe deja (reset complet)
DROP DATABASE IF EXISTS mfc;

-- Creation de la base avec encodage UTF-8 complet
CREATE DATABASE mfc
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

-- Selection de la base
USE mfc;

-- Encodage de la session courante
SET NAMES 'utf8mb4';
SET CHARACTER SET utf8mb4;

-- ============================================================
-- TABLE 1 : utilisateurs
-- Comptes de connexion a l'application (Java ou PHP)
-- ============================================================
CREATE TABLE utilisateurs (
  id_utilisateur INT           NOT NULL AUTO_INCREMENT,
  login          VARCHAR(50)   NOT NULL,
  password       VARCHAR(255)  NOT NULL,
  role           ENUM('utilisateur','admin','formateur')
                               NOT NULL DEFAULT 'utilisateur',
  PRIMARY KEY (id_utilisateur),
  UNIQUE KEY uk_login (login)      -- Evite les doublons de login
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 2 : categories
-- Categories de formations (ex : Informatique, Reseau...)
-- ============================================================
CREATE TABLE categories (
  id_categorie INT          NOT NULL AUTO_INCREMENT,
  nom          VARCHAR(100) NOT NULL,
  description  TEXT         NULL,
  PRIMARY KEY (id_categorie)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 3 : formateurs
-- Intervenants pouvant animer des formations
-- Champs adresse complets pour Java GestionFormateurs
-- ============================================================
CREATE TABLE formateurs (
  id_formateur INT          NOT NULL AUTO_INCREMENT,
  nom          VARCHAR(100) NOT NULL,
  prenom       VARCHAR(100) NOT NULL,
  email        VARCHAR(150) NULL,
  telephone    VARCHAR(20)  NULL,
  num_rue      VARCHAR(10)  NULL,
  nom_rue      VARCHAR(200) NULL,
  code_postal  VARCHAR(10)  NULL,
  ville        VARCHAR(100) NULL,
  PRIMARY KEY (id_formateur),
  UNIQUE KEY uk_email_form (email)  -- Email unique si renseigne
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 4 : formations
-- Catalogue des formations disponibles
-- Depend de : categories, formateurs
-- ============================================================
CREATE TABLE formations (
  id_formation INT            NOT NULL AUTO_INCREMENT,
  titre        VARCHAR(200)   NOT NULL,
  prix         DECIMAL(8,2)   NOT NULL DEFAULT 0.00,
  categorie_id INT            NOT NULL,
  formateur_id INT            NOT NULL,
  PRIMARY KEY (id_formation),
  CONSTRAINT fk_form_categorie
    FOREIGN KEY (categorie_id) REFERENCES categories (id_categorie)
    ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT fk_form_formateur
    FOREIGN KEY (formateur_id) REFERENCES formateurs (id_formateur)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 5 : apprenants
-- Stagiaires pouvant s'inscrire aux sessions
-- Champs adresse complets comme formateurs
-- ============================================================
CREATE TABLE apprenants (
  id_apprenant INT          NOT NULL AUTO_INCREMENT,
  nom          VARCHAR(100) NOT NULL,
  prenom       VARCHAR(100) NOT NULL,
  email        VARCHAR(150) NULL,
  telephone    VARCHAR(20)  NULL,
  num_rue      VARCHAR(10)  NULL,
  nom_rue      VARCHAR(200) NULL,
  code_postal  VARCHAR(10)  NULL,
  ville        VARCHAR(100) NULL,
  PRIMARY KEY (id_apprenant),
  UNIQUE KEY uk_email_app (email)   -- Email unique si renseigne
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 6 : sessions
-- Planification d'une formation (dates + salle)
-- Depend de : formations
-- ============================================================
CREATE TABLE sessions (
  id_session   INT          NOT NULL AUTO_INCREMENT,
  formation_id INT          NOT NULL,
  date_debut   DATE         NOT NULL,
  date_fin     DATE         NOT NULL,
  salle        VARCHAR(100) NOT NULL,
  PRIMARY KEY (id_session),
  CONSTRAINT fk_sess_formation
    FOREIGN KEY (formation_id) REFERENCES formations (id_formation)
    ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- TABLE 7 : inscriptions
-- Liaison apprenant <-> session (table de jointure)
-- Depend de : apprenants, sessions
-- ON DELETE CASCADE : si apprenant ou session supprime,
--   les inscriptions liees sont automatiquement supprimees
-- ============================================================
CREATE TABLE inscriptions (
  id_inscription   INT  NOT NULL AUTO_INCREMENT,
  apprenant_id     INT  NOT NULL,
  session_id       INT  NOT NULL,
  date_inscription DATE NOT NULL,
  PRIMARY KEY (id_inscription),
  UNIQUE KEY uk_inscription (apprenant_id, session_id), -- Empêche le doublon
  CONSTRAINT fk_insc_apprenant
    FOREIGN KEY (apprenant_id) REFERENCES apprenants (id_apprenant)
    ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT fk_insc_session
    FOREIGN KEY (session_id) REFERENCES sessions (id_session)
    ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ============================================================
-- DONNEES DE TEST
-- ============================================================

-- ---- Utilisateurs (3 comptes) ----
-- Mot de passe en clair pour le TP
-- En production : utiliser password_hash() en PHP ou bcrypt
INSERT INTO utilisateurs (login, password, role) VALUES
  ('admin',      'admin123',  'admin'),
  ('formateur1', 'form123',   'formateur'),
  ('stagiaire1', 'stag123',   'utilisateur');

-- ---- Categories (5 categories) ----
INSERT INTO categories (nom, description) VALUES
  ('Informatique',      'Programmation, algorithmes et developpement logiciel'),
  ('Reseau',            'Administration reseau, securite et infrastructures'),
  ('Base de donnees',   'Conception, administration et requetage SQL'),
  ('Developpement web', 'HTML, CSS, JavaScript, PHP et frameworks modernes'),
  ('Bureautique',       'Suite Office, Excel avance, Word et PowerPoint');

-- ---- Formateurs (4 formateurs avec adresse complete) ----
INSERT INTO formateurs (nom, prenom, email, telephone, num_rue, nom_rue, code_postal, ville) VALUES
  ('Martin',   'Alice',  'a.martin@mfc.fr',   '0611111111', '12',  'Rue de la Paix',         '75001', 'Paris'),
  ('Dupont',   'Bob',    'b.dupont@mfc.fr',   '0622222222', '5',   'Avenue Jean Jaures',     '69003', 'Lyon'),
  ('Bernard',  'Claire', 'c.bernard@mfc.fr',  '0633333333', '28',  'Cours Victor Hugo',      '33000', 'Bordeaux'),
  ('Rousseau', 'David',  'd.rousseau@mfc.fr', '0644444444', '3',   'Boulevard Michelet',     '13008', 'Marseille');

-- ---- Formations (6 formations) ----
-- categorie_id : 1=Informatique, 2=Reseau, 3=BDD, 4=Web, 5=Bureautique
-- formateur_id : 1=Alice Martin, 2=Bob Dupont, 3=Claire Bernard, 4=David Rousseau
INSERT INTO formations (titre, prix, categorie_id, formateur_id) VALUES
  ('Java Avance',            1200.00, 1, 1),
  ('Reseaux Cisco CCNA',      950.00, 2, 2),
  ('MySQL Complet',           800.00, 3, 3),
  ('JavaScript et Node.js',  1100.00, 4, 1),
  ('Excel Expert',            450.00, 5, 4),
  ('PHP et Laravel',          980.00, 4, 3);

-- ---- Apprenants (6 stagiaires avec adresse complete) ----
INSERT INTO apprenants (nom, prenom, email, telephone, num_rue, nom_rue, code_postal, ville) VALUES
  ('Lefevre',  'Marie',   'm.lefevre@mail.fr',  '0612345678', '7',  'Rue des Lilas',           '75020', 'Paris'),
  ('Moreau',   'Thomas',  't.moreau@mail.fr',   '0623456789', '14', 'Impasse du Moulin',       '69007', 'Lyon'),
  ('Simon',    'Julie',   'j.simon@mail.fr',    '0634567890', '2',  'Place Bellecour',         '69002', 'Lyon'),
  ('Lambert',  'Nicolas', 'n.lambert@mail.fr',  '0645678901', '31', 'Rue Nationale',           '59000', 'Lille'),
  ('Girard',   'Emma',    'e.girard@mail.fr',   '0656789012', '9',  'Avenue de la Gare',       '33100', 'Bordeaux'),
  ('Fontaine', 'Lucas',   'l.fontaine@mail.fr', '0667890123', '45', 'Boulevard des Capucines', '13001', 'Marseille');

-- ---- Sessions (5 sessions planifiees) ----
-- formation_id : 1=Java, 2=Cisco, 3=MySQL, 4=JavaScript, 5=Excel
INSERT INTO sessions (formation_id, date_debut, date_fin, salle) VALUES
  (1, '2025-06-02', '2025-06-06', 'Salle A101'),
  (2, '2025-06-09', '2025-06-13', 'Salle B202'),
  (3, '2025-06-16', '2025-06-18', 'Salle A101'),
  (4, '2025-07-01', '2025-07-05', 'Salle C303'),
  (5, '2025-07-07', '2025-07-08', 'Salle B202');

-- ---- Inscriptions (8 inscriptions) ----
-- apprenant_id : 1=Marie, 2=Thomas, 3=Julie, 4=Nicolas, 5=Emma, 6=Lucas
-- session_id   : 1=Java, 2=Cisco, 3=MySQL, 4=JavaScript, 5=Excel
INSERT INTO inscriptions (apprenant_id, session_id, date_inscription) VALUES
  (1, 1, '2025-05-10'),
  (2, 1, '2025-05-11'),
  (3, 2, '2025-05-12'),
  (4, 3, '2025-05-13'),
  (5, 3, '2025-05-14'),
  (1, 4, '2025-05-15'),
  (6, 4, '2025-05-15'),
  (2, 5, '2025-05-16');

-- ============================================================
-- VERIFICATION APRES IMPORTATION
-- Lancer ces requetes pour verifier que tout est correct
-- ============================================================

-- Nombre de lignes par table
SELECT 'utilisateurs'  AS table_name, COUNT(*) AS nb_lignes FROM utilisateurs  UNION ALL
SELECT 'categories',                  COUNT(*)              FROM categories            UNION ALL
SELECT 'formateurs',                  COUNT(*)              FROM formateurs            UNION ALL
SELECT 'formations',                  COUNT(*)              FROM formations            UNION ALL
SELECT 'apprenants',                  COUNT(*)              FROM apprenants            UNION ALL
SELECT 'sessions',                    COUNT(*)              FROM sessions              UNION ALL
SELECT 'inscriptions',                COUNT(*)              FROM inscriptions;

-- Formations avec categorie et formateur (test des jointures)
SELECT f.titre, f.prix,
       c.nom                          AS categorie,
       CONCAT(fr.prenom, ' ', fr.nom) AS formateur
FROM   formations f
JOIN   categories  c  ON f.categorie_id = c.id_categorie
JOIN   formateurs  fr ON f.formateur_id = fr.id_formateur
ORDER  BY f.titre;

-- Inscriptions completes (4 tables jointes - utilise dans GestionInscriptions.java)
SELECT i.id_inscription,
       CONCAT(a.prenom, ' ', a.nom)   AS stagiaire,
       f.titre                         AS formation,
       s.date_debut,
       s.salle,
       i.date_inscription
FROM   inscriptions i
JOIN   apprenants  a ON i.apprenant_id = a.id_apprenant
JOIN   sessions    s ON i.session_id   = s.id_session
JOIN   formations  f ON s.formation_id = f.id_formation
ORDER  BY i.date_inscription;

-- Test connexion LoginForm (Java) ou AuthController (PHP)
SELECT login, role
FROM   utilisateurs
WHERE  login    = 'admin'
AND    password = 'admin123';
-- Resultat attendu : 1 ligne -> login='admin', role='admin'

-- Message de fin
SELECT 'Base mfc creee et peuplee avec succes !' AS message;
