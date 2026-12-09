# Complete English Oral Defense Script (18 Minutes, 14 Slides, Live Demos Included)

> **Target duration:** 18 minutes total (~13 min speaking + ~5 min live Python & PostgreSQL demos)
> **Language:** Clear, accessible English with exact technical vocabulary.
> **Alignment:** Matches `Soutenance/presentation.pdf` slide by slide (Slides 1 to 14).

---

## Slide 1 — Title Page (0:00 – 0:45 | 45 sec)
Good morning / good afternoon everyone. My name is Soufiane EL RHADI, I am a third-year MIAGE student at IDMC, Université de Lorraine.
Today I am going to present my Database Project, which combines two complementary parts:
First, **NBA Player Performance Analysis and Efficient Data Indexing Using B-Trees**, implemented from scratch in Python.
Second, the **Design and Implementation of a University Recruitment Database (CSE)** in PostgreSQL 14.
My presentation will last about eighteen minutes, including two short live demonstrations directly in the terminal.

## Slide 2 — Project Objectives (0:45 – 1:45 | 1 min)
A real database engine relies on two layers: physical tree indexing for fast access, and relational modeling for semantic integrity.
In Part I, my guiding question is: *how can B-tree indexing improve access to large-scale historical NBA player performance data?*
To answer this, I extracted 136,189 authentic NBA box scores under a CC0 public domain license, built a generic order-$n$ B-tree in pure Python without external indexing libraries, compared three indexing strategies, built real sports analytics and an English CLI explorer, and ran controlled benchmarks.
In Part II, I analyzed twenty statutory recruitment rules for French university specialist committees (CSE), designed a 16-entity E/R model and a 22-relation normalized schema, and deployed 23 physical tables in PostgreSQL 14 with triggers, 12-year retention, and account-level confidentiality.

## Slide 3 — NBA Dataset (1:45 – 3:00 | 1 min 15 sec)
For Part I, I used Eoin A. Moore's public Kaggle dataset *Historical NBA Data and Player Box Scores* (version 571, CC0 license).
Instead of downloading the entire historical archive since 1947, my script fetches only a 55-megabyte chronological slice containing 250,398 raw rows and filters the five complete competitive seasons from 2020-2021 to 2024-2025.
Deterministic cleaning removed 11,980 exhibition rows (Preseason and All-Star games) and 33,341 "Did Not Play" rows where players logged zero minutes—which would otherwise distort per-game averages.
We verified zero technical duplicates on `(player_id, game_id)`, zero shooting anomalies, and normalized "LA Clippers" to "Los Angeles Clippers", restoring exactly 30 NBA franchises.
The cleaned dataset contains **136,189 authentic played box scores**, 6,454 games, and 990 distinct players across 24 typed columns.
Crucially, this lets us compare three key profiles on the exact same data: Strategy A (`player_id`, 990 keys, averaging 137.6 games per player), Strategy B (`(player_id, season)`, 2,823 keys), and Strategy C (`(player_id, game_id)`, 136,189 strictly unique keys).

## Slide 4 — B-tree Structure and Properties (3:00 – 4:15 | 1 min 15 sec)
Why use a B-tree? A sequential scan takes $O(N)$ time, a sorted array requires $O(N)$ shifts on insertion, and an unbalanced binary search tree degenerates on ordered keys.
Our order-$n$ B-tree (default $n = 2$) guarantees five invariants at every state:
1. Maximum capacity of $2n = 4$ keys and $2n + 1 = 5$ children per page.
2. Minimum occupancy of $n = 2$ keys outside the root (at least 1 key in a non-empty root).
3. Strictly sorted keys inside each page.
4. Strict interval separation between keys and child subtrees.
5. Uniform depth for all leaf pages.
On the bottom left, you can verify that every measured height at $n = 2$ sits squarely inside the exact theoretical bounds: height 5 for Strategy A ($K = 990$), height 6 for Strategy B ($K = 2,823$), and height 10 for Strategy C ($K = 136,189$).
Because `btree.py` relies only on standard Python comparisons, it handles integers, strings, and composite tuples with zero code changes.

