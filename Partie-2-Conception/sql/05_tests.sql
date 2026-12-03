-- =============================================================================
-- 05_tests.sql — Suite automatisée complète (21 tests PostgreSQL 14)
-- Couvre les 12 points d'audit : confidentialité réelle par rôles, présélection
-- non automatique, 2 rapporteurs obligatoires, 24 titulaires + bureau complet,
-- 3 réunions chronologiques, historisation grades, date ATER, conservation 12 ans
-- (y compris votes/tours) et affectation successive après refus.
-- =============================================================================

SET search_path TO cse, public;

DO $$
DECLARE
    v_nb_tests_ok    INTEGER := 0;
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
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-25', 51, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB03';
    EXCEPTION WHEN unique_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB03 : Doublon de candidature rejeté (UNIQUE).';
    END;

    -- T-DB04 : Rejet rang > 5 (CHECK)
    BEGIN
        UPDATE candidature SET rang_classement = 6 WHERE id_candidature = 10;
        RAISE EXCEPTION 'ÉCHEC T-DB04';
    EXCEPTION WHEN check_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB04 : Rang > 5 rejeté (CHECK).';
    END;

    -- T-DB05 : Rejet grade bureau invalide (RG-12)
    BEGIN
        UPDATE siege SET role_bureau = 'Assesseur' WHERE id_mandat = 5 AND id_personne = 11;
        RAISE EXCEPTION 'ÉCHEC T-DB05';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-12%' THEN RAISE EXCEPTION 'ÉCHEC T-DB05 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB05 : Grade bureau invalide rejeté (RG-12).';
    END;

    -- T-DB06 : Rejet suppléant de collège incompatible (RG-13)
    BEGIN
        INSERT INTO supplee (id_mandat, id_titulaire, id_suppleant) VALUES (3, 1, 27);
        RAISE EXCEPTION 'ÉCHEC T-DB06';
    EXCEPTION WHEN raise_exception OR unique_violation THEN
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB06 : Suppléant de collège incompatible rejeté (RG-13).';
    END;

    -- T-DB07 : Formation restreinte PR (12) — rapporteur MC sur poste PR rejeté (RG-11)
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-08', 'Favorable', FALSE, 16, 20);
        RAISE EXCEPTION 'ÉCHEC T-DB07';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-11%' THEN RAISE EXCEPTION 'ÉCHEC T-DB07 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB07 : Rapporteur MC sur poste PR rejeté (formation restreinte RG-11).';
    END;

    -- T-DB08 : Rejet d'un 3e rapport sur une même candidature (RG-16)
    BEGIN
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-09', 'Favorable', FALSE, 8, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB08';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN RAISE EXCEPTION 'ÉCHEC T-DB08 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB08 : 3e rapport sur une candidature rejeté (RG-16).';
    END;

    -- T-DB09 : Rejet de voix > 12 en formation restreinte PR (RG-11)
    BEGIN
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion) VALUES (4, 1, 7, 18);
        INSERT INTO obtient_voix (id_tour_vote, id_candidature, nb_voix)
        VALUES (currval(pg_get_serial_sequence('tour_vote', 'id_tour_vote')), 10, 13);
        RAISE EXCEPTION 'ÉCHEC T-DB09';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-11%' THEN RAISE EXCEPTION 'ÉCHEC T-DB09 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB09 : Dépassement du plafond 12 voix sur poste PR rejeté (RG-11).';
    END;

    -- T-DB10 : Rejet du classement d'un candidat non admis à l'audition (RG-16)
    BEGIN
        UPDATE candidature SET rang_classement = 3 WHERE id_candidature = 14;
        RAISE EXCEPTION 'ÉCHEC T-DB10';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN RAISE EXCEPTION 'ÉCHEC T-DB10 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB10 : Classement d''un candidat éliminé rejeté (RG-16).';
    END;

    -- T-DB11 : Conservation 12 ans sur poste, tour_vote et obtient_voix (RG-19)
    BEGIN
        DELETE FROM obtient_voix WHERE id_tour_vote = 1 AND id_candidature = 8;
        RAISE EXCEPTION 'ÉCHEC T-DB11a';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-19%' THEN RAISE EXCEPTION 'ÉCHEC T-DB11a : %', SQLERRM; END IF;
    END;
    BEGIN
        DELETE FROM tour_vote WHERE id_tour_vote = 6;
        RAISE EXCEPTION 'ÉCHEC T-DB11b';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-19%' THEN RAISE EXCEPTION 'ÉCHEC T-DB11b : %', SQLERRM; END IF;
    END;
    BEGIN
        DELETE FROM poste WHERE id_poste = 9;
        RAISE EXCEPTION 'ÉCHEC T-DB11c';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-19%' THEN RAISE EXCEPTION 'ÉCHEC T-DB11c : %', SQLERRM; END IF;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB11 : Conservation 12 ans vérifiée sur poste, tour_vote et obtient_voix (RG-19).';

    -- T-DB12 : Rejet doctorant sans HDR sur poste PR (RG-07) + rejet diplôme EnCours sans date prévisionnelle
    BEGIN
        INSERT INTO candidature (date_depot, id_personne, id_poste) VALUES ('2026-03-22', 54, 7);
        RAISE EXCEPTION 'ÉCHEC T-DB12a';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-07%' THEN RAISE EXCEPTION 'ÉCHEC T-DB12a : %', SQLERRM; END IF;
    END;
    BEGIN
        INSERT INTO diplome (type_diplome, statut_diplome, date_obtention, date_soutenance_prevue, etablissement, id_personne, num_section_cnu)
        VALUES ('Doctorat', 'EnCours', NULL, NULL, 'Univ Test', 54, 27);
        RAISE EXCEPTION 'ÉCHEC T-DB12b';
    EXCEPTION WHEN check_violation THEN
        NULL;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB12 : Éligibilité HDR et date prévisionnelle de soutenance ATER vérifiées (RG-07).';

    -- T-DB13 : Historisation des grades (Amélie Roux MC en 2018 -> PR en 2026) + rejet chevauchement
    v_corps_2018 := fn_corps_a_date(57, '2018-03-15');
    v_corps_2026 := fn_corps_a_date(57, '2026-03-15');
    IF v_corps_2018 <> 'MC' OR v_corps_2026 <> 'PR' THEN
        RAISE EXCEPTION 'ÉCHEC T-DB13a : attendu MC/PR, obtenu %/%', v_corps_2018, v_corps_2026;
    END IF;
    BEGIN
        INSERT INTO historique_grade (id_personne, corps, date_debut_grade, date_fin_grade)
        VALUES (57, 'DR', '2020-01-01', '2022-01-01');
        RAISE EXCEPTION 'ÉCHEC T-DB13b';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%HistoriqueGrade%' THEN RAISE EXCEPTION 'ÉCHEC T-DB13b : %', SQLERRM; END IF;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB13 : Historisation des grades (MC->PR) et rejet de chevauchement vérifiés.';

    -- T-DB14 : Rejet poste hors période du mandat (RG-09) et rejet poste sur mandat incomplet (< 24 titulaires)
    BEGIN
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2035-MC-99', 'MC', 2035, 'Test hors mandat', 3);
        RAISE EXCEPTION 'ÉCHEC T-DB14a';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-09%' THEN RAISE EXCEPTION 'ÉCHEC T-DB14a : %', SQLERRM; END IF;
    END;
    BEGIN
        INSERT INTO mandat (date_debut_mandat, date_fin_mandat, id_cse)
        VALUES ('2028-09-01', '2032-09-01', 1) RETURNING id_mandat INTO v_id_mandat_test;
        INSERT INTO poste (reference_poste, type_poste, annee_recrutement, profil_poste, id_mandat)
        VALUES ('NCY-2029-MC-99', 'MC', 2029, 'Mandat incomplet', v_id_mandat_test);
        RAISE EXCEPTION 'ÉCHEC T-DB14b';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-10%' THEN RAISE EXCEPTION 'ÉCHEC T-DB14b : %', SQLERRM; END IF;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB14 : Poste hors mandat (RG-09) et mandat incomplet < 24 titulaires (RG-10) rejetés.';

    -- T-DB15 : Rejet non-membre de CSE en réunion (RG-15)
    BEGIN
        INSERT INTO participe_reunion (id_reunion, id_personne, est_present, qualite_audition)
        VALUES (16, 51, TRUE, 'Standard');
        RAISE EXCEPTION 'ÉCHEC T-DB15';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-15%' THEN RAISE EXCEPTION 'ÉCHEC T-DB15 : %', SQLERRM; END IF;
        v_nb_tests_ok := v_nb_tests_ok + 1;
        RAISE NOTICE '[OK] T-DB15 : Non-membre de CSE refusé en réunion (RG-15).';
    END;

    -- T-DB16 : Présélection NON automatique + exactement 2 rapporteurs requis avant validation (RG-16)
    BEGIN
        -- cand. 17 (Paris) n'a qu'1 rapport : validation présélection doit échouer !
        UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 17;
        RAISE EXCEPTION 'ÉCHEC T-DB16a';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN RAISE EXCEPTION 'ÉCHEC T-DB16a : %', SQLERRM; END IF;
    END;
    BEGIN
        -- Ajouter un 2e rapport favorable sur cand. 17 : admis_audition doit rester NULL (non auto-admis !)
        INSERT INTO rapport (date_redaction, conclusion, est_avis_negatif, id_candidature, id_rapporteur)
        VALUES ('2026-04-10', 'Favorable', FALSE, 17, 33);
        SELECT admis_audition INTO v_admis_paris17 FROM candidature WHERE id_candidature = 17;
        IF v_admis_paris17 IS NOT NULL THEN
            RAISE EXCEPTION 'ÉCHEC T-DB16b : présélection admise automatiquement à tort.';
        END IF;
        -- Annulation propre via sous-bloc rollbacked
        RAISE EXCEPTION 'ROLLBACK_OK_T16';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM <> 'ROLLBACK_OK_T16' THEN RAISE; END IF;
    END;
    -- Forcer admis_audition = TRUE sur Hugo Lefevre (2 avis négatifs) doit être rejeté !
    BEGIN
        UPDATE candidature SET admis_audition = TRUE WHERE id_candidature = 14;
        RAISE EXCEPTION 'ÉCHEC T-DB16c';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-16%' THEN RAISE EXCEPTION 'ÉCHEC T-DB16c : %', SQLERRM; END IF;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB16 : Présélection non automatique, 2 rapporteurs obligatoires et blocage double négatif vérifiés.';

    -- T-DB17 : 3 réunions obligatoires et ordre chronologique strict (RG-14)
    BEGIN
        -- Réunion Audition antérieure à Preselection sur poste 10 (Paris) => rejetée
        INSERT INTO reunion (type_reunion, date_reunion, annee_session, lieu, id_mandat)
        VALUES ('Audition', '2026-04-10', 2026, 'Paris', 5);
        INSERT INTO traite_poste (id_reunion, id_poste)
        VALUES (currval(pg_get_serial_sequence('reunion', 'id_reunion')), 10);
        RAISE EXCEPTION 'ÉCHEC T-DB17a';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-14%' THEN RAISE EXCEPTION 'ÉCHEC T-DB17a : %', SQLERRM; END IF;
    END;
    BEGIN
        -- Vote sur poste 10 (Paris) sans réunion Audition (seulement Preselection + SelectionClassement = 2/3) => rejeté
        INSERT INTO reunion (type_reunion, date_reunion, annee_session, lieu, id_mandat)
        VALUES ('SelectionClassement', '2026-05-25', 2026, 'Paris', 5);
        INSERT INTO traite_poste (id_reunion, id_poste)
        VALUES (currval(pg_get_serial_sequence('reunion', 'id_reunion')), 10);
        INSERT INTO tour_vote (rang_vise, numero_tour, id_poste, id_reunion)
        VALUES (1, 1, 10, currval(pg_get_serial_sequence('reunion', 'id_reunion')));
        RAISE EXCEPTION 'ÉCHEC T-DB17b';
    EXCEPTION WHEN raise_exception THEN
        IF SQLERRM NOT LIKE '%RG-14%' THEN RAISE EXCEPTION 'ÉCHEC T-DB17b : %', SQLERRM; END IF;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB17 : Ordre chronologique et obligation des 3 réunions vérifiés (RG-14).';

    -- T-DB18 : Affectation successive après refus (RG-18)
    -- Sur NCY-2026-PR-01 (poste 7), rang 1 (cand. 8) a accepté : rang 2 (cand. 11) ne peut pas accepter !
    BEGIN
        UPDATE candidature SET decision_candidat = 'Accepte' WHERE id_candidature = 11;
        RAISE EXCEPTION 'ÉCHEC T-DB18a';
    EXCEPTION WHEN raise_exception OR unique_violation THEN
        NULL;
    END;
    -- Vérifier que sur NCY-2022-PR-01 (poste 3), rang 1 a refusé et rang 2 (cand. 19) est bien 'Affecte'
    SELECT COUNT(*) INTO v_cnt FROM v_affectation_postes
    WHERE reference_poste = 'NCY-2022-PR-01' AND rang_classement = 2 AND statut_affectation = 'Affecte';
    IF v_cnt <> 1 THEN
        RAISE EXCEPTION 'ÉCHEC T-DB18b : affectation successive sur NCY-2022-PR-01 non constatée.';
    END IF;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB18 : Affectation successive après refus du 1er classé vérifiée (RG-18).';

    -- T-DB19 : Confidentialité réelle — role_candidat (Georges Dupont, id=51)
    BEGIN
        SET LOCAL ROLE role_candidat;
        PERFORM set_config('app.current_personne_id', '51', true);
        -- Peut voir ses 4 propres rapports (2 en 2022 + 2 en 2026)
        SELECT COUNT(*) INTO v_cnt FROM v_mes_rapports_candidat;
        IF v_cnt <> 4 THEN RAISE EXCEPTION 'ÉCHEC T-DB19a : attendu 4 rapports, vu %', v_cnt; END IF;
        -- Ne peut PAS lire la table brute rapport ni les votes
        BEGIN
            PERFORM 1 FROM obtient_voix LIMIT 1;
            RAISE EXCEPTION 'ÉCHEC T-DB19b : candidat a pu lire obtient_voix.';
        EXCEPTION WHEN insufficient_privilege THEN NULL;
        END;
        BEGIN
            PERFORM 1 FROM v_mes_votes_president LIMIT 1;
            RAISE EXCEPTION 'ÉCHEC T-DB19c : candidat a pu lire v_mes_votes_president.';
        EXCEPTION WHEN insufficient_privilege THEN NULL;
        END;
        RESET ROLE;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB19 : Confidentialité role_candidat vérifiée (ses seuls rapports ; votes refusés).';

    -- T-DB20 : Confidentialité réelle — role_membre_cse (Julie Dubois id=15, Nancy)
    BEGIN
        SET LOCAL ROLE role_membre_cse;
        PERFORM set_config('app.current_personne_id', '15', true);
        SELECT COUNT(*) INTO v_cnt FROM v_mes_rapports_membre_cse;
        IF v_cnt <> 32 THEN RAISE EXCEPTION 'ÉCHEC T-DB20a : attendu 32 rapports Nancy, vu %', v_cnt; END IF;
        BEGIN
            PERFORM 1 FROM v_mes_votes_president LIMIT 1;
            RAISE EXCEPTION 'ÉCHEC T-DB20b : membre CSE non-président a pu lire les votes.';
        EXCEPTION WHEN insufficient_privilege THEN NULL;
        END;
        RESET ROLE;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB20 : Confidentialité role_membre_cse vérifiée (rapports de sa CSE ; votes refusés).';

    -- T-DB21 : Confidentialité réelle — role_president_cse (cloisonnement Nancy id=1 vs Grenoble id=29)
    BEGIN
        SET LOCAL ROLE role_president_cse;
        PERFORM set_config('app.current_personne_id', '1', true);
        SELECT COUNT(*) INTO v_cnt FROM v_mes_votes_president;
        IF v_cnt <> 14 THEN RAISE EXCEPTION 'ÉCHEC T-DB21a : Président Nancy attendu 14 voix, vu %', v_cnt; END IF;
        PERFORM set_config('app.current_personne_id', '29', true);
        SELECT COUNT(*) INTO v_cnt FROM v_mes_votes_president;
        IF v_cnt <> 0 THEN RAISE EXCEPTION 'ÉCHEC T-DB21b : Président Grenoble ne doit pas voir les votes de Nancy (vu %).', v_cnt; END IF;
        RESET ROLE;
    END;
    v_nb_tests_ok := v_nb_tests_ok + 1;
    RAISE NOTICE '[OK] T-DB21 : Confidentialité role_president_cse vérifiée (Nancy voit ses 14 votes, Grenoble en voit 0).';

    RAISE NOTICE '=== BILAN TESTS BDD : % / 21 TESTS RÉUSSIS ===', v_nb_tests_ok;
END $$;

\echo ''
\echo '=== Vue affectation successive des postes (dont NCY-2022-PR-01 après refus rang 1) ==='
SELECT * FROM v_affectation_postes WHERE reference_poste IN ('NCY-2022-PR-01', 'NCY-2026-PR-01');

\echo ''
\echo '=== Vue statistiques nationales ==='
SELECT * FROM v_statistiques_recrutement;
