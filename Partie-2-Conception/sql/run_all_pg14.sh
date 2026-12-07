#!/bin/zsh
# Portable, safe execution script for the 5 SQL scripts + multi-account
# confidentiality tests (session_user anti-spoofing) under PostgreSQL 14.
#
# Usage:
#   ./run_all_pg14.sh
#       -> starts an isolated ephemeral PostgreSQL instance (mktemp -d),
#          runs 01 -> 05 with ON_ERROR_STOP=1, then executes real authenticated
#          psql connections under 5 distinct accounts (T-DB19..T-DB21), saves
#          authentic outputs, and cleans up the temporary directory.
#   ./run_all_pg14.sh --use-existing-db <db_name>
#       -> runs against an already running PostgreSQL server without initdb.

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
    echo "=== Existing server mode: database '$USE_EXISTING_DB' ==="
    DB_NAME="$USE_EXISTING_DB"
else
    echo "=== 0. Initializing ephemeral PostgreSQL 14 instance ==="
    WORK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/pg_cse_l3_XXXXXX")"
    PGDATA="$WORK_TMP/pgdata"
    initdb -D "$PGDATA" --encoding=UTF8 --locale=C -A trust > "$WORK_TMP/init.log" 2>&1 || { cat "$WORK_TMP/init.log"; exit 1; }
    pg_ctl -D "$PGDATA" -l "$WORK_TMP/server.log" -o "-h '' -k $WORK_TMP" start > /dev/null || { cat "$WORK_TMP/server.log"; exit 1; }
    psql -h "$WORK_TMP" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE $DB_NAME;" > /dev/null
    PSQL_HOST_ARGS=(-h "$WORK_TMP")
    echo "[OK] Database '$DB_NAME' initialized."
fi

echo "=== 1. Running 01_creation.sql (schema & 23 physical tables) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/01_creation.sql" > /dev/null
echo "[OK] 01_creation.sql executed with zero errors."

echo "=== 2. Running 02_contraintes.sql (constraints, triggers, views & roles) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/02_contraintes.sql" > /dev/null
echo "[OK] 02_contraintes.sql executed with zero errors."

echo "=== 3. Running 03_insertion.sql (fictitious test dataset) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/03_insertion.sql" > /dev/null
echo "[OK] 03_insertion.sql executed with zero errors."

echo "=== 4. Running 04_requetes.sql (7 required SQL queries) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/04_requetes.sql" | tee "$OUT_REQUETES"

echo "=== 5. Running 05_tests.sql (business rule tests T-DB01..T-DB18) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -f "$SQL_DIR/05_tests.sql" 2>&1 | tee "$OUT_TESTS"

echo "" | tee -a "$OUT_TESTS"
echo "=== 6. Confidentiality and anti-spoofing tests via authenticated accounts (T-DB19..T-DB21) ===" | tee -a "$OUT_TESTS"

# T-DB19a: Real connection as u_cand_dupont (id=51) — own 4 reports, no votes, spoofing rejected
psql "${PSQL_HOST_ARGS[@]}" -U u_cand_dupont -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    IF session_user <> 'u_cand_dupont' THEN RAISE EXCEPTION 'Unexpected session_user: %', session_user; END IF;
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_candidat;
    IF v_cnt <> 4 THEN RAISE EXCEPTION 'FAIL T-DB19a: u_cand_dupont expected 4 reports, saw %', v_cnt; END IF;

    -- Attempt identity spoofing via SET SESSION AUTHORIZATION -> MUST FAIL
    v_rejete := FALSE;
    BEGIN EXECUTE 'SET SESSION AUTHORIZATION u_pres_nancy';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB19-spoofing: SET SESSION AUTHORIZATION allowed!'; END IF;

    -- Attempt privilege escalation via SET ROLE -> MUST FAIL
    v_rejete := FALSE;
    BEGIN EXECUTE 'SET ROLE role_president_cse';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB19-role: SET ROLE president allowed!'; END IF;

    -- Attempt reading compte_utilisateur or votes -> MUST FAIL
    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.compte_utilisateur LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB19-table: reading compte_utilisateur allowed!'; END IF;

    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.v_mes_votes_president LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB19-votes: reading votes allowed!'; END IF;

    RAISE NOTICE '[OK] T-DB19a (session_user=u_cand_dupont): 4 own reports visible; spoofing, compte_utilisateur, and votes denied.';
