-- =============================================================================
-- 02_contraintes.sql — Contraintes CHECK, index d'unicité partielle,
-- déclencheurs PL/pgSQL (règles métier) et vues de confidentialité (RG-19, RG-20)
-- =============================================================================

SET search_path TO cse, public;

-- =============================================================================
-- 1. CONTRAINTES DE DOMAINE ET DE COHÉRENCE INTRA-TABLE (CHECK)
-- =============================================================================

ALTER TABLE discipline
    ADD CONSTRAINT chk_cnu_positif CHECK (num_section_cnu BETWEEN 1 AND 99);

ALTER TABLE personne
    ADD CONSTRAINT chk_personne_corps CHECK (
        corps_actuel IN ('Doctorant', 'ATER', 'MC', 'CR', 'PR', 'DR', 'Autre')
    );

ALTER TABLE diplome
    ADD CONSTRAINT chk_diplome_type CHECK (type_diplome IN ('Doctorat', 'HDR')),
    ADD CONSTRAINT chk_diplome_statut CHECK (statut_diplome IN ('EnCours', 'Obtenu')),
    ADD CONSTRAINT chk_diplome_date CHECK (
        (statut_diplome = 'Obtenu' AND date_obtention IS NOT NULL)
        OR statut_diplome = 'EnCours'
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
-- 2. INDEX D'UNICITÉ PARTIELLE (Bureau unique par mandat, Rang unique par poste)
-- =============================================================================

-- Au plus un Président, un Vice-Président et un Assesseur par mandat de CSE (RG-12)
CREATE UNIQUE INDEX uq_bureau_role_par_mandat
    ON siege (id_mandat, role_bureau)
    WHERE role_bureau <> 'Aucun';

-- Au plus un candidat par rang (1 à 5) sur un même poste (RG-18)
CREATE UNIQUE INDEX uq_rang_par_poste
    ON candidature (id_poste, rang_classement)
    WHERE rang_classement IS NOT NULL;

-- =============================================================================
-- 3. DÉCLENCHEURS PL/pgSQL — RÈGLES MÉTIER INTER-TABLES
-- (Règles impossibles à garantir par de simples clés ou contraintes CHECK)
-- =============================================================================

-- 3.1 Cohérence de Siege : collège = corps, bureau = PR/PR/MC, max 12 titulaires par collège,
--     commission jamais uniquement DR/CR (RG-10, RG-12)
CREATE OR REPLACE FUNCTION fn_verif_siege() RETURNS TRIGGER AS $$
DECLARE
    v_corps VARCHAR(20);
    v_nb_titulaires INTEGER;
    v_nb_univ_dans_college INTEGER;
BEGIN
    SELECT corps_actuel INTO v_corps
    FROM personne WHERE id_personne = NEW.id_personne;

    -- Vérification adéquation corps / collège
    IF NEW.college = 'PR_DR' AND v_corps NOT IN ('PR', 'DR') THEN
        RAISE EXCEPTION 'RG-10 : Un membre du collège PR_DR doit être PR ou DR (reçu : %).', v_corps;
    END IF;
    IF NEW.college = 'MC_CR' AND v_corps NOT IN ('MC', 'CR') THEN
        RAISE EXCEPTION 'RG-10 : Un membre du collège MC_CR doit être MC ou CR (reçu : %).', v_corps;
    END IF;

    -- Vérification des grades du bureau (RG-12)
    IF NEW.role_bureau IN ('President', 'VicePresident') AND v_corps <> 'PR' THEN
        RAISE EXCEPTION 'RG-12 : Le % doit obligatoirement être un Professeur (PR), reçu : %.',
            NEW.role_bureau, v_corps;
    END IF;
    IF NEW.role_bureau = 'Assesseur' AND v_corps <> 'MC' THEN
        RAISE EXCEPTION 'RG-12 : L''Assesseur doit obligatoirement être un Maître de conférences (MC), reçu : %.',
            v_corps;
    END IF;

    -- Effectif maximal par collège : 12 titulaires PR/DR et 12 titulaires MC/CR (total 24)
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

        -- Interdiction d'un collège composé uniquement de DR ou uniquement de CR (RG-10)
        IF v_nb_titulaires = 11 AND v_corps IN ('DR', 'CR') THEN
            SELECT COUNT(*) INTO v_nb_univ_dans_college
            FROM siege s
            JOIN personne p ON p.id_personne = s.id_personne
            WHERE s.id_mandat = NEW.id_mandat
              AND s.college = NEW.college
              AND s.statut_membre = 'Titulaire'
              AND s.id_personne <> NEW.id_personne
              AND p.corps_actuel IN ('PR', 'MC');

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

-- 3.2 Cohérence de Supplee : titulaire/suppléant de même collège dans le même mandat (RG-13)
CREATE OR REPLACE FUNCTION fn_verif_supplee() RETURNS TRIGGER AS $$
DECLARE
    v_statut_tit  VARCHAR(15);
    v_col_tit     VARCHAR(10);
    v_statut_sup  VARCHAR(15);
    v_col_sup     VARCHAR(10);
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

-- 3.3 Éligibilité d'une candidature : diplôme (RG-07), qualification CNU valide 4 ans (RG-06), classement après audition
CREATE OR REPLACE FUNCTION fn_verif_candidature() RETURNS TRIGGER AS $$
DECLARE
    v_type_poste   VARCHAR(10);
    v_section_cnu  INTEGER;
    v_ok_diplome   BOOLEAN;
    v_ok_qualif    BOOLEAN;
BEGIN
    SELECT p.type_poste, c.num_section_cnu
      INTO v_type_poste, v_section_cnu
    FROM poste p
    JOIN mandat m ON m.id_mandat = p.id_mandat
    JOIN cse c    ON c.id_cse = m.id_cse
    WHERE p.id_poste = NEW.id_poste;

    -- Vérification du diplôme selon le type de poste (RG-07)
    IF v_type_poste = 'ATER' THEN
        SELECT EXISTS (
            SELECT 1 FROM diplome d
            WHERE d.id_personne = NEW.id_personne
              AND d.type_diplome = 'Doctorat'
              AND d.statut_diplome IN ('EnCours', 'Obtenu')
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
        RAISE EXCEPTION 'RG-07 : Diplôme requis manquant pour la candidature de la personne % sur le poste % (%).',
            NEW.id_personne, NEW.id_poste, v_type_poste;
    END IF;

    -- Vérification de la qualification CNU (valide 4 ans) pour MC et PR (RG-06)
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

    -- Un candidat ne peut être classé s'il n'a pas été admis à l'audition (RG-16, RG-18)
    IF NEW.rang_classement IS NOT NULL AND COALESCE(NEW.admis_audition, FALSE) = FALSE THEN
        RAISE EXCEPTION 'RG-16 : Un candidat non admis à l''audition ne peut pas être classé.';
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_verif_candidature
    BEFORE INSERT OR UPDATE ON candidature
    FOR EACH ROW EXECUTE FUNCTION fn_verif_candidature();

-- 3.4 Cohérence des rapports : max 2, membre CSE, formation restreinte PR (12 PR/DR),
--     non-conflit d'intérêt, présentateur = rapporteur ou son suppléant (RG-11, RG-13, RG-16)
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

    -- Non-conflit d'intérêt
    IF NEW.id_rapporteur = v_id_candidat THEN
        RAISE EXCEPTION 'Conflit d''intérêt : le candidat % ne peut pas être son propre rapporteur.', v_id_candidat;
    END IF;

    -- Exactement 2 rapports maximum par candidature (RG-16)
    SELECT COUNT(*) INTO v_nb_rapports
    FROM rapport
    WHERE id_candidature = NEW.id_candidature
      AND id_rapport <> COALESCE(NEW.id_rapport, -1);

    IF v_nb_rapports >= 2 THEN
        RAISE EXCEPTION 'RG-16 : La candidature % possède déjà 2 rapports.', NEW.id_candidature;
    END IF;

    -- Le rapporteur doit siéger dans le mandat concerné
    SELECT college INTO v_college_rap
    FROM siege
    WHERE id_mandat = v_id_mandat AND id_personne = NEW.id_rapporteur;

    IF v_college_rap IS NULL THEN
        RAISE EXCEPTION 'RG-16 : Le rapporteur % ne siège pas dans le mandat %.', NEW.id_rapporteur, v_id_mandat;
    END IF;

    -- Formation restreinte PR : seuls PR/DR peuvent rapporter sur un poste PR (RG-11)
    IF v_type_poste = 'PR' AND v_college_rap <> 'PR_DR' THEN
        RAISE EXCEPTION 'RG-11 (formation restreinte PR) : Seul un membre PR/DR peut rapporter sur un poste PR.';
    END IF;

    -- Si le rapport est présenté par une autre personne, ce doit être le suppléant officiel du rapporteur (RG-13)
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

-- 3.5 Mise à jour automatique : double avis négatif => non admis à l'audition (RG-16)
CREATE OR REPLACE FUNCTION fn_maj_admis_audition() RETURNS TRIGGER AS $$
DECLARE
    v_nb_total   INTEGER;
    v_nb_negatif INTEGER;
BEGIN
    SELECT COUNT(*), COUNT(*) FILTER (WHERE est_avis_negatif)
      INTO v_nb_total, v_nb_negatif
    FROM rapport
    WHERE id_candidature = NEW.id_candidature;

    IF v_nb_total = 2 THEN
        UPDATE candidature
           SET admis_audition = (v_nb_negatif < 2)
         WHERE id_candidature = NEW.id_candidature
           AND admis_audition IS DISTINCT FROM (v_nb_negatif < 2);
    END IF;

    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_maj_admis_audition
    AFTER INSERT OR UPDATE ON rapport
    FOR EACH ROW EXECUTE FUNCTION fn_maj_admis_audition();

-- 3.6 Cohérence des tours de vote et plafond de votants (12 pour PR, 24 pour MC/ATER) (RG-11, RG-18)
CREATE OR REPLACE FUNCTION fn_verif_tour_vote() RETURNS TRIGGER AS $$
DECLARE
    v_type_reunion VARCHAR(25);
    v_traite       BOOLEAN;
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

    -- Plafond votants : 12 en formation restreinte PR, 24 en formation plénière MC/ATER (RG-10, RG-11)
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

-- 3.7 Protection de la conservation réglementaire sur 12 ans (RG-19)
CREATE OR REPLACE FUNCTION fn_proteger_conservation_12_ans() RETURNS TRIGGER AS $$
DECLARE
    v_annee INTEGER;
BEGIN
    IF TG_TABLE_NAME = 'poste' THEN
        v_annee := OLD.annee_recrutement;
    ELSIF TG_TABLE_NAME = 'candidature' THEN
        SELECT annee_recrutement INTO v_annee FROM poste WHERE id_poste = OLD.id_poste;
    ELSIF TG_TABLE_NAME = 'rapport' THEN
        SELECT p.annee_recrutement INTO v_annee
        FROM candidature c JOIN poste p ON p.id_poste = c.id_poste
        WHERE c.id_candidature = OLD.id_candidature;
    END IF;

    IF v_annee > EXTRACT(YEAR FROM CURRENT_DATE) - 12 THEN
        RAISE EXCEPTION 'RG-19 : Suppression interdite avant l''expiration du délai légal de conservation de 12 ans (année %).',
            v_annee;
    END IF;

    RETURN OLD;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_conservation_poste
    BEFORE DELETE ON poste
    FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();

CREATE TRIGGER trg_conservation_candidature
    BEFORE DELETE ON candidature
    FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();

CREATE TRIGGER trg_conservation_rapport
    BEFORE DELETE ON rapport
    FOR EACH ROW EXECUTE FUNCTION fn_proteger_conservation_12_ans();

-- 3.8 Cohérence temporelle Poste/Mandat, Reunion/Mandat et appartenance ParticipeReunion (RG-09, RG-14, RG-15)
CREATE OR REPLACE FUNCTION fn_verif_poste_mandat() RETURNS TRIGGER AS $$
DECLARE
    v_deb INTEGER;
    v_fin INTEGER;
BEGIN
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

CREATE OR REPLACE FUNCTION fn_verif_reunion_mandat() RETURNS TRIGGER AS $$
DECLARE
    v_deb DATE;
    v_fin DATE;
BEGIN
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

-- =============================================================================
-- 4. VUES MÉTIER, CONFIDENTIALITÉ ET STATISTIQUES (RG-19, RG-20)
-- =============================================================================

-- 4.1 Classements publics (aucun détail de vote exposé)
CREATE OR REPLACE VIEW v_classements_publics AS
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

-- 4.2 Détail des tours de vote (accès strictement réservé au président de la CSE)
CREATE OR REPLACE VIEW v_detail_votes_president AS
SELECT
    c.code_cse,
    u.ville,
    pres.id_personne AS id_president_cse,
    pres.nom || ' ' || pres.prenom AS president_cse,
    po.annee_recrutement,
    po.reference_poste,
    po.type_poste,
    tv.rang_vise,
    tv.numero_tour,
    cand_p.nom || ' ' || cand_p.prenom AS candidat,
    ov.nb_voix
FROM obtient_voix ov
JOIN tour_vote tv     ON tv.id_tour_vote = ov.id_tour_vote
JOIN candidature ca   ON ca.id_candidature = ov.id_candidature
JOIN personne cand_p  ON cand_p.id_personne = ca.id_personne
JOIN poste po         ON po.id_poste = tv.id_poste
JOIN mandat m         ON m.id_mandat = po.id_mandat
JOIN cse c            ON c.id_cse = m.id_cse
JOIN universite u     ON u.id_universite = c.id_universite
JOIN siege s_pres     ON s_pres.id_mandat = m.id_mandat AND s_pres.role_bureau = 'President'
JOIN personne pres    ON pres.id_personne = s_pres.id_personne
ORDER BY po.annee_recrutement DESC, po.reference_poste, tv.rang_vise, tv.numero_tour, ov.nb_voix DESC;

-- 4.3 Rapports consultables par le candidat concerné uniquement (RG-20)
CREATE OR REPLACE VIEW v_rapports_candidat AS
SELECT
    ca.id_personne AS id_candidat,
    po.reference_poste,
    po.annee_recrutement,
    r.id_rapport,
    r.date_redaction,
    r.conclusion,
    r.est_avis_negatif,
    r.commentaire
FROM rapport r
JOIN candidature ca ON ca.id_candidature = r.id_candidature
JOIN poste po       ON po.id_poste = ca.id_poste;

-- 4.4 Rapports consultables par tout membre d'une même CSE (RG-20)
CREATE OR REPLACE VIEW v_rapports_membre_cse AS
SELECT
    s.id_personne AS id_membre_lecteur,
    c.code_cse,
    po.reference_poste,
    cand_p.nom || ' ' || cand_p.prenom AS candidat,
    rap_p.nom  || ' ' || rap_p.prenom  AS rapporteur,
    pres_p.nom || ' ' || pres_p.prenom AS presentateur,
    r.conclusion,
    r.est_avis_negatif
FROM rapport r
JOIN candidature ca  ON ca.id_candidature = r.id_candidature
JOIN personne cand_p ON cand_p.id_personne = ca.id_personne
JOIN poste po        ON po.id_poste = ca.id_poste
JOIN mandat m        ON m.id_mandat = po.id_mandat
JOIN cse c           ON c.id_cse = m.id_cse
JOIN siege s         ON s.id_mandat = m.id_mandat
JOIN personne rap_p  ON rap_p.id_personne = r.id_rapporteur
LEFT JOIN personne pres_p ON pres_p.id_personne = r.id_presentateur;

-- 4.5 Composition complète des CSE (avec calcul automatique du caractère extérieur)
CREATE OR REPLACE VIEW v_composition_cse AS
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
    p.corps_actuel,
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

-- 4.6 Statistiques globales sur l'ensemble des recrutements (RG-20)
CREATE OR REPLACE VIEW v_statistiques_recrutement AS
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
