# Guide Pédagogique et Préparation à la Soutenance (L3 MIAGE)

Ce document regroupe les notions du cours mobilisées, les traces pas à pas, les justifications de conception, les questions/réponses attendues en soutenance (en **anglais simple** pour la Partie I, en **français** pour la Partie II) et des exercices de vérification.

---

## PARTIE I — B-ARBRE (Soutenance en anglais)

### 1. Notions du cours (`Cours1-39.pdf`, slides 15–39)
- **Pourquoi un B-arbre ?** (slides 13–16) : recherche linéaire $O(N)$ vs recherche dichotomique $O(\log_2 N)$ ; pour de grands volumes sur disque/index, un index hiérarchisé équilibré (Bayer & McCreight) empêche la dégénérescence et garantit $O(\log_{n+1} K)$.
- **Convention du cours (ordre $n$, ici $n = 2$)** :
  - Au plus $2n = 4$ clés et $2n + 1 = 5$ enfants par page (slide 16).
  - Au moins $n = 2$ clés par page hors racine ; au moins $1$ clé dans la racine non vide (slide 31).
  - Clés triées dans chaque page ; pour `cles[i]`, `enfants[i] < cles[i] < enfants[i + 1]` (slide 17).
  - Toutes les feuilles au même niveau.
  - **Division après débordement** ($2n + 1 = 5$ clés) : la médiane d'indice `milieu = n = 2` remonte au père ; `[:2]` reste à gauche, `[3:]` va à droite (slides 20–24).
