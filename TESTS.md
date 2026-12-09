# Verification & Test Evidence Summary

All tests below were executed locally on macOS `arm64` (Python 3.15.2, PostgreSQL 14.17, TeX Live 2025). Zero test results were fabricated.

## 1. Part I — Python B-Tree & NBA Test Suites (10 / 10 PASSED)

| Suite | Command | Tests | Duration | Status | Log Artifact |
|---|---|---:|---:|---|---|
| Core B-tree | `python3 Partie-1-B-Arbre/tests/test_btree_etape1.py` | 6 / 6 | 0.000 s | **OK** | `Partie-1-B-Arbre/results_tests_etape1.txt` |
| Full NBA & Fault Injection | `python3 Partie-1-B-Arbre/tests/test_btree_complet.py` | 4 / 4 | 4.267 s | **OK** | `Partie-1-B-Arbre/results_tests_complet.txt` |

**Verified highlights:**
- Domain-independent `O, S, W` split cascade ($h = 3$, 9 pages, 0 invariant errors).
- Fault-injection test (`test_03`) proving `verifier_proprietes()` rejects injected page overflow, underflow, unsorted keys, and leaf-depth skew.
- Full ingestion & verification of **136,189 authentic NBA box scores** across Strategy A (`990` keys, $h=5$, 366 pages, 67.62% fill), Strategy B (`2,823` keys, $h=6$, 1,044 pages, 67.60% fill), and Strategy C (`136,189` unique keys, $h=10$, 64,828 pages, 52.52% fill), plus 200/200 random row lookups and LeBron James / Stephen Curry / Victor Wembanyama integrity checks.
- Reproducible live demos verified: `demo.py` (`results_demo.txt`) and `nba_explorer.py --demo` (`results_explorer_demo.txt`).
- Full benchmark & analytics logs archived: `results_dataset_stats.txt`, `results_nba_analytics.txt`, `results_benchmark.txt`.

## 2. Part II — PostgreSQL 14.17 CSE Database Suite (21 / 21 PASSED)

| Suite | Command | Tests | Status | Log Artifact |
|---|---|---:|---|---|
| Business Rules (`T-DB01..T-DB18`) | `zsh Partie-2-Conception/sql/run_all_pg14.sh` | 18 / 18 | **OK** | `Partie-2-Conception/sql/resultats_tests.txt` |
| Multi-Account Confidentiality & Anti-Spoofing (`T-DB19..T-DB21`) | `zsh Partie-2-Conception/sql/run_all_pg14.sh` | 3 / 3 | **OK** | `Partie-2-Conception/sql/resultats_tests.txt` |
| 7 Required SQL Queries (`a`–`g`) | `04_requetes.sql` (inside `run_all_pg14.sh`) | 7 / 7 | **OK** | `Partie-2-Conception/sql/resultats_requetes.txt` |
| Physical Table Inventory | 23 tables verified (22 business + `compte_utilisateur`) | 23 / 23 | **OK** | `Partie-2-Conception/sql/inventaire_tables.txt` |

## 3. Document Build, Visual Inspection & Coherence Audits

- **English Report (`Rapport/main.pdf`):** 49 pages ($\le 50$), 0 LaTeX errors, 0 warnings, visually verified via contact sheets (`Rapport/.verification/sheet_*.png`, `Rapport/planche_contact.pdf`).
- **English Defense Slides (`Soutenance/presentation.pdf`):** 14 slides (16:9), visually verified via `Soutenance/.verification/slides_sheet_1..3.png`.
- **Residual postal-code audit:** `0` matches across Part I report chapters, conclusion, appendices, slides, English oral kit, and French revision sheets (Nancy & Metz preserved solely inside Part II CSE).
- **Conceptual E/R purity audit:** `0` foreign keys (`#`) inside `Partie-2-Conception/modeles/schema_ea.tex` and `Rapport/sections/09_p2_er_model.tex`.
