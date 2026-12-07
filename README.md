# Database Project — L3 MIAGE (2026–2027)

**Université de Lorraine — IDMC** | Instructors: Pr K. Smaïli and A. Laggoun  
**GitHub Repository:** `https://github.com/Soufianeerd/projetBDDL3` (branch `main`)  
**Format:** Individual project, fully executed and verified locally. Final report, slides, live demonstrations, and oral defense kit delivered in English, complemented by French written-exam revision sheets.

## Project Contents

1. **Part I — Python B-tree (`Partie-1-B-Arbre/`)** *(10 / 10 Python unit tests passed)*
   - Real public dataset: `Partie-1-B-Arbre/data/codes_postaux_france.csv` (La Poste / `data.gouv.fr`, Open Licence v2.0, **39,192 records**, **35,007 distinct `#Code_commune_INSEE` keys**, 2,298 multi-record municipalities including Nancy `54395` and Metz `57463`).
   - Standard Python implementation (`btree.py`, `loader.py`): default order $n = 2$ (at most $2n = 4$ keys and $2n + 1 = 5$ children, at least $n = 2$ keys outside the root, bottom-up overflow split with median key promotion, record lists per key for duplicate keys).
   - Validation, dataset statistics & benchmarks: `analyze_dataset.py` (`results_dataset_stats.txt` + `Rapport/figures/dataset_duplicates.pdf`), `tests/test_btree_etape1.py` (6/6 OK), `tests/test_btree_complet.py` (4/4 OK), English live demo `demo.py` (`results_demo.txt`), `benchmark.py` (`results_benchmark.txt`: $h = 9$, **17,500 pages**, 50.01% fill factor due to native ascending CSV order, 2.46 µs mean RAM lookup vs 1,668.57 µs linear scan $\approx 678\times$), and English vector charts (`plot_benchmarks.py` → `Rapport/figures/perf_scaling.pdf`, `perf_orders.pdf`).

2. **Part II — University Recruitment Database (`Partie-2-Conception/`)** *(21 / 21 PostgreSQL 14.17 tests passed)*
   - Business-rule analysis (`01_analyse_regles_gestion.md`, 20 rules) and data dictionary (`02_dictionnaire_donnees_et_ea.md`).
   - Entity-Relationship model (`modeles/schema_ea.pdf` and English report figure `Rapport/figures/schema_ea.pdf`): **16 entities, 26 relationships**.
   - Relational model (`03_modele_relationnel.md`): **22 business relations** (18 strictly in BCNF — every determinant of a non-trivial FD is a superkey — 3 with SQL-locked derived temporal attributes, 1 in 3NF) + 1 technical security table `compte_utilisateur` = **23 physical PostgreSQL tables**.
   - PostgreSQL 14 scripts (`sql/01_creation.sql` to `05_tests.sql`, English live demo runner `sql/run_all_pg14.sh`) populated with a **fictitious test dataset** (59 people, 5 complete 24-titular mandates, 2018–2026): declarative constraints, partial unique indexes, PL/pgSQL triggers, `SECURITY BARRIER` views filtered on `session_user` across 5 authenticated `psql -U` accounts, **7 SQL queries** (`sql/resultats_requetes.txt`), and **21 automated tests** (`sql/resultats_tests.txt`).

3. **Expanded English LaTeX Report (`Rapport/`)**
   - `Rapport/main.tex` → `Rapport/main.pdf` (**44 pages**, 100% English, strictly under the 50-page cap, structured into General Introduction, Part I Sections 1–6, Part II Sections 7–13, General Conclusion, Bibliography, and Appendices A–C; IDMC petrol-blue `#005C64` palette with official IDMC & Université de Lorraine logos; 0 errors, 0 warnings, 0 overfull boxes; dataset duplicate chart, 6 B-tree/architecture TikZ diagrams including orders 1/2/3 and 4-state `O`/`S`/`W` walkthrough, recruitment lifecycle diagram, 5 modular partial E/R views, full landscape E/R diagram, English benchmark charts, all 10 Python methods and 5 PostgreSQL scripts documented with real verbatim excerpts, individual normalization audit of all 22 relations, all 7 SQL queries and 31 tests detailed, and Appendix C with all 54 rows of Query `d)`). Overview contact sheet: `Rapport/planche_contact.pdf`.

4. **English Defense & Revision Kit (`Soutenance/`)**
   - `Soutenance/presentation.tex` → `Soutenance/presentation.pdf` (**14 English Beamer 16:9 slides**, IDMC petrol-blue `#005C64` on pure white, official logos, 0 warnings, 0 overfull boxes).
   - `Soutenance/English/`: complete 18-minute oral defense script including live demos (`ORAL_SCRIPT.md`), technical vocabulary & pronunciation guide (`TECHNICAL_VOCABULARY.md`), live terminal demo runbook (`LIVE_DEMO.md`), 25 jury questions (`JURY_QUESTIONS.md`), short pocket answers (`SHORT_ANSWERS.md`), and 4-stage mock defense guide (`MOCK_DEFENSE.md`).
   - `Soutenance/Revision/`: 11 French written-exam revision sheets (`01_B_Arbres.md` through `11_Exercices_Corriges.md`) grounded in the available course documents and the 2012 exam paper.

## Quick Reproducible Execution

```bash
# Part I — Unit tests, dataset stats, live English demo, benchmarks, and English vector charts (Python 3)
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py
python3 Partie-1-B-Arbre/tests/test_btree_complet.py
python3 Partie-1-B-Arbre/analyze_dataset.py
python3 Partie-1-B-Arbre/demo.py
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
