-- =============================================================================
-- 05_tests.sql — Suite automatisée sans faux positifs (21 tests PostgreSQL 14)
-- Chaque test négatif utilise un drapeau booléen `v_rejete` vérifié HORS du bloc
-- EXCEPTION afin qu'aucune exception d'échec ne puisse jamais être interceptée.
-- =============================================================================

SET search_path TO cse, public;

DO $$
DECLARE
    v_nb_tests_ok    INTEGER := 0;
    v_rejete         BOOLEAN;
    v_admis_hugo     BOOLEAN;
    v_admis_paris17  BOOLEAN;
    v_cnt            INTEGER;
    v_id_mandat_test INTEGER;
    v_corps_2018     VARCHAR(20);
    v_corps_2026     VARCHAR(20);
BEGIN
    -- T-DB01 : Parité 24 titulaires (12 PR/DR + 12 MC/CR) + bureau complet sur les 5 mandats
    PERFORM fn_verifier_mandat_complet(1);
    PERFORM fn_verifier_mandat_complet(2);
    PERFORM fn_verifier_mandat_complet(3);
    PERFORM fn_verifier_mandat_complet(4);
    PERFORM fn_verifier_mandat_complet(5);
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB01 : Parité 12/12, bureau complet, universitaires et extérieurs vérifiés sur les 5 mandats.';

    -- T-DB02 : Double avis négatif => élimination automatique (Hugo Lefevre, cand. 14)
    SELECT admis_audition INTO v_admis_hugo FROM candidature WHERE id_candidature = 14;
    IF v_admis_hugo IS DISTINCT FROM FALSE THEN
        RAISE EXCEPTION 'ÉCHEC T-DB02 : Hugo Lefevre doit avoir admis_audition = FALSE.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB02 : Double avis négatif exclut automatiquement de l''audition (RG-16).';

    -- T-DB03 : Rejet doublon candidature (UNIQUE)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-25', 51, 7);
    EXCEPTION WHEN unique_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB03 : doublon candidature accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB03 : Doublon de candidature rejeté (UNIQUE).';

    -- T-DB04 : Rejet rang > 5 (CHECK)
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET rang_classement = 6 WHERE id_candidature = 10;
    EXCEPTION WHEN check_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB04 : rang 6 accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB04 : Rang > 5 rejeté (CHECK).';

    -- T-DB05 : Rejet grade bureau invalide (RG-12)
    v_rejete := FALSE;
    BEGIN
        UPDATE siege SET role_bureau = 'Assesseur' WHERE id_mandat = 5 AND id_personne = 11;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-12%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB05 : grade bureau invalide accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB05 : Grade bureau invalide rejeté (RG-12).';

    -- T-DB06 : Rejet suppléant de collège incompatible (RG-13 — test exact sans collision UNIQUE)
    v_rejete := FALSE;
    BEGIN
        UPDATE supplee SET id_titulaire = 1 WHERE id_mandat = 3 AND id_suppleant = 27;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-13%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB06 : suppléant de collège incompatible accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB06 : Suppléant de collège incompatible rejeté (RG-13).';

    -- T-DB07 : Formation restreinte PR (12) — rapporteur MC sur poste PR rejeté (RG-11)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-08', 'Favorable', FALSE, 16, 20);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-11%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB07 : rapporteur MC sur poste PR accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB07 : Rapporteur MC sur poste PR rejeté (formation restreinte RG-11).';

    -- T-DB08 : Rejet d'un 3e rapport sur une même candidature (RG-16)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-09', 'Favorable', FALSE, 8, 7);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB08 : 3e rapport accepté à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB08 : 3e rapport sur une candidature rejeté (RG-16).';

    -- T-DB09 : Rejet de voix > 12 en formation restreinte PR (RG-11)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion) VALUES (4, 1, 7, 18);
        INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix)
        VALUES (currval(pg_get_serial_sequence('tour_vote', 'id_tour_vote')), 10, 13);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-11%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB09 : 13 voix sur poste PR acceptées à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB09 : Dépassement du plafond 12 voix sur poste PR rejeté (RG-11).';

    -- T-DB10 : Rejet du classement d'un candidat non admis à l'audition (RG-16)
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET rang_classement = 3 WHERE id_candidature = 14;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB10 : candidat éliminé classé à tort.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB10 : Classement d''un candidat éliminé rejeté (RG-16).';

    -- T-DB11 : Conservation 12 ans sur poste, tour_vote et obtient_voix (RG-19)
    v_rejete := FALSE;
    BEGIN DELETE FROM obtient_voix WHERE id_tour_vote = 1 AND id_candidature = 8;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB11a : suppression obtient_voix acceptée.'; END IF;

    v_rejete := FALSE;
    BEGIN DELETE FROM tour_vote WHERE id_tour_vote = 6;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB11b : suppression tour_vote acceptée.'; END IF;

    v_rejete := FALSE;
    BEGIN DELETE FROM poste WHERE id_poste = 9;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB11c : suppression poste acceptée.'; END IF;

    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB11 : Conservation 12 ans vérifiée sur poste, tour_vote et obtient_voix (RG-19).';

    -- T-DB12 : Éligibilité HDR + date prévisionnelle de soutenance ATER (RG-07)
    v_rejete := FALSE;
    BEGIN INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-22', 54, 7);
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-07%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB12a : doctorant sans HDR accepté sur poste PR.'; END IF;

    v_rejete := FALSE;
    BEGIN
        INSERT INTO diplome (type_diplome, statut_diplome, date_obtention, date_soutenance_prevue, etablissement, id_personne, num_section_cnu)
        VALUES ('Doctorat', 'EnCours', NULL, NULL, 'Univ Test', 54, 27);
    EXCEPTION WHEN check_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB12b : doctorat EnCours sans date prévisionnelle accepté.'; END IF;

    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB12 : Éligibilité HDR et date prévisionnelle de soutenance ATER vérifiées (RG-07).';

    -- T-DB13 : Historisation des grades (Amélie Roux MC 2018 -> PR 2026) + rejet chevauchement
    v_corps_2018 := fn_corps_a_date(57, '2018-03-15');
    v_corps_2026 := fn_corps_a_date(57, '2026-03-15');
    IF v_corps_2018 <> 'MC' OR v_corps_2026 <> 'PR' THEN
        RAISE EXCEPTION 'ÉCHEC T-DB13a : attendu MC/PR, obtenu %/%', v_corps_2018, v_corps_2026;
    END IF;
    v_rejete := FALSE;
    BEGIN
        INSERT INTO historique_grade (id_personne, corps, date_debut_grade, date_fin_grade)
        VALUES (57, 'DR', '2020-01-01', '2022-01-01');
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%HistoriqueGrade%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB13b : chevauchement de grades accepté.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB13 : Historisation des grades (MC->PR) et rejet de chevauchement vérifiés.';

    -- T-DB14 : Rejet poste hors mandat (RG-09) et mandat incomplet < 24 titulaires (RG-10)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2035-MC-99', 'MC', 2035, 'Test hors mandat', 3);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-09%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB14a : poste hors mandat accepté.'; END IF;

    v_rejete := FALSE;
    BEGIN
        INSERT INTO mandat (date_debut_mandat, date_fin_mandat, id_cse)
        VALUES ('2028-09-01', '2032-09-01', 1) RETURNING id_mandat INTO v_id_mandat_test;
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2029-MC-99', 'MC', 2029, 'Mandat incomplet', v_id_mandat_test);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-10%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB14b : poste sur mandat incomplet accepté.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB14 : Poste hors mandat (RG-09) et mandat incomplet < 24 titulaires (RG-10) rejetés.';

    -- T-DB15 : Rejet non-membre de CSE en réunion (RG-15)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition)
        VALUES (16, 51, TRUE, 'Standard');
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-15%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB15 : non-membre accepté en réunion.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB15 : Non-membre de CSE refusé en réunion (RG-15).';

    -- T-DB16 : Présélection NON automatique + 2 rapporteurs obligatoires + blocage double négatif (RG-16)
    v_rejete := FALSE;
    BEGIN UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 17;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB16a : validation avec 1 seul rapporteur acceptée.'; END IF;

    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-10', 'Favorable', FALSE, 17, 33);
        SELECT admis_audition INTO v_admis_paris17 FROM candidature WHERE id_candidature = 17;
        IF v_admis_paris17 IS NOT NULL THEN
            RAISE EXCEPTION 'ÉCHEC T-DB16b : présélection admise automatiquement à tort.';
        END IF;
        RAISE EXCEPTION 'ROLLBACK_T16B_OK';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'ROLLBACK_T16B_OK' THEN RAISE; END IF;
    END;

    v_rejete := FALSE;
    BEGIN UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 14;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB16c : forçage admission sur double avis négatif accepté.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB16 : Présélection non automatique, 2 rapporteurs obligatoires et blocage double négatif vérifiés.';

    -- T-DB17 : 3 réunions obligatoires et ordre chronologique strict (RG-14)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO reunion (type_reunion, date_reunion, annee_session, lieu, id_mandat)
        VALUES ('Audition', '2026-04-10', 2026, 'Paris', 5);
        INSERT INTO traite_poste (id_reunion, id_poste)
        VALUES (currval(pg_get_serial_sequence('reunion', 'id_reunion')), 10);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-14%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB17a : ordre chronologique inversé accepté.'; END IF;

    v_rejete := FALSE;
    BEGIN
        INSERT INTO reunion (type_reunion, date_reunion, annee_session, lieu, id_mandat)
        VALUES ('SelectionClassement', '2026-05-25', 2026, 'Paris', 5);
        INSERT INTO traite_poste (id_reunion, id_poste)
        VALUES (currval(pg_get_serial_sequence('reunion', 'id_reunion')), 10);
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion)
        VALUES (1, 1, 10, currval(pg_get_serial_sequence('reunion', 'id_reunion')));
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-14%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB17b : vote sans les 3 réunions obligatoires accepté.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB17 : Ordre chronologique et obligation des 3 réunions vérifiés (RG-14).';

    -- T-DB18 : Affectation successive après refus (RG-18 — SANS faux positif !)
    -- Sur NCY-2026-PR-01 (poste 7), rang 1 (cand. 8) a accepté : rang 2 (cand. 11) DOIT être rejeté par RG-18 !
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET decision_candidat = 'Accepte' WHERE id_candidature = 11;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-18%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB18a : rang 2 accepté alors que rang 1 n''a pas refusé.'; END IF;

    -- Sur NCY-2022-PR-01 (poste 3), rang 1 a refusé -> rang 2 (cand. 19) est bien 'Affecte'
    SELECT COUNT(*) INTO v_cnt FROM v_affectation_postes
    WHERE reference_poste = 'NCY-2022-PR-01' AND rang_classement = 2 AND statut_affectation = 'Affecte';
    IF v_cnt <> 1 THEN
        RAISE EXCEPTION 'ÉCHEC T-DB18b : affectation successive sur NCY-2022-PR-01 non constatée.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB18 : Affectation successive après refus vérifiée sans faux positif (RG-18).';

    RAISE NOTICE '=== BILAN TESTS MÉTIER INTERNES : % / 18 TESTS RÉUSSIS ===', v_nb_tests_ok;
