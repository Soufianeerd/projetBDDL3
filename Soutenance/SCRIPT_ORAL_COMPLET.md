# Script oral complet de soutenance (14 diapositives — 17 min 30)

Ce document correspond exactement aux **14 diapositives** de `Soutenance/presentation.pdf`.
Chaque diapositive comprend :
- la durée cible (total exact : **17 min 30 s**),
- une **version anglaise** rédigée en phrases courtes avec un vocabulaire technique précis,
- sa **traduction française** pour l'apprentissage et la soutenance en français.

> **Rappel linguistique** : selon les consignes consignées dans le projet, la Partie I est à défendre en anglais ; la Partie II peut être présentée en français (ou en anglais à l'aide de la version fournie ci-dessous). Aucune vidéo n'est requise.

---

## Tableau de minutage (17 min 30 s)

| Slide | Titre de la diapositive | Durée | Cumul |
|---:|---|---:|---:|
| 1 | Page de garde | 0 min 45 | 0 min 45 |
| 2 | Objectifs et organisation du projet | 1 min 00 | 1 min 45 |
| 3 | Jeu de données public : codes postaux de France | 1 min 15 | 3 min 00 |
| 4 | Propriétés du B-arbre et structure d'une `Page` | 1 min 15 | 4 min 15 |
| 5 | Recherche itérative et gestion des doublons | 1 min 15 | 5 min 30 |
| 6 | Insertion récursive et division avec promotion | 1 min 30 | 7 min 00 |
| 7 | Validation : 10 tests unitaires et démonstration réelle | 1 min 15 | 8 min 15 |
| 8 | Mesures de performances et interprétation nuancée | 1 min 30 | 9 min 45 |
| 9 | Recrutement universitaire : besoins et règles de gestion | 1 min 15 | 11 min 00 |
| 10 | Modèle Entité-Association (16 entités, 26 associations) | 1 min 30 | 12 min 30 |
| 11 | Modèle relationnel et formes normales | 1 min 30 | 14 min 00 |
| 12 | Implémentation PostgreSQL 14 : contraintes, triggers et droits | 1 min 30 | 15 min 30 |
| 13 | Les sept requêtes SQL et leurs résultats (données fictives) | 1 min 15 | 16 min 45 |
| 14 | Conclusion, limites et perspectives | 0 min 45 | **17 min 30** |

---

## Script diapositive par diapositive

### Slide 1 — Page de garde (0 min 45)

**English version**
> Good morning. My name is Soufiane El Rhadi, and I am a third-year MIAGE student at IDMC, Université de Lorraine. Today, I will present my database project supervised by Professor Smaïli and Mr. Laggoun. Although this project is normally done by a team, I carried it out individually from start to finish. I will first present the Python B-tree implementation on real public data, and then move to the relational database for university recruitment committees.

**Traduction française**
> Bonjour. Je m'appelle Soufiane El Rhadi, étudiant en Licence 3 MIAGE à l'IDMC, Université de Lorraine. Je présente aujourd'hui mon projet de bases de données encadré par le Pr Smaïli et M. Laggoun. Bien que ce projet soit habituellement réalisé en groupe, je l'ai mené individuellement de bout en bout. Je commencerai par l'implémentation d'un B-arbre en Python sur des données publiques réelles, avant de présenter la base relationnelle dédiée aux commissions de spécialistes.

---

### Slide 2 — Objectifs et organisation du projet (1 min 00)

**English version**
> A database management system relies on two complementary layers. First, physical indexing structures speed up data lookup. Second, relational modeling and integrity constraints keep business data consistent.
>
> This project covers both layers. In Part I, I collected a real dataset with more than 10,000 rows, implemented an order-$n$ B-tree in standard Python, handled duplicate keys without data loss, and ran automated tests and benchmarks. In Part II, I analyzed twenty business rules for French university recruitment committees, called CSE. I designed an Entity-Relationship model, translated it into a normalized relational schema, and deployed it in PostgreSQL 14 with triggers, access control, seven SQL queries, and twenty-one automated tests. Every program, script, and measurement shown today was executed and verified locally.

**Traduction française**
> Un système de gestion de bases de données repose sur deux niveaux complémentaires. D'abord, les structures d'indexation physique accélèrent l'accès aux données. Ensuite, la modélisation relationnelle et les contraintes d'intégrité garantissent la cohérence des données métier.
>
> Ce projet couvre ces deux niveaux. En Partie I, j'ai collecté un jeu de données réel de plus de 10 000 lignes, implémenté un B-arbre d'ordre $n$ en Python standard, géré les clés répétées sans perte de données et exécuté des tests automatisés et des mesures de performances. En Partie II, j'ai analysé vingt règles de gestion liées aux commissions de spécialistes universitaires (CSE). J'ai conçu le modèle Entité-Association, réalisé le passage au schéma relationnel normalisé, puis déployé la base sous PostgreSQL 14 avec déclencheurs, contrôle d'accès, sept requêtes SQL et vingt et un tests automatisés. Chaque programme, script et mesure présenté aujourd'hui a été exécuté et vérifié localement.

---

### Slide 3 — Jeu de données public : codes postaux de France (1 min 15)

**English version**
> For Part I, I chose the official French postal-code dataset published by La Poste on `data.gouv.fr` under Open Licence 2.0. The CSV file contains 39,192 records, about 1.48 megabytes, with zero malformed lines.
>
> The file has two geographic codes: the postal code used for mail routing, and the INSEE municipality code, which is the official five-character municipal identifier. I chose the INSEE code as the index key because it is much more selective: it gives 35,007 distinct keys, compared to only 6,328 postal codes.
>
> However, the INSEE key is not strictly unique across all rows. Exactly 2,298 municipalities appear several times. For example, Nancy (`54395`) has two postal codes, `54000` and `54100`. Metz (`57463`) has three postal codes: `57000`, `57050`, and `57070`. One merged municipality (`14371`) even reaches 22 rows. If the B-tree stored only one record per key, we would lose data. That concrete observation guided our design.

**Traduction française**
> Pour la Partie I, j'ai choisi la base officielle des codes postaux publiée par La Poste sur `data.gouv.fr` sous Licence Ouverte v2.0. Le fichier CSV contient 39 192 enregistrements, soit environ 1,48 Mo, sans aucune ligne mal formée.
>
> Deux codes géographiques coexistent : le code postal, utilisé pour l'acheminement du courrier, et le code commune INSEE, identifiant administratif officiel sur cinq caractères. J'ai retenu le code INSEE comme clé d'indexation car il est bien plus sélectif : 35 007 clés distinctes contre seulement 6 328 codes postaux.
>
> Cette clé reste toutefois répétée sur une partie du fichier : 2 298 communes possèdent plusieurs entrées. Par exemple, Nancy (`54395`) correspond aux codes postaux `54000` et `54100`, et Metz (`57463`) aux codes `57000`, `57050` et `57070`. Une commune fusionnée (`14371`) atteint même 22 lignes. Si le B-arbre ne conservait qu'un enregistrement par clé, une partie des données serait perdue. Ce constat concret a guidé notre conception.

---

### Slide 4 — Propriétés du B-arbre et structure d'une `Page` (1 min 15)

**English version**
> A B-tree of order $n$ is a balanced multi-way search tree. Unlike a simple binary search tree, it never degenerates on sorted input. In my implementation, the default order is $n = 2$, and five invariants hold at all times:
>
> First, each page holds at most $2n = 4$ keys and $2n + 1 = 5$ child pointers. Second, every page except the root holds at least $n = 2$ keys, while a non-empty root holds at least one key. Third, keys inside each page stay strictly sorted. Fourth, every key in child `i` is smaller than key `i`, and every key in child `i + 1` is greater than key `i`. Fifth, all leaf pages lie at the exact same depth.
>
> For 35,007 distinct keys at order $n = 2$, the theoretical height is guaranteed between 7 and 9 levels. On the right, you can see our `Page` structure in `btree.py`: four attributes—`est_feuille`, `cles`, `valeurs`, and `enfants`. Keeping `btree.py` separate from `loader.py` makes the tree reusable for any comparable key type.

**Traduction française**
> Un B-arbre d'ordre $n$ est un arbre de recherche multi-voies toujours équilibré. Contrairement à un arbre binaire de recherche simple, il ne dégénère jamais sur des données triées. Par défaut, l'ordre est fixé à $n = 2$ et cinq invariants sont maintenus en permanence :
>
> Premièrement, une page contient au plus $2n = 4$ clés et $2n + 1 = 5$ pointeurs enfants. Deuxièmement, toute page hors racine contient au moins $n = 2$ clés, et la racine non vide au moins une clé. Troisièmement, les clés d'une page sont strictement croissantes. Quatrièmement, chaque clé de `enfants[i]` est inférieure à $k_i$, et chaque clé de `enfants[i + 1]` lui est supérieure. Cinquièmement, toutes les feuilles se situent à la même profondeur.
>
> Pour 35 007 clés distinctes à l'ordre $n = 2$, la hauteur théorique est garantie entre 7 et 9 niveaux. À droite figure la structure d'une `Page` dans `btree.py` : quatre attributs (`est_feuille`, `cles`, `valeurs` et `enfants`). Séparer `btree.py` de `loader.py` permet de réutiliser l'index pour tout type de clé comparable.

---

### Slide 5 — Recherche itérative et gestion des doublons (1 min 15)

**English version**
> Let us look at lookup and duplicate handling. On the left, `rechercher(cle)` uses an iterative `while` loop from the root, avoiding recursive call-stack overhead. Inside the current page, index `i` advances while the target key is greater than `page.cles[i]`. On an exact match, it returns `page.valeurs[i]`. On a leaf miss, it returns `None`. Otherwise, it moves down to `page.enfants[i]`.
>
> The top-right diagram traces `rechercher('O')`. At the root `['G', 'M', 'U']`, `'O'` is greater than `'G'` and `'M'` and smaller than `'U'`, so the search jumps directly to `enfants[2]` and finds `'O'` at index 1.
>
> Below it, you can see how duplicates work on real data. Each entry `page.valeurs[i]` is a list of records. When the second row of Nancy (`54395`, `54100`) arrives, the key is already in `page.cles`. We simply append the new dictionary to `page.valeurs[i]`. The same applies to the three rows of Metz (`57463`). Keys stay strictly unique and ordered, with zero data loss.

**Traduction française**
> Regardons la recherche et la gestion des doublons. À gauche, `rechercher(cle)` utilise une boucle `while` itérative depuis la racine, sans surcoût d'appels récursifs. Dans la page courante, l'indice `i` avance tant que la clé cherchée dépasse `page.cles[i]`. En cas d'égalité, la méthode renvoie `page.valeurs[i]`. Sur une feuille sans correspondance, elle renvoie `None`. Sinon, elle descend dans `page.enfants[i]`.
>
> Le schéma en haut à droite trace `rechercher('O')`. Dans la racine `['G', 'M', 'U']`, `'O'` est supérieure à `'G'` et `'M'` et inférieure à `'U'` : la recherche suit directement `enfants[2]` et trouve `'O'` à l'indice 1.
>
> En dessous figure la gestion des doublons sur nos données réelles. Chaque entrée `page.valeurs[i]` est une liste d'enregistrements. Quand la deuxième ligne de Nancy (`54395`, `54100`) est insérée, la clé existe déjà dans `page.cles` : on ajoute simplement le dictionnaire à `page.valeurs[i]`. Il en va de même pour les trois lignes de Metz (`57463`). Les clés restent strictement uniques et ordonnées, sans aucune perte de données.

---

### Slide 6 — Insertion récursive et division avec promotion (1 min 30)

**English version**
> Unlike lookup, insertion needs to propagate page splits back up toward the root. I split it into three methods in `btree.py`.
>
> First, `_inserer_recursif` locates index `i`. If the key already exists, it appends the record to `valeurs[i]`. On a leaf, it inserts the new key at `i`. On an internal page, it recurses into `enfants[i]`. If the child split, it inserts the promoted median at `i` and the new right page at `i + 1`. Whenever a page exceeds `2n` keys, it calls `_diviser_page`.
>
> Second, `_diviser_page` cuts an overflowing page of `2n + 1` keys around `milieu = n`. The median key moves up to the parent. The first `n` keys stay on the left, and the last `n` keys go to a new right page. On an internal page, the `2n + 2` child pointers split at `milieu + 1`, so each page with `n` keys keeps exactly `n + 1` children.
>
> Third, `inserer` handles the root. As shown in the bottom-right diagram, if a split reaches the root, a new root containing only the median key is created above the two halves. Because height only grows at the top, all leaves remain at the same depth.

**Traduction française**
> Contrairement à la recherche, l'insertion doit pouvoir remonter une division d'un enfant vers son parent. Elle est découpée en trois méthodes dans `btree.py`.
>
> D'abord, `_inserer_recursif` trouve la position `i`. Si la clé existe déjà, l'enregistrement est ajouté à `valeurs[i]`. Sur une feuille, la nouvelle clé est insérée en `i`. Sur une page interne, l'appel descend dans `enfants[i]` ; si l'enfant s'est divisé, la médiane promue est insérée en `i` et la page droite en `i + 1`. Dès qu'une page dépasse `2n` clés, elle appelle `_diviser_page`.
>
> Ensuite, `_diviser_page` scinde la page de `2n + 1` clés autour de `milieu = n`. La clé médiane remonte au parent ; les `n` clés inférieures restent à gauche et les `n` clés supérieures forment une nouvelle page droite. Sur une page interne, les `2n + 2` enfants sont partagés à `milieu + 1`, afin que chaque page de `n` clés garde exactement `n + 1` enfants.
>
> Enfin, `inserer` traite le cas de la racine. Comme illustré en bas à droite, si une division atteint le sommet, une nouvelle racine ne contenant que la médiane est créée au-dessus des deux moitiés. La hauteur n'augmentant que par le haut, toutes les feuilles restent toujours à profondeur égale.

---

### Slide 7 — Validation : 10 tests unitaires et démonstration réelle (1 min 15)

**English version**
> To validate the implementation, I ran two `unittest` test suites under Python 3.15.2. All ten tests passed without weakening any assertion. The core suite runs six tests covering the empty tree, first insertion, root split, the step-by-step `O`, `S`, `W` letter trace, and Nancy's duplicate key. The full suite runs four tests checking empty-tree observations, cascading splits on 500 shuffled keys, multi-level duplicates, and the full 39,192-row CSV load with a 500-row cross-check.
>
> On the right is the exact three-level tree built by `demo.py` after inserting `O`, `S`, and `W`: root `['R']`, height 3, 9 pages, and zero invariant errors. On the full dataset at order $n = 2$, `demo.py` indexes all 39,192 records—35,007 distinct keys—in 0.237 seconds, producing height 9, 17,500 pages, and zero errors in `verifier_proprietes()`. Lookups return two postal codes for Nancy, three for Metz, and `None` for the missing key `99999`.

**Traduction française**
> Pour valider l'implémentation, j'ai exécuté deux suites `unittest` sous Python 3.15.2. Les dix tests réussissent sans affaiblir aucune assertion. La suite noyau vérifie en six tests l'arbre vide, la première insertion, la division de la racine, la trace pas à pas `O`, `S`, `W` et le doublon de Nancy. La suite complète valide en quatre tests les méthodes d'observation sur arbre vide, les divisions en cascade sur 500 clés mélangées, les doublons multi-niveaux et le chargement des 39 192 lignes CSV avec contrôle croisé sur 500 lignes.
>
> À droite figure l'arbre réel à trois niveaux produit par `demo.py` après ajout de `O`, `S` et `W` : racine `['R']`, hauteur 3, 9 pages et 0 erreur d'invariant. Sur le jeu complet à $n = 2$, `demo.py` indexe les 39 192 enregistrements (35 007 clés) en 0,237 s, avec une hauteur de 9, 17 500 pages et 0 erreur dans `verifier_proprietes()`. Les recherches renvoient deux codes postaux pour Nancy, trois pour Metz et `None` pour la clé absente `99999`.

---

### Slide 8 — Mesures de performances et interprétation nuancée (1 min 30)

**English version**
> Next, `benchmark.py` measured scaling at order $n = 2$ and the effect of order $n$ from 2 to 32 in Python RAM. Look at the two charts from our actual runs.
>
> First, on our test machine, lookup takes 2.46 microseconds on average at $n = 2$, and 2.28 microseconds at $n = 4$, compared to 1,668.57 microseconds for a sequential scan—about 678 times faster at $n = 2$. This exact ratio depends on Python and our hardware, but it clearly shows logarithmic versus linear scaling.
>
> Second, notice that the measured fill factor stays right around 50.01 percent for every order. Why? Because La Poste delivers the CSV already sorted by ascending INSEE code. Every split hits the rightmost leaf and leaves the left half at minimum capacity, 50 percent, pushing height to its upper bound of 9. By contrast, the well-known 69 percent average fill factor for random insertion order is a theoretical result from the literature; we did not measure random order here.
>
> Third, we must separate RAM measurements from disk theory. Going from $n = 2$ to $n = 32$ cuts height from 9 to 3 and divides page count by 16—a major theoretical advantage for disk I/O in a real DBMS, which we do not measure here because our code runs in RAM. In Python RAM, scanning larger pages linearly raises lookup time at $n = 32$ to 4.10 microseconds. Using binary search with `bisect` inside each page is an interesting hypothesis to test, not a proven gain yet.

**Traduction française**
> Ensuite, `benchmark.py` a mesuré la montée en charge à $n = 2$ et l'influence de l'ordre $n$ de 2 à 32 en mémoire vive Python. Voici les deux graphiques issus des mesures réelles.
>
> Premièrement, sur notre machine de test, une recherche prend en moyenne 2,46 microsecondes à $n = 2$ et 2,28 microsecondes à $n = 4$, contre 1 668,57 microsecondes pour un balayage séquentiel, soit environ 678 fois plus vite à $n = 2$. Ce ratio précis dépend de Python et du matériel, mais illustre nettement la différence entre coût logarithmique et linéaire.
>
> Deuxièmement, le taux de remplissage mesuré reste voisin de 50,01 % quel que soit l'ordre. Cela s'explique par le tri croissant natif du CSV de La Poste : chaque division touche la feuille la plus à droite et laisse la moitié gauche à sa capacité minimale de 50 %, ce qui pousse la hauteur vers sa borne haute de 9. Le taux moyen d'environ 69 % en insertion aléatoire est un rappel théorique de la littérature, non mesuré dans ce projet.
>
> Troisièmement, il faut distinguer les mesures en RAM de la théorie sur disque. Passer de $n = 2$ à $n = 32$ réduit la hauteur de 9 à 3 et divise le nombre de pages par 16 : c'est un fort gain théorique sur les entrées-sorties disque d'un SGBD, non mesuré ici puisque notre prototype tourne en RAM. En RAM Python, le balayage linéaire de pages plus larges fait remonter la recherche à 4,10 microsecondes à $n = 32$. Recourir à une recherche dichotomique (`bisect`) intra-page reste une hypothèse à vérifier expérimentalement.

---

### Slide 9 — Recrutement universitaire : besoins et règles de gestion (1 min 15)

**English version**
> Let us now move to Part II: designing a relational database for French university recruitment committees, called CSE. Each CSE belongs to a university and a CNU discipline section, such as section 27 for Computer Science, and handles three types of positions: ATER, Associate Professor (MC), and Full Professor (PR).
>
> Analyzing the specification revealed twenty business rules. First, every person is stored once, while their academic rank is tracked over time—because an MC can be promoted to PR during the 12-year retention window. A person can both sit on a CSE and apply for a PR position, or sit on two CSEs at once, such as Nancy and Grenoble.
>
> Second, each CSE is elected for four years with 24 titular members: 12 PR or DR and 12 MC or CR, including university staff, external members, substitutes of the same college, and a three-member board (PR, PR, MC). For PR positions, the committee sits in a restricted panel of only the 12 PR/DR members.
>
> Third, every campaign runs through three chronological meetings: preselection with two reviewers—where two negative reviews eliminate the candidate, without automatic admission otherwise—audition, and ranking of at most five candidates with cascade offers after a refusal. All records must be kept for 12 years, with strict confidentiality on reports and votes.

**Traduction française**
> Passons maintenant à la Partie II : la conception d'une base relationnelle pour les commissions de spécialistes universitaires (CSE). Chaque CSE dépend d'une université et d'une section CNU — comme la section 27 Informatique — et gère les recrutements d'ATER, de maîtres de conférences (MC) et de professeurs (PR).
>
> L'analyse du cahier des charges a dégagé vingt règles de gestion. D'abord, chaque personne est enregistrée une seule fois, tandis que son grade est historisé dans le temps, car un MC peut devenir PR au cours des douze années d'archivage. Une même personne peut siéger en CSE tout en candidatant sur un poste de PR, ou appartenir simultanément aux CSE de Nancy et de Grenoble.
>
> Ensuite, un mandat dure quatre ans et compte 24 titulaires à parité : 12 PR/DR et 12 MC/CR, incluant des universitaires, des membres extérieurs, des suppléants de même collège et un bureau de trois titulaires (PR, PR, MC). Pour un poste de PR, la commission siège en formation restreinte limitée aux 12 PR/DR.
>
> Enfin, chaque campagne enchaîne trois réunions chronologiques : présélection avec deux rapporteurs — où deux avis négatifs éliminent automatiquement sans admission automatique dans le cas contraire —, audition, puis classement d'au plus cinq candidats avec affectation en cascade en cas de refus. Tout est conservé douze ans, avec cloisonnement strict des rapports et des votes.

---

### Slide 10 — Modèle Entité-Association (16 entités, 26 associations) (1 min 30)

**English version**
> This diagram shows our full Entity-Relationship model: 16 entities with underlined identifiers, 26 oval associations, and min-max cardinalities on every branch. Let me highlight four key modeling decisions.
>
> First, `HistoriqueGrade` is separated from `Personne`. Storing the rank inside `Personne` would overwrite past status upon promotion and break historical queries. Similarly, `Diplome` includes a planned defense date for doctoral students applying to ATER positions.
>
> Second, `Poste` and `Reunion` connect only to `Mandat`, which itself connects in `(1,1)` to `CSE`. Removing a direct link to `CSE` prevents contradictory committee references.
>
> Third, `Siege` carries cardinality `(24,n)` on the `Mandat` side for the 24 titulars plus substitutes, while the restricted PR panel is simply the `PR_DR` subset of that same mandate.
>
> Fourth, we use roles where needed: the ternary association `Supplee` links `Personne` twice to `Mandat` as *Titulaire* and *Suppléant*, and `Rapport` connects twice to `Personne` via `RedigePar` for the author and `PresentePar` for an absent author's substitute.

**Traduction française**
> Ce schéma présente le modèle Entité-Association complet : 16 entités aux identifiants soulignés, 26 associations ovales et les cardinalités minimale et maximale sur chaque branche. Quatre choix structurent ce modèle.
>
> Premièrement, `HistoriqueGrade` est extrait de `Personne`. Garder le grade dans `Personne` écraserait l'ancien statut en cas de promotion et fausserait les requêtes historiques. De même, `Diplome` porte une date prévisionnelle de soutenance pour les doctorants candidats ATER.
>
> Deuxièmement, `Poste` et `Reunion` sont reliés uniquement à `Mandat`, lui-même relié en `(1,1)` à `CSE`. Supprimer un lien direct vers `CSE` empêche toute incohérence entre un poste et sa commission.
>
> Troisièmement, `Siege` porte la cardinalité `(24,n)` côté `Mandat` pour les 24 titulaires complétés par des suppléants ; la formation restreinte PR correspond simplement au sous-ensemble `PR_DR` de ce même mandat.
>
> Quatrièmement, nous utilisons des rôles explicites : l'association ternaire `Supplee` relie deux fois `Personne` à `Mandat` (*Titulaire* et *Suppléant*), et `Rapport` est relié deux fois à `Personne` via `RedigePar` pour l'auteur et `PresentePar` pour le suppléant en cas d'absence.

---

### Slide 11 — Modèle relationnel et formes normales (1 min 30)

**English version**
> Translating the E/A diagram into a relational schema follows systematic rules. The 16 entities become 16 relations. Twenty associations have maximum cardinality 1 on one side, so they merge as foreign keys into the target relation, renaming multiple roles such as `IdRapporteur` and `IdPresentateur`. The remaining six many-to-many or ternary associations become dedicated tables, giving 22 business relations—plus one technical table, `compte_utilisateur`, for a total of 23 physical tables in PostgreSQL.
>
> On the right, we check functional dependencies and normal forms. Recall the exact definition of Boyce-Codd Normal Form (BCNF): for every non-trivial functional dependency, the determinant must be a **superkey**—that is, it must contain a candidate key.
>
> Eighteen of our 22 relations are strictly in BCNF. For instance, `Personne` has no rank attribute, `Siege` has no partial dependency, `Supplee` has two candidate keys per mandate, and `Poste` avoids the transitive dependency `IdPoste -> IdMandat -> IdCSE`. Three relations—`Mandat`, `Qualification`, and `Reunion`—keep a derived temporal attribute for clean period queries, strictly enforced by SQL `CHECK` constraints or triggers. Finally, `TourVote` remains in 3NF by keeping `IdReunion` as an explicit audit link to the ranking meeting.

**Traduction française**
> Le passage du schéma E/A au modèle relationnel suit des règles systématiques. Les 16 entités deviennent 16 relations. Vingt associations ont une cardinalité maximale de 1 d'un côté et sont absorbées sous forme de clés étrangères, avec renommage des rôles multiples comme `IdRapporteur` et `IdPresentateur`. Les six associations $n:m$ ou ternaire restent des tables propres, soit 22 relations métier — plus une table technique, `compte_utilisateur`, donnant 23 tables physiques sous PostgreSQL.
>
> À droite figure l'analyse des dépendances fonctionnelles et des formes normales. Rappelons la définition exacte de la BCNF (forme normale de Boyce-Codd) : tout déterminant d'une dépendance fonctionnelle non triviale doit être une **superclé**, c'est-à-dire contenir une clé candidate.
>
> Dix-huit de nos 22 relations sont strictement en BCNF : par exemple `Personne` sans redondance de grade, `Siege` sans dépendance partielle, `Supplee` avec deux clés candidates par mandat, et `Poste` sans dépendance transitive `IdPoste -> IdMandat -> IdCSE`. Trois relations — `Mandat`, `Qualification` et `Reunion` — conservent un attribut temporel dérivé pour simplifier les requêtes d'intervalle, verrouillé par `CHECK` ou déclencheur. Enfin, `TourVote` reste en 3FN en conservant `IdReunion` comme lien explicite d'audit vers la séance de classement.

---

### Slide 12 — Implémentation PostgreSQL 14 : contraintes, triggers et droits (1 min 30)

**English version**
> Rather than trusting client code, we enforce business rules directly inside PostgreSQL 14 across three layers.
>
> First, declarative constraints in `01_creation.sql` and `02_contraintes.sql`: composite primary and foreign keys (such as `supplee` referencing `siege`), `CHECK` constraints for four-year durations, ATER defense dates, and ranks 1 to 5, plus partial unique indexes ensuring at most one active rank per person and one titular per board role.
>
> Second, PL/pgSQL triggers handle cross-table rules: 12/12 parity, the restricted PR panel, chronological order of the three meetings, automatic elimination on two negative reviews, and blocking deletion for 12 years across eight historical tables.
>
> Third, confidentiality uses `REVOKE ALL FROM PUBLIC`, an admin-only mapping table `compte_utilisateur`, and `SECURITY BARRIER` views filtered on `session_user`, which cannot be forged by non-superusers. The reproducible script `run_all_pg14.sh` validates 21 out of 21 automated tests, including three multi-account security tests across five separate PostgreSQL connections.

**Traduction française**
> Plutôt que de faire reposer la cohérence sur une application cliente, les règles métier sont garanties directement dans PostgreSQL 14 sur trois niveaux.
>
> Premièrement, les contraintes déclaratives dans `01_creation.sql` et `02_contraintes.sql` : clés primaires et étrangères composites (comme `supplee` référençant `siege`), contraintes `CHECK` pour les durées de quatre ans, les soutenances ATER et les rangs 1 à 5, ainsi que des index d'unicité partielle garantissant au plus un grade actif par personne et un titulaire par rôle du bureau.
>
> Deuxièmement, les déclencheurs PL/pgSQL assurent les règles inter-tables : parité 12/12, formation restreinte PR, ordre chronologique des trois réunions, élimination automatique sur double avis négatif et blocage de suppression avant douze ans sur huit tables historiques.
>
> Troisièmement, la confidentialité repose sur `REVOKE ALL FROM PUBLIC`, la table `compte_utilisateur` réservée à l'administrateur et des vues `SECURITY BARRIER` filtrées sur `session_user`, non falsifiable par un compte applicatif. Le script reproductible `run_all_pg14.sh` valide 21 tests automatisés sur 21, dont trois tests multi-comptes sur cinq connexions PostgreSQL distinctes.

---

### Slide 13 — Les sept requêtes SQL et leurs résultats (données fictives) (1 min 15)

**English version**
> To verify the database end to end, we populated it with a consistent fictitious test dataset covering 59 fictitious people and five complete mandates across Nancy, Grenoble, and Paris from 2018 to 2026, and executed all seven required SQL queries.
>
> Query `a` calls `fn_corps_a_date` at the application date and finds five associate professors applying in Nancy. Query `b` uses `INTERSECT` to isolate the three of them who applied in both Nancy and Paris. Query `c` joins `est_auteur` and `publication` to return Georges Dupont's three 2018 papers, excluding his 2021 paper.
>
> Query `d` queries `v_composition_cse` on the active mandate and returns 54 rows: 26 members in Grenoble and 28 in Nancy; the full 54-row table is included in Appendix B of the report. Query `e` uses `INTERSECT` on active mandates to identify the four members sitting on both committees. Finally, queries `f` and `g` read `v_classements_publics` without exposing votes, showing 2 ranked candidates in 2018 and 13 over the last five years—including the 2022 cascade appointment where the second-ranked candidate accepted after the first refused.

**Traduction française**
> Pour valider l'ensemble de la base, nous l'avons peuplée avec un jeu d'essai fictif cohérent de 59 personnes et cinq mandats complets couvrant Nancy, Grenoble et Paris de 2018 à 2026, puis exécuté les sept requêtes SQL demandées.
>
> La requête `a` appelle `fn_corps_a_date` à la date de dépôt et retourne cinq maîtres de conférences candidats à Nancy. La requête `b` emploie `INTERSECT` pour isoler les trois qui postulent à la fois à Nancy et à Paris. La requête `c` joint `est_auteur` et `publication` pour retrouver les trois publications 2018 de M. Georges Dupont, en excluant son article de 2021.
>
> La requête `d` interroge `v_composition_cse` sur le mandat actif et retourne 54 lignes : 26 membres à Grenoble et 28 à Nancy ; le tableau intégral figure en Annexe B du rapport. La requête `e` applique `INTERSECT` sur les mandats actifs pour repérer les quatre membres siégeant simultanément dans les deux commissions. Enfin, les requêtes `f` et `g` lisent `v_classements_publics` sans divulguer les voix, affichant 2 classés en 2018 et 13 sur les cinq dernières années — dont l'affectation en cascade de 2022 où le deuxième classé accepte le poste après le refus de la première.

---

### Slide 14 — Conclusion, limites et perspectives (0 min 45)

**English version**
> To conclude, both parts of the project are complete, tested, and consistent. In Part I, our Python B-tree indexes real French postal-code data with zero invariant errors, preserves duplicate keys, and illustrates the practical contrast between in-memory execution and theoretical disk behavior. In Part II, the CSE database enforces complex recruitment and privacy rules directly inside PostgreSQL 14, verified by 21 automated tests and seven SQL queries on fictitious data.
>
> Looking ahead, clear extensions include adding B-tree deletion with page merging, testing `bisect` inside pages experimentally, exploring B+-tree leaf linking, and running `EXPLAIN ANALYZE` load tests with targeted indexes on a larger CSE dataset.
>
> Thank you for your attention. I am ready to answer your questions.

**Traduction française**
> En conclusion, les deux parties du projet sont complètes, testées et cohérentes entre elles. En Partie I, le B-arbre Python indexe les données réelles des codes postaux sans erreur d'invariant, conserve les doublons et illustre l'écart pratique entre mesures en mémoire vive et comportement théorique sur disque. En Partie II, la base des CSE fait respecter des règles métier et de confidentialité complexes directement dans PostgreSQL 14, validées par 21 tests automatisés et sept requêtes sur un jeu fictif.
>
> Parmi les prolongements naturels figurent l'ajout de la suppression avec fusion de pages dans le B-arbre, le test expérimental de `bisect` intra-page, l'étude d'un chaînage des feuilles façon B$^+$-arbre, ainsi que des tests de charge (`EXPLAIN ANALYZE`) avec index ciblés sur un plus grand volume de dossiers CSE.
>
> Merci de votre attention. Je suis disponible pour répondre à vos questions.

---

## Questions probables du jury et réponses expliquées (EN / FR)

### Partie I — B-arbre

**Q1. Why does `_diviser_page` split `enfants` at `milieu + 1` while `cles` splits at `milieu`?**
- **EN:** Because the median key at index `milieu` ($n$) moves up to the parent. That leaves `n` keys in the left page (`[:milieu]`) and `n` keys in the right page (`[milieu + 1:]`). In a B-tree, an internal page with `n` keys must have `n + 1` child pointers, so the left page keeps `enfants[:milieu + 1]` (indices `0..n`) and the right page gets `enfants[milieu + 1:]` (indices `n+1..2n+1`).
- **FR :** La clé médiane d'indice `milieu` ($n$) remonte au parent, laissant $n$ clés à gauche (`[:milieu]`) et $n$ clés à droite (`[milieu + 1:]`). Une page interne à $n$ clés doit posséder exactement $n + 1$ pointeurs enfants : la page gauche garde donc `enfants[:milieu + 1]` (`0..n`) et la droite reçoit `enfants[milieu + 1:]` (`n+1..2n+1`).

**Q2. Why does `_inserer_recursif` insert the new right page at `i + 1` and not at `i`?**
- **EN:** We descended into `page.enfants[i]`, which keeps the smaller half (`< cle_med`). The new `droite` page holds keys strictly greater than `cle_med`, so it must sit immediately to the right of `cle_med`, at index `i + 1`.
- **FR :** On est descendu dans `page.enfants[i]`, qui devient la moitié gauche (`< cle_med`). La nouvelle page `droite` contient les clés strictement supérieures à `cle_med` et doit donc être insérée juste à sa droite, à l'indice `i + 1`.

**Q3. Why is your measured fill factor 50.01% instead of ~69%?**
- **EN:** Because La Poste's CSV is already sorted by ascending INSEE code (`01001` to `98833`). Each insertion goes into the rightmost leaf; when it splits, the left half stays untouched at its minimum capacity of $n$ keys ($n / 2n = 50\%$). The ~69% average ($\ln 2$) is a theoretical result from the literature for random insertion order, which we did not measure here.
- **FR :** Parce que le CSV de La Poste est déjà trié par code INSEE croissant (`01001` à `98833`). Chaque insertion touche la feuille la plus à droite ; après division, la moitié gauche reste figée à sa capacité minimale de $n$ clés ($50\,\%$). Le taux moyen d'environ $69\,\%$ ($\ln 2$) est un résultat théorique de la littérature pour un ordre aléatoire, non mesuré ici.

**Q4. Why did lookup get slower at $n = 32$ in your benchmark if larger orders are supposed to be better?**
- **EN:** Larger orders reduce tree height (`9 -> 3`) and page count (`17,500 -> 1,093`), which is a major theoretical advantage for disk I/O in a real DBMS. However, our prototype runs entirely in Python RAM and scans each page linearly (`while`). At $n = 32$, each page holds up to 64 keys, so extra in-page comparisons outweigh saving tree levels. Using `bisect` inside each page is a hypothesis we could benchmark to see if it shifts the optimum upward.
- **FR :** Un ordre élevé réduit la hauteur (`9 -> 3`) et le nombre de pages (`17 500 -> 1 093`), ce qui réduit en théorie les entrées-sorties disque d'un SGBD. Mais notre prototype s'exécute en mémoire vive Python avec un balayage linéaire intra-page (`while`). À $n = 32$ (jusqu'à 64 clés par page), les comparaisons locales l'emportent sur le gain de hauteur. Employer `bisect` est une piste à mesurer expérimentalement.

**Q5. How do you handle duplicate keys without breaking strict ordering?**
- **EN:** Each key in `page.cles[i]` maps to a list of records in `page.valeurs[i]`. Inserting an existing key like Nancy (`54395`) or Metz (`57463`) simply appends the new record to that list without duplicating the key or triggering any split.
- **FR :** Chaque clé `page.cles[i]` renvoie vers une liste d'enregistrements `page.valeurs[i]`. Insérer une clé existante comme Nancy (`54395`) ou Metz (`57463`) ajoute simplement l'enregistrement à cette liste sans dupliquer la clé ni déclencher de division.

**Q6. What is the difference between a B-tree and a B+-tree, and how would you add deletion?**
- **EN:** In our B-tree, records are stored in both internal and leaf pages. In a B+-tree (used by PostgreSQL), all data pointers live in linked leaf pages, which makes range queries very fast. To add deletion, deleting from an internal page would replace the key with its in-order predecessor or successor from a leaf; if a page then fell below $n$ keys, we would borrow a key from a rich sibling via the parent separator, or merge two siblings with the parent separator.
- **FR :** Dans notre B-arbre, les enregistrements résident aussi bien dans les pages internes que dans les feuilles. Dans un B$^+$-arbre (comme dans PostgreSQL), les données sont regroupées dans des feuilles chaînées, ce qui accélère les requêtes par intervalle. Pour ajouter la suppression, on remplacerait une clé interne par son prédécesseur ou successeur dans une feuille ; en cas de sous-remplissage ($< n$ clés), on emprunterait une clé à un frère voisin via le séparateur parent, ou on fusionnerait deux pages sœurs.

---

### Partie II — Base de données des CSE

**Q7. Quelle est la définition exacte de la BCNF ? Pourquoi dire « superclé » et non « clé candidate » ?**
- **FR :** Une relation est en BCNF si, pour toute dépendance fonctionnelle non triviale $X \to Y$, le déterminant $X$ est une **superclé** (il contient une clé candidate, mais n'est pas forcément minimal). Par exemple, dans `Personne`, `{IdPersonne, Nom} -> Prenom` est non triviale et respecte la BCNF car `{IdPersonne, Nom}` est une superclé, même si ce n'est pas une clé candidate minimale.
- **EN:** A relation is in BCNF if, for every non-trivial functional dependency $X \to Y$, $X$ is a **superkey** (contains a candidate key, not necessarily minimal). For instance, `{IdPersonne, Nom} -> Prenom` is non-trivial and satisfies BCNF because `{IdPersonne, Nom}` is a superkey, even though it is not minimal.

**Q8. Pourquoi ne pas avoir mis `id_cse` dans `Poste`, et pourquoi avoir extrait `HistoriqueGrade` de `Personne` ?**
- **FR :** Mettre `id_cse` dans `Poste` en plus de `id_mandat` créerait la dépendance transitive `IdPoste -> IdMandat -> IdCSE` (violation de 3FN/BCNF) et permettrait d'associer un poste à une CSE différente de celle de son mandat. Extraire `HistoriqueGrade` évite d'écraser le grade passé lorsqu'un MC est promu PR sur les 12 ans d'historique, ce qui est indispensable pour `fn_corps_a_date` (requêtes `a` et `b`).
- **EN:** Putting `id_cse` in `Poste` alongside `id_mandat` would create a transitive dependency `IdPoste -> IdMandat -> IdCSE`, allowing mismatched committees. Extracting `HistoriqueGrade` prevents promotions over 12 years from overwriting past ranks needed by `fn_corps_a_date`.

**Q9. Pourquoi `Mandat`, `Qualification` et `Reunion` ne sont-elles pas strictement en BCNF, et pourquoi `TourVote` est-elle en 3FN ?**
- **FR :** `Mandat.DateFinMandat` ($+4$ ans), `Qualification.DateFin` ($+4$ ans) et `Reunion.AnneeSession` dépendent d'un autre attribut non clé (`DateDebutMandat`, `DateDebut`, `DateReunion`). Nous les avons conservés volontairement pour faciliter les requêtes d'intervalle et verrouillés par contrainte `CHECK` ou déclencheur. Pour `TourVote`, `#IdReunion` est conservé comme clé étrangère explicite vers la séance de classement à des fins d'audit (relation en 3FN).
- **EN:** Those three tables keep a derived temporal attribute for simpler range queries, strictly synchronized by SQL `CHECK` constraints or triggers. `TourVote` keeps `IdReunion` as an explicit foreign key to the ranking meeting for auditability, leaving it in 3NF.

**Q10. Comment distinguez-vous la CSE ordinaire (24 membres) de la formation restreinte PR (12 membres) ?**
- **FR :** Un mandat de CSE comporte toujours 24 titulaires (12 `PR_DR` et 12 `MC_CR`), vérifiés par `fn_verifier_mandat_complet` et `trg_verif_siege`. La formation restreinte PR n'est pas une seconde table : lorsque `poste.type_poste = 'PR'`, `trg_verif_rapport` exige que les rapporteurs appartiennent au collège `PR_DR`, et `trg_verif_obtient_voix` plafonne la somme des voix d'un tour à 12 au lieu de 24.
- **EN:** Each mandate always has 24 titulars (12 `PR_DR`, 12 `MC_CR`). When `type_poste = 'PR'`, `trg_verif_rapport` restricts reviewers to `PR_DR`, and `trg_verif_obtient_voix` caps total votes per round at 12 instead of 24.

**Q11. Comment empêchez-vous un utilisateur d'usurper l'identité d'un autre candidat ou d'un autre président de CSE ?**
- **FR :** Tous les droits publics sont révoqués sur les tables de base. La correspondance entre compte PostgreSQL et personne est stockée dans `compte_utilisateur`, inaccessible aux comptes applicatifs. Les vues sensibles sont déclarées `WITH (security_barrier = true)` et filtrent sur `session_user`, qui identifie la connexion authentifiée et ne peut être modifié par `SET ROLE` ou `SET SESSION AUTHORIZATION` pour un compte non-superutilisateur. Cela a été testé sur cinq connexions `psql -U` distinctes (`T-DB19` à `T-DB21`).
- **EN:** Public access to base tables is revoked. `compte_utilisateur` (admin-only) maps each PostgreSQL login to a person. Sensitive views use `SECURITY BARRIER` and filter on `session_user`, which non-superusers cannot spoof. This was verified with five separate `psql -U` connections.

**Q12. Quelle a été votre part personnelle et quel rôle a joué l'assistance IA dans ce projet ?**
- **FR :** J'ai réalisé ce projet individuellement : j'ai piloté l'analyse des besoins, validé les choix de modélisation et d'architecture, relu et compris le code Python et les scripts SQL, et exécuté localement tous les tests, benchmarks et requêtes. Un assistant IA m'a accompagné pour structurer la démarche, aider à la rédaction et à la révision du rapport LaTeX, assister la mise au point des scripts de test et automatiser le contrôle visuel des PDF ; chaque résultat présenté a été vérifié et exécuté localement.
- **EN:** I conducted this project individually: I drove the requirements analysis, validated the modeling and design choices, reviewed the Python and SQL code, and executed all tests, benchmarks, and queries locally. An AI assistant supported project structuring, LaTeX writing and revision, test scripting, and visual PDF verification; every deliverable was reviewed and verified locally.