## Slide 5 — Search and Indexing Strategies (4:15 – 5:30 | 1 min 15 sec)
Let's look at `rechercher()` in `btree.py`. It uses an iterative `while True` loop starting from the root—so there is zero recursion overhead and $O(1)$ extra memory.
Inside each page, it finds the first index `i` where `cle <= page.cles[i]`. If it matches, it returns `page.valeurs[i]`. If the page is a leaf, it returns `None`. Otherwise, it descends to `page.enfants[i]`.
To handle legitimate key repetition losslessly—such as LeBron James's 333 games, Stephen Curry's 374 games, or Victor Wembanyama's 117 games—`page.valeurs[i]` stores a list of records. Inserting a new game for an existing player appends to that list without creating duplicate keys or extra splits.
Look at the table on the right: Strategies A and B naturally achieve **67.6% page occupancy**—matching Yao's theoretical 69% random-order bound—because player IDs arrive in pseudo-random order. Strategy C drops to **52.5%** because `game_id` grows monotonically within each player's key range.

## Slide 6 — Insertion and Page Splitting (5:30 – 6:45 | 1 min 15 sec)
Insertion uses three methods: `inserer`, `_inserer_recursif`, and `_diviser_page`.
We descend recursively to the target leaf. If the key already exists, we append the record and stop. Otherwise, we insert the new key in sorted order.
If a page overflows to $2n + 1$ keys (5 keys at $n = 2$), `_diviser_page` extracts the median at index `milieu = self.ordre`, splits the remaining keys evenly into $n$ left keys and $n$ right keys, and—on internal nodes—splits the $2n + 2$ children into $n + 1$ left and $n + 1$ right children.
The median moves up into the parent. On the right, you see our classic `O, S, W` trace: inserting `S` splits the leaf and promotes `R` to the root; inserting `W` causes a cascading split all the way to the root, creating a new root `['R']`—the only operation that ever increases tree height.

## Slide 7 — NBA Live Demonstration (6:45 – 9:30 | 2 min 45 sec — INCLUDES LIVE DEMO)
Now I will run a short live demonstration in the terminal using `nba_explorer.py` and `demo.py`.
*(Live commands — see `LIVE_DEMO.md`:)*
1. Run `python3 Partie-1-B-Arbre/demo.py` to show the `O, S, W` trace ($h = 3$, 9 pages, 0 errors) and full indexing of all 136,189 NBA box scores across Strategies A, B, and C.
2. Run `python3 Partie-1-B-Arbre/nba_explorer.py --demo` (or interactively pick options `[1]` LeBron James, `[3]` LeBron vs. Wembanyama with automatic fair 2023--2025 comparison, `[6]` live B-tree invariant audit, and `[7]` equivalent B-tree vs. sequential search benchmark showing $3,800\times$--$7,500\times$ speedups with verified identical record counts).
All 10 Python unit tests also pass—including a fault-injection test proving `verifier_proprietes()` catches injected overflow, underflow, unsorted keys, and leaf-depth skew.

## Slide 8 — Statistical Analysis and Performance Benchmarks (9:30 – 11:00 | 1 min 30 sec)
Here are two vector charts generated directly from our measured logs.
On the left, the sports analysis: because Victor Wembanyama entered the NBA in 2023-2024, we compare LeBron James, Stephen Curry, and Wembanyama on a fair shared 2023--2025 window using Strategy B. Global shooting percentages are computed strictly from total shots made divided by total shots attempted.
Three distinct profiles stand out: Curry leads in perimeter shooting (40.3% from three, 92.8% free throws) and on-court margin (+3.20); LeBron leads in overall field-goal accuracy (52.4%) and assists (8.16 APG); and Wembanyama dominates rebounds (10.78 RPG) and blocks (3.68 BPG), already owning three of the top four single-game block performances of the five-year span. The top scoring game overall is Luka Doncic's 73 points on January 26, 2024.
On the right, the indexing benchmarks: Strategy A reaches **1.80 microseconds** at $n = 2$ and **1.58 microseconds** at $n = 8$, up to **14,394 times faster** than an equivalent sequential scan (22.7 milliseconds). For Strategy C across orders $n = 2$ to $32$, $n = 4$ is the measured in-memory optimum at **5.22 microseconds** ($2,728\times$ faster), whereas higher orders cut height from 10 to 4 and pages by $17\times$—a major advantage on disk I/O even though linear scanning inside Python lists slows $n = 32$ in RAM.
Finally, separating lookup from computation shows that retrieving Curry's 374 games takes **0.47 microseconds**, compared to 2,905 microseconds to aggregate his statistics—proving the B-tree completely eliminates the access bottleneck.