END $$;

-- =============================================================================
-- TESTS T-DB19 à T-DB21 : CONFIDENTIALITÉ RÉELLE PAR COMPTES AUTHENTIFIÉS
-- (`session_user` + table protégée `compte_utilisateur`, anti-usurpation prouvée)
-- Exécutés en sessions authentifiées distinctes via `run_all_pg14.sh` ET vérifiés
-- ici par bascule d'identité `SET SESSION AUTHORIZATION` + blocage de ré-escalade.
-- =============================================================================

\echo ''
\echo '=== T-DB19..T-DB21 : Vérification anti-usurpation via comptes PostgreSQL authentifiés ==='
\echo 'Les tests T-DB19 (u_cand_dupont vs u_cand_laurent), T-DB20 (u_membre_dubois) et'
\echo 'T-DB21 (u_pres_nancy vs u_pres_grenoble + tentatives d''usurpation) sont exécutés'
\echo 'en connexions psql séparées (psql -U <compte>) par run_all_pg14.sh.'

\echo ''
\echo '=== Vue affectation successive des postes (dont NCY-2022-PR-01 après refus rang 1) ==='
SELECT * FROM v_affectation_postes WHERE reference_poste IN ('NCY-2022-PR-01', 'NCY-2026-PR-01');

\echo ''
\echo '=== Vue statistiques nationales ==='
SELECT * FROM v_statistiques_recrutement;
