-- =============================================================================
-- 02_contraintes.sql — Contraintes CHECK, index uniques partiels, triggers PL/pgSQL,
-- conservation complète 12 ans et confidentialité réelle par rôles PostgreSQL
-- =============================================================================

SET search_path TO cse, public;

-- =============================================================================
-- 1. CONTRAINTES DE DOMAINE ET DE COHÉRENCE INTRA-TABLE (CHECK)
-- =============================================================================

ALTER TABLE discipline
    ADD CONSTRAINT chk_cnu_positif CHECK (num_section_cnu BETWEEN 1 AND 99);

ALTER TABLE historique_grade
    ADD CONSTRAINT chk_grade_corps CHECK (
        corps IN ('Doctorant', 'ATER', 'MC', 'CR', 'PR', 'DR', 'Autre')
    ),
    ADD CONSTRAINT chk_grade_dates CHECK (
        date_fin_grade IS NULL OR date_fin_grade > date_debut_grade
    );

ALTER TABLE diplome
    ADD CONSTRAINT chk_diplome_type CHECK (type_diplome IN ('Doctorat', 'HDR')),
    ADD CONSTRAINT chk_diplome_statut CHECK (statut_diplome IN ('EnCours', 'Obtenu')),
    ADD CONSTRAINT chk_diplome_dates CHECK (
        (statut_diplome = 'Obtenu' AND date_obtention IS NOT NULL AND date_soutenance_prevue IS NULL)
        OR (statut_diplome = 'EnCours' AND type_diplome = 'Doctorat'
            AND date_obtention IS NULL AND date_soutenance_prevue IS NOT NULL)
    );

ALTER TABLE qualification
    ADD CONSTRAINT chk_qualif_corps CHECK (corps_qualifie IN ('MC', 'PR')),
    ADD CONSTRAINT chk_qualif_4ans CHECK (date_fin = (date_debut + INTERVAL '4 years')::DATE);

ALTER TABLE publication
    ADD CONSTRAINT chk_pub_support CHECK (type_support IN ('Revue', 'Congres')),
    ADD CONSTRAINT chk_pub_annee CHECK (annee_parution BETWEEN 1950 AND 2100);

ALTER TABLE est_auteur
    ADD CONSTRAINT chk_ordre_auteur CHECK (ordre_auteur >= 1);

ALTER TABLE enseignement
    ADD CONSTRAINT chk_ens_heures CHECK (volume_horaire > 0);

ALTER TABLE charge_administrative
    ADD CONSTRAINT chk_charge_annees CHECK (annee_fin IS NULL OR annee_fin >= annee_debut);

ALTER TABLE mandat
    ADD CONSTRAINT chk_mandat_4ans CHECK (
        date_fin_mandat = (date_debut_mandat + INTERVAL '4 years')::DATE
    );

ALTER TABLE siege
    ADD CONSTRAINT chk_siege_statut CHECK (statut_membre IN ('Titulaire', 'Suppleant')),
    ADD CONSTRAINT chk_siege_college CHECK (college IN ('PR_DR', 'MC_CR')),
    ADD CONSTRAINT chk_siege_bureau CHECK (
        role_bureau IN ('President', 'VicePresident', 'Assesseur', 'Aucun')
    ),
    ADD CONSTRAINT chk_bureau_titulaire CHECK (
        role_bureau = 'Aucun' OR statut_membre = 'Titulaire'
    );

ALTER TABLE supplee
    ADD CONSTRAINT chk_supplee_distincts CHECK (id_titulaire <> id_suppleant);

ALTER TABLE poste
    ADD CONSTRAINT chk_poste_type CHECK (type_poste IN ('ATER', 'MC', 'PR')),
    ADD CONSTRAINT chk_poste_annee CHECK (annee_recrutement BETWEEN 2000 AND 2100);

ALTER TABLE candidature
    ADD CONSTRAINT chk_cand_rang CHECK (rang_classement IS NULL OR rang_classement BETWEEN 1 AND 5),
    ADD CONSTRAINT chk_cand_decision CHECK (decision_candidat IN ('EnAttente', 'Accepte', 'Refuse'));

ALTER TABLE reunion
    ADD CONSTRAINT chk_reunion_type CHECK (
        type_reunion IN ('Preselection', 'Audition', 'SelectionClassement')
    );

ALTER TABLE participe_reunion
    ADD CONSTRAINT chk_participe_qualite CHECK (
        qualite_audition IN ('Standard', 'MembreAudition', 'AuditeurLibre')
    );

ALTER TABLE rapport
    ADD CONSTRAINT chk_rapport_conclusion CHECK (
        conclusion IN (
            'TresFavorable', 'Favorable', 'Mitige', 'Reserve', 'AAuditionner', 'Defavorable'
        )
    ),
    ADD CONSTRAINT chk_rapport_defavorable_negatif CHECK (
        conclusion <> 'Defavorable' OR est_avis_negatif = TRUE
    );

ALTER TABLE tour_vote
    ADD CONSTRAINT chk_vote_rang CHECK (rang_vise BETWEEN 1 AND 5),
    ADD CONSTRAINT chk_vote_tour CHECK (numero_tour >= 1);

ALTER TABLE obtient_voix
    ADD CONSTRAINT chk_voix_positif CHECK (nb_voix >= 0);

-- =============================================================================
-- 2. INDEX D'UNICITÉ PARTIELLE
-- =============================================================================

-- Au plus un grade actif (date_fin_grade IS NULL) par personne
CREATE UNIQUE INDEX uq_grade_actif_par_personne
    ON historique_grade (id_personne)
    WHERE date_fin_grade IS NULL;

-- Au plus un Président, un Vice-Président et un Assesseur par mandat de CSE (RG-12)
CREATE UNIQUE INDEX uq_bureau_role_par_mandat
    ON siege (id_mandat, role_bureau)
    WHERE role_bureau <> 'Aucun';

-- Au plus un candidat par rang (1 à 5) sur un même poste (RG-18)
CREATE UNIQUE INDEX uq_rang_par_poste
    ON candidature (id_poste, rang_classement)
    WHERE rang_classement IS NOT NULL;

-- Au plus un candidat affecté ('Accepte') par poste (RG-18)
CREATE UNIQUE INDEX uq_affecte_par_poste
    ON candidature (id_poste)
    WHERE decision_candidat = 'Accepte';