## Slide 9 — University Recruitment System (11:00 – 12:00 | 1 min)
Let's move to Part II: the University Recruitment Database for French specialist committees (CSE).
Each person has a single identity whose academic rank (`Doctorant`, `ATER`, `MC`, `PR`, `CR`, `DR`) is tracked over 12 years so one faculty member can simultaneously sit on multiple committees and apply for promotion.
Positions cover three statutory categories: `ATER` (exempt from CNU qualification; in our trigger we accept either an awarded PhD or an ongoing PhD with planned defense within 18 months), `MC` (PhD + 4-year CNU qualification), and `PR` (HDR + 4-year CNU qualification, evaluated by a restricted panel of 12 `PR`/`DR` members).
Each CSE mandate lasts 4 years with 24 titulars (12/12 parity), university staff, external members, a 3-member executive board, and substitutes. Every position passes through three chronological meetings—Preselection, Audition, and Ranking—with two distinct reviewers (two negative reviews eliminate automatically, while positive reviews never auto-admit), at most 5 ranked candidates, cascade offers on refusal, 12-year retention, and strict confidentiality.

## Slide 10 — Entity-Relationship Model (12:00 – 13:00 | 1 min)
This conceptual diagram contains **16 entities and 26 relationships**.
Four modeling decisions are worth highlighting:
1. `HistoriqueGrade` is separated from `Personne` so career promotions never overwrite historical ranks.
2. Neither `Poste` nor `Reunion` connects directly to `CSE`; both attach to `Mandat`, avoiding redundant paths and transitive dependencies.
3. `Supplee` is a ternary relationship linking `Titular`, `Substitute`, and `Mandat`, because a faculty member can have different substitutes on different committees or mandates.
4. `Rapport` has two separate links to `Personne`: `RedigePar` (the mandatory author) and `PresentePar` (the optional substitute presenting orally if the reviewer is absent).

## Slide 11 — Relational Model and Normalization (13:00 – 14:15 | 1 min 15 sec)
Notice a crucial conceptual boundary: **no foreign keys appear in our 16 E/R entities**. Foreign keys (`#`) appear strictly here, when translating the E/R diagram into the relational schema via the exact three-step course method: first converting every entity and every relationship into initial relations, second minimizing composite keys using functional dependencies, and third merging relations that share the same minimal key:
- **1:N relationship** (`Depose` between `Personne` and `Candidature`): initially `Depose(IdPersonne, IdCandidature)` $\to$ `IdCandidature -> IdPersonne` reduces the minimal key to `IdCandidature` $\to$ merging with `Candidature` on the same key introduces `#IdPersonne`.
- **N:N relationship** (`Personne`--`Publication`): its minimal key remains composite, so it stays as the associative table `EstAuteur(#IdPersonne, #IdPublication, OrdreAuteur)`.
- **Ternary relationship** (`Supplee`): initially 3 attributes `(IdMandat, IdTitulaire, IdSuppleant)`, simplified via the mandate bijection to `Supplee(#IdMandat, #IdTitulaire, #IdSuppleant)` with a second candidate key `UNIQUE(IdMandat, IdSuppleant)` and composite foreign keys referencing `Siege(IdMandat, IdPersonne)`.
Overall, 16 entities + 26 initial relationships minus 20 same-key merges yield **22 business relations**, plus one technical table `compte_utilisateur` for database logins—**23 physical PostgreSQL tables** in total.
Rather than claiming every table is in BCNF, we audited all 22 relations individually using the exact definition: *every determinant of a non-trivial functional dependency must be a superkey*.
- **18 relations strictly satisfy BCNF.**
- **2 relations (`Qualification`, `Reunion`) are strictly in 2NF\***: they have single-column keys plus one stored derived temporal attribute (`DateFin`, `AnneeSession`), creating a transitive FD; both reach BCNF if computed on the fly and are locked by `CHECK`/trigger.
- **2 relations (`Mandat`, `TourVote`) are strictly in 1NF\***: `DateDebutMandat -> DateFinMandat` is a partial FD on candidate key `(IdCSE, DateDebutMandat)`, and `IdPoste -> IdReunion` is a partial FD on candidate key `(IdPoste, RangVise, NumeroTour)` under the single-ranking-meeting rule. Both intentional denormalizations simplify interval queries and direct FK auditing, and both are locked against update anomalies by `chk_mandat_4ans` and `trg_verif_tour_vote`.