- **Parallèle exact avec la slide 39 (C++)** :
  - `enfants[0]` $\equiv$ `pt0` ; `(cles[i], enfants[i + 1])` $\equiv$ `tab_cellules[i] = {cle, pt}`.
  - Ajout projet (D-01, D-03) : `valeurs[i]` stocke la liste des enregistrements associés à `cles[i]` (gère les 2 298 codes INSEE multi-lignes du CSV sans casser l'ordre strict).

### 2. Accompagnement ciblé des 4 méthodes du noyau (`Partie-1-B-Arbre/btree.py`)

#### Méthode 1 : `rechercher(self, cle)` (lignes 60–68)
- **Variables** : `page = self.racine`, `i = 0`.
- **Trace concrète** sur l'arbre de la slide 19 (`racine = ["G","M","U"]`, `enfants[2] = ["N","O","R","T"]`) :
  - Chercher `"O"` : dans la racine, `"O" > "G"` (`i=1`), `"O" > "M"` (`i=2`), `"O" < "U"` (stop). Pas égal à `"U"` et pas feuille → `page = page.enfants[2]`. Dans `["N","O","R","T"]`, `"O" > "N"` (`i=1`), `"O" == "O"` → retourne `page.valeurs[1]`.
  - Chercher `"P"` : même descente → dans `["N","O","R","T"]`, `i=2` (`"P" < "R"`), pas égal, `page.est_feuille == True` → retourne `None`.

#### Méthode 2 : `_diviser_page(self, page)` (lignes 112–125)
- **Précondition** : `len(page.cles) == 2 * self.ordre + 1` (soit 5 clés pour $n=2$).
- **Variables** : `milieu = self.ordre` (`2`), `cle_mediane = page.cles[milieu]`, `val_mediane = page.valeurs[milieu]`, `page_droite = Page(est_feuille=page.est_feuille)`.
- **Point piège à maîtriser** :
  - Clés/valeurs : gauche `[:milieu]` (2 clés : indices `0, 1`), médiane `[milieu]` (indice `2`, **ne reste ni à gauche ni à droite**), droite `[milieu + 1:]` (2 clés : indices `3, 4`).
  - Enfants (si `not page.est_feuille`, 6 enfants `0..5`) : gauche `[:milieu + 1]` (3 enfants `0, 1, 2`), droite `[milieu + 1:]` (3 enfants `3, 4, 5`). Raison : $n$ clés nécessitent exactement $n + 1$ pointeurs enfants !

#### Méthode 3 : `_inserer_recursif(self, page, cle, enregistrement)` (lignes 84–110)
- **Cas 1 (clé déjà présente)** : `i < len(page.cles) and page.cles[i] == cle` → `page.valeurs[i].append(enregistrement)` et `return None`.
- **Cas 2 (feuille)** : `page.cles.insert(i, cle)` et `page.valeurs.insert(i, [enregistrement])`.
- **Cas 3 (page interne)** : `promotion = self._inserer_recursif(page.enfants[i], cle, enregistrement)`. Si `promotion is not None`, décomposer `(cle_med, val_med, page_droite)` et insérer `cle_med` à `i`, `val_med` à `i`, et `page_droite` à **`i + 1`** (car `page_droite` contient les clés $> \text{cle\_med}$ !).
- **Fin** : si `len(page.cles) > self.max_cles`, `return self._diviser_page(page)`, sinon `return None`.

#### Méthode 4 : `inserer(self, cle, enregistrement=None)` (lignes 77–94)
- Appelle `promotion = self._inserer_recursif(self.racine, cle, enregistrement)`.
- Si `promotion is not None` : crée `nouvelle_racine = Page(est_feuille=False)`, place `[cle_med]`, `[val_med]`, `[self.racine, droite]`, et remplace `self.racine = nouvelle_racine`. C'est le **seul** endroit où la hauteur de l'arbre augmente (+1), garantissant que toutes les feuilles restent au même niveau.

### 2 bis. Maîtrise des 5 méthodes d'observation et de vérification (Étape 2, lignes 162–283)
- **`parcours_ordonne(self)`** : parcours infixe récursif (DFS) : pour chaque indice `i`, visite `page.enfants[i]`, ajoute `(page.cles[i], page.valeurs[i])`, puis visite enfin `page.enfants[-1]`. Garantit la sortie strictement triée de toutes les clés en $O(K)$.
- **`hauteur(self)`** : retourne `0` si la racine est vide (`len(self.racine.cles) == 0`), sinon descend uniquement par `page.enfants[0]` en incrémentant `h` jusqu'à une feuille ($O(h)$, exact car toutes les feuilles sont à la même profondeur).
- **`compter_pages(self)`** : récursion simple `1 + sum(_compter(enfant) for enfant in page.enfants)` comptant toutes les pages allouées ($O(P)$).
- **`afficher(self)`** : parcours en largeur (BFS) niveau par niveau (`Niveau 0`, `Niveau 1`, ...) pour comparer visuellement avec les schémas du cours.
- **`verifier_proprietes(self)`** : audit récursif complet vérifiant en un passage : (1) `len(cles) == len(valeurs)` et listes d'enregistrements non vides, (2) capacité $\le 2n$ partout et $\ge n$ hors racine, (3) ordre strict dans chaque page et respect des bornes `(borne_min, borne_max)` héritées des clés séparatrices parentes, (4) `0` enfant sur feuille et `nb_cles + 1` enfants sur page interne, (5) profondeur identique de toutes les feuilles (`len(profondeurs_feuilles) == 1`).

> **Résultats réels mesurés (`results_demo.txt`, `results_benchmark.txt`)** : 10/10 tests réussis ; `39 192` enregistrements / `35 007` clés INSEE chargés en `0.237 s` ($n=2$) ; hauteur $h = 9$ (borne haute exacte) ; `17 500` pages ; remplissage `50.01%` (dû au tri croissant natif du CSV La Poste) ; recherche moyenne `2.46 µs` vs `1 668.57 µs` séquentiel ($\approx 678\times$ plus rapide).

### 3. Questions de soutenance Partie I et réponses en anglais simple

- **Q1: What is the order of your B-tree, and what are the min/max keys per page?**
  > *A: We follow the course convention of order $n = 2$. Every page holds at most $2n = 4$ keys and $2n + 1 = 5$ children. Every page except the root holds at least $n = 2$ keys; the root can hold as few as $1$ key when the tree grows in height.*
- **Q2: Why do you split after overflow instead of splitting full nodes on the way down?**
  > *A: We follow the exact bottom-up post-overflow algorithm taught in class (slides 19 to 24). When a page reaches $2n + 1 = 5$ keys, the median key at index $n$ is promoted to the parent, and the split propagates upward only if needed.*
- **Q3: Why does `enfants` split at `milieu + 1` while `cles` splits at `milieu`?**
  > *A: The median key at index `milieu` moves up to the parent, leaving `milieu` keys on the left and `milieu` keys on the right. An internal page with $n$ keys must have $n + 1$ children, so the left page keeps `milieu + 1` children (`0..n`) and the right page receives the remaining `milieu + 1` children (`n+1..2n+1`).*
- **Q4: How did you handle duplicate keys in your dataset?**
  > *A: In our French postal-code dataset (39,192 records, 35,007 distinct INSEE codes), 2,298 municipalities such as Nancy (`54395`) or Metz (`57463`) have multiple postal codes. Each key in a page maps to a list of records (`valeurs[i]`), so strict ordering (`left < key < right`) is preserved with zero data loss.*
- **Q5: What is the theoretical height of your B-tree for 35,007 distinct keys with $n = 2$?**
  > *A: Between $\lceil \log_5(35\,008) \rceil = 7$ and $1 + \lfloor \log_3(17\,504) \rfloor = 9$. That guarantees logarithmic search time in $O(\log_{n+1} K)$.*

### 4. Exercices de modification en direct (Partie I)
1. Changer `ordre=2` en `ordre=4` dans `BArbre(ordre=4)` et prédire l'impact sur la hauteur ($\le 1 + \lfloor \log_5(17\,504) \rfloor = 7$) et le nombre de pages.
2. Remplacer la recherche linéaire dans `page.cles` par `bisect_left` (recherche dichotomique) et expliquer pourquoi cela n'a d'impact significatif que pour des ordres $n$ élevés.
3. Ajouter un compteur `self.nb_divisions` incrémenté dans `_diviser_page` pour compter le nombre exact de splits sur les 39 192 insertions.

---

## PARTIE II — BASE DE DONNÉES DES CSE (Soutenance en français)

### 1. Justifications des cardinalités clés (`Cours67-84.pdf`)
- **`Personne` unique (aucune duplication)** : un `MC` ou `CR` peut être simultanément membre de CSE (`Siege`) et candidat `PR` (`Depose`), et membre de plusieurs CSE (`Siege (0,n)`).
- **`Mandat (24,n) — Siege — (0,n) Personne`** : une CSE ordinaire comporte 24 titulaires (12 `PR_DR` + 12 `MC_CR`) complétés par des suppléants (notation de borne minimale exacte comme `3,n` slide 80). La formation restreinte `PR` (12 membres) n'est pas une autre CSE : c'est le sous-ensemble `college = 'PR_DR'` du même mandat, contrôlé par les triggers `trg_verif_rapport` et `trg_verif_obtient_voix`.
- **`Poste (1,1) — ConcerneMandat — (0,n) Mandat` (sans lien direct `Poste — CSE`)** : évite un cycle transitif redondant car `Mandat (1,1) — ADureeMandat — CSE` détermine déjà la CSE de manière unique (garantit la 3FN/BCNF).
- **`Rapport (1,1) — Evalue — (2,2) Candidature`** : chaque candidature fait l'objet de 2 rapports (slide 78 : même logique que `Match (2,4) — Joue`).
- **`RedigePar (1,1)` et `PresentePar (0,1)` entre `Rapport` et `Personne`** : associations multiples entre deux mêmes entités (slides 81–84) ; si le titulaire est absent, son suppléant présente son rapport.
- **`Supplee` ternaire (`Mandat`, `Titulaire`, `Suppleant`)** : une même personne peut avoir des suppléants différents selon le mandat/la CSE ; usage de synonymes `IdTitulaire` / `IdSuppleant` au passage relationnel (slide 135).

### 2. Passage E/A → Relationnel (`Cours124-142.pdf`, slides 132–138)
- 16 entités → 16 relations initiales ; 26 associations → 26 relations initiales.
- 20 associations ont une cardinalité maximale `1` d'un côté : leur clé minimale se réduit à l'identifiant de ce côté, puis elles sont **fusionnées** dans la relation d'entité de même clé (slide 133–134).
- 6 associations restent des relations propres : `EstAuteur`, `Siege`, `Supplee` (clé minimale `(IdMandat, IdTitulaire)`, clé candidate `(IdMandat, IdSuppleant)`), `TraitePoste`, `ParticipeReunion`, `ObtientVoix`.
- Résultat : **22 relations métier** dont **18 strictement en BCNF**, **2 en 2FN\*** (`Qualification.DateFin`, `Reunion.AnneeSession` : clé mono-attribut + colonne temporelle dérivée créant une DF transitive verrouillée par `CHECK`/trigger), et **2 en 1FN\*** (`Mandat.DateFinMandat`, `TourVote.#IdReunion` : DF partielle sur une clé candidate composite, verrouillée par `chk_mandat_4ans` et `trg_verif_tour_vote`), plus 1 table physique technique `compte_utilisateur` (= **23 tables PostgreSQL 14**).

### 3. Points clés des 7 requêtes SQL (`04_requetes.sql`)
- **`a` et `b`** : joignent `personne → candidature → poste → mandat → cse → universite` en évaluant le grade historisé à la date de dépôt (`fn_corps_a_date(p.id_personne, ca.date_depot) = 'MC'`) ; `b` utilise `INTERSECT` entre `'Nancy'` et `'Paris'`.
- **`c`** : jointure `personne → est_auteur → publication` avec `annee_parution = 2018` (exclut 2021).
- **`d`** : utilise `v_composition_cse` filtrée dynamiquement sur le mandat actif (`CURRENT_DATE BETWEEN date_debut_mandat AND date_fin_mandat`) avec calcul automatique de `est_exterieur`.
- **`e`** : `INTERSECT` sur `siege → mandat → cse → universite` entre `'Grenoble'` et `'Nancy'` filtré sur le mandat actif courant (garantit la participation simultanée).
- **`f` et `g`** : interrogent `v_classements_publics` (sans aucun détail de vote, RG-20) ; `g` filtre dynamiquement sur 5 années civiles inclusives (`EXTRACT(YEAR FROM CURRENT_DATE)::INT - 4` à `EXTRACT(YEAR FROM CURRENT_DATE)::INT`, soit 2022–2026).

### 4. Questions probables des enseignants (Partie II)
- **Q1 : Pourquoi des triggers PL/pgSQL en plus des `CHECK` et des clés étrangères ?**
  > *R : En SQL standard et PostgreSQL, une contrainte `CHECK` ne porte que sur la ligne courante d'une seule table. Des règles comme la parité 12/12 dans `Siege`, la formation restreinte PR sur `Rapport` et `ObtientVoix`, la validité 4 ans de la qualification CNU dans `Candidature`, ou le blocage de suppression avant 12 ans nécessitent de consulter d'autres tables ou d'agréger plusieurs lignes, d'où les déclencheurs PL/pgSQL (`02_contraintes.sql`).*
- **Q2 : Comment garantissez-vous qu'une personne ne soit pas dupliquée quand elle est membre de CSE et candidate PR ?**
  > *R : Il existe une unique table `personne` (`id_personne`). Par exemple, Claire Martin (`id_personne = 13`, `MC`) apparaît à la fois dans `siege` (CSE de Nancy) et dans `candidature` (postes PR de Nancy et Paris), tout en étant empêchée par `trg_verif_rapport` d'être rapportrice sur sa propre candidature.*
- **Q3 : Comment distinguez-vous la CSE à 24 membres de la formation restreinte à 12 membres pour un poste PR ?**
  > *R : Le mandat de la CSE contient toujours 24 titulaires (12 `PR_DR` + 12 `MC_CR`), vérifiés par `trg_verif_siege`. Lorsque `poste.type_poste = 'PR'`, `trg_verif_rapport` impose que les rapporteurs soient du collège `PR_DR` et `trg_verif_obtient_voix` plafonne la somme des voix d'un tour à 12 (au lieu de 24 pour `MC`/`ATER`).*
- **Q4 : Pourquoi la table `Poste` n'a-t-elle pas de clé étrangère `id_cse` ?**
  > *R : Parce que `id_poste → id_mandat` et `id_mandat → id_cse` ; stocker `id_cse` dans `poste` introduirait une dépendance transitive (violation de 3FN) et permettrait une anomalie où un poste pointerait vers une CSE différente de celle de son mandat.*
- **Q5 : Comment assurez-vous la confidentialité des votes et des rapports ?**
  > *R : Après `REVOKE ALL FROM PUBLIC`, une table technique protégée `compte_utilisateur(nom_compte_pg, id_personne)` (inaccessible aux comptes applicatifs) associe chaque compte PostgreSQL authentifié (`LOGIN NOSUPERUSER`) à sa personne. Les classements sont exposés via `v_classements_publics` sans les voix ; les vues `SECURITY BARRIER` (`v_mes_rapports_candidat`, `v_mes_rapports_membre_cse`, `v_mes_votes_president`) filtrent strictement sur `session_user` (non falsifiable par `SET ROLE` ou `SET SESSION AUTHORIZATION`), vérifié par 5 connexions `psql -U` distinctes (`T-DB19a..T-DB21b`).*

### 5. Exercices rapides pour vérifier ta maîtrise (Partie II)
1. Réécrire la requête `b` sans `INTERSECT` (en utilisant `EXISTS` ou `GROUP BY ... HAVING`).
2. Expliquer quelle dépendance fonctionnelle permet de fusionner `ADureeMandat(IdMandat, IdCSE)` dans `Mandat` et pourquoi on ne peut pas fusionner `Siege(IdMandat, IdPersonne)` dans `Personne`.
3. Identifier dans `05_tests.sql` quel test échoue si l'on désactive `trg_verif_rapport` (`T-DB07` et `T-DB08`).
