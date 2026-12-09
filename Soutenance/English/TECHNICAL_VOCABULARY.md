# Technical Vocabulary — English / French Bilingual Glossary

| English Term | French Equivalent | Project Context |
|---|---|---|
| Box score | Feuille de match (statistiques individuelles) | 136,189 authentic NBA player-game records (2020–2025) |
| DNP (Did Not Play) | Match non joué (0 minute) | 33,341 inactive rows excluded during data cleaning |
| Technical duplicate | Doublon technique | 0 erroneous duplicate `(player_id, game_id)` pairs verified |
| Key multiplicity / repetition | Multiplicité / répétition légitime de clé | One `player_id` mapping to up to 457 played games |
| Composite key (tuple key) | Clé composite (tuple Python) | `(player_id, season)` (Strategy B) and `(player_id, game_id)` (Strategy C) |
| Page occupancy / fill factor | Taux de remplissage des pages | 67.6% on Strategies A/B (pseudo-random) vs. 52.5% on Strategy C (monotonic suffix) |
| Overflow split & median promotion | Division après débordement et promotion de la médiane | `_diviser_page` splits $2n+1$ keys into $n$ left, 1 median, $n$ right |
| Underflow consolidation / merging | Consolidation / fusion après sous-remplissage | Merging $(n-1)$-key page + $n$-key sibling + 1 separator $= 2n$ keys |
| Equivalent sequential scan | Recherche séquentielle équivalente | Baseline returning the exact same record list as B-tree lookup |
| Global shooting percentage | Pourcentage global aux tirs | $\sum \text{made} / \sum \text{attempted}$ (never mean of per-game %) |
| Fault-injection test | Test par injection de fautes | Verifying `verifier_proprietes()` catches overflow, underflow, unsorted keys, leaf skew |
| Candidate key / Superkey | Clé candidate / Superclé | Minimal unique determinant vs. any superset of a candidate key |
| Partial functional dependency | Dépendance fonctionnelle partielle | `DateDebutMandat -> DateFinMandat` in `Mandat`; `IdPoste -> IdReunion` in `TourVote` |
| Transitive functional dependency | Dépendance fonctionnelle transitive | `DateDebut -> DateFin` in `Qualification`; `DateReunion -> AnneeSession` in `Reunion` |
| Boyce-Codd Normal Form (BCNF) | Forme normale de Boyce-Codd | Every determinant of a non-trivial FD is a superkey (18/22 CSE relations) |
| Partial unique index | Index d'unicité partiel | `CREATE UNIQUE INDEX ... WHERE ...` (4 indexes in `02_contraintes.sql`) |
| Security-barrier view | Vue `SECURITY BARRIER` | Blocks predicate-pushdown leaks; filtered on `session_user` |
| Cascade appointment | Affectation en cascade | Offer moves to rank 2, 3, ... only after higher-ranked candidates refuse |