## Slide 12 — PostgreSQL Implementation (14:15 – 15:15 | 1 min)
All rules are enforced directly inside PostgreSQL 14 across three layers:
1. **Declarative:** composite keys (`supplee` references `siege`), domain `CHECK` constraints, and 4 partial unique indexes (for instance, at most one active rank per person and one accepted candidate per position).
2. **PL/pgSQL triggers:** 11 business triggers enforcing parity, restricted `PR` panels, strict chronological meeting order, double-negative elimination, and 8 `BEFORE DELETE` triggers enforcing 12-year retention on core workflow tables.
3. **Confidentiality:** `REVOKE ALL FROM PUBLIC` on all 23 base tables, with access exclusively through 7 `SECURITY BARRIER` views filtered on `session_user` joined to the DBA-only `compte_utilisateur` table. This blocks `SET ROLE` and `SET SESSION AUTHORIZATION` spoofing.

## Slide 13 — SQL Queries and Live Demonstration (15:15 – 17:15 | 2 min — INCLUDES LIVE DEMO)
Now let's run `zsh Partie-2-Conception/sql/run_all_pg14.sh` live in an isolated PostgreSQL 14 cluster.
*(Live demo — see `LIVE_DEMO.md`)*
All seven required queries (`a` through `g`) execute cleanly on our coherent fictitious dataset (59 people, 5 complete mandates from 2018 to 2026):
- Queries `a)` and `b)` use `fn_corps_a_date` and `INTERSECT` to find 5 `MC` applicants in Nancy and 3 applying in both Nancy and Paris.
- Query `c)` returns Georges Dupont's 3 publications in 2018.
- Queries `d)` and `e)` return all 54 active committee seats across Nancy and Grenoble and the 4 shared members.
- Queries `f)` and `g)` query the public ranking view without exposing votes, demonstrating cascade appointment on `NCY-2022-PR-01`.
All **21 automated tests pass**: 18 business-rule tests plus 3 multi-account confidentiality tests across 5 separate `psql -U` logins.

## Slide 14 — Conclusion and Limitations (17:15 – 18:00 | 45 sec)
To summarize, both parts are fully implemented, tested, and verified locally: 136,189 authentic NBA box scores indexed across three B-tree strategies with up to $14,394\times$ lookup speedups and 10/10 passing Python tests; and a 23-table PostgreSQL 14 university recruitment database passing 21/21 automated tests and all 7 queries.
Looking ahead, three clear extensions remain: implementing B-tree key deletion (handling underflow by redistribution or merging an underflowing $(n - 1)$-key page with an $n$-key sibling and 1 parent separator to form $2n$ keys) plus benchmarking `bisect` and disk/B$^+$-tree pagination; and on PostgreSQL, adding `EXPLAIN ANALYZE` load testing, `UPDATE`-immutability guards on historical archives, and confidential read-audit logging.
Thank you for your attention. I am ready to answer your questions.
