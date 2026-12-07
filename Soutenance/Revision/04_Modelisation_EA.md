# Fiche 04 — Modélisation Entité-Association (E/A)

> **Sources disponibles utilisées :** `Documentation/Cours/Cours67-84.pdf` (Pr K. Smaïli, diapositives 67 à 84) ; mise en pratique dans `Partie-2-Conception/modeles/schema_ea.tex`.

---

## 1. Définitions fondamentales (`Cours67-84.pdf`, slides 67–68 et 74–76)

- **Univers du discours** (slide 67) : ensemble des objets réels ou abstraits (entités) utiles pour représenter le système d'information $\to$ modèle / base d'information.
- **Entité** (slide 68) : objet abstrait ou concret dans l'univers du discours (ex. *M. Dupont*, *une R5*, *Paris*).
- **Type-entité** : ensemble d'entités définies par un même ensemble de types-propriétés et jouant un rôle identique dans le SI. Une **occurrence** est un élément individualisé de ce type.
- **Attribut (propriété)** (slide 74) : donnée élémentaire perçue sur un objet (entité) ou sur une association (ex. `Quantite` sur `Comporte`).
- **Identifiant** (slides 74, 76) : attribut particulier (souligné dans le rectangle) tel qu'à une valeur d'identifiant correspond **au plus une** entité du type.
- **Relation / Association** (ovale) : lien perçu entre des entités de l'univers du discours.

---

## 2. Dimension et sortes de relations (slides 69–70)

- **Dimension (arité)** : nombre d'entités concernées par une occurrence de l'association :
  - **Dimension 1 (réflexive / unaire)** : ex. *« Jean est le frère de Christine »* (slide 70), ou `Personne — Marié` avec rôles *Est marié à* / *Est le mari de* (slides 72–73).
  - **Dimension 2 (binaire)** : ex. *« Jean vit à Paris »*, `Client — PasseCom — Commande`.
  - **Dimension 3 (ternaire)** : ex. `Professeur — Enseigne — Matière / Classe` (slides 79–80) ; dans notre projet : `Supplee` (`Personne [Titulaire]`, `Personne [Suppléant]`, `Mandat`).
- **Trois sortes de relations binaires entre $A$ et $B$** (slide 70) :
  - `(1:1)` : une occurrence de $A$ n'est liée qu'à une occurrence de $B$ (et réciproquement).
  - `(1:n)` : une occurrence de $A$ peut être liée à plusieurs occurrences de $B$, l'inverse étant `(1:1)`.
  - `(n:m)` : chaque occurrence de $A$ ou de $B$ peut être liée à plusieurs occurrences de l'autre type.

---

## 3. Cardinalités `(min, max)` — lecture exacte du cours (slide 71)

Sur un schéma `A — (a, b) — R — (c, d) — B` (notation française / Merise utilisée en cours) :
- **`a`** : à une occurrence de `A`, on associe au **minimum** `a` occurrences de `B` (`0` = participation facultative, `1` = obligatoire, ou entier exact comme `2` ou `3` ou `24`).
- **`b`** : à une occurrence de `A`, on associe au **maximum** `b` occurrences de `B` (`1`, entier exact comme `2` ou `4`, ou `n`).
- **`c`** : à une occurrence de `B`, on associe au **minimum** `c` occurrences de `A`.
- **`d`** : à une occurrence de `B`, on associe au **maximum** `d` occurrences de `A`.

> **Piège classique :** ne jamais inverser la notation française (où `(a,b)` est placé **du côté de `A`**) avec la notation UML !

---

## 4. Exemples de référence du cours (`Cours67-84.pdf`, slides 72–84)

1. **Commandes (slides 72–75) :**
   - `Client (1,n) — PasseCom — (1,1) Commande (1,n) — Comporte [Quantite] — (0,n) Produit`
   - `Personne (0,1) [Est marié à] — Marié — (0,1) [Est le mari de] Personne`
2. **Tournoi de tennis (slides 77–78) :**
   - `Joueur (1,n) — Joue — (2,4) Match` *(un match oppose 2 joueurs en simple ou 4 en double)*
   - `Joueur (0,n) — Gagne — (1,2) Match` *(1 gagnant en simple, 2 en double)*
   - `Match (1,1) — MatTour — (1,n) Tournoi`
3. **Ternaire `Enseigne` (slides 79–80) :**
   - `Professeur (0,n)`, `Matière (0,n)`, `Classe (3,n)` *(une classe suit au moins 3 enseignements)*.
4. **Associations multiples entre deux mêmes entités (slides 81–84) :**
   - `Personne — Vend (0,n / 0,n) — Appartement` et `Personne — Achète (0,n / 0,n) — Appartement`.
   - `Personne — Posséder (0,n / 1,2) — Appartement`, `Louer (0,n / 0,1)`, `Habiter (0,n / 0,n)`.
   - **Parallèle projet CSE :** `RedigePar (1,1)` et `PresentePar (0,1)` entre `Rapport` et `Personne`.

---

## 5. Méthode en 6 étapes pour réussir un schéma E/A en examen

1. **Identifier les entités** (noms concrets ou abstraits durables) et souligner un **identifiant** simple par entité.
2. **Ne jamais dupliquer une entité** : si une même personne peut jouer plusieurs rôles (ex. candidat et membre de CSE, propriétaire et locataire), créer une seule entité `Personne` avec plusieurs associations ou rôles.
3. **Historiser les états évolutifs** : si un attribut change dans le temps et qu'on doit garder l'historique (grades, emplois, scolarité post-bac comme dans `ExamBDD2012.pdf`), en faire une **entité datée** (`HistoriqueGrade`, `Emploi`, `Inscription`).
4. **Placer les attributs portés par un lien sur l'association** (ex. `Quantite` sur `Comporte`, `NbVoix` sur `ObtientVoix`, `EstPresent` sur `ParticipeReunion`).
5. **Éliminer les chemins transitifs redondants** : si `Poste —(1,1)— Mandat —(1,1)— CSE`, ne pas ajouter de lien direct `Poste — CSE`.
6. **Vérifier chaque cardinalité** dans les deux sens en lisant à voix basse : *« Une occurrence de A participe au minimum X fois et au maximum Y fois à R »*.
