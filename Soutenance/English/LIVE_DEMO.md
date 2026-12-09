# Live Demonstration Guide (Oral Defense — ~5 Minutes Total)

Run all commands from the project root directory:
```bash
cd ~/Desktop/Projet-BDD-L3
```

---

## Demo 1 — Part I: NBA B-Tree Engine & Interactive Explorer (~2 min 45 sec)

### Step 1A: Algorithm Trace (`O, S, W`) + Full 136,189-Row A/B/C Indexing (~20 sec)
```bash
python3 Partie-1-B-Arbre/demo.py
```
**What to point out to the jury:**
- The exact `O, S, W` split cascade: leaf split promoting `R`, then root split creating new root `['R']` ($h = 3$, 9 pages, 0 errors).
- Full ingestion of **136,189 authentic NBA box scores** across Strategies A (`990` keys, `h = 5`, `366` pages, `67.62%` occ.), B (`2,823` keys, `h = 6`, `1,044` pages, `67.60%` occ.), and C (`136,189` unique keys, `h = 10`, `64,828` pages, `52.52%` occ.) — all `valid=True (errors=0)`.
- Real lookups for LeBron James (`2544`), Stephen Curry (`201939`), and Victor Wembanyama (`1641705`).

### Step 1B: Interactive English NBA Explorer (~2 min)
Run non-interactive fast demo (all 7 features in 5 seconds):
```bash
python3 Partie-1-B-Arbre/nba_explorer.py --demo
```
Or launch interactively if the jury wants to test a custom player:
```bash
python3 Partie-1-B-Arbre/nba_explorer.py
```
**Recommended live sequence if interactive:**
1. Option `[1]` → type `LeBron James` → shows 333 games, 26.55 PPG, global FG 51.6%, separate B-tree lookup vs. aggregation time.
2. Option `[3]` → compare `LeBron James` vs `Victor Wembanyama` → automatically adds the fair shared `2023-2025` window via Strategy B!
3. Option `[6]` → live B-tree structural audit across Strategies A, B, and C.
4. Option `[7]` → type `Victor Wembanyama` → equivalent B-tree vs. sequential scan (`~2 us` vs `~14 ms`, `> 3,800x–7,500x` speedup, identical record counts verified).
5. Option `[0]` → exit.

### Step 1C: Quick Unit Test Proof (optional, ~5 sec)
```bash
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py && python3 Partie-1-B-Arbre/tests/test_btree_complet.py
```
Expected: `Ran 6 tests ... OK` + `Ran 4 tests ... OK` (10 / 10 passed, including fault-injection check on `verifier_proprietes()`).

---

## Demo 2 — Part II: PostgreSQL 14 University Recruitment Database (~2 min)

### Single Command End-to-End Ephemeral Cluster Deployment & Verification
```bash
zsh Partie-2-Conception/sql/run_all_pg14.sh
```
**What to point out to the jury:**
- Creates a clean isolated PostgreSQL 14.17 cluster (`initdb`), loads `01_creation.sql` through `05_tests.sql` with `ON_ERROR_STOP=1`.
- Displays all **7 required SQL queries** (`a)` to `g)`), including Query `a)` (5 MC applicants in Nancy via `fn_corps_a_date`), Query `b)` (`INTERSECT` Nancy & Paris = 3 rows), Query `d)` (54 active members across Nancy & Grenoble), and Query `g)` (cascade appointment on `NCY-2022-PR-01`).
- Displays **21 / 21 automated tests passed**: 18 business-rule tests (`T-DB01..T-DB18`) + 3 multi-account confidentiality and anti-spoofing tests (`T-DB19..T-DB21`) across 5 separate `psql -U` connections.