-- =============================================================================
-- 3. FONCTIONS UTILITAIRES MÉTIER
-- =============================================================================

-- 3.0 Grade d'une personne à une date donnée (historisation des grades)
CREATE OR REPLACE FUNCTION fn_corps_a_date(
    p_id_personne INTEGER,
    p_date        DATE DEFAULT CURRENT_DATE
) RETURNS VARCHAR(20) AS $$
DECLARE
    v_corps VARCHAR(20);
BEGIN
    SELECT corps INTO v_corps
    FROM historique_grade
    WHERE id_personne = p_id_personne
      AND date_debut_grade <= p_date
      AND (date_fin_grade IS NULL OR date_fin_grade >= p_date)
    ORDER BY date_debut_grade DESC
    LIMIT 1;
    RETURN v_corps;
END;
$$ LANGUAGE plpgsql STABLE;

-- 3.1 Validation complète d'un mandat (24 titulaires = 12 PR/DR + 12 MC/CR,
--     non uniquement DR/CR, extérieurs présents, bureau complet PR/PR/MC) (RG-10, RG-12)
CREATE OR REPLACE FUNCTION fn_verifier_mandat_complet(p_id_mandat INTEGER) RETURNS VOID AS $$
DECLARE
    v_nb_pr_dr      INTEGER;
    v_nb_mc_cr      INTEGER;
    v_nb_univ       INTEGER;
    v_nb_ext        INTEGER;
    v_nb_pres       INTEGER;
    v_nb_vp         INTEGER;
    v_nb_assesseur  INTEGER;
    v_date_deb      DATE;
    v_id_univ_cse   INTEGER;
BEGIN
    SELECT m.date_debut_mandat, c.id_universite
      INTO v_date_deb, v_id_univ_cse
    FROM mandat m JOIN cse c ON c.id_cse = m.id_cse
    WHERE m.id_mandat = p_id_mandat;

    SELECT
        COUNT(*) FILTER (WHERE s.statut_membre = 'Titulaire' AND s.college = 'PR_DR'),
        COUNT(*) FILTER (WHERE s.statut_membre = 'Titulaire' AND s.college = 'MC_CR'),
        COUNT(*) FILTER (WHERE s.statut_membre = 'Titulaire' AND fn_corps_a_date(s.id_personne, v_date_deb) IN ('PR', 'MC')),
        COUNT(*) FILTER (WHERE s.statut_membre = 'Titulaire' AND p.id_universite IS DISTINCT FROM v_id_univ_cse),
        COUNT(*) FILTER (WHERE s.role_bureau = 'President'),
        COUNT(*) FILTER (WHERE s.role_bureau = 'VicePresident'),
        COUNT(*) FILTER (WHERE s.role_bureau = 'Assesseur')
      INTO v_nb_pr_dr, v_nb_mc_cr, v_nb_univ, v_nb_ext, v_nb_pres, v_nb_vp, v_nb_assesseur
    FROM siege s
    JOIN personne p ON p.id_personne = s.id_personne
    WHERE s.id_mandat = p_id_mandat;

    IF v_nb_pr_dr <> 12 OR v_nb_mc_cr <> 12 THEN
        RAISE EXCEPTION 'RG-10 : Mandat % incomplet (% PR_DR, % MC_CR ; 12 + 12 = 24 titulaires exigés).',
            p_id_mandat, v_nb_pr_dr, v_nb_mc_cr;
    END IF;
    IF v_nb_univ = 0 THEN
        RAISE EXCEPTION 'RG-10 : Le mandat % ne peut pas être composé uniquement de DR et de CR.', p_id_mandat;
    END IF;
    IF v_nb_ext = 0 THEN
        RAISE EXCEPTION 'RG-10 : Le mandat % doit comporter au moins un membre extérieur à l''université.', p_id_mandat;
    END IF;
    IF v_nb_pres <> 1 OR v_nb_vp <> 1 OR v_nb_assesseur <> 1 THEN
        RAISE EXCEPTION 'RG-12 : Bureau incomplet pour le mandat % (Président=%, VP=%, Assesseur=%).',
            p_id_mandat, v_nb_pres, v_nb_vp, v_nb_assesseur;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- =============================================================================
-- 4. DÉCLENCHEURS PL/pgSQL — RÈGLES MÉTIER INTER-TABLES
-- =============================================================================

-- 4.1 Non-chevauchement des périodes dans HistoriqueGrade
CREATE OR REPLACE FUNCTION fn_verif_historique_grade() RETURNS TRIGGER AS $$
BEGIN
    IF EXISTS (
        SELECT 1 FROM historique_grade h
        WHERE h.id_personne = NEW.id_personne
          AND h.id_historique_grade <> COALESCE(NEW.id_historique_grade, -1)
          AND daterange(h.date_debut_grade, COALESCE(h.date_fin_grade, 'infinity'::DATE), '[]')
              && daterange(NEW.date_debut_grade, COALESCE(NEW.date_fin_grade, 'infinity'::DATE), '[]')
    ) THEN
        RAISE EXCEPTION 'HistoriqueGrade : chevauchement de périodes de grade pour la personne %.', NEW.id_personne;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_historique_grade
    BEFORE INSERT OR UPDATE ON historique_grade
    FOR EACH ROW EXECUTE FUNCTION fn_verif_historique_grade();

-- 4.2 Cohérence de Siege : collège = grade à la date du mandat, bureau = PR/PR/MC,
--     max 12 titulaires par collège, non uniquement DR/CR (RG-10, RG-12)
CREATE OR REPLACE FUNCTION fn_verif_siege() RETURNS TRIGGER AS $$
DECLARE
    v_date_deb              DATE;
    v_corps                 VARCHAR(20);
    v_nb_titulaires         INTEGER;
    v_nb_univ_dans_college  INTEGER;
