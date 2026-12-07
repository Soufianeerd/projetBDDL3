# Likely Jury Questions & Detailed Technical Answers (English)

Prepared for the L3 MIAGE Database Project defense. Each question includes a complete, accurate English answer and key technical points to emphasize.

---

## Part I — Python B-tree & Benchmarking

### Q1. Why did you choose the INSEE municipality code rather than the postal code as your index key?
**Answer:**
The INSEE municipality code (`#Code_commune_INSEE`) has far higher selectivity: it produces **35,007 distinct keys** across the **39,192 records**, whereas `Code_postal` has only 6,328 distinct values. At the same time, 2,298 municipalities—such as Nancy (`54395`) and Metz (`57463`)—have multiple postal codes, which gives us a genuine real-world test case for duplicate-key handling.

### Q2. What are the five invariants of a B-tree of order $n$?
**Answer:**
1. Every page contains at most $2n$ keys and $2n + 1$ child pointers ($4$ keys and $5$ children for $n = 2$).
2. Every non-root page contains at least $n$ keys ($2$ for $n = 2$); a non-empty root contains at least $1$ key.
3. Keys inside each page are kept in strictly ascending order.
4. For every key $k_i$ in an internal page, all keys in `enfants[i]` are strictly smaller than $k_i$, and all keys in `enfants[i + 1]` are strictly greater than $k_i$.
5. All leaf pages lie at the exact same depth.

### Q3. Why do you split after overflow instead of splitting full nodes proactively on the way down?
**Answer:**
We implemented the classic bottom-up post-overflow strategy: insert down to the target leaf, and only split when a page actually reaches $2n + 1$ keys, promoting the median key at index `milieu = n` upward. This keeps pages fuller than proactive top-down splitting and matches the exact step-by-step `O`, `S`, `W` trace.

### Q4. Why does `_diviser_page` slice `cles` at `milieu` but slice `enfants` at `milieu + 1`?
**Answer:**
Because the median key at index `milieu` ($n$) is promoted to the parent—it stays in neither the left page nor the right page. That leaves $n$ keys on the left (`[:milieu]`) and $n$ keys on the right (`[milieu + 1:]`). An internal page with $n$ keys must have $n + 1$ child pointers, so the left page keeps `enfants[:milieu + 1]` (indices `0..n`) and the right page receives `enfants[milieu + 1:]` (indices `n+1..2n+1`).

### Q5. In `_inserer_recursif`, why is the newly created right page inserted at `i + 1` instead of `i`?
**Answer:**
Because recursion descended into `page.enfants[i]`, which becomes the left half containing keys strictly smaller than `cle_med`. The newly created `droite` page contains keys strictly greater than `cle_med`, so it must be placed immediately to the right of `cle_med`, at index `i + 1`.

### Q6. Why can height only increase at the root, and why does that keep all leaves balanced?
**Answer:**
Every leaf and internal split happens horizontally at the same level. Only when a split propagates all the way to the root does `inserer` create a new root above the two halves. That adds exactly 1 to the depth of *every* leaf simultaneously, preserving uniform leaf depth.

### Q7. How did you handle duplicate keys without violating strict ordering?
**Answer:**
Each entry `page.cles[i]` is paired with a list of records in `page.valeurs[i]`. When an existing key is inserted again—such as Nancy's second postal code `54100` under `54395`—`_inserer_recursif` appends the record to `page.valeurs[i]` and returns `None` without duplicating the key or triggering any split.

### Q8. How did you compute the theoretical height bounds `[7, 9]` for 35,007 keys at $n = 2$?
**Answer:**
- Minimum height (fullest tree, $2n + 1 = 5$ branching): $\lceil \log_5(35,007 + 1) \rceil = \lceil 6.50 \rceil = 7$.
- Maximum height (sparsest valid tree, $n + 1 = 3$ branching below root): $1 + \lfloor \log_3((35,007 + 1)/2) \rfloor = 1 + \lfloor 8.89 \rfloor = 9$.
Our measured height of $h = 9$ sits right on the upper bound.

