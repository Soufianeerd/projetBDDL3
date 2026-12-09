# Simplified English Oral Defense Script (Memorization Version — 18 Minutes, 14 Slides)

> **Goal:** Easy-to-memorize bullet cues in clear, natural English matching `Soutenance/presentation.pdf` (14 slides) and the full script (`ORAL_SCRIPT.md`).
> **Timing:** ~13 min speaking + ~5 min live demos = **18 minutes exact**.

---

## Slide 1 — Title Page (0:00 – 0:45)
- Good morning everyone. I am **Soufiane EL RHADI**, L3 MIAGE student at IDMC.
- Today I present my Database Project in **two parts**:
  1. **NBA Player Performance Analysis & B-Tree Indexing** in pure Python.
  2. **University Recruitment Database (CSE)** in PostgreSQL 14.
- Total time: **18 minutes**, with **two live terminal demos**.

## Slide 2 — Project Objectives (0:45 – 1:45)
- A real DBMS needs **fast physical indexing** and **strict relational integrity**.
- **Part I question:** *How does B-tree indexing speed up large-scale NBA box score access?*
  - 136,189 authentic NBA rows (`CC0`), pure Python order-$n$ B-tree, 3 key strategies, analytics, CLI, 10 tests, benchmarks.
- **Part II goal:** Model 20 CSE rules $\to$ 16 E/R entities $\to$ 22 business relations $\to$ 23 PostgreSQL tables with triggers, 12-year archive, and privacy.

## Slide 3 — NBA Dataset (1:45 – 3:00)
- Source: Kaggle *Historical NBA Data* (Eoin Moore, v571, `CC0` public domain).
- Bounded 55 MiB slice $\to$ 5 complete seasons (`2020-21` to `2024-25`).
- Cleaning (`prepare_nba_data.py`): removed 11,980 exhibition games & **33,341 DNP rows** (`minutes <= 0`), **0 technical duplicates**, normalized `LA Clippers` $\to$ exact 30 franchises.
- Final CSV: **136,189 played box scores**, 6,454 games, 990 players.
- Three keys on the same data: **A** `player_id` (990 keys), **B** `(player_id, season)` (2,823 keys), **C** `(player_id, game_id)` (136,189 unique keys).

## Slide 4 — B-tree Structure and Properties (3:00 – 4:15)
- Order-$n$ B-tree ($n = 2$ default), **five invariants**:
  1. Max $2n = 4$ keys, $2n + 1 = 5$ children.
  2. Min $n = 2$ keys outside root ($\ge 1$ in root).
  3. Sorted keys inside each page.
  4. Strict interval separation (`enfants[i] < cles[i] < enfants[i+1]`).
  5. All leaves at the same depth.
- Measured heights match exact theory: **A = 5**, **B = 6**, **C = 10**.
- Generic Python engine: handles ints, strings, and composite tuples with zero code changes.