BEGIN
    SELECT date_debut_mandat INTO v_date_deb
    FROM mandat WHERE id_mandat = NEW.id_mandat;

    v_corps := fn_corps_a_date(NEW.id_personne, v_date_deb);
    IF v_corps IS NULL THEN
        RAISE EXCEPTION 'RG-10 : Aucun grade historisé pour la personne % à la date du mandat (%).',
            NEW.id_personne, v_date_deb;
    END IF;

    IF NEW.college = 'PR_DR' AND v_corps NOT IN ('PR', 'DR') THEN
        RAISE EXCEPTION 'RG-10 : Un membre du collège PR_DR doit être PR ou DR (reçu : %).', v_corps;
    END IF;
    IF NEW.college = 'MC_CR' AND v_corps NOT IN ('MC', 'CR') THEN
        RAISE EXCEPTION 'RG-10 : Un membre du collège MC_CR doit être MC ou CR (reçu : %).', v_corps;
    END IF;

    IF NEW.role_bureau IN ('President', 'VicePresident') AND v_corps <> 'PR' THEN
        RAISE EXCEPTION 'RG-12 : Le % doit obligatoirement être un Professeur (PR), reçu : %.',
            NEW.role_bureau, v_corps;
    END IF;
    IF NEW.role_bureau = 'Assesseur' AND v_corps <> 'MC' THEN
        RAISE EXCEPTION 'RG-12 : L''Assesseur doit obligatoirement être un Maître de conférences (MC), reçu : %.',
            v_corps;
    END IF;

    IF NEW.statut_membre = 'Titulaire' THEN
        SELECT COUNT(*) INTO v_nb_titulaires
        FROM siege
        WHERE id_mandat = NEW.id_mandat
          AND college = NEW.college
          AND statut_membre = 'Titulaire'
          AND id_personne <> NEW.id_personne;

        IF v_nb_titulaires >= 12 THEN
            RAISE EXCEPTION 'RG-10 : Le mandat % compte déjà 12 titulaires dans le collège %.',
                NEW.id_mandat, NEW.college;
        END IF;

        IF v_nb_titulaires = 11 AND v_corps IN ('DR', 'CR') THEN
            SELECT COUNT(*) INTO v_nb_univ_dans_college
            FROM siege s
            WHERE s.id_mandat = NEW.id_mandat
              AND s.college = NEW.college
              AND s.statut_membre = 'Titulaire'
              AND s.id_personne <> NEW.id_personne
              AND fn_corps_a_date(s.id_personne, v_date_deb) IN ('PR', 'MC');

            IF v_nb_univ_dans_college = 0 THEN
                RAISE EXCEPTION 'RG-10 : Un collège ne peut pas être composé uniquement de DR ou de CR.';
            END IF;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_siege
    BEFORE INSERT OR UPDATE ON siege
    FOR EACH ROW EXECUTE FUNCTION fn_verif_siege();

-- 4.3 Cohérence de Supplee : titulaire/suppléant de même collège dans le même mandat (RG-13)
CREATE OR REPLACE FUNCTION fn_verif_supplee() RETURNS TRIGGER AS $$
DECLARE
    v_statut_tit VARCHAR(15);
    v_col_tit    VARCHAR(10);
    v_statut_sup VARCHAR(15);
    v_col_sup    VARCHAR(10);
BEGIN
    SELECT statut_membre, college INTO v_statut_tit, v_col_tit
    FROM siege WHERE id_mandat = NEW.id_mandat AND id_personne = NEW.id_titulaire;

    SELECT statut_membre, college INTO v_statut_sup, v_col_sup
    FROM siege WHERE id_mandat = NEW.id_mandat AND id_personne = NEW.id_suppleant;

    IF v_statut_tit <> 'Titulaire' THEN
        RAISE EXCEPTION 'RG-13 : La personne % n''est pas titulaire dans le mandat %.', NEW.id_titulaire, NEW.id_mandat;
    END IF;
    IF v_statut_sup <> 'Suppleant' THEN
        RAISE EXCEPTION 'RG-13 : La personne % n''est pas suppléante dans le mandat %.', NEW.id_suppleant, NEW.id_mandat;
    END IF;
    IF v_col_tit <> v_col_sup THEN
        RAISE EXCEPTION 'RG-13 : Le suppléant (%) et le titulaire (%) doivent être du même collège.', v_col_sup, v_col_tit;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_supplee
    BEFORE INSERT OR UPDATE ON supplee
    FOR EACH ROW EXECUTE FUNCTION fn_verif_supplee();

-- 4.4 Cohérence Poste/Mandat + mandat complet (24 titulaires + bureau) (RG-09, RG-10, RG-12)
CREATE OR REPLACE FUNCTION fn_verif_poste_mandat() RETURNS TRIGGER AS $$
DECLARE
    v_deb INTEGER;
    v_fin INTEGER;
BEGIN
    PERFORM fn_verifier_mandat_complet(NEW.id_mandat);

    SELECT EXTRACT(YEAR FROM date_debut_mandat)::INT,
           EXTRACT(YEAR FROM date_fin_mandat)::INT
      INTO v_deb, v_fin
    FROM mandat WHERE id_mandat = NEW.id_mandat;

    IF NEW.annee_recrutement < v_deb OR NEW.annee_recrutement > v_fin THEN
        RAISE EXCEPTION 'RG-09 : L''année de recrutement (%) est hors période du mandat (% - %).',
            NEW.annee_recrutement, v_deb, v_fin;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_poste_mandat
    BEFORE INSERT OR UPDATE ON poste
    FOR EACH ROW EXECUTE FUNCTION fn_verif_poste_mandat();

-- 4.5 Cohérence Reunion/Mandat + mandat complet + ordre chronologique dans TraitePoste (RG-14)
CREATE OR REPLACE FUNCTION fn_verif_reunion_mandat() RETURNS TRIGGER AS $$
DECLARE
    v_deb DATE;
    v_fin DATE;
BEGIN
    PERFORM fn_verifier_mandat_complet(NEW.id_mandat);

    SELECT date_debut_mandat, date_fin_mandat INTO v_deb, v_fin
    FROM mandat WHERE id_mandat = NEW.id_mandat;

    IF NEW.date_reunion < v_deb OR NEW.date_reunion > v_fin THEN
        RAISE EXCEPTION 'RG-14 : La date de réunion (%) est hors du mandat (% à %).',
            NEW.date_reunion, v_deb, v_fin;
    END IF;
    IF EXTRACT(YEAR FROM NEW.date_reunion)::INT <> NEW.annee_session THEN
        RAISE EXCEPTION 'RG-14 : L''année de session (%) ne correspond pas à la date de réunion (%).',
            NEW.annee_session, NEW.date_reunion;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_reunion_mandat
    BEFORE INSERT OR UPDATE ON reunion
    FOR EACH ROW EXECUTE FUNCTION fn_verif_reunion_mandat();

