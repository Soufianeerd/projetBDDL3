#!/bin/zsh
# Script portable et sûr d'exécution des 5 scripts SQL + tests d'authentification
# multi-comptes (anti-usurpation session_user) sous PostgreSQL 14.
#
# Utilisation :
#   ./run_all_pg14.sh
#       -> démarre une instance isolée éphémère (mktemp -d), exécute 01 -> 05 avec
#          ON_ERROR_STOP=1, puis lance des connexions psql réellement authentifiées
#          sous 5 comptes PostgreSQL distincts (T-DB19..T-DB21), enregistre les sorties
#          réelles et nettoie uniquement ce répertoire temporaire.
#   ./run_all_pg14.sh --use-existing-db <nom_bdd>
#       -> exécute sur un serveur PostgreSQL déjà démarré sans créer d'instance.

set -euo pipefail

SQL_DIR="$(cd "$(dirname "$0")" && pwd)"
OUT_REQUETES="$SQL_DIR/resultats_requetes.txt"
OUT_TESTS="$SQL_DIR/resultats_tests.txt"
OUT_INVENTAIRE="$SQL_DIR/inventaire_tables.txt"

USE_EXISTING_DB=""
if [[ "${1:-}" == "--use-existing-db" && -n "${2:-}" ]]; then
    USE_EXISTING_DB="$2"
fi

WORK_TMP=""
PGDATA=""
PSQL_HOST_ARGS=()
DB_NAME="projet_cse_l3"

cleanup() {
    if [[ -n "$PGDATA" && -f "$PGDATA/postmaster.pid" ]]; then
        pg_ctl -D "$PGDATA" -m fast stop > /dev/null 2>&1 || true
    fi
    if [[ -n "$WORK_TMP" && -d "$WORK_TMP" ]]; then
        rm -rf "$WORK_TMP"
    fi
}
trap cleanup EXIT

if [[ -n "$USE_EXISTING_DB" ]]; then
    echo "=== Mode serveur existant : base '$USE_EXISTING_DB' ==="
    DB_NAME="$USE_EXISTING_DB"
else
    WORK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/pg_cse_l3_XXXXXX")"
    PGDATA="$WORK_TMP/pgdata"
    initdb -D "$PGDATA" --encoding=UTF8 --locale=C -A trust > "$WORK_TMP/init.log" 2>&1 || { cat "$WORK_TMP/init.log"; exit 1; }
    pg_ctl -D "$PGDATA" -l "$WORK_TMP/server.log" -o "-h '' -k $WORK_TMP" start > /dev/null || { cat "$WORK_TMP/server.log"; exit 1; }
    psql -h "$WORK_TMP" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE $DB_NAME;" > /dev/null
    PSQL_HOST_ARGS=(-h "$WORK_TMP")
fi

echo "=== 1. Exécution 01_creation.sql ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/01_creation.sql" > /dev/null
echo "[OK] 01_creation.sql exécuté sans erreur."

echo "=== 2. Exécution 02_contraintes.sql ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/02_contraintes.sql" > /dev/null
echo "[OK] 02_contraintes.sql exécuté sans erreur."

echo "=== 3. Exécution 03_insertion.sql ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/03_insertion.sql" > /dev/null
echo "[OK] 03_insertion.sql exécuté sans erreur."

echo "=== 4. Exécution 04_requetes.sql ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/04_requetes.sql" | tee "$OUT_REQUETES"

echo "=== 5. Exécution 05_tests.sql (T-DB01..T-DB18) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/05_tests.sql" 2>&1 | tee "$OUT_TESTS"

echo "" | tee -a "$OUT_TESTS"
echo "=== 6. Tests réels de confidentialité et anti-usurpation par comptes authentifiés (T-DB19..T-DB21) ===" | tee -a "$OUT_TESTS"