### Q9. Why is your measured fill factor 50.01% instead of the classic ~69%?
**Answer:**
Because La Poste's CSV is already sorted in ascending INSEE order (`01001` to `98833`). Every insertion goes to the rightmost leaf. Whenever that leaf splits, the left half keeps $n$ keys out of $2n$ (50% occupancy) and never receives another key. The ~69% average ($\approx \ln 2$) is a theoretical property for random insertion order, which we deliberately distinguished from our measured sorted-input behavior.

### Q10. Why did lookup get slower at $n = 32$ (`4.10 µs`) compared to $n = 4$ (`2.28 µs`)?
**Answer:**
We must separate in-memory measurements from disk theory. Raising $n$ from 2 to 32 reduces height from 9 to 3 and page count from 17,500 to 1,093—a huge theoretical disk I/O benefit in a disk-based DBMS. However, our prototype runs in Python RAM and scans each page linearly (`while`). At $n = 32$ (up to 64 keys per page), extra intra-page comparisons outweigh saving tree levels. Using `bisect` is an experimental hypothesis we could benchmark next.

### Q11. What is the difference between your B-tree and a B+-tree?
**Answer:**
In our B-tree, records are stored in both internal and leaf pages, so a search can stop early at an internal node. In a B+-tree (used by PostgreSQL), all data records or pointers live in the leaves, internal nodes store only routing keys (giving higher fanout), and leaves are linked sequentially for fast range scans.

### Q12. How would you add key deletion to `btree.py`?
**Answer:**
If the key is in an internal node, we first swap it with its in-order predecessor (largest key in left subtree) or successor (smallest key in right subtree) from a leaf, reducing deletion to a leaf deletion. If removing the key causes underflow ($< n$ keys), we first try **redistribution** (borrowing a key from an adjacent sibling with $> n$ keys via the parent separator). If both adjacent siblings have only $n$ keys, we **merge** the deficient page, a sibling, and their parent separator, propagating upward if the parent underflows; if the root becomes empty, its sole child becomes the new root and height decreases by 1.

---

## Part II — Modeling, Normalization & PostgreSQL 14

### Q13. Why is `HistoriqueGrade` a separate entity instead of an attribute of `Personne`?
**Answer:**
The database must retain 12 years of history. An Associate Professor (`MC`) can be promoted to Full Professor (`PR`) during that window. Storing `Corps` inside `Personne` would overwrite past status and break retrospective queries like Query `a)` and Query `b)`, which check who held rank `MC` at the exact date of application via `fn_corps_a_date`.

### Q14. Why did you omit a direct foreign key `id_cse` inside `poste` and `reunion`?
**Answer:**
Because each `poste` and `reunion` references a `mandat` (`id_mandat`), and each `mandat` references exactly one `cse` (`id_cse`). Adding `id_cse` directly to `poste` would introduce the transitive dependency `id_poste -> id_mandat -> id_cse`, violating 3NF/BCNF and creating the risk of linking a position to a committee that contradicts its mandate.

### Q15. What is the exact definition of BCNF, and why say "superkey" instead of "candidate key"?
**Answer:**
A relation is in Boyce-Codd Normal Form (BCNF) if, for every non-trivial functional dependency $X \to Y$, the determinant $X$ is a **superkey** (i.e., contains a candidate key, not necessarily minimal). For example, in `Personne`, `{IdPersonne, Nom} -> Prenom` is non-trivial and valid in BCNF because `{IdPersonne, Nom}` is a superkey, even though it is not minimal.

### Q16. Why are 3 relations (`Mandat`, `Qualification`, `Reunion`) not strictly BCNF, and why is `TourVote` in 3NF?
**Answer:**
`Mandat.DateFinMandat` ($+4$ years), `Qualification.DateFin` ($+4$ years), and `Reunion.AnneeSession` are derived temporal attributes determined by another non-key attribute. We kept them intentionally so range queries (`BETWEEN date_debut_mandat AND date_fin_mandat`) stay clean and readable, while locking them strictly with SQL `CHECK` constraints or triggers so update anomalies cannot occur. For `TourVote`, `#IdReunion` is kept as an explicit audit link to the ranking meeting, leaving it in 3NF.

### Q17. How do you model the ternary `Supplee` relationship and guarantee both people sit on the same mandate?
**Answer:**
In the E/R model, `Supplee` links `Personne` twice (roles *Titular* and *Substitute*) to `Mandat`. In SQL, `supplee` has primary key `(id_mandat, id_titulaire)`, unique constraint `(id_mandat, id_suppleant)`, and two **composite foreign keys** referencing `siege(id_mandat, id_personne)`. A trigger also verifies that the titular and substitute belong to the same college (`PR_DR` or `MC_CR`).

