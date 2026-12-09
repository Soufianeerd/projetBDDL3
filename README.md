# Database Project — L3 MIAGE (2026–2027)

**Université de Lorraine — IDMC** | Instructors: Pr K. Smaïli and A. Laggoun  
**GitHub Repository:** `https://github.com/Soufianeerd/projetBDDL3` (branch `main`; legacy postal-code snapshot preserved on tag/branch `backup-codes-postaux-9375fb7`)  
**Format:** Individual project, fully executed and verified locally. Final report, slides, interactive NBA CLI, live demonstrations, and oral defense kit delivered in English, complemented by French written-exam revision sheets.

## Project Contents

1. **Part I — NBA Player Performance Analysis and Efficient Data Indexing Using B-Trees (`Partie-1-B-Arbre/`)** *(10 / 10 Python unit tests passed)*
   - **Authentic NBA dataset (`CC0: Public Domain`):** extracted via `prepare_nba_data.py` from Eoin A. Moore's Kaggle *Historical NBA Data and Player Box Scores* (v571, `github.com/eoinmooremath/nba-data-pipeline`) into `Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv` (18.12 MiB, UTF-8, 24 typed columns, SHA-256 archived in `data/README_DATA.md`): **136,189 cleaned played box scores** across five complete competitive seasons (`2020-2021` to `2024-2025`), **990 distinct players**, **6,454 games**, **30 NBA franchises**, **0 technical duplicates**, and **33,341 DNP rows removed**.
   - **Domain-agnostic Python B-tree engine (`btree.py`, `loader.py`):** default order $n = 2$ (at most $2n$ keys and $2n + 1$ children, at least $n$ keys outside the root, bottom-up overflow split with median promotion, lossless multi-game record lists). Supports three indexing strategies without modifying `btree.py`:
     - **Strategy A (`player_id`):** 990 keys (mean 137.56 games/key, max 457), $h = 5$, 366 pages, **67.62% occupancy**, **1.80 µs** hit ($n=2$) / **1.58 µs** ($n=8$) vs. 22,686 µs equivalent sequential scan (**12,576×–14,394×** speedup).
     - **Strategy B (`(player_id, season)`):** 2,823 keys (mean 48.24 games/key, max 105), $h = 6$, 1,044 pages, **67.60% occupancy**, **4.59 µs** hit ($n=2$, **5,335×** speedup).
     - **Strategy C (`(player_id, game_id)`):** **136,189 unique keys** (100% unique), $h = 10$, 64,828 pages, **52.52% occupancy** at $n = 2$; in-memory optimum at $n = 4$ (**5.22 µs** hit, **2,728×** speedup vs. 14,240 µs sequential); $n = 32$ reduces height to $h = 4$ and cuts pages $17\times$ (3,822 pages).
   - **Real NBA sports analytics (`nba_analytics.py` → `results_nba_analytics.txt`):** authentic career profiles, season evolution, top single-game performances (Luka Doncic 73 PTS; Victor Wembanyama owning 3 of top 4 block games), global shooting percentages (`sum(made)/sum(attempted)`), and fair shared-window `2023-2025` comparison of LeBron James, Stephen Curry, and Victor Wembanyama.
   - **Interactive English terminal explorer (`nba_explorer.py`), reproducible demo (`demo.py`), tests (`tests/`), benchmarks (`benchmark.py`), and 4 vector charts (`plot_benchmarks.py`):** 10/10 unit tests passed (including `O, S, W` cascade and fault-injection check on `verifier_proprietes()`), lookup vs. aggregation separation (`0.47 µs` lookup vs. `2,905 µs` stats aggregation for Curry), and 4 vector PDF charts (`perf_scaling.pdf`, `perf_orders.pdf`, `nba_strategies_compare.pdf`, `nba_stars_evolution.pdf`).