CREATE OR REPLACE FUNCTION fn_verif_traite_poste() RETURNS TRIGGER AS $$
DECLARE
    v_mandat_reun  INTEGER;
    v_mandat_poste INTEGER;
    v_type_reun    VARCHAR(25);
    v_date_reun    DATE;
    v_date_pres    DATE;
    v_date_aud     DATE;
    v_date_sel     DATE;
BEGIN
    SELECT id_mandat, type_reunion, date_reunion
      INTO v_mandat_reun, v_type_reun, v_date_reun
    FROM reunion WHERE id_reunion = NEW.id_reunion;

    SELECT id_mandat INTO v_mandat_poste
    FROM poste WHERE id_poste = NEW.id_poste;

    IF v_mandat_reun <> v_mandat_poste THEN
        RAISE EXCEPTION 'RG-14 : La réunion % et le poste % appartiennent à des mandats différents.',
            NEW.id_reunion, NEW.id_poste;
    END IF;

    -- Au plus une réunion de chaque type par poste
    IF EXISTS (
        SELECT 1 FROM traite_poste tp
        JOIN reunion r ON r.id_reunion = tp.id_reunion
        WHERE tp.id_poste = NEW.id_poste
          AND r.type_reunion = v_type_reun
          AND tp.id_reunion <> NEW.id_reunion
    ) THEN
        RAISE EXCEPTION 'RG-14 : Le poste % dispose déjà d''une réunion de type %.',
            NEW.id_poste, v_type_reun;
    END IF;

    -- Vérification de l'ordre chronologique strict : Preselection < Audition < SelectionClassement
    SELECT
        MAX(r.date_reunion) FILTER (WHERE r.type_reunion = 'Preselection'),
        MAX(r.date_reunion) FILTER (WHERE r.type_reunion = 'Audition'),
        MAX(r.date_reunion) FILTER (WHERE r.type_reunion = 'SelectionClassement')
      INTO v_date_pres, v_date_aud, v_date_sel
    FROM traite_poste tp
    JOIN reunion r ON r.id_reunion = tp.id_reunion
    WHERE tp.id_poste = NEW.id_poste
      AND tp.id_reunion <> NEW.id_reunion;

    IF v_type_reun = 'Preselection' THEN v_date_pres := v_date_reun; END IF;
    IF v_type_reun = 'Audition' THEN v_date_aud := v_date_reun; END IF;
    IF v_type_reun = 'SelectionClassement' THEN v_date_sel := v_date_reun; END IF;

    IF v_date_pres IS NOT NULL AND v_date_aud IS NOT NULL AND v_date_pres >= v_date_aud THEN
        RAISE EXCEPTION 'RG-14 : Ordre chronologique violé : Preselection (%) doit précéder Audition (%).',
            v_date_pres, v_date_aud;
    END IF;
    IF v_date_aud IS NOT NULL AND v_date_sel IS NOT NULL AND v_date_aud >= v_date_sel THEN
        RAISE EXCEPTION 'RG-14 : Ordre chronologique violé : Audition (%) doit précéder SelectionClassement (%).',
            v_date_aud, v_date_sel;
    END IF;
    IF v_date_pres IS NOT NULL AND v_date_sel IS NOT NULL AND v_date_pres >= v_date_sel THEN
        RAISE EXCEPTION 'RG-14 : Ordre chronologique violé : Preselection (%) doit précéder SelectionClassement (%).',
            v_date_pres, v_date_sel;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_traite_poste
    BEFORE INSERT OR UPDATE ON traite_poste
    FOR EACH ROW EXECUTE FUNCTION fn_verif_traite_poste();

-- 4.6 Appartenance obligatoire à la CSE pour participer à une réunion (RG-15)
CREATE OR REPLACE FUNCTION fn_verif_participe_reunion() RETURNS TRIGGER AS $$
DECLARE
    v_id_mandat INTEGER;
    v_siege     BOOLEAN;
BEGIN
    SELECT id_mandat INTO v_id_mandat FROM reunion WHERE id_reunion = NEW.id_reunion;

    SELECT EXISTS (
        SELECT 1 FROM siege
        WHERE id_mandat = v_id_mandat AND id_personne = NEW.id_personne
    ) INTO v_siege;

    IF NOT v_siege THEN
        RAISE EXCEPTION 'RG-15 : La personne % ne siège pas dans le mandat % de la réunion %.',
            NEW.id_personne, v_id_mandat, NEW.id_reunion;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_participe_reunion
    BEFORE INSERT OR UPDATE ON participe_reunion
    FOR EACH ROW EXECUTE FUNCTION fn_verif_participe_reunion();

-- 4.7 Éligibilité candidature (diplôme + date prévisionnelle ATER, CNU 4 ans),
--     exactement 2 rapporteurs avant validation de présélection,
--     pas d'admission malgré 2 avis négatifs, affectation successive après refus (RG-06, RG-07, RG-16, RG-18)
CREATE OR REPLACE FUNCTION fn_verif_candidature() RETURNS TRIGGER AS $$
DECLARE
    v_type_poste    VARCHAR(10);
    v_section_cnu   INTEGER;
    v_ok_diplome    BOOLEAN;
    v_ok_qualif     BOOLEAN;
    v_nb_rapp       INTEGER;
    v_nb_neg        INTEGER;
    v_non_refuse    INTEGER;