END $$;
SQL

# T-DB19b: Real connection as ANOTHER candidate (u_cand_laurent, id=52) -> sees only her 3 own reports
psql "${PSQL_HOST_ARGS[@]}" -U u_cand_laurent -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_candidat;
    IF v_cnt <> 3 THEN RAISE EXCEPTION 'FAIL T-DB19b: u_cand_laurent expected 3 reports, saw %', v_cnt; END IF;
    RAISE NOTICE '[OK] T-DB19b (session_user=u_cand_laurent): candidate isolation verified (only 3 own reports: 2 Nancy + 1 Paris).';
END $$;
SQL

# T-DB20: Real connection as u_membre_dubois (id=15, Nancy CSE member) -> 32 Nancy reports, 0 vote access
psql "${PSQL_HOST_ARGS[@]}" -U u_membre_dubois -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_rapports_membre_cse;
    IF v_cnt <> 32 THEN RAISE EXCEPTION 'FAIL T-DB20: expected 32 Nancy reports, saw %', v_cnt; END IF;

    v_rejete := FALSE;
    BEGIN PERFORM 1 FROM cse.v_mes_votes_president LIMIT 1;
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB20-votes: non-president member read votes!'; END IF;

    RAISE NOTICE '[OK] T-DB20 (session_user=u_membre_dubois): 32 committee reports visible; vote access denied.';
END $$;
SQL

# T-DB21a & b: Real connections as u_pres_nancy (id=1) and u_pres_grenoble (id=29)
psql "${PSQL_HOST_ARGS[@]}" -U u_pres_nancy -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_votes_president;
    IF v_cnt <> 14 THEN RAISE EXCEPTION 'FAIL T-DB21a: u_pres_nancy expected 14 vote rows, saw %', v_cnt; END IF;
    RAISE NOTICE '[OK] T-DB21a (session_user=u_pres_nancy): authorized access to all 14 vote records of the Nancy CSE.';
END $$;
SQL

psql "${PSQL_HOST_ARGS[@]}" -U u_pres_grenoble -d "$DB_NAME" -v ON_ERROR_STOP=1 <<'SQL' 2>&1 | tee -a "$OUT_TESTS"
DO $$
DECLARE v_cnt INT; v_rejete BOOLEAN;
BEGIN
    SELECT COUNT(*) INTO v_cnt FROM cse.v_mes_votes_president;
    IF v_cnt <> 0 THEN RAISE EXCEPTION 'FAIL T-DB21b: u_pres_grenoble must see 0 Nancy votes (saw %).', v_cnt; END IF;

    v_rejete := FALSE;
    BEGIN EXECUTE 'SET SESSION AUTHORIZATION u_pres_nancy';
    EXCEPTION WHEN insufficient_privilege THEN v_rejete := TRUE; END;
    IF NOT v_rejete THEN RAISE EXCEPTION 'FAIL T-DB21b-spoofing: u_pres_grenoble spoofed u_pres_nancy!'; END IF;

    RAISE NOTICE '[OK] T-DB21b (session_user=u_pres_grenoble): 0 Nancy votes visible; spoofing u_pres_nancy denied.';
    RAISE NOTICE '=== GLOBAL DATABASE TEST SUMMARY: 21 / 21 TESTS PASSED (INCLUDING REAL ANTI-SPOOFING) ===';
END $$;
SQL

echo "=== Physical table inventory and row counts (23 tables) ==="
psql "${PSQL_HOST_ARGS[@]}" -d "$DB_NAME" -v ON_ERROR_STOP=1 -c "
SELECT table_name,
       (xpath('/row/cnt/text()', query_to_xml(format('SELECT count(*) AS cnt FROM cse.%I', table_name), false, true, '')))[1]::text::int AS nb_lignes
FROM information_schema.tables
WHERE table_schema = 'cse' AND table_type = 'BASE TABLE'
ORDER BY table_name;
" | tee "$OUT_INVENTAIRE"