# T-DB19a : Connexion réelle sous u_cand_dupont (id=51) — ses 4 rapports, pas de votes, usurpation impossible
psql "${PSQL_HOST_ARGS[@]}" -U u_cand_dupont -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    IF session_user <> 'u_cand_dupont' THEN RAISE EXCEPTION 'Session inattendue : %', session_user; END IF;
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_candidat;
    IF v_cnt <> 4 THEN RAISE EXCEPTION 'ÉCHEC T-DB19a : u_cand_dupont attendu 4 rapports, vu %', v_cnt; END IF;

    -- Tentative d'usurpation par SET SESSION AUTHORIZATION -> DOIT ÉCHOUER
    v_rejete := FALSE;
    BEGIN EXECUTE 'SET SESSION AUTHORIZATION u_pres_nancy';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB19-usurpation : SET SESSION AUTHORIZATION autorisé !'; END IF;

    -- Tentative d'usurpation par SET ROLE -> DOIT ÉCHOUER
    v_rejete := FALSE;
    BEGIN EXECUTE 'SET ROLE role_president_cse';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB19-role : SET ROLE president autorisé !'; END IF;

    -- Tentative de lecture/modification de compte_utilisateur ou obtient_voix -> DOIT ÉCHOUER
    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.compte_utilisateur LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB19-table : lecture compte_utilisateur autorisée !'; END IF;

    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.v_mes_votes_president LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB19-votes : lecture votes autorisée !'; END IF;

    RAISE NOTICE '[OK] T-DB19a (session_user=u_cand_dupont) : 4 rapports propres visibles ; usurpation, compte_utilisateur et votes refusés.';
END $$;
SQL

# T-DB19b : Connexion réelle sous un AUTRE candidat (u_cand_laurent, id=52) -> voit uniquement SES 3 rapports (2 Nancy + 1 Paris)
psql "${PSQL_HOST_ARGS[@]}" -U u_cand_laurent -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_candidat;
    IF v_cnt <> 3 THEN RAISE EXCEPTION 'ÉCHEC T-DB19b : u_cand_laurent attendu 3 rapports, vu %', v_cnt; END IF;
    RAISE NOTICE '[OK] T-DB19b (session_user=u_cand_laurent) : cloisonnement entre candidats vérifié (3 rapports propres uniquement : 2 Nancy + 1 Paris).';
END $$;
SQL

# T-DB20 : Connexion réelle sous u_membre_dubois (id=15, membre CSE Nancy) -> 32 rapports Nancy, 0 accès votes
psql "${PSQL_HOST_ARGS[@]}" -U u_membre_dubois -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_membre_cse;
    IF v_cnt <> 32 THEN RAISE EXCEPTION 'ÉCHEC T-DB20 : attendu 32 rapports Nancy, vu %', v_cnt; END IF;

    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.v_mes_votes_president LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB20-votes : membre non-président a lu les votes !'; END IF;

    RAISE NOTICE '[OK] T-DB20 (session_user=u_membre_dubois) : 32 rapports de sa CSE visibles ; accès aux votes refusé.';
END $$;
SQL

# T-DB21a & b : Connexions réelles sous u_pres_nancy (id=1) et u_pres_grenoble (id=29)
psql "${PSQL_HOST_ARGS[@]}" -U u_pres_nancy -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_votes_president;
    IF v_cnt <> 14 THEN RAISE EXCEPTION 'ÉCHEC T-DB21a : u_pres_nancy attendu 14 lignes de votes, vu %', v_cnt; END IF;
    RAISE NOTICE '[OK] T-DB21a (session_user=u_pres_nancy) : accès autorisé aux 14 résultats de votes de la CSE de Nancy.';
END $$;
SQL

psql "${PSQL_HOST_ARGS[@]}" -U u_pres_grenoble -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_votes_president;
    IF v_cnt <> 0 THEN RAISE EXCEPTION 'ÉCHEC T-DB21b : u_pres_grenoble ne doit voir aucun vote de Nancy (vu %).', v_cnt; END IF;

    v_rejete := FALSE;
    BEGIN EXECUTE 'SET SESSION AUTHORIZATION u_pres_nancy';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'ÉCHEC T-DB21b-usurpation : u_pres_grenoble a usurpé u_pres_nancy !'; END IF;

    RAISE NOTICE '[OK] T-DB21b (session_user=u_pres_grenoble) : 0 vote de Nancy visible ; usurpation de u_pres_nancy refusée.';
    RAISE NOTICE '=== BILAN GLOBAL TESTS BDD : 21 / 21 TESTS RÉUSSIS (DONT ANTI-USURPATION RÉELLE) ===';
END $$;
SQL

echo "=== Inventaire des tables et volumes insérés ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -c "
SELECT table_name,
       (xpath('/row/cnt/text()', query_to_xml(format('SELECT count(*) AS cnt FROM cse.%I', table_name), false, true, '')))[1]::text::int AS nb_lignes
FROM information_schema.tables
WHERE table_schema = 'cse' AND table_type = 'BASE TABLE'
ORDER BY table_name;
" | tee "$OUT_INVENTAIRE"