BEGIN
    SELECT p.type_poste, c.num_section_cnu
      INTO v_type_poste, v_section_cnu
    FROM poste p
    JOIN mandat m ON m.id_mandat = p.id_mandat
    JOIN cse c    ON c.id_cse = m.id_cse
    WHERE p.id_poste = NEW.id_poste;

    -- Diplôme requis selon le poste (RG-07), incluant date prévisionnelle de soutenance pour ATER
    IF v_type_poste = 'ATER' THEN
        SELECT EXISTS (
            SELECT 1 FROM diplome d
            WHERE d.id_personne = NEW.id_personne
              AND d.type_diplome = 'Doctorat'
              AND (
                  d.statut_diplome = 'Obtenu'
                  OR (d.statut_diplome = 'EnCours'
                      AND d.date_soutenance_prevue >= NEW.date_depot
                      AND d.date_soutenance_prevue <= (NEW.date_depot + INTERVAL '18 months')::DATE)
              )
        ) INTO v_ok_diplome;
    ELSIF v_type_poste = 'MC' THEN
        SELECT EXISTS (
            SELECT 1 FROM diplome d
            WHERE d.id_personne = NEW.id_personne
              AND d.type_diplome = 'Doctorat'
              AND d.statut_diplome = 'Obtenu'
              AND d.num_section_cnu = v_section_cnu
        ) INTO v_ok_diplome;
    ELSIF v_type_poste = 'PR' THEN
        SELECT EXISTS (
            SELECT 1 FROM diplome d
            WHERE d.id_personne = NEW.id_personne
              AND d.type_diplome = 'HDR'
              AND d.statut_diplome = 'Obtenu'
              AND d.num_section_cnu = v_section_cnu
        ) INTO v_ok_diplome;
    END IF;

    IF NOT v_ok_diplome THEN
        RAISE EXCEPTION 'RG-07 : Diplôme requis (ou date prévisionnelle de soutenance ATER) manquant pour personne % sur poste % (%).',
            NEW.id_personne, NEW.id_poste, v_type_poste;
    END IF;

    -- Qualification CNU valide 4 ans pour MC et PR (RG-06)
    IF v_type_poste IN ('MC', 'PR') THEN
        SELECT EXISTS (
            SELECT 1 FROM qualification q
            WHERE q.id_personne = NEW.id_personne
              AND q.num_section_cnu = v_section_cnu
              AND q.corps_qualifie = v_type_poste
              AND NEW.date_depot BETWEEN q.date_debut AND q.date_fin
        ) INTO v_ok_qualif;

        IF NOT v_ok_qualif THEN
            RAISE EXCEPTION 'RG-06 : Aucune qualification CNU % valide en section % à la date % pour la personne %.',
                v_type_poste, v_section_cnu, NEW.date_depot, NEW.id_personne;
        END IF;
    END IF;

    -- Exactement 2 rapporteurs distincts obligatoires avant de valider la présélection (RG-16)
    IF NEW.admis_audition IS NOT NULL THEN
        SELECT COUNT(DISTINCT id_rapporteur),
               COUNT(*) FILTER (WHERE est_avis_negatif)
          INTO v_nb_rapp, v_nb_neg
        FROM rapport
        WHERE id_candidature = NEW.id_candidature;

        IF v_nb_rapp <> 2 THEN
            RAISE EXCEPTION 'RG-16 : Exactement 2 rapporteurs distincts sont requis avant validation de présélection (actuel : %).',
                v_nb_rapp;
        END IF;
        IF NEW.admis_audition = TRUE AND v_nb_neg >= 2 THEN
            RAISE EXCEPTION 'RG-16 : Admission impossible : les deux rapporteurs ont émis un avis négatif.';
        END IF;
    END IF;

    -- Un candidat non admis à l'audition ne peut pas être classé (RG-16)
    IF NEW.rang_classement IS NOT NULL AND COALESCE(NEW.admis_audition, FALSE) = FALSE THEN
        RAISE EXCEPTION 'RG-16 : Un candidat non admis à l''audition ne peut pas être classé.';
    END IF;

    -- Affectation successive après refus d'un candidat mieux classé (RG-18)
    IF NEW.decision_candidat IN ('Accepte', 'Refuse') AND NEW.rang_classement IS NULL THEN
        RAISE EXCEPTION 'RG-18 : Seul un candidat classé (rang 1 à 5) peut accepter ou refuser le poste.';
    END IF;

    IF NEW.decision_candidat = 'Accepte' AND NEW.rang_classement > 1 THEN
        SELECT COUNT(*) INTO v_non_refuse
        FROM candidature c
        WHERE c.id_poste = NEW.id_poste
          AND c.rang_classement IS NOT NULL
          AND c.rang_classement < NEW.rang_classement
          AND c.decision_candidat <> 'Refuse';

        IF v_non_refuse > 0 THEN
            RAISE EXCEPTION 'RG-18 : Affectation au rang % impossible tant que les candidats mieux classés n''ont pas tous refusé.',
                NEW.rang_classement;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_candidature
    BEFORE INSERT OR UPDATE ON candidature
    FOR EACH ROW EXECUTE FUNCTION fn_verif_candidature();

-- 4.8 Rapports : max 2, non-conflit, formation restreinte PR, présentateur = rapporteur ou suppléant (RG-11, RG-13, RG-16)
CREATE OR REPLACE FUNCTION fn_verif_rapport() RETURNS TRIGGER AS $$
DECLARE
    v_id_mandat      INTEGER;
    v_type_poste     VARCHAR(10);
    v_id_candidat    INTEGER;
    v_nb_rapports    INTEGER;
    v_college_rap    VARCHAR(10);
    v_est_suppleant  BOOLEAN;
BEGIN
    SELECT p.id_mandat, p.type_poste, c.id_personne
      INTO v_id_mandat, v_type_poste, v_id_candidat
    FROM candidature c
    JOIN poste p ON p.id_poste = c.id_poste
    WHERE c.id_candidature = NEW.id_candidature;

    IF NEW.id_rapporteur = v_id_candidat THEN
        RAISE EXCEPTION 'Conflit d''intérêt : le candidat % ne peut pas être son propre rapporteur.', v_id_candidat;
    END IF;

    SELECT COUNT(*) INTO v_nb_rapports
    FROM rapport
    WHERE id_candidature = NEW.id_candidature
      AND id_rapport <> COALESCE(NEW.id_rapport, -1);

    IF v_nb_rapports >= 2 THEN
        RAISE EXCEPTION 'RG-16 : La candidature % possède déjà 2 rapports.', NEW.id_candidature;
    END IF;

    SELECT college INTO v_college_rap
    FROM siege
    WHERE id_mandat = v_id_mandat AND id_personne = NEW.id_rapporteur;

    IF v_college_rap IS NULL THEN
        RAISE EXCEPTION 'RG-16 : Le rapporteur % ne siège pas dans le mandat %.', NEW.id_rapporteur, v_id_mandat;
    END IF;

    IF v_type_poste = 'PR' AND v_college_rap <> 'PR_DR' THEN
        RAISE EXCEPTION 'RG-11 (formation restreinte PR) : Seul un membre PR/DR peut rapporter sur un poste PR.';
    END IF;

    IF NEW.id_presentateur IS NOT NULL AND NEW.id_presentateur <> NEW.id_rapporteur THEN
        SELECT EXISTS (
            SELECT 1 FROM supplee s
            WHERE s.id_mandat = v_id_mandat
              AND s.id_titulaire = NEW.id_rapporteur
              AND s.id_suppleant = NEW.id_presentateur
        ) INTO v_est_suppleant;

        IF NOT v_est_suppleant THEN
            RAISE EXCEPTION 'RG-13 : Le présentateur % n''est pas le suppléant officiel du rapporteur %.',
                NEW.id_presentateur, NEW.id_rapporteur;
        END IF;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_rapport
    BEFORE INSERT OR UPDATE ON rapport
    FOR EACH ROW EXECUTE FUNCTION fn_verif_rapport();

