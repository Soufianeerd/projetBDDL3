# Fiche 10 — SQL : requêtes, contraintes, exécution et PostgreSQL 14

> **Transparence sur les sources :** aucune diapositive dédiée au langage SQL ne figure dans `Documentation/Cours/`. Cette fiche s'appuie sur l'exercice SQL d'`ExamBDD2012.pdf` (Exercice 1 : `EXISTS` et complexité), les notions standards L3 MIAGE, et les requêtes/contraintes réellement exécutées sous PostgreSQL 14 dans `Partie-2-Conception/sql/`.

---

## 1. Ordre d'écriture vs ordre logique d'évaluation d'un `SELECT`

**Écriture :**
```sql
SELECT [DISTINCT] colonnes / agrégats
FROM table1
JOIN table2 ON condition_jointure
WHERE condition_sur_lignes
GROUP BY colonnes_de_regroupement
HAVING condition_sur_groupes
ORDER BY colonnes [ASC | DESC];
```

**Ordre logique d'exécution (indispensable pour éviter les erreurs) :**
1. `FROM` / `JOIN` (construction des combinaisons de lignes)
2. `WHERE` (filtrage des lignes individuelles — **jamais d'agrégat ici**)
3. `GROUP BY` (regroupement par clé)
4. `HAVING` (filtrage des groupes — **agrégats autorisés ici**)
5. `SELECT` (calcul des expressions / `DISTINCT`)
6. Ensemblistes (`UNION`, `INTERSECT`, `EXCEPT`)
7. `ORDER BY` (tri final)

---

## 2. Jointures, agrégats et sous-requêtes

- **Jointure interne (`INNER JOIN`)** : ne conserve que les lignes qui ont une correspondance des deux côtés.
- **Jointure externe gauche (`LEFT JOIN`)** : conserve toutes les lignes de la table de gauche (valeurs `NULL` à droite si aucune correspondance). Utile pour trouver les entités **sans** lien (`WHERE droite.id IS NULL`).
- **Agrégats :** `COUNT(*)`, `COUNT(col)` (ignore `NULL`), `COUNT(DISTINCT col)`, `SUM`, `AVG`, `MIN`, `MAX`, `STRING_AGG(...)`.
- **Sous-requête corrélée avec `EXISTS` (vu dans `ExamBDD2012.pdf`, Exo 1) :**
  - `EXISTS (SELECT 1 FROM ... WHERE ...)` renvoie `TRUE` dès qu'au moins une ligne correspond (court-circuit possible dès la première correspondance).
  - *Attention piège `NOT IN` avec `NULL` :* si la sous-requête de `NOT IN` retourne un seul `NULL`, la condition entière s'évalue à `UNKNOWN` (aucune ligne retournée) ! Préférer **`NOT EXISTS`**.

---

## 3. Opérateurs ensemblistes SQL

| Opérateur | Effet | Exemple projet CSE (`04_requetes.sql`) |
|---|---|---|
| `UNION` / `UNION ALL` | Réunion (sans / avec doublons) | Regrouper deux ensembles de personnes |
| `INTERSECT` | Intersection (présent dans les deux requêtes) | Requêtes `b)` (MC à Nancy **et** Paris) et `e)` (membres à Grenoble **et** Nancy) |
| `EXCEPT` | Différence (dans la 1re mais pas la 2e) | Candidats à Nancy mais pas à Paris |

*Condition obligatoire :* les deux `SELECT` doivent avoir le **même nombre de colonnes** et des **types compatibles**.

---

## 4. Algorithmes d'exécution d'une jointure / sous-requête `EXISTS` (Exo 1 `ExamBDD2012.pdf`)

Soit $R$ de taille $N$ (ex. `Client`) et $S$ de taille $M$ (ex. `Commande`) :
1. **Boucles imbriquées (Nested Loop Join) :**
   - Pour chaque tuple de $R$, parcourir $S$ (avec sortie anticipée possible dans `EXISTS` dès la première correspondance).
   - Complexité pire cas : **$O(N \times M)$** itérations (meilleur cas `EXISTS` si correspondance immédiate : $O(N)$).
2. **Boucles imbriquées indexées (Index Nested Loop, ex. B-arbre sur `S.numclient`) :**
   - Pour chaque tuple de $R$, rechercher dans l'index B-arbre de $S$ en $O(\log M)$.
   - Complexité : **$O(N \log M)$**.
3. **Jointure tri-fusion (Sort-Merge Join) :**
   - Trier $R$ et $S$ sur la clé de jointure, puis parcourir en parallèle : **$O(N \log N + M \log M)$**.
4. **Jointure par hachage (Hash Join) :**
   - Construire une table de hachage sur la plus petite relation puis sonder avec la grande : **$O(N + M)$** en moyenne.

---

## 5. DDL, contraintes, déclencheurs et sécurité (PostgreSQL 14 — projet CSE)

- **Clés composites :** `PRIMARY KEY (id_mandat, id_personne)` et `FOREIGN KEY (id_mandat, id_titulaire) REFERENCES siege(id_mandat, id_personne)`.
- **Contraintes `CHECK` :** portent sur une seule ligne (ex. `rang_classement BETWEEN 1 AND 5`, durée de 4 ans).
- **Index d'unicité partielle :** `CREATE UNIQUE INDEX ... ON historique_grade (id_personne) WHERE date_fin_grade IS NULL;` (unicité conditionnelle).
- **Déclencheurs (`TRIGGER` PL/pgSQL) :** indispensables pour les règles inter-lignes / inter-tables (parité 12/12, formation restreinte PR, conservation 12 ans).
- **Confidentialité :** `REVOKE ALL FROM PUBLIC`, vues `WITH (security_barrier = true)` filtrées sur `session_user` (identifiant de session authentifiée non falsifiable par `SET ROLE`), `GRANT SELECT` ciblés par rôle.
