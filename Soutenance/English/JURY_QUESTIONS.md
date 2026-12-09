# Probable Jury Questions & Model Answers (NBA B-Trees + CSE PostgreSQL 14)

## Part I — NBA Dataset, Composite Keys, Duplicates, B-Trees, Benchmarks & Sports Analytics

### Q1. Why did you choose NBA player box scores instead of another dataset?
Because NBA box scores offer 136,189 authentic, structured records (well above the 10,000 minimum) under a permissive CC0 public domain license, while naturally exercising **three different indexing workloads** on the same data: high-multiplicity lookups (`player_id`), medium-multiplicity composite lookups (`(player_id, season)`), and strictly unique point lookups (`(player_id, game_id)`). It also lets us pair low-level B-tree algorithmics with meaningful sports analytics.

### Q2. How did you verify data quality and avoid distorted averages?
Our reproducible script `prepare_nba_data.py` downloaded a bounded 55 MiB chronological slice (250,398 raw rows) and filtered the five complete seasons `2020-2021` to `2024-2025`. We excluded 11,980 exhibition rows (Preseason + All-Star) and **33,341 DNP / non-played rows** (`minutes <= 0`), because keeping inactive bench rows would deflate PPG/RPG/APG by ~20%. We verified **0 technical duplicates** on `(player_id, game_id)`, **0 shot anomalies** (`made > attempted`), normalized `"LA Clippers"` to `"Los Angeles Clippers"` (restoring exact 30 franchises), and archived SHA-256 digests.

### Q3. What is the difference between a technical duplicate and legitimate key repetition?
A **technical duplicate** is an erroneous duplicate row representing the same event twice—on `(player_id, game_id)`, we verified **0 technical duplicates**. By contrast, under Strategy A (`player_id`), the same player legitimately appears in many different games (up to 457 times for Mikal Bridges). Our B-tree handles legitimate repetition losslessly by storing a list of records in `page.valeurs[i]` under one unique key in `page.cles[i]`.

### Q4. How does your B-tree support composite keys like `(player_id, season)` without changing `btree.py`?
Python compares tuples lexicographically: `(2544, '2023-2024') < (2544, '2024-2025') < (201939, '2020-2021')`. Because `btree.py` uses only generic `<`, `>`, and `==` comparisons, the exact same engine indexes integers, strings, and composite tuples with zero code modification.

### Q5. Why is page occupancy 67.6% on Strategies A and B, but only 52.5% on Strategy C?
This is a classic empirical demonstration of insertion order! Even though the CSV is sorted chronologically by date:
- For **Strategies A & B**, new `player_id` keys arrive in pseudo-random integer order as players enter their first game, distributing splits across the whole tree and yielding **67.6%** fill—matching Yao's theoretical $\approx 69\%$ random-order fill.
- For **Strategy C (`(player_id, game_id)`)**, once a player exists, every new game appends a monotonically larger `game_id` at the right end of that player's key interval, triggering right-hand splits that leave left pages at minimum capacity $n$ (converging toward 50%, measured at **52.52%**).

### Q6. Why was order $n = 4$ faster than $n = 32$ in your Python benchmark?
Because our benchmark runs in **main memory** in Python using a linear `while` scan and `list.insert()` inside each page, whose CPU cost scales as $O(n)$ per level. At $n = 4$, height already drops from 10 to 7 while pages stay tiny (at most 8 keys), giving the fastest build (`1.06 s`) and lookup (`5.22 us`). On a **disk-based DBMS**, however, $n = 32$ (or $n \approx 200$) would dominate because reducing height from 10 to 4 cuts disk page I/O by 60%. Replacing the linear scan with `bisect.bisect_left` is an optimization hypothesis for $n \ge 16$ that would need separate benchmarking.

### Q7. How do you ensure your B-tree vs. sequential search comparison is fair?
Two ways: first, every sequential scan baseline produces the **exact same result set** as the corresponding B-tree strategy (collecting all games for Strategy A, all season games for Strategy B, or stopping at the unique match for Strategy C). Second, we measure pure `rechercher()` lookup time separately from Python statistical aggregation time—showing, for example, that looking up Stephen Curry's 374 games takes **0.47 us** while aggregating his stats takes **2,905 us** ($6,231\times$ longer).

