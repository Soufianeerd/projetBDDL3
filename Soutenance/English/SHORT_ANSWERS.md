# Short Answers Cheat Sheet (Rapid Jury Responses)

| Topic | Crisp 1–2 Sentence Answer |
|---|---|
| **Dataset source & size** | Kaggle *Historical NBA Data & Player Box Scores* (Eoin A. Moore, v571, `CC0` public domain). Bounded 55 MiB slice filtered to 5 complete seasons (`2020-2025`): **136,189 played box scores**, 6,454 games, 990 players, 30 franchises. |
| **Why remove 33,341 DNPs?** | Inactive zero-minute roster rows are not games played; keeping them would deflate PPG/RPG/APG denominators by ~20%. |
| **Technical dup vs. multiplicity** | **0 technical duplicates** on `(player_id, game_id)`; legitimate repetition on `player_id` (up to 457 games for Mikal Bridges) is stored losslessly as a record list in `page.valeurs[i]`. |
| **3 indexing strategies ($n=2$)** | **A (`player_id`)**: 990 keys, $h=5$, 366 pages, 67.6% occ. **B (`player, season`)**: 2,823 keys, $h=6$, 1,044 pages, 67.6% occ. **C (`player, game`)**: 136,189 unique keys, $h=10$, 64,828 pages, 52.5% occ. |
| **Why 67.6% vs. 52.5% fill?** | Strategies A & B receive `player_id` in pseudo-random order (matching Yao's $\approx 69\%$ random-order fill); Strategy C receives monotonically growing `game_id` suffixes per player, causing right-hand splits near 50%. |
| **Why $n = 4$ optimal in RAM?** | Linear `while` scan and `list.insert()` cost $O(n)$ CPU per level in Python, peaking at $n = 4$ (`5.22 us`, `2,728x`). Higher $n$ cuts height ($10 \to 4$) and pages ($17\times$), which dominates on disk I/O. |
| **Lookup vs. aggregation** | Retrieving Curry's 374 games via Strategy A takes **0.47 us** vs. **2,905 us** to aggregate his stats ($6,231\times$ ratio); sequential scan alone takes 22.7 ms. |
| **Global FG% / 3P% formula** | Always $\sum \text{made} / \sum \text{attempted}$ (never mean of per-game percentages). |
| **Fair star comparison** | Wembanyama played only `2023-2025` (117 GP), so we compare LeBron, Curry, and Wembanyama on the exact same 2-season window via Strategy B. |
| **Theoretical B-tree merge** | Underflow occurs at $n - 1$ keys; merging combines the $(n - 1)$-key page, an $n$-key sibling, and 1 parent separator into $(n - 1) + n + 1 = 2n$ keys. |
| **CSE normalization audit** | Out of 22 business relations: **18 strictly BCNF**, **2 in 2NF\*** (`Qualification`, `Reunion`: transitive derived dates locked by SQL), **2 in 1NF\*** (`Mandat`, `TourVote`: partial FDs on composite candidate keys, locked by `chk_mandat_4ans` and `trg_verif_tour_vote`). |
| **ATER assumptions** | Exempt from CNU qualification; requires awarded PhD or ongoing PhD with planned defense within 18 months of filing; doctoral CNU section not restricted to post's section. |
| **12-year retention scope** | `BEFORE DELETE` triggers on 8 core workflow tables (`v_annee > CURRENT_YEAR - 12`), plus `ON DELETE RESTRICT` FKs on ancillary tables; `UPDATE` immutability noted as future extension. |
| **Anti-spoofing security** | `REVOKE ALL FROM PUBLIC` on all 23 base tables; 7 `SECURITY BARRIER` views join DBA-only `compte_utilisateur` on `session_user`, blocking `SET ROLE` and `SET SESSION AUTHORIZATION`. |
