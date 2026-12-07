# Complete English Oral Defense Script (14 Slides — 18 Minutes Including Live Demos)

This script matches the exact **14 English slides** in `Soutenance/presentation.pdf` and targets a total duration of **18 minutes 00 seconds**, including both live terminal demonstrations (Python B-tree at Slide 7 and PostgreSQL 14 at Slide 13).

Every sentence is written in clear, direct academic English designed to be easy to memorize and pronounce for a French-speaking L3 MIAGE student.

---

## 1. Master Timing Plan (18 min 00 s)

| Slide | Exact Slide Title | Mode | Target Duration | Cumulative |
|---:|---|---|---:|---:|
| 1 | Database Project — Title Page | Talk | 0 min 40 | 0 min 40 |
| 2 | Project Objectives | Talk | 0 min 50 | 1 min 30 |
| 3 | Public Dataset: French Postal Codes | Talk | 1 min 05 | 2 min 35 |
| 4 | B-tree Structure and Properties | Talk | 1 min 10 | 3 min 45 |
| 5 | Search Algorithm and Duplicate Keys | Talk | 1 min 10 | 4 min 55 |
| 6 | Insertion and Page Splitting | Talk | 1 min 20 | 6 min 15 |
| 7 | Validation and Live Python Demonstration | Talk + **Live Demo** | 2 min 15 | 8 min 30 |
| 8 | Performance Analysis | Talk | 1 min 20 | 9 min 50 |
| 9 | University Recruitment System | Talk | 1 min 05 | 10 min 55 |
| 10 | Entity-Relationship Model | Talk | 1 min 20 | 12 min 15 |
| 11 | Relational Model and Normalization | Talk | 1 min 20 | 13 min 35 |
| 12 | PostgreSQL Implementation | Talk | 1 min 20 | 14 min 55 |
| 13 | SQL Queries and Live Demonstration | Talk + **Live Demo** | 2 min 15 | 17 min 10 |
| 14 | Conclusion and Limitations | Talk | 0 min 50 | **18 min 00** |

> **Pacing tip:** Aim to reach Slide 8 by minute **9:50**. If you are behind by more than 30 seconds, summarize the terminal output faster without skipping the invariant check or the 21/21 summary line.

---

## 2. Slide-by-Slide Spoken Script

### Slide 1 — Database Project — Title Page *(0 min 40 | 0:00 – 0:40)*

**Exact words to say:**
> Good morning. My name is Soufiane El Rhadi, and I am a third-year MIAGE student at IDMC, Université de Lorraine.
> Today, I will present my Database Project, supervised by Professor Smaïli and Mr. Laggoun.
> Although this project is usually completed in a team, I carried out the entire work individually, from requirements analysis to local testing.
> My presentation has two main parts: first, a Python B-tree index tested on real French postal-code data; second, a PostgreSQL 14 relational database for French university recruitment committees, called CSE.

**Transition to Slide 2:**
> Let us start with the main objectives of the project.

---

### Slide 2 — Project Objectives *(0 min 50 | 0:40 – 1:30)*

**Exact words to say:**
> A database management system relies on two complementary layers.
> First, physical indexing structures make data lookup fast even on large datasets.
> Second, relational modeling and integrity constraints keep business data accurate and consistent.
>
> In Part I, I collected a real public dataset of more than 10,000 rows, implemented an order-$n$ B-tree in standard Python, preserved duplicate keys without data loss, and ran automated tests and benchmarks.
> In Part II, I analyzed twenty business rules for university faculty recruitment, designed an entity-relationship model, translated it into a normalized relational model, and implemented it in PostgreSQL 14 with triggers, account-based confidentiality, seven SQL queries, and twenty-one automated tests.
> Every script, test, and benchmark shown today was executed and verified locally.

**Transition to Slide 3:**
> Let us begin Part I by looking at the real public dataset I selected.

---

### Slide 3 — Public Dataset: French Postal Codes *(1 min 05 | 1:30 – 2:35)*