### Q8. Why did you compute global shooting percentages from totals, and why add a 2023–2025 window?
Averaging per-game FG% weights a 1-for-1 game equally with a 15-for-30 game, which is statistically wrong. Global FG% must be $\sum \text{fg\_made} / \sum \text{fg\_attempted}$. Similarly, Victor Wembanyama only played 2 seasons (`2023-2025`, 117 games), whereas LeBron and Curry played all 5 seasons (`2020-2025`). Using Strategy B, we compare all three fairly on the exact same `2023-2025` window.

### Q9. How would you implement B-tree key deletion if asked to extend `btree.py`?
If the key is in an internal node, replace it with its in-order predecessor (max of left subtree) or successor (min of right subtree) from a leaf, then delete that key from the leaf. If a non-root page underflows to **$n - 1$ keys**:
1. **Redistribution:** if an adjacent sibling has $> n$ keys, rotate one key through the parent separator.
2. **Merging (consolidation):** if adjacent siblings have exactly $n$ keys, merge the underflowing $(n - 1)$-key page, the $n$-key sibling, and 1 parent separator into a single full page of **$(n - 1) + n + 1 = 2n$ keys**, then check the parent recursively (shrinking tree height by 1 if the root becomes empty).

### Q10. How do you know `verifier_proprietes()` actually catches bugs?
In `test_btree_complet.py` (`test_03`), we deliberately inject four structural faults into a valid B-tree—page overflow ($2n + 1$ keys), non-root underflow ($n - 1$ keys), unsorted intra-page keys, and uneven leaf depths—and assert that `verifier_proprietes()` returns `False` and reports every single violation.

---

## Part II — University Recruitment Database (CSE, PostgreSQL 14)

### Q11. Why are `Mandat` and `TourVote` classified in 1NF* instead of BCNF?
Because in `Mandat`, `(IdCSE, DateDebutMandat)` is a composite candidate key and `DateDebutMandat -> DateFinMandat` (+4 years) depends on a proper subset of that key—a **partial dependency** violating 2NF. Similarly, in `TourVote`, `(IdPoste, RangVise, NumeroTour)` is a composite candidate key and under the single-ranking-meeting rule, `IdPoste -> IdReunion` is a **partial dependency** on a proper subset of that key. Both are intentional denormalizations (simplifying interval queries and direct FK auditing), both reach BCNF if derived dynamically, and both are locked against update anomalies by `chk_mandat_4ans` and `trg_verif_tour_vote`. Meanwhile, `Qualification` and `Reunion` have single-attribute keys, so their derived columns create transitive FDs (**2NF\***), while the other **18 relations strictly satisfy BCNF**.

### Q12. What assumptions did you make for ATER applications?
In `trg_verif_candidature`: (1) `ATER` applicants are exempt from CNU qualification; (2) they must hold either an awarded PhD or an ongoing PhD with `date_soutenance_prevue` within 18 months of `date_depot`; and (3) unlike `MC`/`PR`, we do not restrict an ATER applicant's doctoral CNU section to match the post's section. Other statutory French ATER categories (e.g., civil servants) are outside this simplified rule set.

### Q13. How does your 12-year retention policy work, and what are its limits?
Eight `BEFORE DELETE` triggers (`trg_conservation_*`) block deletion on the 8 core recruitment workflow tables (`mandat`, `siege`, `reunion`, `poste`, `candidature`, `rapport`, `tour_vote`, `obtient_voix`) whenever the record's year exceeds `CURRENT_YEAR - 12`. Ancillary tables are indirectly shielded by `ON DELETE RESTRICT` FKs. Its documented limits are calendar-year granularity and the fact that `BEFORE DELETE` does not block `UPDATE` overwrites or superuser `TRUNCATE`.

### Q14. How do you prevent a candidate or committee member from spoofing another user's identity?
All public rights on the 23 base tables are revoked (`REVOKE ALL FROM PUBLIC`). Confidential views use `WITH (security_barrier = true)` and join against the DBA-only table `compte_utilisateur` filtering on `session_user` (never a client-supplied parameter). Because logins are `NOSUPERUSER`, `SET SESSION AUTHORIZATION` and `SET ROLE` fail with `insufficient_privilege`, verified in `T-DB19..T-DB21`.