-- 4.9 Présélection NON automatique : 2 avis négatifs => élimination automatique (FALSE),
--     sinon admis_audition reste NULL jusqu'à décision explicite de la CSE (RG-16)
CREATE OR REPLACE FUNCTION fn_maj_elimination_preselection() RETURNS TRIGGER AS $$
DECLARE
    v_nb_total   INTEGER;
    v_nb_negatif INTEGER;
BEGIN
    SELECT COUNT(DISTINCT id_rapporteur), COUNT(*) FILTER (WHERE est_avis_negatif)
      INTO v_nb_total, v_nb_negatif
    FROM rapport
    WHERE id_candidature = NEW.id_candidature;

    IF v_nb_total = 2 AND v_nb_negatif = 2 THEN
        UPDATE candidature
           SET admis_audition = FALSE
         WHERE id_candidature = NEW.id_candidature
           AND admis_audition IS DISTINCT FROM FALSE;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_maj_elimination_preselection
    AFTER INSERT OR UPDATE ON rapport
    FOR EACH ROW EXECUTE FUNCTION fn_maj_elimination_preselection();

-- 4.10 Tours de vote : 3 réunions obligatoires (Preselection < Audition < SelectionClassement)
--      et plafond de votants (12 pour PR, 24 pour MC/ATER) (RG-11, RG-14, RG-18)
CREATE OR REPLACE FUNCTION fn_verif_tour_vote() RETURNS TRIGGER AS $$
DECLARE
    v_type_reunion VARCHAR(25);
    v_traite       BOOLEAN;
    v_nb_types     INTEGER;
BEGIN
    SELECT type_reunion INTO v_type_reunion
    FROM reunion WHERE id_reunion = NEW.id_reunion;

    IF v_type_reunion <> 'SelectionClassement' THEN
        RAISE EXCEPTION 'RG-18 : Un tour de vote ne peut avoir lieu que lors d''une réunion SelectionClassement.';
    END IF;

    SELECT EXISTS (
        SELECT 1 FROM traite_poste
        WHERE id_reunion = NEW.id_reunion AND id_poste = NEW.id_poste
    ) INTO v_traite;

    IF NOT v_traite THEN
        RAISE EXCEPTION 'RG-18 : Le poste % n''est pas traité par la réunion %.', NEW.id_poste, NEW.id_reunion;
    END IF;

    -- Vérifie que les 3 réunions obligatoires existent pour ce poste (leur ordre est garanti par trg_verif_traite_poste)
    SELECT COUNT(DISTINCT r.type_reunion) INTO v_nb_types
    FROM traite_poste tp
    JOIN reunion r ON r.id_reunion = tp.id_reunion
    WHERE tp.id_poste = NEW.id_poste;

    IF v_nb_types <> 3 THEN
        RAISE EXCEPTION 'RG-14 : Le poste % doit passer par les 3 réunions obligatoires avant vote (trouvées : %).',
            NEW.id_poste, v_nb_types;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_tour_vote
    BEFORE INSERT OR UPDATE ON tour_vote
    FOR EACH ROW EXECUTE FUNCTION fn_verif_tour_vote();

CREATE OR REPLACE FUNCTION fn_verif_obtient_voix() RETURNS TRIGGER AS $$
DECLARE
    v_poste_vote    INTEGER;
    v_poste_cand    INTEGER;
    v_admis         BOOLEAN;
    v_type_poste    VARCHAR(10);
    v_total_voix    INTEGER;
    v_plafond_voix  INTEGER;
BEGIN
    SELECT tv.id_poste, p.type_poste
      INTO v_poste_vote, v_type_poste
    FROM tour_vote tv
    JOIN poste p ON p.id_poste = tv.id_poste
    WHERE tv.id_tour_vote = NEW.id_tour_vote;

    SELECT id_poste, admis_audition
      INTO v_poste_cand, v_admis
    FROM candidature WHERE id_candidature = NEW.id_candidature;

    IF v_poste_vote <> v_poste_cand THEN
        RAISE EXCEPTION 'RG-18 : La candidature % ne porte pas sur le poste du tour de vote %.',
            NEW.id_candidature, NEW.id_tour_vote;
    END IF;

    IF COALESCE(v_admis, FALSE) = FALSE THEN
        RAISE EXCEPTION 'RG-16 : Un candidat non admis à l''audition ne peut recevoir de voix.';
    END IF;

    v_plafond_voix := CASE WHEN v_type_poste = 'PR' THEN 12 ELSE 24 END;

    SELECT COALESCE(SUM(nb_voix), 0) INTO v_total_voix
    FROM obtient_voix
    WHERE id_tour_vote = NEW.id_tour_vote
      AND id_candidature <> NEW.id_candidature;

    IF v_total_voix + NEW.nb_voix > v_plafond_voix THEN
        RAISE EXCEPTION 'RG-11 : Le total des voix (% > %) dépasse l''effectif réglementaire pour un poste %.',
            v_total_voix + NEW.nb_voix, v_plafond_voix, v_type_poste;
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_obtient_voix
    BEFORE INSERT OR UPDATE ON obtient_voix
    FOR EACH ROW EXECUTE FUNCTION fn_verif_obtient_voix();

