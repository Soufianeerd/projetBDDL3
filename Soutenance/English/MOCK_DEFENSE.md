# Mock Defense Simulation (18 Minutes + 10 Minutes Q&A)

## Timing Plan (18 Minutes Total)
| Phase | Slides | Target Time | Key Focus |
|---|---|---|---|
| Introduction & Dataset | Slides 1–3 | 3:00 | NBA research question, Kaggle CC0 provenance, 136,189 clean played rows, A/B/C keys |
| B-Tree Theory & Algorithms | Slides 4–6 | 3:45 | Five invariants, exact height bounds, `rechercher`, multi-game `valeurs`, `_diviser_page`, `O, S, W` |
| **Live Demo 1 (Python NBA)** | Slide 7 | **2:45** | `demo.py` (`O, S, W` + A/B/C load) + `nba_explorer.py --demo` (LeBron/Curry/Wembanyama + live speedup) |
| Sports Analytics & Benchmarks | Slide 8 | 1:30 | Fair 2023–2025 comparison, 67.6% vs 52.5% occupancy, $n=4$ RAM vs disk, 0.47 us lookup vs 2.91 ms agg |
| CSE Requirements & Models | Slides 9–11 | 3:15 | 20 rules, ATER assumptions, 16-entity E/R, 22 relations (18 BCNF, 2 in 2NF*, 2 in 1NF* SQL-locked) |
| PostgreSQL & **Live Demo 2** | Slides 12–13 | **3:00** | Triggers, 12-yr retention, `session_user` views, `run_all_pg14.sh` (7 queries + 21/21 tests) |
| Conclusion & Limitations | Slide 14 | 0:45 | Summary, `(n-1)+n+1=2n` theoretical merge, `bisect`/B+-tree, PostgreSQL scaling/audit |

## Self-Check Checklist Before Entering the Room
1. Open terminal in `~/Desktop/Projet-BDD-L3` with font size readable from the back of the room.
2. Verify `python3 Partie-1-B-Arbre/demo.py` and `python3 Partie-1-B-Arbre/nba_explorer.py --demo` run in under 6 seconds.
3. Verify `zsh Partie-2-Conception/sql/run_all_pg14.sh` finishes cleanly with `21 / 21 tests passed`.
4. Keep `Rapport/main.pdf` and `Soutenance/presentation.pdf` open side by side (no internet connection needed!).
5. Practice speaking the tricky technical terms aloud: *composite tuple key*, *monotonic suffix*, *Yao's occupancy bound*, *underflow consolidation*, *Boyce-Codd Normal Form*, *partial functional dependency*, *security-barrier view*.
