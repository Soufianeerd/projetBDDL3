# Short English Answers — Quick Memorization Sheet (Top 25 Questions)

2-to-3 sentence punchy answers designed to be memorized easily and delivered calmly during Q&A.

---

## Part I — B-tree (Q1–Q12)

1. **Why INSEE code instead of postal code?**
   > It is much more selective: 35,007 distinct INSEE keys versus 6,328 postal codes, while still testing real duplicate keys on 2,298 municipalities like Nancy and Metz.

2. **What are the min and max keys per page at order $n = 2$?**
   > Every page holds at most $2n = 4$ keys and $5$ children. Every non-root page holds at least $n = 2$ keys, and a non-empty root holds at least $1$ key.

3. **How do you store duplicate keys?**
   > Each key `page.cles[i]` maps to a list of records in `page.valeurs[i]`. Duplicate insertions simply append to that list without duplicating the key or splitting the page.

4. **Why split `enfants` at `milieu + 1` while `cles` splits at `milieu`?**
   > The median key at index `milieu` moves up to the parent, leaving `n` keys on each side. An internal node with `n` keys needs `n + 1` children, so the left page keeps `[:milieu + 1]` and the right gets `[milieu + 1:]`.

5. **Why insert the right page at `i + 1` in `_inserer_recursif`?**
   > Because `enfants[i]` keeps the smaller half (`< cle_med`), and the new right page holds keys strictly greater than `cle_med`, so it belongs right after `cle_med` at `i + 1`.

6. **When does tree height increase?**
   > Only when a split propagates all the way to the root and `inserer` allocates a new root above both halves. That adds one level to every leaf at once, keeping the tree balanced.

7. **How is the `[7, 9]` height bound computed for 35,007 keys ($n = 2$)?**
   > Minimum height is $\lceil \log_5(35,008) \rceil = 7$ (full pages), and maximum height is $1 + \lfloor \log_3(17,504) \rfloor = 9$ (minimum occupancy). Our measured height is 9.

8. **Why is the measured fill factor 50.01% instead of ~69%?**
   > La Poste's CSV is already sorted by ascending INSEE code, so every split hits the rightmost leaf and leaves the left half at minimum occupancy (50%). The ~69% figure is a theoretical result for random insertion order.

9. **Why is search slower at $n = 32$ than at $n = 4$?**
   > Higher orders reduce tree height (9 to 3) and pages (17,500 to 1,093), which theoretically cuts disk I/O. In Python RAM, however, our linear intra-page loop scans up to 64 keys per page, making $n = 32$ slower (`4.10 µs` vs `2.28 µs`).

10. **Would `bisect` fix the slowdown at $n = 32$?**
    > It is a strong hypothesis because it reduces intra-page search from $O(n)$ to $O(\log n)$, but it needs experimental benchmarking to weigh function-call overhead against small Python lists.

11. **Difference between B-tree and B+-tree?**
    > In our B-tree, records live in both internal and leaf pages. In a B+-tree, all records live in linked leaf pages, which increases internal fanout and speeds up range queries.

12. **How would deletion work?**
    > Replace an internal key with its in-order predecessor or successor from a leaf, then remove from the leaf. On underflow ($< n$ keys), borrow from a rich sibling via the parent (redistribution), or merge two siblings with their parent separator.

---

## Part II — Modeling, Normalization & PostgreSQL (Q13–Q25)

13. **Why separate `HistoriqueGrade` from `Personne`?**
    > Over 12 years, an `MC` can be promoted to `PR`. Keeping rank inside `Personne` would overwrite past ranks and break historical queries like `fn_corps_a_date`.

14. **Why no `id_cse` column inside `poste`?**
    > Because `id_poste -> id_mandat -> id_cse` would create a transitive dependency violating 3NF/BCNF and risking contradictory committee references.

15. **Exact definition of BCNF?**
    > Every determinant $X$ of a non-trivial functional dependency $X \to Y$ must be a **superkey** (i.e., contain a candidate key).

16. **Why are 18 relations in BCNF, 3 with derived attributes, and 1 in 3NF?**
    > Eighteen strictly satisfy BCNF; `Mandat`, `Qualification`, and `Reunion` keep a derived temporal attribute locked by SQL `CHECK`/triggers for clean range queries; `TourVote` keeps `#IdReunion` for direct meeting auditability (3NF).

17. **Why do you need triggers in addition to `CHECK` constraints?**
    > `CHECK` constraints only inspect one row at a time. Triggers enforce cross-table and aggregate rules: 12/12 parity, restricted `PR` panel, 4-year qualification validity, meeting chronology, and 12-year delete protection.

18. **How is the restricted 12-member `PR` panel enforced?**
    > It reuses the same 24-titular mandate: when `type_poste = 'PR'`, triggers restrict reviewers to college `PR_DR` and cap total votes per round at 12 instead of 24.

19. **How does preselection handle two negative reviews vs.\ two positive reviews?**
    > Two negative reviews trigger automatic elimination (`admis_audition = FALSE`). Positive reviews leave `admis_audition = NULL` so the committee always makes the admission decision explicitly.

20. **How does cascade appointment work after rank 1 refuses?**
    > A trigger verifies that rank $k$ can only accept if all candidates ranked $1 \dots k-1$ have refused (`decision_candidat = 'Refuse'`), as demonstrated on `NCY-2022-PR-01`.

21. **How is confidentiality enforced against spoofing?**
    > Base tables revoke all `PUBLIC` rights, `compte_utilisateur` is admin-only, and `SECURITY BARRIER` views filter on `session_user`, which non-superusers cannot change via `SET ROLE` or `SET SESSION AUTHORIZATION`.

22. **How did you test confidentiality?**
    > In `run_all_pg14.sh`, tests `T-DB19` to `T-DB21` open five separate authenticated `psql -U` sessions (two candidates, one CSE member, two CSE presidents) and verify both isolation and spoofing rejection.

23. **Why use `INTERSECT` in Queries `b)` and `e)`?**
    > It directly expresses set intersection ("Nancy AND Paris" / "Grenoble AND Nancy") cleanly without duplicates; `EXISTS` or `GROUP BY ... HAVING` would give the same result.

24. **Are the data real or fictitious?**
    > Part I uses 39,192 real public postal-code records from La Poste. Part II uses a consistent fictitious test dataset of 59 people and 5 complete mandates (2018–2026).

25. **Personal contribution and AI assistance?**
    > I did the entire project individually—requirements analysis, design validation, code/SQL review, and all local executions. An AI assistant supported drafting, English translation, test-script structuring, and visual PDF checks, and I verified every deliverable locally.
