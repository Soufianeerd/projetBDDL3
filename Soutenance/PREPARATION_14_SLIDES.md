# Préparation individuelle des 14 diapositives (Structure uniforme FR / EN)

> **Usage :** chaque diapositive (`1 / 14` à `14 / 14`) de `Soutenance/presentation.pdf` est préparée selon la **même structure en 8 points** :
> 1. **Références exactes du cours** · 2. **Définitions à mémoriser** · 3. **Explication en français** · 4. **Application au projet** · 5. **Justification des choix** · 6. **Erreurs courantes à éviter** · 7. **Explication orale en anglais (complète + version courte)** · 8. **Questions possibles du jury & réponses accessibles en anglais**.

---

## Slide 1 — Title Page (0:00 – 0:45)
1. **Références cours :** Énoncé du projet L3 MIAGE 2026–2027 (Pr K. Smaïli & A. Laggoun) — 2 parties complémentaires, soutenance 18 min avec démos.
2. **Définitions à mémoriser :** *SGBD* (Système de Gestion de Bases de Données) — combine couche physique (indexation) et couche logique/conceptuelle (modélisation relationnelle + contraintes).
3. **Explication FR :** Ouverture sobre et structurée présentant votre identité, le titre exact des deux parties (B-arbre sur données NBA + base CSE sous PostgreSQL 14) et la durée (18 minutes incluant 2 démos terminal).
4. **Application au projet :** Annonce le fil conducteur : accès physique rapide (Partie I) + intégrité sémantique stricte (Partie II).
5. **Justification :** Accroche claire qui montre immédiatement au jury que les deux parties forment un tout cohérent d'ingénierie BDD.
6. **Erreurs courantes :** Lire la diapo mot pour mot ; oublier d'annoncer les deux démos live ; dépasser 45 secondes.
7. **Oral EN :**
   - *Complet :* "Good morning everyone. I am Soufiane EL RHADI, third-year MIAGE student at IDMC. Today I will present my Database Project in two complementary parts: NBA player performance analysis with a pure Python B-tree index, and a university recruitment database (CSE) in PostgreSQL 14. This 18-minute defense includes two short terminal demos."
   - *Court (mémo) :* "I am Soufiane EL RHADI, L3 MIAGE. Two parts today: NBA B-tree indexing in Python, and the CSE recruitment database in PostgreSQL 14. Eighteen minutes with two live demos."
8. **Questions jury & réponses EN :**
   - *Q: How did you split your work between personal coding and AI tools?*
   - *A:* "I led the requirements analysis, validated every conceptual, relational, and algorithmic choice, reviewed all Python and SQL code, and executed every test and benchmark locally. I used AI as an editorial and productivity assistant for structuring docs, LaTeX formatting, and proofreading—with zero fabricated outputs."

---