**Exact words to say:**
> For Part I, I used the official French postal-code database published by La Poste on `data.gouv.fr` under Open Licence 2.0.
> The CSV file contains 39,192 records—about 1.48 megabytes—with zero malformed rows.
>
> Two geographic codes exist in this file: the postal code used for mail routing, and the INSEE municipality code, which is the official five-character municipal identifier.
> I selected the INSEE code as the index key because it is much more selective: it gives 35,007 distinct keys, compared to only 6,328 postal codes.
>
> However, the INSEE key is not unique on every row. Exactly 2,298 municipalities appear multiple times.
> For example, Nancy (`54395`) has two postal codes: `54000` and `54100`.
> Metz (`57463`) has three postal codes: `57000`, `57050`, and `57070`.
> One merged municipality (`14371`) even has 22 records.
> If our B-tree stored only one record per key, we would silently lose data. That real-world observation directly guided our B-tree design.

**Transition to Slide 4:**
> Let us now review the structure and invariants of our B-tree.

---

### Slide 4 — B-tree Structure and Properties *(1 min 10 | 2:35 – 3:45)*

**Exact words to say:**
> A B-tree of order $n$ is a self-balancing multi-way search tree.
> Unlike a simple binary search tree, it never degenerates on sorted input.
> In my implementation, the default order is $n = 2$, and five structural invariants hold at all times:
>
> First, each page holds at most $2n = 4$ keys and $2n + 1 = 5$ child pointers.
> Second, every non-root page holds at least $n = 2$ keys, while a non-empty root holds at least one key.
> Third, keys inside each page stay strictly sorted in ascending order.
> Fourth, every key in child `i` is smaller than key `i`, and every key in child `i + 1` is greater than key `i`.
> Fifth, all leaf pages lie at the exact same depth.
>
> For 35,007 distinct keys at order $n = 2$, the theoretical height is guaranteed between 7 and 9 levels.
> On the right, you can see our `Page` class in `btree.py`: four attributes—`est_feuille`, `cles`, `valeurs`, and `enfants`.
> Keeping `btree.py` separate from `loader.py` makes the B-tree reusable for any comparable key type.

**Transition to Slide 5:**
> Let us see how lookup works and how duplicate keys are stored.

---

### Slide 5 — Search Algorithm and Duplicate Keys *(1 min 10 | 3:45 – 4:55)*

**Exact words to say:**
> On the left, `rechercher(cle)` uses an iterative `while` loop starting from the root, avoiding recursive call-stack overhead.
> Inside the current page, index `i` moves forward while the target key is greater than `page.cles[i]`.
> If `page.cles[i]` matches the key, we return `page.valeurs[i]`.
> If we reach a leaf without a match, we return `None`. Otherwise, we descend into `page.enfants[i]`.
>
> The top-right diagram traces searching for `'O'`.
> In the root `['G', 'M', 'U']`, `'O'` is greater than `'G'` and `'M'` and smaller than `'U'`, so `i = 2`. We descend into `enfants[2]` and find `'O'` at index 1.
>
> Below that, you can see how duplicate keys work.
> Each slot `page.valeurs[i]` holds a list of records.
> When Nancy's second row (`54395`, `54100`) is inserted, key `'54395'` already exists, so we append the record to `page.valeurs[i]`.
> The same applies to Metz's three rows. Keys stay strictly unique and sorted, with zero data loss.

**Transition to Slide 6:**
> Now let us examine insertion, page overflow, and splitting.

---

### Slide 6 — Insertion and Page Splitting *(1 min 20 | 4:55 – 6:15)*

**Exact words to say:**
> Unlike search, insertion must propagate splits upward when a page overflows.
> I structured it into three methods in `btree.py`.
>
> First, `_inserer_recursif` locates position `i`. If the key exists, it appends the record to `valeurs[i]`.
> On a leaf, it inserts the new key at `i`.
> On an internal node, it recurses into `enfants[i]`. If the child splits, it inserts the promoted median key at `i` and the new right page at `i + 1`.
> Whenever a page reaches $2n + 1 = 5$ keys, it calls `_diviser_page`.
>
> Second, `_diviser_page` splits the overflowing page around `milieu = self.ordre`.
> The median key moves up to the parent. The first `n` keys stay on the left, and the last `n` keys go to a new right page.
> For an internal node, the $2n + 2$ children split at `milieu + 1`, so each page of `n` keys keeps exactly `n + 1` children.
>
> Third, `inserer` handles the root. As shown at the bottom right, if a split reaches the root, a new root with only the median key is created above both halves.
> Because height grows only at the root, all leaves always stay at the same depth.

**Transition to Slide 7 (Live Python Demo):**
> Let us verify this behavior live in the terminal with our unit tests and demonstration script.

---