-- 4.11 Conservation complète sur 12 ans : TOUTES les tables historiques (y compris votes & tours) (RG-19)
CREATE OR REPLACE FUNCTION fn_proteger_conservation_12_ans() RETURNS TRIGGER AS $$
DECLARE
    v_annee INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'mandat' THEN
        v_annee := EXTRACT(YEAR FROM OLD.date_fin_mandat)::INT;
    ELSIF TG_TABLE_NAME = 'siege' THEN
        SELECT EXTRACT(YEAR FROM date_fin_mandat)::INT INTO v_annee FROM mandat WHERE id_mandat = OLD.id_mandat;
    ELSIF TG_TABLE_NAME = 'reunion' THEN
        v_annee := OLD.annee_session;
    ELSIF TG_TABLE_NAME = 'poste' THEN
        v_annee := OLD.annee_recrutement;
    ELSIF TG_TABLE_NAME = 'candidature' THEN
        SELECT annee_recrutement INTO v_annee FROM poste WHERE id_poste = OLD.id_poste;
    ELSIF TG_TABLE_NAME = 'rapport' THEN
        SELECT p.annee_recrutement INTO v_annee
        FROM candidature c JOIN poste p ON p.id_poste = c.id_poste
        WHERE c.id_candidature = OLD.id_candidature;
    ELSIF TG_TABLE_NAME = 'tour_vote' THEN
        SELECT annee_recrutement INTO v_annee FROM poste WHERE id_poste = OLD.id_poste;
    ELSIF TG_TABLE_NAME = 'obtient_voix' THEN
        SELECT p.annee_recrutement INTO v_annee
        FROM tour_vote tv JOIN poste p ON p.id_poste = tv.id_poste
        WHERE tv.id_tour_vote = OLD.id_tour_vote;
    END IF;

    IF v_annee > EXTRACT(YEAR FROM CURRENT_DATE)::INT - 12 THEN
        RAISE EXCEPTION 'RG-19 : Suppression interdite dans % avant l''expiration du délai légal de 12 ans (année %).',
            TG_TABLE_NAME, v_annee;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_conservation_mandat       BEFORE DELETE ON mandat       FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_siege        BEFORE DELETE ON siege        FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_reunion      BEFORE DELETE ON reunion      FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_poste        BEFORE DELETE ON poste        FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_candidature  BEFORE DELETE ON candidature  FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_rapport      BEFORE DELETE ON rapport      FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_tour_vote    BEFORE DELETE ON tour_vote    FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();
CREATE TRIGGER trg_conservation_obtient_voix BEFORE DELETE ON obtient_voix FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();

-- =============================================================================
-- 5. VUES MÉTIER, AFFECTATION SUCCESSIVE, CONFIDENTIALITÉ ET RÔLES POSTGRESQL (RG-20)
-- =============================================================================

-- 5.1 Classements publics (aucun détail de vote exposé)
CREATE OR REPLACE VIEW v_classements_publics WITH (security_barrier = true) AS
SELECT
    u.ville,
    u.nom_universite,
    c.code_cse,
    d.num_section_cnu,
    d.intitule_discipline,
    po.annee_recrutement,
    po.reference_poste,
    po.type_poste,
    ca.rang_classement,
    pe.nom,
    pe.prenom,
    ca.decision_candidat
FROM candidature ca
JOIN personne pe   ON pe.id_personne = ca.id_personne
JOIN poste po      ON po.id_poste = ca.id_poste
JOIN mandat m      ON m.id_mandat = po.id_mandat
JOIN cse c         ON c.id_cse = m.id_cse
JOIN universite u  ON u.id_universite = c.id_universite
JOIN discipline d  ON d.num_section_cnu = c.num_section_cnu
WHERE ca.rang_classement IS NOT NULL
ORDER BY po.annee_recrutement DESC, po.reference_poste, ca.rang_classement;

-- 5.2 Affectation successive par poste (candidat affecté ou prochain appelé après refus) (RG-18)
CREATE OR REPLACE VIEW v_affectation_postes WITH (security_barrier = true) AS
SELECT
    po.reference_poste,
    po.type_poste,
    po.annee_recrutement,
    ca.rang_classement,
    pe.nom || ' ' || pe.prenom AS candidat,
    ca.decision_candidat,
    CASE
        WHEN ca.decision_candidat = 'Accepte' THEN 'Affecte'
        WHEN ca.decision_candidat = 'Refuse'  THEN 'Desiste'
        WHEN NOT EXISTS (
            SELECT 1 FROM candidature c2
            WHERE c2.id_poste = ca.id_poste
              AND c2.rang_classement < ca.rang_classement
              AND c2.decision_candidat <> 'Refuse'
        ) AND NOT EXISTS (
            SELECT 1 FROM candidature c3
            WHERE c3.id_poste = ca.id_poste AND c3.decision_candidat = 'Accepte'
        ) THEN 'ProposeEnCours'
        ELSE 'ListeComplementaire'
    END AS statut_affectation
FROM candidature ca
JOIN personne pe ON pe.id_personne = ca.id_personne
JOIN poste po    ON po.id_poste = ca.id_poste
WHERE ca.rang_classement IS NOT NULL
ORDER BY po.annee_recrutement DESC, po.reference_poste, ca.rang_classement;

-- 5.3 Composition complète des CSE (avec grade à la date du mandat et indicateur extérieur)
CREATE OR REPLACE VIEW v_composition_cse WITH (security_barrier = true) AS
SELECT
    u.ville,
    u.nom_universite,
    c.code_cse,
    d.num_section_cnu,
    m.id_mandat,
    m.date_debut_mandat,
    m.date_fin_mandat,
    p.id_personne,
    p.nom,
    p.prenom,
    fn_corps_a_date(p.id_personne, m.date_debut_mandat) AS corps_au_mandat,
    s.college,
    s.statut_membre,
    s.role_bureau,
    u_orig.nom_universite AS etablissement_origine,
    (p.id_universite IS DISTINCT FROM c.id_universite) AS est_exterieur
FROM siege s
JOIN mandat m         ON m.id_mandat = s.id_mandat
JOIN cse c            ON c.id_cse = m.id_cse
JOIN universite u     ON u.id_universite = c.id_universite
JOIN discipline d     ON d.num_section_cnu = c.num_section_cnu
JOIN personne p       ON p.id_personne = s.id_personne
LEFT JOIN universite u_orig ON u_orig.id_universite = p.id_universite;

-- 5.4 Statistiques globales sur l'ensemble des recrutements (RG-20)
CREATE OR REPLACE VIEW v_statistiques_recrutement WITH (security_barrier = true) AS
SELECT
    u.ville,
    d.num_section_cnu,
    d.intitule_discipline,
    po.annee_recrutement,
    po.type_poste,
    COUNT(DISTINCT po.id_poste)                                            AS nb_postes,
    COUNT(ca.id_candidature)                                               AS nb_candidatures,
    COUNT(ca.id_candidature) FILTER (WHERE ca.admis_audition IS TRUE)      AS nb_auditionnes,
    COUNT(ca.id_candidature) FILTER (WHERE ca.rang_classement IS NOT NULL) AS nb_classes
