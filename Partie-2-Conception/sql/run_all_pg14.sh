#!/bin/zsh
# Script portable et sûr d'exécution des 5 scripts SQL sous PostgreSQL 14.
#
# Utilisation :
#   ./run_all_pg14.sh
#       -> démarre une instance isolée éphémère dans un répertoire temporaire unique
#          (mktemp -d), exécute 01_creation.sql -> 05_tests.sql avec ON_ERROR_STOP=1,
#          enregistre les sorties réelles, puis arrête et supprime uniquement ce répertoire temporaire.
#   ./run_all_pg14.sh --use-existing-db <nom_bdd>
#       -> exécute les 5 scripts sur un serveur PostgreSQL déjà démarré sans créer d'instance.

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
PSQL_ARGS=()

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
    PSQL_ARGS=(-d "$USE_EXISTING_DB" -v ON_ERROR_STOP=1)
else
    WORK_TMP="$(mktemp -d "${TMPDIR:-/tmp}/pg_cse_l3_XXXXXX")"
    PGDATA="$WORK_TMP/pgdata"
    initdb -D "$PGDATA" --encoding=UTF8 --locale=C -A trust > "$WORK_TMP/init.log" 2>&1 || { cat "$WORK_TMP/init.log"; exit 1; }
    pg_ctl -D "$PGDATA" -l "$WORK_TMP/server.log" -o "-h '' -k $WORK_TMP" start > /dev/null || { cat "$WORK_TMP/server.log"; exit 1; }
    psql -h "$WORK_TMP" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE projet_cse_l3;" > /dev/null
    PSQL_ARGS=(-h "$WORK_TMP" -d projet_cse_l3 -v ON_ERROR_STOP=1)
fi

echo "=== 1. Exécution 01_creation.sql ==="
psql "${PSQL_ARGS[@]}" -f "$SQL_DIR/01_creation.sql" > /dev/null
echo "[OK] 01_creation.sql exécuté sans erreur."

echo "=== 2. Exécution 02_contraintes.sql ==="
psql "${PSQL_ARGS[@]}" -f "$SQL_DIR/02_contraintes.sql" > /dev/null
echo "[OK] 02_contraintes.sql exécuté sans erreur."

echo "=== 3. Exécution 03_insertion.sql ==="
psql "${PSQL_ARGS[@]}" -f "$SQL_DIR/03_insertion.sql" > /dev/null
echo "[OK] 03_insertion.sql exécuté sans erreur."

echo "=== 4. Exécution 04_requetes.sql ==="
psql "${PSQL_ARGS[@]}" -f "$SQL_DIR/04_requetes.sql" | tee "$OUT_REQUETES"

echo "=== 5. Exécution 05_tests.sql ==="
psql "${PSQL_ARGS[@]}" -f "$SQL_DIR/05_tests.sql" 2>&1 | tee "$OUT_TESTS"

echo "=== Inventaire des 22 tables et volumes insérés ==="
psql "${PSQL_ARGS[@]}" -c "
SELECT table_name,
       (xpath('/row/cnt/text()', query_to_xml(format('SELECT count(*) AS cnt FROM cse.%I', table_name), false, true, '')))[1]::text::int AS nb_lignes
FROM information_schema.tables
WHERE table_schema = 'cse' AND table_type = 'BASE TABLE'
ORDER BY table_name;
" | tee "$OUT_INVENTAIRE"