### Slide 7 — Validation and Live Python Demonstration *(2 min 15 | 6:15 – 8:30)*

**Spoken intro (20 s):**
> Before looking at benchmarks, let me run the live Python demonstration and our automated test suite.
> All 10 unit tests pass—6 core tests and 4 full-scale tests. Let us run `demo.py` first.

**Terminal commands to execute:**
```bash
python3 Partie-1-B-Arbre/demo.py
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py
python3 Partie-1-B-Arbre/tests/test_btree_complet.py
```

**What to point at and comment on in the terminal (1 min 35 s):**
1. **Initial B-tree structure:**
   > Here is our initial order-2 B-tree: root `['G', 'M', 'U']` and four leaves.
2. **Insertion of `'O'`:**
   > Inserting `'O'` goes directly into a non-full leaf: `['N', 'O', 'R', 'T']`.
3. **Insertion of `'S'` (overflow & median promotion):**
   > Inserting `'S'` causes a page overflow with 5 keys. The leaf splits into `['N', 'O']` and `['S', 'T']`, and the median key `'R'` is promoted to the root, which becomes `['G', 'M', 'R', 'U']`.
4. **Insertion of `'W'` (root split):**
   > Inserting `'W'` overflows the rightmost leaf, promotes `'X'`, and overflows the root itself. A new root `['R']` is created, height increases from 2 to 3, and we get 9 pages with 0 invariant errors.
5. **Complete dataset loading:**
   > Next, `demo.py` loads all 39,192 records from `codes_postaux_france.csv` in about 0.24 seconds.
   > We get 35,007 distinct INSEE keys, height 9—within the theoretical bounds of 7 to 9—17,500 pages, and `Structural invariants: True (errors=0)`.
6. **Live search queries:**
   > Finally, searching for Nancy (`54395`) returns 2 postal codes (`54000`, `54100`), Metz (`57463`) returns 3 postal codes, and missing key `99999` returns `None`.
7. **Automated unit tests:**
   > Both `unittest` suites confirm 6 plus 4—10 out of 10 tests passing.

**Transition to Slide 8:**
> Now let us analyze the benchmark measurements and distinguish experimental behavior from theoretical properties.

---

### Slide 8 — Performance Analysis *(1 min 20 | 8:30 – 9:50)*

**Exact words to say:**
> Using `benchmark.py`, I measured scaling at order $n = 2$ and the impact of order $n$ from 2 to 32 in Python RAM.
>
> First, lookup is much faster than a sequential scan: 2.46 microseconds on average at $n = 2$—and 2.28 microseconds at $n = 4$—compared to 1,668.57 microseconds for a linear scan. That is about 678 times faster at $n = 2$. The exact factor depends on Python and hardware, but it confirms logarithmic versus linear scaling.
>
> Second, notice that our measured fill factor stays at 50.01 percent for every order.
> Why? Because La Poste's CSV is natively sorted in ascending INSEE order. Every split happens on the rightmost leaf and leaves the left half at minimum occupancy, 50 percent, pushing height to its upper bound of 9.
> By contrast, the ~69 percent fill factor for random insertion order is a theoretical result from the literature—we did not measure random order here.
>
> Third, we must separate RAM measurements from disk theory.
> Increasing $n$ from 2 to 32 cuts height from 9 to 3 and divides page count from 17,500 down to 1,093—a huge theoretical disk I/O advantage in a real DBMS, which is not measured here because our code runs in RAM.
> In Python RAM, scanning wider pages linearly slows lookup at $n = 32$ to 4.10 microseconds. Using `bisect` inside each page is a promising hypothesis to test experimentally.

**Transition to Slide 9:**
> That concludes Part I. Let us now move to Part II: designing and implementing the university recruitment database in PostgreSQL 14.

---

### Slide 9 — University Recruitment System *(1 min 05 | 9:50 – 10:55)*

**Exact words to say:**
> In France, university specialist committees—called CSE—recruit faculty in a given CNU discipline section, such as section 27 for Computer Science, for three types of positions: `ATER`, Associate Professor (`MC`), and Full Professor (`PR`).
>
> Analyzing the specification revealed twenty business rules.
> First, each person is recorded once, while their academic rank is tracked over 12 years, because an `MC` can be promoted to `PR` over time. One person can also sit on a CSE while applying for a `PR` position, or sit on two committees at once, such as Nancy and Grenoble.
>
> Second, each CSE mandate lasts 4 years with 24 titular members: 12 `PR`/`DR` and 12 `MC`/`CR`, including university staff, external members, substitutes from the same college, and a three-member board (`PR`, `PR`, `MC`).
> For `PR` positions, the committee meets in a restricted panel of only the 12 `PR`/`DR` members.
>
> Third, every recruitment follows three chronological meetings: preselection with two reviewers—where two negative reviews eliminate the candidate, with no automatic admission otherwise—audition, and ranking of at most 5 candidates with cascade offers after a refusal.
> All data must be kept for 12 years, with strict privacy on review reports and vote counts.

