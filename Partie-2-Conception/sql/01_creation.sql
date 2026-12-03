-- =============================================================================
-- 01_creation.sql — Création du schéma physique PostgreSQL 14 (22 tables)
-- Projet Base de Données L3 MIAGE 2026-2027 — Gestion des CSE
-- Issu directement du modèle relationnel (Cours124-142.pdf, slides 132-137)
-- =============================================================================

DROP SCHEMA IF EXISTS cse CASCADE;
CREATE SCHEMA cse;
SET search_path TO cse, public;

-- 1. Universite (ou organisme de recherche d'origine)
CREATE TABLE universite (
    id_universite   SERIAL PRIMARY KEY,
    nom_universite  VARCHAR(150) NOT NULL UNIQUE,
    ville           VARCHAR(80)  NOT NULL
);

-- 2. Discipline (section CNU)
CREATE TABLE discipline (
    num_section_cnu     INTEGER PRIMARY KEY,
    intitule_discipline VARCHAR(150) NOT NULL UNIQUE
);

-- 3. Personne (identité unique : candidat, membre de CSE, auteur)
--    Le grade est historisé dans `historique_grade` (aucune redondance).
CREATE TABLE personne (
    id_personne     SERIAL PRIMARY KEY,
    nom             VARCHAR(80)  NOT NULL,
    prenom          VARCHAR(80)  NOT NULL,
    email           VARCHAR(150) NOT NULL UNIQUE,
    id_universite   INTEGER REFERENCES universite(id_universite)
);

-- 4. HistoriqueGrade (historisation complète du grade sur 12 ans)
CREATE TABLE historique_grade (
    id_historique_grade SERIAL PRIMARY KEY,
    corps               VARCHAR(20) NOT NULL,
    date_debut_grade    DATE        NOT NULL,
    date_fin_grade      DATE,
    id_personne         INTEGER     NOT NULL REFERENCES personne(id_personne),
    UNIQUE (id_personne, date_debut_grade)
);

-- 5. Diplome (avec date prévisionnelle de soutenance pour doctorat en cours ATER)
CREATE TABLE diplome (
    id_diplome            SERIAL PRIMARY KEY,
    type_diplome          VARCHAR(20)  NOT NULL,
    statut_diplome        VARCHAR(15)  NOT NULL,
    date_obtention        DATE,
    date_soutenance_prevue DATE,
    etablissement         VARCHAR(150) NOT NULL,
    id_personne           INTEGER      NOT NULL REFERENCES personne(id_personne),
    num_section_cnu       INTEGER      NOT NULL REFERENCES discipline(num_section_cnu)
);

-- 6. Qualification CNU (valable 4 ans)
CREATE TABLE qualification (
    id_qualification SERIAL PRIMARY KEY,
    corps_qualifie   VARCHAR(10) NOT NULL,
    date_debut       DATE        NOT NULL,
    date_fin         DATE        NOT NULL,
    id_personne      INTEGER     NOT NULL REFERENCES personne(id_personne),
    num_section_cnu  INTEGER     NOT NULL REFERENCES discipline(num_section_cnu)
);

-- 7. Publication
CREATE TABLE publication (
    id_publication     SERIAL PRIMARY KEY,
    titre              VARCHAR(250) NOT NULL,
    type_support       VARCHAR(20)  NOT NULL,
    nom_support        VARCHAR(200) NOT NULL,
    annee_parution     INTEGER      NOT NULL,
    est_internationale BOOLEAN      NOT NULL DEFAULT TRUE
);

-- 8. EstAuteur (association N:M Personne <-> Publication)
CREATE TABLE est_auteur (
    id_personne     INTEGER NOT NULL REFERENCES personne(id_personne),
    id_publication  INTEGER NOT NULL REFERENCES publication(id_publication),
    ordre_auteur    INTEGER NOT NULL DEFAULT 1,
    PRIMARY KEY (id_personne, id_publication)
);

-- 9. Enseignement (CV)
CREATE TABLE enseignement (
    id_enseignement SERIAL PRIMARY KEY,
    intitule_cours  VARCHAR(200) NOT NULL,
    niveau          VARCHAR(50)  NOT NULL,
    volume_horaire  INTEGER      NOT NULL,
    annee_univ      VARCHAR(15)  NOT NULL,
    etablissement   VARCHAR(150) NOT NULL,
    id_personne     INTEGER      NOT NULL REFERENCES personne(id_personne)
);

-- 10. ChargeAdministrative (CV)
CREATE TABLE charge_administrative (
    id_charge       SERIAL PRIMARY KEY,
    intitule_charge VARCHAR(200) NOT NULL,
    annee_debut     INTEGER      NOT NULL,
    annee_fin       INTEGER,
    etablissement   VARCHAR(150) NOT NULL,
    id_personne     INTEGER      NOT NULL REFERENCES personne(id_personne)
);

-- 11. CSE (Commission de Spécialistes d'Établissement)
CREATE TABLE cse (
    id_cse          SERIAL PRIMARY KEY,
    code_cse        VARCHAR(40) NOT NULL UNIQUE,
    date_creation   DATE        NOT NULL,
    id_universite   INTEGER     NOT NULL REFERENCES universite(id_universite),
    num_section_cnu INTEGER     NOT NULL REFERENCES discipline(num_section_cnu),
    UNIQUE (id_universite, num_section_cnu)
);

-- 12. Mandat (élu pour 4 ans)
CREATE TABLE mandat (
    id_mandat         SERIAL PRIMARY KEY,
    date_debut_mandat DATE    NOT NULL,
    date_fin_mandat   DATE    NOT NULL,
    id_cse            INTEGER NOT NULL REFERENCES cse(id_cse),
    UNIQUE (id_cse, date_debut_mandat)
);

-- 13. Siege (composition d'une CSE pour un mandat : 24 titulaires + suppléants + bureau)
CREATE TABLE siege (
    id_mandat       INTEGER     NOT NULL REFERENCES mandat(id_mandat),
    id_personne     INTEGER     NOT NULL REFERENCES personne(id_personne),
    statut_membre   VARCHAR(15) NOT NULL,
    college         VARCHAR(10) NOT NULL,
    role_bureau     VARCHAR(20) NOT NULL DEFAULT 'Aucun',
    PRIMARY KEY (id_mandat, id_personne)
);

-- 14. Supplee (association ternaire Mandat + Titulaire + Suppléant)
CREATE TABLE supplee (
    id_mandat     INTEGER NOT NULL,
    id_titulaire  INTEGER NOT NULL,
    id_suppleant  INTEGER NOT NULL,
    PRIMARY KEY (id_mandat, id_titulaire),
    UNIQUE (id_mandat, id_suppleant),
    FOREIGN KEY (id_mandat, id_titulaire) REFERENCES siege(id_mandat, id_personne),
    FOREIGN KEY (id_mandat, id_suppleant) REFERENCES siege(id_mandat, id_personne)
);

-- 15. Poste ouvert au recrutement (rattaché au mandat actif de la CSE)
CREATE TABLE poste (
    id_poste          SERIAL PRIMARY KEY,
    reference_poste   VARCHAR(50)  NOT NULL UNIQUE,
    type_poste        VARCHAR(10)  NOT NULL,
    annee_recrutement INTEGER      NOT NULL,
    profil_poste      VARCHAR(200) NOT NULL,
    id_mandat         INTEGER      NOT NULL REFERENCES mandat(id_mandat)
);

-- 16. Candidature
CREATE TABLE candidature (
    id_candidature    SERIAL PRIMARY KEY,
    date_depot        DATE        NOT NULL,
    admis_audition    BOOLEAN,
    resultat_audition VARCHAR(100),
    rang_classement   INTEGER,
    decision_candidat VARCHAR(15) NOT NULL DEFAULT 'EnAttente',
    id_personne       INTEGER     NOT NULL REFERENCES personne(id_personne),
    id_poste          INTEGER     NOT NULL REFERENCES poste(id_poste),
    UNIQUE (id_personne, id_poste)
);

-- 17. Reunion (3 réunions obligatoires : Preselection < Audition < SelectionClassement)
CREATE TABLE reunion (
    id_reunion    SERIAL PRIMARY KEY,
    type_reunion  VARCHAR(25)  NOT NULL,
    date_reunion  DATE         NOT NULL,
    annee_session INTEGER      NOT NULL,
    lieu          VARCHAR(150) NOT NULL,
    id_mandat     INTEGER      NOT NULL REFERENCES mandat(id_mandat)
);

-- 18. TraitePoste (association N:M Reunion <-> Poste)
CREATE TABLE traite_poste (
    id_reunion INTEGER NOT NULL REFERENCES reunion(id_reunion),
    id_poste   INTEGER NOT NULL REFERENCES poste(id_poste),
    PRIMARY KEY (id_reunion, id_poste)
);

-- 19. ParticipeReunion (présences, absences, commission d'audition / auditeurs libres)
CREATE TABLE participe_reunion (
    id_reunion       INTEGER     NOT NULL REFERENCES reunion(id_reunion),
    id_personne      INTEGER     NOT NULL REFERENCES personne(id_personne),
    est_present      BOOLEAN     NOT NULL,
    qualite_audition VARCHAR(20) NOT NULL DEFAULT 'Standard',
    PRIMARY KEY (id_reunion, id_personne)
);

-- 20. Rapport (exactement 2 rapports distincts par candidature)
CREATE TABLE rapport (
    id_rapport       SERIAL PRIMARY KEY,
    date_redaction   DATE        NOT NULL,
    conclusion       VARCHAR(25) NOT NULL,
    est_avis_negatif BOOLEAN     NOT NULL,
    commentaire      TEXT,
    id_candidature   INTEGER     NOT NULL REFERENCES candidature(id_candidature),
    id_rapporteur    INTEGER     NOT NULL REFERENCES personne(id_personne),
    id_presentateur  INTEGER     REFERENCES personne(id_personne),
    UNIQUE (id_candidature, id_rapporteur)
);

-- 21. TourVote (tours de vote de la 3e réunion pour chaque rang 1..5 d'un poste)
CREATE TABLE tour_vote (
    id_tour_vote SERIAL PRIMARY KEY,
    rang_vise    INTEGER NOT NULL,
    numero_tour  INTEGER NOT NULL,
    id_poste     INTEGER NOT NULL REFERENCES poste(id_poste),
    id_reunion   INTEGER NOT NULL REFERENCES reunion(id_reunion),
    UNIQUE (id_poste, rang_vise, numero_tour)
);

-- 22. ObtientVoix (résultat de chaque candidat à chaque tour de vote)
CREATE TABLE obtient_voix (
    id_tour_vote   INTEGER NOT NULL REFERENCES tour_vote(id_tour_vote),
    id_candidature INTEGER NOT NULL REFERENCES candidature(id_candidature),
    nb_voix        INTEGER NOT NULL,
    PRIMARY KEY (id_tour_vote, id_candidature)
);