## Slide 5 — Search and Indexing Strategies (4:15 – 5:30)
- `rechercher()` is **iterative** (`while True`, $O(1)$ extra memory).
- Repeated keys append to `page.valeurs[i]` (LeBron 333, Curry 374, Wembanyama 117) $\to$ **zero duplicate keys, zero extra splits**.
- Occupancy contrast: **A & B = 67.6%** (pseudo-random `player_id`, matches Yao's $\approx 69\%$ bound) vs. **C = 52.5%** (monotonic `game_id` suffix $\to$ right-hand splits near 50%).

## Slide 6 — Insertion and Page Splitting (5:30 – 6:45)
- Three methods: `inserer`, `_inserer_recursif`, `_diviser_page`.
- Insert in leaf $\to$ if $2n + 1$ keys (5 keys), extract median at `milieu = n`, split keys $n/n$ and children $(n+1)/(n+1)$, promote median up.
- `O, S, W` trace: `S` promotes `R`; `W` splits the root into `['R']` — **the only way height grows**.

## Slide 7 — NBA Live Demonstration (6:45 – 9:30 | LIVE DEMO 1)
- Run `python3 Partie-1-B-Arbre/demo.py` $\to$ `O, S, W` ($h=3$, 9 pages, 0 errors) + A/B/C full 136,189-row load.
- Run `python3 Partie-1-B-Arbre/nba_explorer.py --demo` $\to$ LeBron, Curry 2020-21, Wembanyama progression, and live speedup (**3,862x to 7,512x** vs. sequential scan).
- All **10 / 10 Python unit tests pass**, including fault injection on `verifier_proprietes()`.

## Slide 8 — Statistical Analysis and Performance Benchmarks (9:30 – 11:00)
- **Sports (shared 2023–2025 window, true total-based FG%/3P%):**
  - Curry: 3P% (**40.3%**) & +/- (+3.20).
  - LeBron: FG% (**52.4%**) & assists (8.16).
  - Wembanyama: rebounds (**10.78**) & blocks (**3.68**, 3 of top 4 block games). Top game: Doncic 73 PTS.
- **Benchmarks:**
  - Strategy A: **1.58 us** at $n=8$ (**14,394x** faster than 22.7 ms sequential).
  - Strategy C: **$n=4$ wins in RAM** (5.22 us, linear scan), while **$n=32$ cuts pages 17x** ($h: 10 \to 4$, wins on disk I/O).
  - Curry lookup **0.47 us** vs. aggregation **2.9 ms** (6,231x ratio) $\to$ index removes the access bottleneck.

## Slide 9 — University Recruitment System (11:00 – 12:00)
- French CSE recruitment: **single person identity**, **12-year rank history**, multi-role (MC on CSE + PR applicant).
- Posts: **ATER** (no CNU, PhD or ongoing PhD $\le 18$ mo), **MC** (PhD + 4-yr CNU), **PR** (HDR + 4-yr CNU + restricted 12-member `PR_DR` panel).
- 4-year mandate: **24 titulars** (12/12 parity), university + external staff, 3-member board, substitutes.
- 3 chronological meetings: Preselection (2 reviewers, double negative eliminates, no auto-admit) $<$ Audition $<$ Ranking ($\le 5$ ranked, cascade offers), 12-year retention, strict privacy.

## Slide 10 — Entity-Relationship Model (12:00 – 13:00)
- Exact course notation: **16 rectangular entities** (underlined IDs, **zero foreign keys**), **26 oval relationships**, `(min,max)` cardinalities.
- Four highlights:
  1. `HistoriqueGrade` separated from `Personne`.
  2. No direct `Poste`/`Reunion`–`CSE` link (no transitive cycle).
  3. Ternary `Supplee` with roles `Titular`/`Substitute` scoped per `Mandat`.
  4. Dual links `RedigePar (1,1)` and `PresentePar (0,1)` on `Rapport`.

## Slide 11 — Relational Model and Normalization (13:00 – 14:15)
- Foreign keys (`#`) appear **only here**, via the **3-step course method**: convert all entities & relationships $\to$ minimize keys $\to$ merge same-key relations.
  - 1:n (`Depose`): `(IdPers, IdCand)` $\to$ min key `IdCand` $\to$ merges into `Candidature(..., #IdPersonne)`.
  - n:m (`EstAuteur`): kept with composite PK `(#IdPersonne, #IdPublication)`.
  - Ternary (`Supplee`): simplified to `(#IdMandat, #IdTitulaire, #IdSuppleant)` + `UNIQUE(IdMandat, IdSuppleant)` + composite FKs to `Siege`.
- Total: **22 business relations** + technical `compte_utilisateur` = **23 physical tables**.
- Honest BCNF audit (*every determinant of non-trivial FD is a superkey*):
  - **18 BCNF**
  - **2 in 2NF\*** (`Qualification`, `Reunion` — derived temporal columns locked by SQL)
  - **2 in 1NF\*** (`Mandat`, `TourVote` — partial FDs on composite candidate keys, locked by `chk_mandat_4ans` and `trg_verif_tour_vote`).

## Slide 12 — PostgreSQL Implementation (14:15 – 15:15)
- Three enforcement layers in PostgreSQL 14:
  1. **Declarative:** composite keys/FKs, `CHECK` rules, 4 partial unique indexes.
  2. **PL/pgSQL triggers:** 12/12 parity, restricted PR panel, 3 chronological meetings, double-negative elimination, 8 `BEFORE DELETE` 12-year guards.
  3. **Confidentiality:** `REVOKE ALL FROM PUBLIC`, DBA-only `compte_utilisateur`, 7 `SECURITY BARRIER` views filtered on `session_user` (blocks `SET ROLE` spoofing).

## Slide 13 — SQL Queries and Live Demonstration (15:15 – 17:15 | LIVE DEMO 2)
- Run `zsh Partie-2-Conception/sql/run_all_pg14.sh` (isolated PostgreSQL 14 cluster).
- **7 queries (`a`–`g`)** on coherent fictitious data (59 people, 5 mandates, 2018–2026):
  - `a/b`: `fn_corps_a_date` + `INTERSECT` (5 Nancy, 3 Nancy & Paris).
  - `c`: Georges Dupont's 3 papers in 2018.
  - `d/e`: 54 active committee members, 4 shared (Nancy & Grenoble).
  - `f/g`: public rankings (no votes), cascade offer on `NCY-2022-PR-01`.
- **21 / 21 automated tests pass** (18 business + 3 multi-account anti-spoofing tests across 5 logins).

## Slide 14 — Conclusion and Limitations (17:15 – 18:00)
- Both parts built, tested, and verified locally: **10/10 Python tests** (136,189 NBA rows, up to 14,394x speedup) and **21/21 PostgreSQL tests** (23 tables, 7 queries).
- Clear future extensions:
  - **B-tree:** key deletion (redistribution or merge: $(n-1) + n + 1 = 2n$ keys), `bisect` benchmark, disk / B$^+$-tree leaves.
  - **PostgreSQL:** `EXPLAIN ANALYZE` scaling, `UPDATE`-immutability on archives, confidential read-audit logs.
- **Thank you for your attention. I am ready for your questions.**