**Transition to Slide 10:**
> Let us see how these twenty rules translate into our entity-relationship model.

---

### Slide 10 — Entity-Relationship Model *(1 min 20 | 10:55 – 12:15)*

**Exact words to say:**
> Here is our complete entity-relationship model: 16 entities with underlined identifiers, 26 oval relationships, and min-max cardinalities on every branch. All entity and attribute names stay aligned with our SQL implementation.
> Let me highlight four key design decisions.
>
> First, `HistoriqueGrade` is separated from `Personne`. Storing the rank inside `Personne` would erase past ranks upon promotion and break historical queries. Likewise, `Diplome` includes `DateSoutenancePrevue` for doctoral students applying to `ATER` positions.
>
> Second, `Poste` and `Reunion` connect only to `Mandat`, which itself connects `(1,1)` to `CSE`. Avoiding a direct link to `CSE` prevents any contradiction between a position and its committee.
>
> Third, `Siege` carries cardinality `(24,n)` on the `Mandat` side for the 24 titulars plus substitutes. The restricted `PR` panel is simply the `PR_DR` subset of that same mandate.
>
> Fourth, we model explicit roles: the ternary relationship `Supplee` links `Personne` twice to `Mandat` as *Titular* and *Substitute*, and `Rapport` connects twice to `Personne` through `RedigePar` for the reviewer and `PresentePar` for a substitute presenting in case of absence.

**Transition to Slide 11:**
> Let us now translate this E/R model into a normalized relational schema.

---

### Slide 11 — Relational Model and Normalization *(1 min 20 | 12:15 – 13:35)*

**Exact words to say:**
> Translating the E/R diagram follows systematic rules.
> The 16 entities become 16 relations with their identifiers as primary keys.
> Twenty relationships have maximum cardinality 1 on one side, so they merge as foreign keys into the target relation—for example, `IdRapporteur` and `IdPresentateur` inside `Rapport`.
> The remaining 6 many-to-many or ternary relationships become dedicated tables: `EstAuteur`, `Siege`, `Supplee`, `TraitePoste`, `ParticipeReunion`, and `ObtientVoix`.
> That produces 22 business relations—plus one technical security table, `compte_utilisateur`—for a total of 23 physical tables in PostgreSQL.
>
> On the right is our normalization check. Recall that a relation is in Boyce-Codd Normal Form (BCNF) if every determinant of a non-trivial functional dependency is a **superkey**—that is, it contains a candidate key.
> Eighteen of our 22 relations are strictly in BCNF, including `Personne`, `Siege`, `Supplee`, and `Poste` (which avoids the transitive dependency `IdPoste -> IdMandat -> IdCSE`).
> Three relations—`Mandat`, `Qualification`, and `Reunion`—retain a derived temporal attribute for simpler range queries, strictly locked by SQL `CHECK` constraints or triggers.
> Finally, `TourVote` remains in 3NF by keeping `#IdReunion` as a direct audit reference to the ranking meeting.

**Transition to Slide 12:**
> Let us see how we enforce these rules and confidentiality directly inside PostgreSQL 14.

---

### Slide 12 — PostgreSQL Implementation *(1 min 20 | 13:35 – 14:55)*

**Exact words to say:**
> Rather than trusting client applications, we enforce business integrity directly inside PostgreSQL 14 across three layers.
>
> First, declarative constraints in `01_creation.sql` and `02_contraintes.sql`: composite primary and foreign keys—such as `supplee` referencing `siege`—`CHECK` constraints for four-year durations, ATER defense dates, and ranks 1 to 5, plus partial unique indexes enforcing at most one active rank per person and one titular per board role.
>
> Second, PL/pgSQL triggers enforce cross-table rules: 12/12 parity, the restricted `PR` panel (max 12 votes and `PR_DR` reviewers only), chronological order of the three meetings, automatic elimination on two negative reviews, and blocking deletion for 12 years across 8 historical tables.
>
> Third, confidentiality uses `REVOKE ALL FROM PUBLIC`, the admin-only mapping table `compte_utilisateur`, and `SECURITY BARRIER` views filtered on `session_user`. Because a regular PostgreSQL login cannot forge `session_user`, candidates see only their own reports, CSE members see only their committee's reports, and only a committee's president can read its vote counts.

