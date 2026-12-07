# Live Demonstration Runbook (Python B-tree & PostgreSQL 14)

Use this checklist to run both live demonstrations cleanly, fast, and stress-free during the 18-minute defense. **No video is needed**: both demos execute live in seconds.

---

## 0. Pre-Flight Checklist (10 Minutes Before Defense)

1. Open Terminal with a large font (`16pt–18pt`, high contrast) and two tabs:
   - **Tab 1 (`Python B-tree`)**: `cd ~/Desktop/Projet-BDD-L3`
   - **Tab 2 (`PostgreSQL 14`)**: `cd ~/Desktop/Projet-BDD-L3`
2. Clear both terminals (`clear`) after doing one dry-run check:
   ```bash
   python3 Partie-1-B-Arbre/demo.py > /dev/null && echo "Python OK"
   zsh Partie-2-Conception/sql/run_all_pg14.sh > /dev/null && echo "PostgreSQL OK"
   ```
3. Keep `Soutenance/presentation.pdf` open in full-screen presentation mode so you can switch with `Cmd + Tab` cleanly between Slides and Terminal.

---

## 1. Live Demo 1 — Python B-tree (Slide 7, ~1 min 45 s)

### Command 1: Run the step-by-step trace + full dataset demo
```bash
python3 Partie-1-B-Arbre/demo.py
```

### Exact Points to Highlight in Output
1. **Initial B-tree structure (`order n = 2`):**
   - `Level 0 : ['G', 'M', 'U']`
   - `Level 1 : ['B', 'D', 'E'] | ['H', 'J'] | ['N', 'R', 'T'] | ['V', 'X', 'Y', 'Z']`
   - *Say:* *"We start with a valid order-2 B-tree of height 2."*
2. **Insertion of `'O'` (non-full leaf):**
   - Leaf 3 becomes `['N', 'O', 'R', 'T']` — no split needed.
3. **Insertion of `'S'` (page overflow + median key promotion):**
   - Leaf 3 overflows to 5 keys (`N, O, R, S, T`).
   - It splits into `['N', 'O']` and `['S', 'T']`; median key `'R'` is promoted into `Level 0 : ['G', 'M', 'R', 'U']`.
4. **Insertion of `'W'` (cascading split + root splitting):**
   - Rightmost leaf overflows (`V, W, X, Y, Z`), promoting `'X'`.
   - Root overflows (`G, M, R, U, X`) and splits into a new root `Level 0 : ['R']`, with `Level 1 : ['G', 'M'] | ['U', 'X']` and 6 leaves at `Level 2`.
   - `Structural invariants valid: True (errors=0) | Height=3 | Pages=9`.
5. **Loading the complete dataset (`codes_postaux_france.csv`):**
   - `Records inserted : 39192`
   - `Distinct INSEE keys : 35007`
   - `Loading time : ~0.24 s`
   - `B-tree height : 9` (within theoretical bounds `[7, 9]`)
   - `Total number of pages : 17500`
   - `Structural invariants : True (errors=0)`
6. **Live search queries (Nancy, Metz, missing key):**
   - `rechercher('54395') [Nancy] -> 2 record(s): NANCY, postal codes=['54000', '54100']`
   - `rechercher('57463') [Metz] -> 3 record(s): METZ, postal codes=['57000', '57050', '57070']`
   - `rechercher('99999') [Missing key] -> None (not found)`

### Command 2: Run the 10 automated unit tests
```bash
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py && python3 Partie-1-B-Arbre/tests/test_btree_complet.py
```
- *Say:* *"All 6 core tests and all 4 full-scale tests pass—10 out of 10—including a 500-row random cross-check against the raw CSV."*

---

## 2. Live Demo 2 — PostgreSQL 14 CSE Database (Slide 13, ~1 min 45 s)

### Command: Full isolated deployment + 7 SQL queries + 21 automated tests
```bash
zsh Partie-2-Conception/sql/run_all_pg14.sh
```

> **Note:** This script automatically creates a temporary isolated PostgreSQL 14 cluster (`initdb` + `pg_ctl`), runs `01_creation.sql` through `05_tests.sql`, opens 5 separate authenticated `psql -U` sessions (`T-DB19` to `T-DB21`), prints the 23-table inventory, and cleanly stops and removes the temporary directory on exit.

### Exact Points to Highlight in Output
1. **Database initialization, table creation, and data insertion:**
   - `[OK] Database 'projet_cse_l3' initialized.`
   - `[OK] 01_creation.sql executed with zero errors.` (23 physical tables)
   - `[OK] 02_contraintes.sql executed with zero errors.` (CHECKs, partial unique indexes, PL/pgSQL triggers, views, privileges)
   - `[OK] 03_insertion.sql executed with zero errors.` (fictitious dataset: 59 people, 5 complete 24-titular mandates)
2. **Execution of the 7 SQL queries (`04_requetes.sql`):**
   - **Query a):** 5 `MC` applicants in Nancy (`Benali`, `Dupont`, `Laurent`, `Martin`, `Roux`) via `fn_corps_a_date`.
   - **Query b):** 3 `MC` applicants in both Nancy and Paris (`Dupont`, `Laurent`, `Martin`) via `INTERSECT`.
   - **Query c):** 3 publications in 2018 for Georges Dupont (2021 paper excluded).
   - **Query d):** 54 active committee members across Grenoble (26) and Nancy (28).
   - **Query e):** 4 members sitting simultaneously on Grenoble and Nancy committees (`Bernard`, `Durand`, `Rousseau`, `Smaili`).
   - **Query f):** 2 ranked candidates in Nancy in 2018 (via `v_classements_publics`, zero vote counts exposed).
   - **Query g):** 13 ranked candidates in Nancy over 2022–2026, showing cascade appointment on `NCY-2022-PR-01` (rank 1 refused -> rank 2 accepted).
3. **Business-rule validation (`T-DB01`..`T-DB18`):**
   - Point to `=== INTERNAL BUSINESS RULE TESTS SUMMARY: 18 / 18 TESTS PASSED ===` (mention restricted `PR` panel `T-DB07`/`T-DB09`, double negative elimination `T-DB02`/`T-DB16`, 12-year retention `T-DB11`, chronological meetings `T-DB17`, cascade offers `T-DB18`).
4. **Confidentiality & anti-spoofing tests (`T-DB19`..`T-DB21`):**
   - `T-DB19a` (`u_cand_dupont`): sees 4 own reports; `SET SESSION AUTHORIZATION`, `SET ROLE`, `compte_utilisateur`, and votes all denied.
   - `T-DB19b` (`u_cand_laurent`): sees only her 3 own reports.
   - `T-DB20` (`u_membre_dubois`): sees 32 Nancy reports; vote access denied.
   - `T-DB21a / b` (`u_pres_nancy` vs `u_pres_grenoble`): Nancy president sees 14 Nancy votes; Grenoble president sees 0 Nancy votes and cannot spoof `u_pres_nancy`.
   - Final line: `=== GLOBAL DATABASE TEST SUMMARY: 21 / 21 TESTS PASSED (INCLUDING REAL ANTI-SPOOFING) ===` + 23-table inventory.

---

## 3. Instant Fallback Commands (If Live Execution Fails)

If any system hiccup occurs, immediately show the verified authentic output files:
```bash
# Fallback for Python Demo
cat Partie-1-B-Arbre/results_demo.txt

# Fallback for PostgreSQL Demo
cat Partie-2-Conception/sql/resultats_tests.txt
cat Partie-2-Conception/sql/inventaire_tables.txt
head -n 65 Partie-2-Conception/sql/resultats_requetes.txt
```