### Q18. Why use PL/pgSQL triggers when you already have `CHECK` constraints and foreign keys?
**Answer:**
In PostgreSQL, a `CHECK` constraint can only inspect columns of the single current row. Cross-table or aggregate rules—such as 12/12 parity across 24 titulars in `siege`, the restricted 12-member `PR` panel in `rapport` and `obtient_voix`, 4-year CNU qualification validity in `candidature`, strict chronology across three meetings, and 12-year delete protection across 8 tables—require querying other rows or tables, which is what PL/pgSQL triggers enforce.

### Q19. How do you distinguish the 24-member ordinary CSE from the 12-member restricted `PR` panel?
**Answer:**
We do not duplicate the committee structure. Every mandate always has 24 titulars (12 `PR_DR` and 12 `MC_CR`). When `poste.type_poste = 'PR'`, `trg_verif_rapport` rejects any reviewer not in college `PR_DR`, and `trg_verif_obtient_voix` caps total votes per voting round at 12 instead of 24.

### Q20. How is double negative preselection handled without causing automatic admission?
**Answer:**
`trg_maj_elimination_preselection` fires after insert/update on `rapport`. Only when `COUNT(DISTINCT id_rapporteur) = 2` AND `COUNT(*) FILTER (WHERE est_avis_negatif) = 2` does it set `admis_audition = FALSE`. When there are favorable reviews, `admis_audition` stays `NULL` until the committee explicitly records its decision—verified by test `T-DB16`.

### Q21. How do you guarantee that a candidate cannot read another candidate's reports or spoof the president's account?
**Answer:**
All privileges on base tables are revoked from `PUBLIC`. The admin-only table `compte_utilisateur` maps each PostgreSQL login (`LOGIN NOSUPERUSER`) to its `id_personne`. Sensitive views (`v_mes_rapports_candidat`, `v_mes_rapports_membre_cse`, `v_mes_votes_president`) are created `WITH (security_barrier = true)` and filter on `session_user`. Because a non-superuser cannot change `session_user` via `SET ROLE` or `SET SESSION AUTHORIZATION`, spoofing fails—verified across 5 separate `psql -U` connections in `T-DB19` through `T-DB21`.

### Q22. Why did you use `INTERSECT` in Queries `b)` and `e)`? Could you write them differently?
**Answer:**
`INTERSECT` maps directly to set intersection in relational algebra, making "Nancy AND Paris" or "Grenoble AND Nancy" immediately readable and duplicate-free. We could also write them with `EXISTS` or `GROUP BY ... HAVING COUNT(DISTINCT u.ville) = 2`, which produces the exact same result.

### Q23. Why do your queries use `CURRENT_DATE` instead of hard-coded years?
**Answer:**
Using `CURRENT_DATE` (in Queries `d)`, `e)`, and `g)`) ensures the queries remain valid automatically over time: active mandates are resolved dynamically via `CURRENT_DATE BETWEEN date_debut_mandat AND date_fin_mandat`, and the 5-year window in Query `g)` computes `EXTRACT(YEAR FROM CURRENT_DATE)::INT - 4` to the current year (2022–2026 in 2026).

---

## Methodology, Scope & Transparency

### Q24. Are the data in Part II real or fictitious?
**Answer:**
Part I uses real public data from La Poste (`39,192` rows). Part II uses a **fictitious test dataset** (59 fictitious people, 5 complete 24-titular mandates across Nancy, Grenoble, and Paris from 2018 to 2026) designed specifically to exercise every business rule, SQL query, and confidentiality test without touching real personal data.

### Q25. What was your personal contribution, and what role did AI assistance play?
**Answer:**
I carried out this project individually: I led the requirements analysis, validated every modeling and architectural choice, read and mastered the Python code and SQL scripts, and locally ran all unit tests, benchmarks, and PostgreSQL validation suites. An AI assistant was used as a support tool to help organize deliverables, assist with LaTeX drafting, English translation, and proofreading, support test-script refinement, and automate PDF contact-sheet inspection. Every result presented today was locally executed and verified.