**Transition to Slide 13 (Live PostgreSQL Demo):**
> Let us now run the complete PostgreSQL deployment, execute all 7 SQL queries, and verify all 21 automated tests live in the terminal.

---

### Slide 13 — SQL Queries and Live Demonstration *(2 min 15 | 14:55 – 17:10)*

**Spoken intro (15 s):**
> Our script `run_all_pg14.sh` initializes an isolated PostgreSQL 14 database, creates all 23 tables, loads constraints and fictitious test data—59 people and 5 complete mandates from 2018 to 2026—then runs the 7 queries and 21 tests. Let us run it now.

**Terminal command to execute:**
```bash
zsh Partie-2-Conception/sql/run_all_pg14.sh
```

**What to point at and comment on in the terminal (1 min 45 s):**
1. **Initialization, creation, and insertion:**
   > You see `01_creation.sql`, `02_contraintes.sql`, and `03_insertion.sql` executing with zero errors.
2. **The 7 SQL queries (`04_requetes.sql`):**
   > - **Query a)** calls `fn_corps_a_date` at application date and returns 5 `MC` candidates in Nancy.
   > - **Query b)** uses `INTERSECT` and keeps only the 3 who applied in both Nancy and Paris: Dupont, Laurent, and Martin.
   > - **Query c)** joins `est_auteur` and `publication`, returning Georges Dupont's 3 publications from 2018 while excluding his 2021 paper.
   > - **Query d)** queries `v_composition_cse` on the active 2024–2028 mandate and returns 54 rows: 26 in Grenoble and 28 in Nancy.
   > - **Query e)** uses `INTERSECT` to find the 4 members sitting on both committees simultaneously.
   > - **Query f) and g)** read `v_classements_publics` without exposing votes: 2 ranked in 2018, and 13 over the last five years—including the 2022 cascade appointment on `NCY-2022-PR-01`, where rank 2 accepted after rank 1 refused.
3. **Business-rule & confidentiality tests (`T-DB01` to `T-DB21`):**
   > Next, 18 internal business-rule tests pass: parity, restricted PR panel, 12-vote cap, double negative elimination, 12-year retention, and cascade offers.
   > Finally, `T-DB19` to `T-DB21` open five separate authenticated `psql -U` sessions: candidates see only their own reports, `SET SESSION AUTHORIZATION` and `SET ROLE` spoofing attempts are denied, and the Grenoble president sees 0 Nancy votes.
   > Summary: **21 / 21 tests passed**, and the table inventory confirms all **23 physical tables**.

**Transition to Slide 14:**
> Let us now wrap up with our main takeaways and limitations.

---

### Slide 14 — Conclusion and Limitations *(0 min 50 | 17:10 – 18:00)*

**Exact words to say:**
> To conclude, both parts of this project are complete, tested, and consistent across code, report, and slides.
> In Part I, the Python B-tree indexes 39,192 real French postal-code records across 35,007 distinct keys, 17,500 pages, and 9 levels with zero invariant errors, passing all 10 tests and highlighting the difference between RAM execution and theoretical disk I/O.
> In Part II, the CSE database enforces twenty recruitment and confidentiality rules directly inside PostgreSQL 14 across 23 physical tables, verified by 7 SQL queries and 21 automated tests.
>
> Looking ahead, clear next steps include implementing B-tree deletion with redistribution and merging, benchmarking `bisect` inside pages, exploring B+-tree leaf linking, and running `EXPLAIN ANALYZE` load tests with targeted indexes on larger CSE volumes.
>
> Thank you for your attention. I will be glad to answer your questions.

---

## 3. Likely Jury Questions and Short English Answers

1. **Why did you choose the INSEE code instead of the postal code?**
   > It is much more selective: 35,007 distinct INSEE keys versus only 6,328 postal codes, while still testing duplicate keys on 2,298 multi-postal-code municipalities like Nancy and Metz.