2. **Part II — University Recruitment Database (`Partie-2-Conception/`)** *(21 / 21 PostgreSQL 14.17 tests passed)*
   - Business-rule analysis (`01_analyse_regles_gestion.md`, 20 rules + explicit ATER assumptions) and data dictionary (`02_dictionnaire_donnees_et_ea.md`).
   - Conceptual Entity-Relationship model (`modeles/schema_ea.pdf`, `Rapport/figures/schema_ea.pdf`): **16 entities (zero foreign keys, underlined identifiers), 26 relationships** with every cardinality justified.
   - Relational model (`03_modele_relationnel.md`): **22 business relations** (18 strictly in BCNF, 2 in 2NF* — `Qualification` and `Reunion` with SQL-locked transitive derived dates — and 2 in 1NF* — `Mandat` and `TourVote` with SQL-locked partial FDs on composite candidate keys) + 1 technical security table `compte_utilisateur` = **23 physical PostgreSQL tables**.
   - PostgreSQL 14 scripts (`sql/01_creation.sql` to `05_tests.sql`, `sql/run_all_pg14.sh`) on a coherent **fictitious test dataset** (59 people, 5 complete 24-titular mandates, 2018–2026): declarative constraints, 4 partial unique indexes, 11 business triggers, 8 twelve-year retention triggers, 7 `SECURITY BARRIER` views filtered on `session_user` across 5 `psql -U` logins, **7 SQL queries** (`sql/resultats_requetes.txt`), and **21 automated tests** (`sql/resultats_tests.txt`).

3. **English Academic Report (`Rapport/`)**
   - `Rapport/main.tex` → `Rapport/main.pdf` (**49 pages**, 100% English, strictly $\le 50$ pages including appendices; IDMC petrol-blue `#005C64` palette with official IDMC & Université de Lorraine logos; 0 errors, 0 warnings, 0 overfull boxes; zero residual postal-code references in Part I; visual E/R-to-relational transformation diagram illustrating 1:N, N:N, and Ternary patterns; all 4 NBA/benchmark vector charts; full landscape E/R diagram; Appendix C with all 54 rows of Query `d)`).

4. **English Defense & French Revision Kit (`Soutenance/`)**
   - `Soutenance/presentation.tex` → `Soutenance/presentation.pdf` (**14 English Beamer 16:9 slides**, IDMC `#005C64` on white, official logos, 18-minute target including live demos).
   - `Soutenance/English/`: `ORAL_SCRIPT.md`, `LIVE_DEMO.md`, `JURY_QUESTIONS.md`, `SHORT_ANSWERS.md`, `MOCK_DEFENSE.md`, `TECHNICAL_VOCABULARY.md` + bilingual `Soutenance/SCRIPT_ORAL_COMPLET.md`.
   - `Soutenance/Revision/`: 11 French written-exam revision sheets (`01_B_Arbres.md` through `11_Exercices_Corriges.md`) updated with NBA numerical examples and exact `Mandat`/`TourVote` normalization.

## Quick Reproducible Execution

```bash
# Part I — NBA B-tree tests, live demo, interactive English CLI, analytics, benchmarks & charts
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py
python3 Partie-1-B-Arbre/tests/test_btree_complet.py
python3 Partie-1-B-Arbre/demo.py
python3 Partie-1-B-Arbre/nba_explorer.py --demo
python3 Partie-1-B-Arbre/nba_analytics.py
python3 Partie-1-B-Arbre/benchmark.py
python3 Partie-1-B-Arbre/plot_benchmarks.py

# Part II — Isolated deployment, 7 SQL queries, and 21 automated tests (PostgreSQL 14)
zsh Partie-2-Conception/sql/run_all_pg14.sh
```

## Project Tracking Files

- [PLAN.md](PLAN.md): Requirements matrix and completion status.
- [AVANCEMENT.md](AVANCEMENT.md): Chronological work log and verification checkpoints.
- [DECISIONS.md](DECISIONS.md): Validated technical decisions and assumptions.
- [TESTS.md](TESTS.md): Test plan and locally executed verification evidence (10/10 Python + 21/21 PostgreSQL 14).