## Slide 2 — Project Objectives (0:45 – 1:45)
1. **Références cours :** `Cours1-39.pdf` (index hiérarchisé, slide 16), `Cours67-84.pdf` (E/A), `Cours124-142.pdf` (relationnel).
2. **Définitions à mémoriser :** *Indexation physique* (accès rapide sur grand volume) vs *intégrité sémantique* (règles métier garanties par le schéma et le SGBD).
3. **Explication FR :** Pose la problématique de la Partie I (*comment un B-arbre accélère l'accès aux box scores NBA historiques ?*) et résume les livrables vérifiés des deux parties.
4. **Application au projet :** 136 189 matchs NBA (`CC0`), 3 stratégies de clés A/B/C, 10 tests Python ; 20 règles CSE, 16 entités, 22 relations métier (23 tables SQL), 21 tests PostgreSQL.
5. **Justification :** Montrer dès la minute 1 que chaque objectif est appuyé par des preuves locales exécutées.
6. **Erreurs courantes :** Confondre les 22 relations métier avec les 23 tables physiques (`compte_utilisateur`).
7. **Oral EN :**
   - *Complet :* "A DBMS combines two pillars: physical indexing for speed and relational modeling for data integrity. In Part I, I ask how B-tree indexing improves access to 136,189 authentic NBA box scores across three key strategies in pure Python. In Part II, I model 20 university recruitment rules into 16 E/R entities, 22 business relations, and 23 PostgreSQL 14 tables with triggers and account-level privacy."
   - *Court (mémo) :* "Part I tests B-tree speed on 136,189 NBA rows with 3 key strategies. Part II enforces 20 CSE rules in PostgreSQL across 16 entities and 23 tables."
8. **Questions jury & réponses EN :**
   - *Q: Why build the B-tree in pure Python without external libraries?*
   - *A:* "To master every low-level step—page capacity, sorted insertion, median promotion, and invariant verification—without hiding the algorithm behind a black-box library."

---

## Slide 3 — NBA Dataset (1:45 – 3:00)
1. **Références cours :** Énoncé Partie I ($\ge 10\,000$ enregistrements publics réels).
2. **Définitions à mémoriser :** *Doublon technique* (même événement enregistré deux fois par erreur) vs *répétition légitime de clé* (même joueur sur plusieurs matchs distincts) ; *DNP* (*Did Not Play*, `minutes <= 0`).
3. **Explication FR :** Détaille la provenance Kaggle (`CC0`), l'extraction bornée 55 Mio (`250 398` lignes brutes), le nettoyage reproductible (`prepare_nba_data.py`), les 136 189 lignes propres et les 3 profils de clés A/B/C.
4. **Application au projet :** $-11\,980$ matchs amicaux/All-Star, $-33\,341$ lignes DNP, `0` doublon technique sur `(player_id, game_id)`, normalisation `LA Clippers → Los Angeles Clippers` (= 30 franchises exactes).
5. **Justification :** Retirer les DNP évite de fausser les moyennes PPG/RPG/APG (~20 % de biais) ; 3 stratégies sur un même jeu de données permettent une vraie étude comparative d'indexation.
6. **Erreurs courantes :** Dire qu'il y a des « doublons » dans le CSV au lieu de distinguer 0 doublon technique vs répétition légitime de `player_id`.
7. **Oral EN :**
   - *Complet :* "I extracted a bounded 55-megabyte slice from Eoin Moore's CC0 Kaggle NBA dataset and cleaned five complete seasons from 2020-2021 to 2024-2025. Removing 11,980 exhibition games and 33,341 zero-minute DNP rows left 136,189 authentic box scores, 6,454 games, 990 players, and 30 normalized franchises, with zero technical duplicates on `(player_id, game_id)`. This lets us compare three keys on the exact same data: `player_id` (990 keys), `(player_id, season)` (2,823 keys), and `(player_id, game_id)` (136,189 unique keys)."
   - *Court (mémo) :* "Five NBA seasons, 2020–2025: 136,189 clean played rows, 0 technical duplicates, 33,341 DNPs removed. Three keys compared: A (990), B (2,823), C (136,189 unique)."
8. **Questions jury & réponses EN :**
   - *Q: Why remove DNP rows instead of filtering them during queries?*
   - *A:* "Because an inactive bench entry is not a played game—keeping 33,341 zero-minute rows would distort every per-game average by roughly 20% and pollute the index."

---

## Slide 4 — B-tree Structure and Properties (3:00 – 4:15)
1. **Références cours :** `Cours1-39.pdf` slides 16–17 (définition Bayer & McCreight, $2n$ clés, $2n+1$ sous-arbres, ordre, séparation), slide 31 (minimum $n$ clés hors racine), slide 39 (`struct Page`).
2. **Définitions à mémoriser :** *B-arbre d'ordre $n$* (convention Smaïli) : $\le 2n$ clés, $\le 2n+1$ enfants, $\ge n$ clés hors racine ($\ge 1$ racine non vide), clés triées, séparation `enfants[i] < cles[i] < enfants[i+1]`, feuilles toutes à même profondeur.
3. **Explication FR :** Rappelle les 5 invariants, la structure d'une `Page` en Python (`cles`, `valeurs`, `enfants`, `est_feuille`) et la vérification empirique des bornes de hauteur pour A ($h=5$), B ($h=6$), C ($h=10$).
4. **Application au projet :** `btree.py` est agnostique au domaine : compare indifféremment entiers (`2544`), chaînes (`'O'`) et tuples composites (`(1641705, '2024-2025')`).
5. **Justification :** Garantir $O(\log_n K)$ dans le pire cas sans jamais dégénérer comme un ABR sur données triées.
6. **Erreurs courantes :** Confondre la convention du cours ($n=2 \Rightarrow$ max $2n=4$ clés) avec la convention Knuth ($m=5$). Toujours préciser « ordre $n=2$ au sens du cours : max $2n=4$ clés ».
7. **Oral EN :**
   - *Complet :* "Following Bayer and McCreight's order-$n$ convention with $n=2$, every page holds at most $2n=4$ keys and $2n+1=5$ children, at least $n=2$ keys outside the root, strictly sorted keys, strict subtree separation, and uniform leaf depth. On the bottom left, all three measured heights—5, 6, and 10—fall squarely inside their exact theoretical bounds. Because `btree.py` uses Python's generic comparison operators, it handles integers, strings, and composite tuples identically."
   - *Court (mémo) :* "Order $n=2$: max 4 keys, min 2 outside root, sorted, balanced leaves. Measured heights 5, 6, and 10 match exact theory. Generic Python engine handles ints, strings, and tuples."
8. **Questions jury & réponses EN :**
   - *Q: What is the exact height formula for an order-$n$ B-tree with $K$ distinct keys?*
   - *A:* "Upper bound: $h \le 1 + \lfloor \log_{n+1}((K+1)/2) \rfloor$, obtained when every non-root page sits at minimum fill $n$. Lower bound: $h \ge \lceil \log_{2n+1}(K+1) \rceil$, obtained when all pages are completely full."

---

## Slide 5 — Search and Indexing Strategies (4:15 – 5:30)
1. **Références cours :** `Cours1-39.pdf` slides 17–18 (descente dans un B-arbre).
2. **Définitions à mémoriser :** *Descente itérative* ($O(1)$ mémoire pile), *taux de remplissage* (occupation moyenne des pages), *borne de Yao* ($\approx 69\%$ en arrivée aléatoire vs $\approx 50\%$ en arrivée monotone).
3. **Explication FR :** Présente le code exact de `rechercher()`, le stockage sans perte des multi-enregistrements dans `page.valeurs[i]`, et le contraste d'occupation entre A/B (`67,6 %`) et C (`52,5 %`).
4. **Application au projet :** LeBron (333 matchs), Curry (374), Wembanyama (117) stockés sous une clé unique sans doublonner la clé dans la page.
5. **Justification :** Préserve la séparation stricte `gauche < cle < droite` tout en évitant des divisions inutiles lors de clés répétées.
6. **Erreurs courantes :** Dire que `rechercher()` est récursive (elle est itérative `while True` !) ; oublier pourquoi Stratégie C tombe à 52,5 %.
7. **Oral EN :**
   - *Complet :* "Our `rechercher()` method descends iteratively in $O(1)$ extra memory. When a key matches, it returns `page.valeurs[i]`—a list holding all box scores for that key, so repeated keys like Curry's 374 games never create duplicate keys or extra splits. Notice the occupancy table: Strategies A and B reach 67.6% fill—matching Yao's theoretical 69% random-order bound—because player IDs arrive in pseudo-random order, whereas Strategy C drops to 52.5% because `game_id` increases monotonically within each player's range."
   - *Court (mémo) :* "Iterative search in $O(1)$ space. Repeated keys append to `page.valeurs[i]` without splitting. A and B reach 67.6% fill (random order); C drops to 52.5% (monotonic `game_id`)."
8. **Questions jury & réponses EN :**
   - *Q: Why not use `bisect` inside `rechercher()`?*
   - *A:* "At $n=2$ (at most 4 keys), a simple `while` loop is faster in Python than a function call to `bisect_left`. For larger orders like $n \ge 16$, using `bisect` is an interesting optimization hypothesis that should be benchmarked separately."

---

## Slide 6 — Insertion and Page Splitting (5:30 – 6:45)
1. **Références cours :** `Cours1-39.pdf` slides 19–24 (insertion, débordement à $2n+1$, promotion de la médiane, trace `O, S, W`, division de la racine).
2. **Définitions à mémoriser :** *Division après débordement* ($2n+1$ clés $\to$ $n$ gauche + médiane promue + $n$ droite), *promotion en cascade*, *division de la racine* (seule opération qui augmente la hauteur $h$).
3. **Explication FR :** Montre les 3 méthodes (`inserer`, `_inserer_recursif`, `_diviser_page`) et le schéma exact `O, S, W` du cours (`milieu = self.ordre`, partage des $2n+2$ enfants en `[:milieu+1]` et `[milieu+1:]`).
4. **Application au projet :** Trace exacte vérifiée par `test_btree_etape1.py` (racine `['R']`, niveau 1 `['G','M'] | ['U','X']`, 6 feuilles, $h=3$, 9 pages).
5. **Justification :** Diviser *après* débordement suit fidèlement le cours et garde la logique de `_diviser_page` courte, symétrique et vérifiable.
6. **Erreurs courantes :** Oublier de découper `page.enfants` sur les nœuds internes (2n+2 enfants $\to$ `n+1` gauche et `n+1` droite) ; croire que la hauteur augmente par le bas (elle augmente toujours par la racine !).
7. **Oral EN :**
   - *Complet :* "Insertion descends recursively to the target leaf. If the key exists, we append to `valeurs` and stop. Otherwise, we insert in sorted order; if the page overflows to $2n+1$ keys, `_diviser_page` extracts the median at index `milieu = n`, splits the keys evenly into $n$ left and $n$ right, splits internal children at `milieu + 1`, and promotes the median upward. On the right, our `O, S, W` trace shows a leaf split promoting `R`, then a root split creating a new root `['R']`—the only operation that ever increases height."
   - *Court (mémo) :* "Insert into leaf; on $2n+1$ overflow, extract median at `n`, split keys $n/n$ and children $(n+1)/(n+1)$, promote upward. Root split is the only way height grows."
8. **Questions jury & réponses EN :**
   - *Q: Why is `milieu + 1` used for splitting `enfants` instead of `milieu`?*
   - *A:* "Because an overflowing internal page has $2n+1$ keys and $2n+2$ children. The left page keeps $n$ keys so it needs $n+1$ children (`[:n+1]`), and the right page keeps $n$ keys so it needs the remaining $n+1$ children (`[n+1:]`)."

---

## Slide 7 — NBA Live Demonstration (6:45 – 9:30)
1. **Références cours :** Validation expérimentale + `verifier_proprietes()` (tous les invariants slides 16–24).
2. **Définitions à mémoriser :** *Test par injection de fautes* (prouver que le vérificateur détecte réellement des arbres corrompus), *benchmark équivalent* (même jeu de résultats entre B-arbre et balayage séquentiel).
3. **Explication FR :** Présentation live des commandes `demo.py` et `nba_explorer.py --demo` (et interactif si le jury veut tester un joueur) + rappel des 10/10 tests unitaires.
4. **Application au projet :** LeBron (333 matchs, 26,55 PPG), Curry 2020-21 (32,17 PPG), Wembanyama (21,44 $\to$ 24,26 PPG, 3,83 BPG), accélération live $3\,862\times$ à $7\,512\times$.
5. **Justification :** Démontre que rien n'est simulé : le code tourne en 5 secondes devant le jury.
6. **Erreurs courantes :** Parler trop vite sans montrer le résultat terminal ; oublier de mentionner l'injection de fautes sur `verifier_proprietes()`.
7. **Oral EN :**
   - *Complet :* "Let me run our live Python demo. First, `demo.py` reproduces the `O, S, W` trace with zero invariant errors, then indexes all 136,189 NBA rows across Strategies A, B, and C. Next, `nba_explorer.py --demo` queries LeBron James, Stephen Curry's 2020-21 season, Victor Wembanyama's progression, and runs a live equivalent benchmark showing 3,800x to 7,500x speedups over sequential scan. All 10 unit tests also pass, including fault injection on `verifier_proprietes()`."
   - *Court (mémo) :* "Live terminal demo: `demo.py` (`O, S, W` + 136,189 rows, 0 errors) and `nba_explorer.py --demo` (LeBron, Curry, Wembanyama + 3,800x–7,500x live speedup). 10/10 unit tests pass."
8. **Questions jury & réponses EN :**
   - *Q: How do you prove your invariant verifier isn't just returning `True`?*
   - *A:* "Test 3 in `test_btree_complet.py` deliberately injects overflow, underflow, unsorted keys, and leaf-depth skew into valid trees and asserts that `verifier_proprietes()` catches every single fault."

---

## Slide 8 — Statistical Analysis and Performance Benchmarks (9:30 – 11:00)
1. **Références cours :** Complexité $O(\log_n K)$ vs $O(N)$ ; compromis RAM vs disque (accès page, `Cours1-39.pdf` slides 15–16).
2. **Définitions à mémoriser :** *Pourcentage global au tir* ($\sum \text{réussis} / \sum \text{tentés}$, jamais la moyenne des pourcentages par match) ; *séparation accès vs agrégation*.
3. **Explication FR :** Commente les deux graphiques vectoriels : comparaison équitable LeBron / Curry / Wembanyama sur la fenêtre commune 2023–2025, et benchmarks (jusqu'à `14 394×` en A, optimum RAM à $n=4$ en C, `0,47 µs` recherche vs `2 905 µs` agrégation pour Curry).
4. **Application au projet :** Explique pourquoi $n=4$ bat $n=32$ en RAM Python (scan linéaire $O(n)$) alors que $n=32$ réduit les pages de $17\times$ ($h : 10 \to 4$), ce qui domine sur disque.
5. **Justification :** Analyse critique honnête qui évite d'interpréter un benchmark RAM comme un benchmark disque.
6. **Erreurs courantes :** Dire que $n=32$ est « mauvais » (non : il est optimal pour les E/S disque, simplement pénalisé en RAM par la boucle linéaire).
7. **Oral EN :**
   - *Complet :* "On the left, using Strategy B on the fair shared 2023–2025 window with true total-based shooting percentages, Curry leads perimeter shooting (40.3% 3P), LeBron leads field-goal accuracy (52.4%) and assists (8.16), and Wembanyama dominates rebounds (10.78) and blocks (3.68). On the right, Strategy A hits 1.58 microseconds at $n=8$—14,394 times faster than sequential scan. On Strategy C, $n=4$ is optimal in RAM (5.22 us) because intra-page scanning is linear, while $n=32$ cuts pages 17-fold, which would win on disk I/O. Finally, retrieving Curry's 374 games takes 0.47 microseconds versus 2.9 milliseconds to aggregate them, proving the index removes the access bottleneck."
   - *Court (mémo) :* "Shared 2023–2025 window: Curry leads 3P, LeBron FG% and assists, Wembanyama blocks. Benchmarks: up to 14,394x speedup; $n=4$ wins in RAM, $n=32$ cuts pages 17x for disk; 0.47 us lookup vs 2.9 ms aggregation."
8. **Questions jury & réponses EN :**
   - *Q: Why compare LeBron, Curry, and Wembanyama on 2023–2025 instead of all 5 seasons?*
   - *A:* "Because Wembanyama entered the NBA in 2023–2024; comparing his 2 seasons against 5 seasons for LeBron and Curry would mix different eras and sample sizes."

---

## Slide 9 — University Recruitment System (11:00 – 12:00)
1. **Références cours :** Énoncé Partie II (p. 1–4 : 6 acteurs, 20 règles de gestion `RG-01`..`RG-20`).
2. **Définitions à mémoriser :** *CSE* (Commission de Spécialistes d'Établissement), *formation restreinte PR* (12 `PR`/`DR`), *affectation en cascade* (refus du rang 1 $\to$ rang 2), *conservation 12 ans*.
3. **Explication FR :** Présente le domaine métier CSE, l'identité unique avec historisation des grades sur 12 ans, les 3 catégories (`ATER`, `MC`, `PR`), la parité 12/12, le bureau 3 membres, les 3 réunions chronologiques et la confidentialité.
4. **Application au projet :** Distingue explicitement les exigences de l'énoncé des hypothèses ATER (dispensé CNU, doctorat obtenu ou en cours avec soutenance $\le 18$ mois).
5. **Justification :** Montre que toute l'analyse métier est maîtrisée avant même d'ouvrir le schéma E/A.
6. **Erreurs courantes :** Dire que la formation restreinte PR est une deuxième CSE (non : c'est le sous-ensemble `PR_DR` du même mandat !) ; oublier que 2 avis favorables n'admettent PAS automatiquement à l'audition.
7. **Oral EN :**
   - *Complet :* "Moving to Part II: the university recruitment database for French CSE committees. Each physical person has one unique identity whose academic rank is tracked over 12 years, allowing multi-role participation. Positions cover ATER, MC, and PR—with PR evaluated by a restricted panel of the 12 PR/DR members. Each 4-year mandate has 24 titulars with 12/12 parity, university and external members, a 3-member board, and substitutes. Every post goes through three chronological meetings—Preselection, Audition, and Ranking—with two negative reviews triggering automatic elimination, cascade offers on refusal, 12-year retention, and strict privacy."
   - *Court (mémo) :* "Part II models French CSE recruitment: single person identity with 12-year rank history, 24-member parity mandates, restricted 12-member PR panel, 3 chronological meetings, double-negative elimination, 12-year archive, and strict privacy."
8. **Questions jury & réponses EN :**
   - *Q: If two reviewers give positive reports, is the candidate automatically invited to the audition?*
   - *A:* "No. Two negative reviews automatically eliminate the candidate (`admis_audition = FALSE`), but otherwise the committee must make an explicit preselection decision—our trigger leaves `admis_audition` as `NULL`."

---

## Slide 10 — Entity-Relationship Model (12:00 – 13:00)
1. **Références cours :** `Cours67-84.pdf` slides 67–84 (rectangles, identifiants soulignés, ovales, attributs d'association, `min,max`, rôles slide 73, ternaire slides 79–80, multiples slides 81–84).
2. **Définitions à mémoriser :** *Entité* vs *association* ; *zéro clé étrangère au niveau conceptuel* ; *association ternaire à rôles* ; *cycle transitif redondant*.
3. **Explication FR :** Guide le jury sur les 16 entités et 26 associations de `schema_ea.pdf` en soulignant les 4 choix majeurs (`HistoriqueGrade`, pas de lien direct `Poste`/`Reunion`–`CSE`, `Siege (24,n)`, ternaire `Supplee` et double lien `RedigePar`/`PresentePar`).
4. **Application au projet :** Strictement conforme à la notation du cours, sans aucune des 9 erreurs du schéma d'un autre groupe.
5. **Justification :** Chaque choix évite une anomalie concrète (perte d'historique, cycle contradictoire, confusion auteur/présentateur, oubli du mandat dans la suppléance).
6. **Erreurs courantes :** Parler de « clés étrangères » sur la Slide 10 (garder les FK pour la Slide 11 !) ; oublier de justifier `24,n` et `2,2`.
7. **Oral EN :**
   - *Complet :* "Our conceptual E/R diagram follows exact course notation: 16 rectangular entities with underlined identifiers and zero foreign keys, and 26 oval relationships with `(min,max)` cardinalities. Four design choices stand out: separating `HistoriqueGrade` from `Personne` to preserve 12-year rank history; removing direct links from `Poste` and `Reunion` to `CSE` to eliminate transitive cycles; modeling `Supplee` as a ternary relationship with explicit `Titular` and `Substitute` roles scoped per mandate; and separating `RedigePar` from `PresentePar` on `Rapport`."
   - *Court (mémo) :* "16 entities, 26 relationships, zero foreign keys. Key choices: separate `HistoriqueGrade`, no direct `Poste`/`Reunion`–`CSE` cycle, ternary `Supplee` with roles, and dual `RedigePar`/`PresentePar` links."
8. **Questions jury & réponses EN :**
   - *Q: Why is `Supplee` ternary instead of a binary reflexive link on `Personne`?*
   - *A:* "Because substitution depends on the specific mandate: a professor can have one substitute in Nancy's 2024 mandate and a different substitute in Grenoble or in the next mandate."

---

## Slide 11 — Relational Model and Normalization (13:00 – 14:15)
1. **Références cours :** `Cours124-142.pdf` slides 129–142 (DF, clé minimale slide 131, transformation en 3 étapes slides 132–137, synonymes slide 135, Armstrong slides 139–142) + définition exacte BCNF.
2. **Définitions à mémoriser :** *Clé minimale* ; *superclé* ; *3 étapes de passage* (tout convertir $\to$ simplifier les clés $\to$ fusionner sur même clé) ; *BCNF* (tout déterminant d'une DF non triviale est une superclé).
3. **Explication FR :** Montre où naissent les clés étrangères (`#`) selon la méthode exacte en 3 étapes du cours, puis présente l'audit mathématique honnête des 22 relations métier (+ 1 table technique `compte_utilisateur`).
4. **Application au projet :** **18 BCNF** ; **2 en 2FN\*** (`Qualification`, `Reunion`) ; **2 en 1FN\*** (`Mandat`, `TourVote` — DF partielles sur clés candidates composites verrouillées par `CHECK`/trigger).
5. **Justification :** Honnêteté mathématique totale (ne pas prétendre « tout est BCNF » quand des colonnes dérivées ou FK d'audit créent des DF partielles/transitives contrôlées).
6. **Erreurs courantes :** Dire que `Mandat` est en 2FN ou `TourVote` en 3FN (non : 1FN\* car DF partielle sur clé candidate composite !) ; oublier les synonymes `IdRapporteur`/`IdPresentateur` et `IdTitulaire`/`IdSuppleant`.
7. **Oral EN :**
   - *Complet :* "Foreign keys appear only here, using the exact three-step course method: first convert all 16 entities and 26 relationships into initial relations, second minimize composite keys via functional dependencies, and third merge same-key relations. For example, `Depose(IdPers, IdCand)` simplifies to key `IdCand` and merges into `Candidature` as `#IdPersonne`, while `EstAuteur` and ternary `Supplee` stay as associative tables. That yields 22 business relations plus `compte_utilisateur`—23 physical tables. Auditing each relation rigorously: 18 satisfy strict BCNF; `Qualification` and `Reunion` are in 2NF* due to derived temporal columns; and `Mandat` and `TourVote` are in 1NF* due to partial FDs on composite candidate keys—all strictly locked by SQL checks and triggers."
   - *Court (mémo) :* "Three-step method: convert all, minimize keys, merge same-key relations → 22 business relations + `compte_utilisateur` = 23 tables. Audit: 18 BCNF, 2 in 2NF*, 2 in 1NF* (`Mandat`, `TourVote`), all SQL-locked."
8. **Questions jury & réponses EN :**
   - *Q: Why not drop `DateFinMandat` from `Mandat` to reach BCNF?*
   - *A:* "We could compute it dynamically to reach strict BCNF, and we explicitly document that. We kept it to make active-mandate `BETWEEN` queries cleaner and faster, while `chk_mandat_4ans` makes update anomalies impossible."

---

## Slide 12 — PostgreSQL Implementation (14:15 – 15:15)
1. **Références cours :** `Cours124-142.pdf` slide 138 (contraintes d'intégrité par dépendances et prédicats) + SQL/PL/pgSQL PostgreSQL 14.
2. **Définitions à mémoriser :** *Index unique partiel* (`WHERE ...`), *déclencheur `BEFORE`/`AFTER`*, *vue `SECURITY BARRIER`*, *`session_user`* (identité de connexion infalsifiable).
3. **Explication FR :** Détaille les 3 couches de protection (`01_creation.sql` / `02_contraintes.sql`) : déclaratif, triggers PL/pgSQL (parité, PR restreint, 3 réunions, conservation 12 ans sur 8 tables), et confidentialité anti-usurpation.
4. **Application au projet :** Extrait réel de `fn_verif_rapport`, `fn_maj_elimination_preselection`, `v_mes_rapports_candidat`, `REVOKE ALL FROM PUBLIC`, 21/21 tests.
5. **Justification :** Un `CHECK` ne voit qu'une seule ligne : les règles inter-tables nécessitent des triggers ; un paramètre de session modifiable serait usurpable : `session_user` + `compte_utilisateur` verrouille réellement l'identité.
6. **Erreurs courantes :** Dire que `current_user` est utilisé (c'est `session_user` !) ; oublier de préciser que `BEFORE DELETE` ne bloque pas les `UPDATE` historiques (limite honnête).
7. **Oral EN :**
   - *Complet :* "PostgreSQL 14 enforces every rule across three layers. First, declarative constraints: composite foreign keys on `supplee`, domain checks, and four partial unique indexes. Second, PL/pgSQL triggers enforcing 12/12 parity, the restricted PR panel, chronological meeting order, double-negative elimination, and 12-year deletion guards on 8 core workflow tables. Third, confidentiality: all public table rights are revoked, and 7 `SECURITY BARRIER` views join the DBA-only `compte_utilisateur` table on `session_user`, blocking `SET ROLE` spoofing."
   - *Court (mémo) :* "Three PostgreSQL layers: declarative keys and partial indexes, PL/pgSQL triggers including 12-year deletion guards, and `SECURITY BARRIER` views on `session_user` with `REVOKE ALL FROM PUBLIC`."
8. **Questions jury & réponses EN :**
   - *Q: Why join `compte_utilisateur` on `session_user` instead of passing a user ID parameter?*
   - *A:* "A client could forge a session parameter. `session_user` is authenticated by PostgreSQL at connection time and cannot be altered by a `NOSUPERUSER` account—proven in tests `T-DB19` to `T-DB21`."

---

## Slide 13 — SQL Queries and Live Demonstration (15:15 – 17:15)
1. **Références cours :** Énoncé Partie II §6.4 (requêtes `a` à `g`), opérateur ensembliste `INTERSECT`.
2. **Définitions à mémoriser :** *`INTERSECT`* (intersection ensembliste exacte), *fenêtre temporelle dynamique* (`CURRENT_DATE`), *données fictives cohérentes*.
3. **Explication FR :** Lance `zsh Partie-2-Conception/sql/run_all_pg14.sh` en direct (cluster éphémère isolé), commente les 7 requêtes (`a`–`g`) et les 21/21 tests automatisés (18 métier + 3 confidentialité sur 5 connexions `psql -U`).
4. **Application au projet :** 59 personnes, 5 mandats complets 2018–2026 ; 54 lignes de `d)` reproduites en Annexe C ; cascade `NCY-2022-PR-01` en `g)`.
5. **Justification :** Un script isolé reproductible prouve au jury que tout fonctionne de zéro sans résidu caché.
6. **Erreurs courantes :** Confondre les données fictives CSE avec les données NBA réelles (toujours dire « authentic NBA data » en Partie I et « coherent fictitious dataset » en Partie II !).
7. **Oral EN :**
   - *Complet :* "Now I run `run_all_pg14.sh` live in an isolated PostgreSQL 14 cluster. All seven required queries succeed on our coherent fictitious dataset: `a)` and `b)` use `fn_corps_a_date` and `INTERSECT` to find 5 MC applicants in Nancy and 3 in both Nancy and Paris; `c)` returns Georges Dupont's 3 publications in 2018; `d)` and `e)` return all 54 active committee members and 4 shared members; `f)` and `g)` query public rankings without exposing votes, including the cascade offer on `NCY-2022-PR-01`. All 21 automated tests pass, including 3 anti-spoofing tests across 5 logins."
   - *Court (mémo) :* "Live `run_all_pg14.sh` demo: isolated PostgreSQL 14 cluster runs all 7 queries (`a`–`g`) and all 21/21 automated tests, including 5-login anti-spoofing."
8. **Questions jury & réponses EN :**
   - *Q: How does Query `a)` handle someone who was MC in 2018 and became PR in 2025?*
   - *A:* "It calls `fn_corps_a_date(id_personne, date_depot)` on `historique_grade`, checking the candidate's rank at the exact application date rather than today's rank."

---

## Slide 14 — Conclusion and Limitations (17:15 – 18:00)
1. **Références cours :** `Cours1-39.pdf` slides 25–38 (suppression / consolidation B-arbre) + bilan global.
2. **Définitions à mémoriser :** *Redistribution* (emprunt à une sœur $> n$ clés via séparateur parent) et *fusion / consolidation* ($(n-1) + n + 1 = 2n$ clés).
3. **Explication FR :** Clôture synthétique mettant en avant les résultats vérifiés des deux parties et les limites assumées avec maturité d'ingénieur (suppression B-arbre, `bisect`/disque/B$^+$-arbre, `EXPLAIN ANALYZE` + immutabilité `UPDATE` + audit de lecture PostgreSQL).
4. **Application au projet :** Récapitule 10/10 tests Python + 21/21 tests SQL + 7 requêtes + 49 pages EN + 14 slides EN.
5. **Justification :** Connaître ses limites et savoir exactement comment les lever donne une excellente impression finale au jury.
6. **Erreurs courantes :** Prétendre que la suppression est codée (elle est théoriquement maîtrisée et explicitement listée en perspective) ; dire $2n-1$ au lieu de $2n$ pour la fusion.
7. **Oral EN :**
   - *Complet :* "In conclusion, both parts are fully implemented and verified locally: 136,189 authentic NBA box scores indexed across three B-tree strategies with up to 14,394x speedups and 10/10 Python tests; and a 23-table PostgreSQL 14 CSE database passing 21/21 tests and all 7 queries. Clear future extensions include B-tree deletion—merging an underflowing $(n-1)$-key page with an $n$-key sibling and 1 parent separator into $2n$ keys—benchmarking `bisect` and B$^+$-tree disk pagination, and adding `EXPLAIN ANALYZE` load tests, `UPDATE`-immutability rules, and read-audit logs in PostgreSQL. Thank you for your attention; I am ready for your questions."
   - *Court (mémo) :* "Both parts verified locally: 10/10 Python tests on 136,189 NBA rows, and 21/21 PostgreSQL tests on 23 CSE tables. Next steps: B-tree deletion (`(n-1)+n+1=2n`), B$^+$-tree disk tests, and PostgreSQL load/audit extensions. Thank you—any questions?"
8. **Questions jury & réponses EN :**
   - *Q: If you had one extra week, which extension would you prioritize first?*
   - *A:* "In Part I, implementing B-tree deletion with fault-injected tests for redistribution and merging; in Part II, adding `UPDATE`-immutability triggers on archived recruitment records and a confidential read-audit log."