2. **Why does `_diviser_page` split `enfants` at `milieu + 1` while `cles` splits at `milieu`?**
   > The median key at index `milieu` moves up to the parent, leaving `n` keys on each side. An internal page with `n` keys needs `n + 1` child pointers, so the left page keeps `enfants[:milieu + 1]` and the right page gets `enfants[milieu + 1:]`.
3. **Why is your fill factor 50.01% instead of ~69%?**
   > Because La Poste's CSV is already sorted in ascending INSEE order. Every insertion hits the rightmost leaf, so each split leaves the left half untouched at minimum occupancy (50%). The ~69% value is a theoretical average for random insertion order.
4. **Why is lookup slower at `n = 32` in your benchmark?**
   > Higher orders shrink tree height (9 to 3) and page count (17,500 to 1,093), which theoretically reduces disk I/O. In Python RAM, however, our linear intra-page loop scans up to 64 keys per page, which outweighs saving levels. Testing `bisect` is a natural next step.
5. **What is the exact definition of BCNF?**
   > A relation is in BCNF if, for every non-trivial functional dependency $X \to Y$, the determinant $X$ is a **superkey**—meaning it contains a candidate key.
6. **Why is `id_cse` omitted from `poste`?**
   > Because `id_poste -> id_mandat -> id_cse` would create a transitive dependency violating 3NF/BCNF and could allow linking a position to the wrong committee.
7. **How is the restricted 12-member `PR` panel enforced?**
   > We do not create a second committee table. When `type_poste = 'PR'`, triggers restrict reviewers in `rapport` to college `PR_DR` and cap total votes per round in `obtient_voix` at 12 instead of 24.
8. **How do you prevent users from spoofing another account?**
   > Public privileges on base tables are revoked, `compte_utilisateur` is admin-only, and `SECURITY BARRIER` views filter on `session_user`, which non-superusers cannot alter via `SET ROLE` or `SET SESSION AUTHORIZATION`.
9. **What was your personal contribution and how was AI used?**
   > I carried out the project individually: I led requirements analysis, validated all design choices, reviewed every Python and SQL file, and locally ran all tests and benchmarks. An AI assistant helped with structuring, LaTeX editing and English translation, test-script support, and visual verification; every output was checked and executed locally.

---

## 4. Technical Backup Sheet (Emergency Contingency Plan)

Use this sheet immediately if a terminal, Python, or PostgreSQL issue occurs during the defense. **Stay calm, never debug live for more than 15 seconds.**

| Problem during defense | Immediate 5-second recovery action | Exact sentence to tell the jury |
|---|---|---|
| `python3` environment fails | Display the pre-recorded authentic trace: `cat Partie-1-B-Arbre/results_demo.txt` | *"Let me display the authentic output recorded from our local run in `results_demo.txt` so we keep on schedule."* |
| `run_all_pg14.sh` fails (`initdb` permission or port/socket issue) | Show the three saved authentic PostgreSQL logs: `cat Partie-2-Conception/sql/resultats_requetes.txt`, `cat Partie-2-Conception/sql/resultats_tests.txt`, and `cat Partie-2-Conception/sql/inventaire_tables.txt` | *"To avoid losing time on local PostgreSQL startup, let me walk through the saved authentic execution outputs from `resultats_requetes.txt` and `resultats_tests.txt`."* |
| Existing PostgreSQL server is already running and preferred | Run `zsh Partie-2-Conception/sql/run_all_pg14.sh --use-existing-db projet_cse_l3` | *"I will run the script directly against the active PostgreSQL database."* |
| Terminal font is too small for the projector | Press `Cmd + +` three times before starting; keep two pre-opened tabs (`Tab 1: Python`, `Tab 2: PostgreSQL`). | *"Let me enlarge the terminal font so the output is readable from the back."* |
| Running behind schedule (past 15:00 at Slide 13) | Skip reading every row of Query `d)` and jump straight to `T-DB19..T-DB21` and the `21 / 21 TESTS PASSED` line. | *"All 54 rows of Query d are in Appendix B of the report; let me highlight the confidentiality tests and the 21/21 summary."* |

**Pre-flight verification commands (run 10 minutes before the defense):**
```bash
cd ~/Desktop/Projet-BDD-L3
python3 Partie-1-B-Arbre/demo.py
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py && python3 Partie-1-B-Arbre/tests/test_btree_complet.py
zsh Partie-2-Conception/sql/run_all_pg14.sh
```
