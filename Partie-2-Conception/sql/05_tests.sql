-- =============================================================================
-- 05_tests.sql — Automated test suite with zero false positives (21 PostgreSQL 14 tests)
-- Every negative test uses a boolean flag `v_rejete` checked OUTSIDE the EXCEPTION
-- block so no failure exception can ever be accidentally caught.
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
    -- T-DB01: Parity of 24 titulars (12 PR/DR + 12 MC/CR) + complete board across all 5 mandates
    PERFORM fn_verifier_mandat_complet(1);
    PERFORM fn_verifier_mandat_complet(2);
    PERFORM fn_verifier_mandat_complet(3);
    PERFORM fn_verifier_mandat_complet(4);
    PERFORM fn_verifier_mandat_complet(5);
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB01: 12/12 parity, complete board, university staff, and external members verified across all 5 mandates.';

    -- T-DB02: Double negative review => automatic elimination (Hugo Lefevre, cand. 14)
    SELECT admis_audition INTO v_admis_hugo FROM candidature WHERE id_candidature = 14;
    IF v_admis_hugo IS DISTINCT FROM FALSE THEN
        RAISE EXCEPTION 'FAIL T-DB02: Hugo Lefevre must have admis_audition = FALSE.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB02: Double negative review automatically eliminates candidate from audition (RG-16).';

    -- T-DB03: Reject duplicate application (UNIQUE)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-25', 51, 7);
    EXCEPTION WHEN unique_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB03: duplicate application wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB03: Duplicate application rejected (UNIQUE).';

    -- T-DB04: Reject rank > 5 (CHECK)
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET rang_classement = 6 WHERE id_candidature = 10;
    EXCEPTION WHEN check_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB04: rank 6 wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB04: Ranking position > 5 rejected (CHECK).';

    -- T-DB05: Reject invalid board rank (RG-12)
    v_rejete := FALSE;
    BEGIN
        UPDATE siege SET role_bureau = 'Assesseur' WHERE id_mandat = 5 AND id_personne = 11;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-12%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB05: invalid board rank wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB05: Invalid board member rank rejected (RG-12).';

    -- T-DB06: Reject substitute from incompatible college (RG-13)
    v_rejete := FALSE;
    BEGIN
        UPDATE supplee SET id_titulaire = 1 WHERE id_mandat = 3 AND id_suppleant = 27;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-13%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB06: incompatible college substitute wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB06: Substitute from incompatible college rejected (RG-13).';

    -- T-DB07: Restricted PR panel (12) — MC reviewer on PR position rejected (RG-11)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-08', 'Favorable', FALSE, 16, 20);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-11%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB07: MC reviewer on PR position wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB07: MC reviewer on PR position rejected (restricted panel RG-11).';

    -- T-DB08: Reject 3rd review report on the same application (RG-16)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-09', 'Favorable', FALSE, 8, 7);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB08: 3rd review report wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB08: 3rd review report on one application rejected (RG-16).';

    -- T-DB09: Reject > 12 votes in restricted PR panel (RG-11)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion) VALUES (4, 1, 7, 18);
        INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix)
        VALUES (currval(pg_get_serial_sequence('tour_vote', 'id_tour_vote')), 10, 13);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-11%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB09: 13 votes on PR position wrongly accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB09: Exceeding 12-vote cap on PR position rejected (RG-11).';

    -- T-DB10: Reject ranking of an eliminated candidate (RG-16)
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET rang_classement = 3 WHERE id_candidature = 14;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB10: eliminated candidate wrongly ranked.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB10: Ranking of an eliminated candidate rejected (RG-16).';

    -- T-DB11: 12-year retention on poste, tour_vote, and obtient_voix (RG-19)
    v_rejete := FALSE;
    BEGIN DELETE FROM obtient_voix WHERE id_tour_vote = 1 AND id_candidature = 8;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB11a: obtient_voix deletion accepted.'; END IF;

    v_rejete := FALSE;
    BEGIN DELETE FROM tour_vote WHERE id_tour_vote = 6;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB11b: tour_vote deletion accepted.'; END IF;

    v_rejete := FALSE;
    BEGIN DELETE FROM poste WHERE id_poste = 9;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-19%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB11c: poste deletion accepted.'; END IF;

    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB11: 12-year retention enforced on poste, tour_vote, and obtient_voix (RG-19).';

    -- T-DB12: HDR eligibility + planned defense date for ATER (RG-07)
    v_rejete := FALSE;
    BEGIN INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-22', 54, 7);
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-07%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB12a: doctoral student without HDR accepted on PR position.'; END IF;

    v_rejete := FALSE;
    BEGIN
        INSERT INTO diplome (type_diplome, statut_diplome, date_obtention, date_soutenance_prevue, etablissement, id_personne, num_section_cnu)
        VALUES ('Doctorat', 'EnCours', NULL, NULL, 'Univ Test', 54, 27);
    EXCEPTION WHEN check_violation THEN
        v_rejete := TRUE;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB12b: ongoing doctorate without planned defense date accepted.'; END IF;

    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB12: HDR eligibility and planned ATER defense date enforced (RG-07).';

    -- T-DB13: Rank history (Amelie Roux MC 2018 -> PR 2026) + overlap rejection
    v_corps_2018 := fn_corps_a_date(57, '2018-03-15');
    v_corps_2026 := fn_corps_a_date(57, '2026-03-15');
    IF v_corps_2018 <> 'MC' OR v_corps_2026 <> 'PR' THEN
        RAISE EXCEPTION 'FAIL T-DB13a: expected MC/PR, got %/%', v_corps_2018, v_corps_2026;
    END IF;
    v_rejete := FALSE;
    BEGIN
        INSERT INTO historique_grade (id_personne, corps, date_debut_grade, date_fin_grade)
        VALUES (57, 'DR', '2020-01-01', '2022-01-01');
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%HistoriqueGrade%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB13b: overlapping rank periods accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB13: Rank history (MC -> PR) and non-overlapping periods verified.';

    -- T-DB14: Reject position outside mandate (RG-09) and incomplete mandate < 24 titulars (RG-10)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2035-MC-99', 'MC', 2035, 'Out-of-mandate test', 3);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-09%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB14a: out-of-mandate position accepted.'; END IF;

    v_rejete := FALSE;
    BEGIN
        INSERT INTO mandat (date_debut_mandat, date_fin_mandat, id_cse)
        VALUES ('2028-09-01', '2032-09-01', 1) RETURNING id_mandat INTO v_id_mandat_test;
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2029-MC-99', 'MC', 2029, 'Incomplete mandate', v_id_mandat_test);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-10%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB14b: position on incomplete mandate accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB14: Out-of-mandate position (RG-09) and incomplete mandate < 24 titulars (RG-10) rejected.';

    -- T-DB15: Reject non-CSE member attending a meeting (RG-15)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition)
        VALUES (16, 51, TRUE, 'Standard');
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-15%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB15: non-member accepted in meeting.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB15: Non-CSE member refused from meeting (RG-15).';

    -- T-DB16: Non-automatic preselection + 2 required reviewers + double-negative lock (RG-16)
    v_rejete := FALSE;
    BEGIN UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 17;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB16a: admission with only 1 reviewer accepted.'; END IF;

    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-10', 'Favorable', FALSE, 17, 33);
        SELECT admis_audition INTO v_admis_paris17 FROM candidature WHERE id_candidature = 17;
        IF v_admis_paris17 IS NOT NULL THEN
            RAISE EXCEPTION 'FAIL T-DB16b: preselection wrongly granted automatically.';
        END IF;
        RAISE EXCEPTION 'ROLLBACK_T16B_OK';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'ROLLBACK_T16B_OK' THEN RAISE; END IF;
    END;

    v_rejete := FALSE;
    BEGIN UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 14;
    EXCEPTION WHEN raise_exception THEN IF SQLERRM LIKE '%RG-16%' THEN v_rejete := TRUE; ELSE RAISE; END IF; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB16c: forcing admission after double negative review accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB16: Non-automatic preselection, 2 required reviewers, and double-negative lock verified.';

    -- T-DB17: 3 mandatory meetings and strict chronological order (RG-14)
    v_rejete := FALSE;
    BEGIN
        INSERT INTO reunion (type_reunion, date_reunion, annee_session, lieu, id_mandat)
        VALUES ('Audition', '2026-04-10', 2026, 'Paris', 5);
        INSERT INTO traite_poste (id_reunion, id_poste)
        VALUES (currval(pg_get_serial_sequence('reunion', 'id_reunion')), 10);
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-14%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB17a: reversed meeting chronology accepted.'; END IF;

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
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB17b: voting without all 3 mandatory meetings accepted.'; END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB17: Strict meeting chronology and 3 mandatory meetings enforced (RG-14).';

    -- T-DB18: Cascade appointment after refusal (RG-18 — zero false positives)
    v_rejete := FALSE;
    BEGIN
        UPDATE candidature SET decision_candidat = 'Accepte' WHERE id_candidature = 11;
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM LIKE '%RG-18%' THEN v_rejete := TRUE; ELSE RAISE; END IF;
    END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB18a: rank 2 accepted while rank 1 had not refused.'; END IF;

    SELECT COUNT(*) INTO v_cnt FROM v_affectation_postes
    WHERE reference_poste = 'NCY-2022-PR-01' AND rang_classement = 2 AND statut_affectation = 'Affecte';
    IF v_cnt <> 1 THEN
        RAISE EXCEPTION 'FAIL T-DB18b: cascade appointment on NCY-2022-PR-01 not observed.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB18: Cascade appointment after refusal verified with zero false positives (RG-18).';

    RAISE NOTICE '=== INTERNAL BUSINESS RULE TESTS SUMMARY: % / 18 TESTS PASSED ===', v_nb_tests_ok;
END $$;

\echo ''
\echo '=== T-DB19..T-DB21: Anti-spoofing and confidentiality via authenticated PostgreSQL accounts ==='
\echo 'Tests T-DB19 (u_cand_dupont vs u_cand_laurent), T-DB20 (u_membre_dubois), and'
\echo 'T-DB21 (u_pres_nancy vs u_pres_grenoble + spoofing attempts) run via separate'
\echo 'authenticated psql sessions (psql -U <account>) in run_all_pg14.sh.'

\echo ''
\echo '=== Cascade position assignment view (including NCY-2022-PR-01 after rank-1 refusal) ==='
SELECT * FROM v_affectation_postes WHERE reference_poste IN ('NCY-2022-PR-01', 'NCY-2026-PR-01');

\echo ''
\echo '=== Recruitment summary statistics view ==='
SELECT * FROM v_statistiques_recrutement;
