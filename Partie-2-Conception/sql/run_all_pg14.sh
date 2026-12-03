#!/bin/zsh
# Script reproductible d'exécution des 5 scripts SQL sous PostgreSQL 14 local.
# Crée une instance isolée temporaire dans /tmp/pg_cse_l3 (socket Unix local, aucun port réseau),
# exécute 01_creation.sql -> 05_tests.sql avec ON_ERROR_STOP=1, enregistre les sorties réelles,
# puis arrête proprement l'instance.

set -euo pipefail

SQL_DIR="/Users/soufianeelrhadi/Desktop/Projet-BDD-L3/Partie-2-Conception/sql"
PGDATA="/tmp/pg_cse_l3"
OUT_REQUETES="$SQL_DIR/resultats_requetes.txt"
OUT_TESTS="$SQL_DIR/resultats_tests.txt"

cleanup() {
    if [ -f "$PGDATA/postmaster.pid" ]; then
        pg_ctl -D "$PGDATA" -m fast stop > /dev/null 2>&1 || true
    fi
}
trap cleanup EXIT

rm -rf "$PGDATA"
initdb -D "$PGDATA" --encoding=UTF8 --locale=C -A trust > /tmp/pg_init.log 2>&1
pg_ctl -D "$PGDATA" -l /tmp/pg_cse_l3.log -o "-h '' -k $PGDATA" start > /dev/null

psql -h "$PGDATA" -d postgres -v ON_ERROR_STOP=1 -c "CREATE DATABASE projet_cse_l3;" > /dev/null

echo "=== 1. Exécution 01_creation.sql ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -f "$SQL_DIR/01_creation.sql" > /dev/null
echo "[OK] 01_creation.sql exécuté sans erreur."

echo "=== 2. Exécution 02_contraintes.sql ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -f "$SQL_DIR/02_contraintes.sql" > /dev/null
echo "[OK] 02_contraintes.sql exécuté sans erreur."

echo "=== 3. Exécution 03_insertion.sql ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -f "$SQL_DIR/03_insertion.sql" > /dev/null
echo "[OK] 03_insertion.sql exécuté sans erreur."

echo "=== 4. Exécution 04_requetes.sql ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -f "$SQL_DIR/04_requetes.sql" | tee "$OUT_REQUETES"

echo "=== 5. Exécution 05_tests.sql ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -f "$SQL_DIR/05_tests.sql" 2>&1 | tee "$OUT_TESTS"

echo "=== Inventaire des tables et volumes insérés ==="
psql -h "$PGDATA" -d projet_cse_l3 -v ON_ERROR_STOP=1 -c "
SELECT table_name,
       (xpath('/row/cnt/text()', query_to_xml(format('SELECT count(*) AS cnt FROM cse.%I', table_name), false, true, '')))[1]::text::int AS nb_lignes
FROM information_schema.tables
WHERE table_schema = 'cse' AND table_type = 'BASE TABLE'
ORDER BY table_name;
" | tee "$SQL_DIR/inventaire_tables.txt"