FROM poste po
JOIN mandat m       ON m.id_mandat = po.id_mandat
JOIN cse c          ON c.id_cse = m.id_cse
JOIN universite u   ON u.id_universite = c.id_universite
JOIN discipline d   ON d.num_section_cnu = c.num_section_cnu
LEFT JOIN candidature ca ON ca.id_poste = po.id_poste
GROUP BY u.ville, d.num_section_cnu, d.intitule_discipline, po.annee_recrutement, po.type_poste
ORDER BY po.annee_recrutement DESC, u.ville, po.type_poste;

-- 5.5 Table physique protégée de correspondance compte PostgreSQL -> Personne
--     et vues SECURITY BARRIER filtrées sur `session_user` (non modifiable par un
--     utilisateur SQL non-superutilisateur : empêche toute usurpation d'identité). (RG-20)
CREATE TABLE compte_utilisateur (
    nom_compte_pg VARCHAR(63) PRIMARY KEY,
    id_personne   INTEGER     NOT NULL UNIQUE REFERENCES personne(id_personne)
);

CREATE OR REPLACE VIEW v_mes_rapports_candidat WITH (security_barrier = true) AS
SELECT
    po.reference_poste,
    po.annee_recrutement,
    r.id_rapport,
    r.date_redaction,
    r.conclusion,
    r.est_avis_negatif,
    r.commentaire
FROM rapport r
JOIN candidature ca       ON ca.id_candidature = r.id_candidature
JOIN poste po             ON po.id_poste       = ca.id_poste
JOIN compte_utilisateur u ON u.id_personne     = ca.id_personne
WHERE u.nom_compte_pg = session_user;

CREATE OR REPLACE VIEW v_mes_rapports_membre_cse WITH (security_barrier = true) AS
SELECT
    c.code_cse,
    po.reference_poste,
    cand_p.nom || ' ' || cand_p.prenom AS candidat,
    rap_p.nom  || ' ' || rap_p.prenom  AS rapporteur,
    pres_p.nom || ' ' || pres_p.prenom AS presentateur,
    r.conclusion,
    r.est_avis_negatif
FROM rapport r
JOIN candidature ca       ON ca.id_candidature = r.id_candidature
JOIN personne cand_p      ON cand_p.id_personne = ca.id_personne
JOIN poste po             ON po.id_poste        = ca.id_poste
JOIN mandat m             ON m.id_mandat        = po.id_mandat
JOIN cse c                ON c.id_cse           = m.id_cse
JOIN siege s              ON s.id_mandat        = m.id_mandat
JOIN compte_utilisateur u ON u.id_personne      = s.id_personne
JOIN personne rap_p       ON rap_p.id_personne  = r.id_rapporteur
LEFT JOIN personne pres_p ON pres_p.id_personne = r.id_presentateur
WHERE u.nom_compte_pg = session_user;

CREATE OR REPLACE VIEW v_mes_votes_president WITH (security_barrier = true) AS
SELECT
    c.code_cse,
    u_cse.ville,
    pres.nom || ' ' || pres.prenom AS president_cse,
    po.annee_recrutement,
    po.reference_poste,
    po.type_poste,
    tv.rang_vise,
    tv.numero_tour,
    cand_p.nom || ' ' || cand_p.prenom AS candidat,
    ov.nb_voix
FROM obtient_voix ov
JOIN tour_vote tv          ON tv.id_tour_vote    = ov.id_tour_vote
JOIN candidature ca        ON ca.id_candidature  = ov.id_candidature
JOIN personne cand_p       ON cand_p.id_personne = ca.id_personne
JOIN poste po              ON po.id_poste        = tv.id_poste
JOIN mandat m              ON m.id_mandat        = po.id_mandat
JOIN cse c                 ON c.id_cse           = m.id_cse
JOIN universite u_cse      ON u_cse.id_universite = c.id_universite
JOIN siege s_pres          ON s_pres.id_mandat   = m.id_mandat AND s_pres.role_bureau = 'President'
JOIN personne pres         ON pres.id_personne   = s_pres.id_personne
JOIN compte_utilisateur cu ON cu.id_personne     = s_pres.id_personne
WHERE cu.nom_compte_pg = session_user
ORDER BY po.annee_recrutement DESC, po.reference_poste, tv.rang_vise, tv.numero_tour, ov.nb_voix DESC;

-- 5.6 Rôles, comptes PostgreSQL authentifiés distincts et permissions minimales (REVOKE PUBLIC)
DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_public')        THEN CREATE ROLE role_public        NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_candidat')      THEN CREATE ROLE role_candidat      NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_membre_cse')    THEN CREATE ROLE role_membre_cse    NOLOGIN; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'role_president_cse') THEN CREATE ROLE role_president_cse NOLOGIN; END IF;

    -- Comptes LOGIN non-superutilisateurs pour tests d'authentification et anti-usurpation
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_public')        THEN CREATE ROLE u_public        LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_public; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_cand_dupont')   THEN CREATE ROLE u_cand_dupont   LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_candidat; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_cand_laurent')  THEN CREATE ROLE u_cand_laurent  LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_candidat; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_membre_dubois') THEN CREATE ROLE u_membre_dubois LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_membre_cse; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_pres_nancy')    THEN CREATE ROLE u_pres_nancy    LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_president_cse; END IF;
    IF NOT EXISTS (SELECT 1 FROM pg_roles WHERE rolname = 'u_pres_grenoble') THEN CREATE ROLE u_pres_grenoble LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE IN ROLE role_president_cse; END IF;
END $$;

REVOKE ALL ON SCHEMA cse FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA cse FROM PUBLIC;
REVOKE ALL ON ALL TABLES IN SCHEMA cse FROM role_public, role_candidat, role_membre_cse, role_president_cse;
-- La table `compte_utilisateur` reste strictement inaccessible à tous les comptes applicatifs (DBA seul).

GRANT USAGE ON SCHEMA cse TO role_public, role_candidat, role_membre_cse, role_president_cse;

GRANT SELECT ON v_classements_publics, v_affectation_postes, v_statistiques_recrutement
    TO role_public, role_candidat, role_membre_cse, role_president_cse;

GRANT SELECT ON v_mes_rapports_candidat TO role_candidat;

GRANT SELECT ON v_composition_cse, v_mes_rapports_membre_cse TO role_membre_cse, role_president_cse;

GRANT SELECT ON v_mes_votes_president TO role_president_cse;
