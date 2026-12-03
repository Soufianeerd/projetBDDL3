-- =============================================================================
-- 05_tests.sql — Suite automatisée de validation des contraintes et règles métier
-- Projet Base de Données L3 MIAGE 2026-2027 (PostgreSQL 14)
-- =============================================================================

SET search_path TO cse, public;

DO $$
DECLARE
    v_nb_pr_nancy    INTEGER;
    v_nb_mc_nancy    INTEGER;
    v_nb_pr_grenoble INTEGER;
    v_nb_mc_grenoble INTEGER;
    v_admis_hugo     BOOLEAN;
    v_nb_tests_ok    INTEGER := 0;
BEGIN
    -- =========================================================================
    -- 1. VÉRIFICATIONS POSITIVES SUR LES DONNÉES CHARGÉES
    -- =========================================================================

    -- T-DB01 : Parité 12 PR/DR + 12 MC/CR = 24 titulaires à Nancy (mandat 3) et Grenoble (mandat 4)
    SELECT COUNT(*) FILTER (WHERE college = 'PR_DR'),
           COUNT(*) FILTER (WHERE college = 'MC_CR')
      INTO v_nb_pr_nancy, v_nb_mc_nancy
    FROM siege WHERE id_mandat = 3 AND statut_membre = 'Titulaire';

    IF v_nb_pr_nancy <> 12 OR v_nb_mc_nancy <> 12 THEN
        RAISE EXCEPTION 'ÉCHEC T-DB01 Nancy : attendu 12/12, obtenu %/%', v_nb_pr_nancy, v_nb_mc_nancy;
    END IF;

    SELECT COUNT(*) FILTER (WHERE college = 'PR_DR'),
           COUNT(*) FILTER (WHERE college = 'MC_CR')
      INTO v_nb_pr_grenoble, v_nb_mc_grenoble
    FROM siege WHERE id_mandat = 4 AND statut_membre = 'Titulaire';

    IF v_nb_pr_grenoble <> 12 OR v_nb_mc_grenoble <> 12 THEN
        RAISE EXCEPTION 'ÉCHEC T-DB01 Grenoble : attendu 12/12, obtenu %/%', v_nb_pr_grenoble, v_nb_mc_grenoble;
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB01 : Composition 24 titulaires (12 PR/DR + 12 MC/CR) vérifiée pour Nancy et Grenoble.';

    -- T-DB02 : Double avis négatif => admis_audition = FALSE automatiquement (Hugo Lefevre, cand. 14)
    SELECT admis_audition INTO v_admis_hugo FROM candidature WHERE id_candidature = 14;
    IF v_admis_hugo IS DISTINCT FROM FALSE THEN
        RAISE EXCEPTION 'ÉCHEC T-DB02 : Hugo Lefevre aurait dû avoir admis_audition = FALSE.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB02 : Double avis négatif exclut automatiquement de l''audition (RG-16).';

    -- =========================================================================
    -- 2. TESTS NÉGATIFS : CHAQUE VIOLATION MÉTIER DOIT ÊTRE REJETÉE
    -- =========================================================================

    -- T-DB03 : Rejet d'une candidature en doublon (UNIQUE id_personne, id_poste)
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-25', 51, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB03 : doublon de candidature accepté à tort.';
    EXCEPTION WHEN unique_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB03 : Doublon de candidature correctement rejeté (UNIQUE).';
    END;

    -- T-DB04 : Rejet d'un rang > 5 (CHECK)
    BEGIN
        UPDATE candidature SET rang_classement = 6 WHERE id_candidature = 10;
        RAISE EXCEPTION 'ÉCHEC T-DB04 : rang 6 accepté à tort.';
    EXCEPTION WHEN check_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB04 : Rang > 5 correctement rejeté (CHECK).';
    END;

    -- T-DB05 : Rejet d'un Assesseur qui n'est pas MC (RG-12)
    BEGIN
        UPDATE siege SET role_bureau = 'Assesseur' WHERE id_mandat = 5 AND id_personne = 11;
        RAISE EXCEPTION 'ÉCHEC T-DB05 : DR nommé Assesseur accepté à tort.';
    EXCEPTION WHEN raise_exception THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB05 : Grade bureau invalide correctement rejeté (RG-12).';
    END;

    -- T-DB06 : Rejet d'un suppléant de collège différent du titulaire (RG-13)
    BEGIN
        INSERT INTO supplee (id_mandat, id_titulaire, id_suppleant) VALUES (3, 1, 27);
        RAISE EXCEPTION 'ÉCHEC T-DB06 : MC suppléant d''un PR accepté à tort.';
    EXCEPTION WHEN raise_exception OR unique_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB06 : Suppléant de collège incompatible correctement rejeté (RG-13).';
    END;

    -- T-DB07 : Formation restreinte PR (12 PR/DR) — un MC (20, membre Paris) ne peut pas rapporter sur un poste PR (cand. 16, poste 10)
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-08', 'Favorable', FALSE, 16, 20);
        RAISE EXCEPTION 'ÉCHEC T-DB07 : MC rapporteur sur poste PR accepté à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-11%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB07 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB07 : Rapporteur MC sur poste PR correctement rejeté (formation restreinte RG-11).';
    END;

    -- T-DB08 : Rejet d'un 3e rapport sur une même candidature (RG-16)
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-09', 'Favorable', FALSE, 8, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB08 : 3e rapport accepté à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB08 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB08 : 3e rapport sur une candidature correctement rejeté (RG-16).';
    END;

    -- T-DB09 : Rejet de voix > 12 en formation restreinte PR (RG-11)
    BEGIN
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion) VALUES (4, 1, 7, 10);
        INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix)
        VALUES (currval(pg_get_serial_sequence('tour_vote', 'id_tour_vote')), 10, 13);
        RAISE EXCEPTION 'ÉCHEC T-DB09 : 13 voix sur poste PR acceptées à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-11%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB09 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB09 : Dépassement du plafond 12 voix sur poste PR rejeté (RG-11).';
    END;

    -- T-DB10 : Rejet du classement d'un candidat éliminé (double avis négatif, cand. 14)
    BEGIN
        UPDATE candidature SET rang_classement = 3 WHERE id_candidature = 14;
        RAISE EXCEPTION 'ÉCHEC T-DB10 : Candidat non auditionné classé à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB10 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB10 : Classement d''un candidat non admis à l''audition rejeté (RG-16).';
    END;

    -- T-DB11 : Rejet de la suppression d'un poste de moins de 12 ans (RG-19)
    BEGIN
        DELETE FROM poste WHERE id_poste = 9;
        RAISE EXCEPTION 'ÉCHEC T-DB11 : Suppression avant 12 ans acceptée à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-19%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB11 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB11 : Protection de la conservation réglementaire 12 ans vérifiée (RG-19).';
    END;

    -- T-DB12 : Rejet d'un doctorant (54) candidatant sans HDR sur un poste PR (RG-07)
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-22', 54, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB12 : Doctorant accepté sur un poste PR à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-07%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB12 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB12 : Candidature PR sans HDR correctement rejetée (RG-07).';
    END;

    -- T-DB13 : Vérification RG-10 (non composée uniquement de DR/CR + présence d'extérieurs)
    IF NOT EXISTS (
        SELECT 1 FROM v_composition_cse
        WHERE code_cse = 'CSE-NANCY-27' AND id_mandat = 3 AND corps_actuel IN ('PR', 'MC')
    ) OR NOT EXISTS (
        SELECT 1 FROM v_composition_cse
        WHERE code_cse = 'CSE-NANCY-27' AND id_mandat = 3 AND est_exterieur = TRUE
    ) OR NOT EXISTS (
        SELECT 1 FROM v_composition_cse
        WHERE code_cse = 'CSE-GRENOBLE-27' AND id_mandat = 4 AND est_exterieur = TRUE
    ) THEN
        RAISE EXCEPTION 'ÉCHEC T-DB13 : Règle RG-10 (universitaires et extérieurs) non satisfaite.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB13 : Présence d''universitaires (PR/MC) et de membres extérieurs vérifiée (RG-10).';

    -- T-DB14 : Rejet d'un poste dont l'année est hors période du mandat (RG-09)
    BEGIN
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2035-MC-99', 'MC', 2035, 'Test hors mandat', 3);
        RAISE EXCEPTION 'ÉCHEC T-DB14 : Poste hors période du mandat accepté à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-09%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB14 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB14 : Poste hors période du mandat correctement rejeté (RG-09).';
    END;

    -- T-DB15 : Rejet d'un participant à une réunion ne siégeant pas dans le mandat (RG-15)
    BEGIN
        INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition)
        VALUES (8, 51, TRUE, 'Standard');
        RAISE EXCEPTION 'ÉCHEC T-DB15 : Non-membre accepté en réunion à tort.';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-15%' THEN
            RAISE EXCEPTION 'ÉCHEC T-DB15 : erreur inattendue (%).', SQLERRM;
        END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB15 : Non-membre de CSE refusé en réunion (RG-15).';
    END;

    RAISE NOTICE '=== BILAN TESTS BDD : % / 15 TESTS RÉUSSIS ===', v_nb_tests_ok;
END $$;

-- Vérification des vues de confidentialité et statistiques (RG-20)
\echo ''
\echo '=== Vue confidentialité : détail des votes (réservé au président de CSE) ==='
SELECT code_cse, president_cse, reference_poste, rang_vise, numero_tour, candidat, nb_voix
FROM v_detail_votes_president
ORDER BY reference_poste, rang_vise, numero_tour, nb_voix DESC;

\echo ''
\echo '=== Vue statistiques nationales ==='
SELECT * FROM v_statistiques_recrutement;
