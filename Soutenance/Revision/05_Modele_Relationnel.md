# Fiche 05 — Modèle relationnel et passage E/A $\to$ Relationnel

> **Sources disponibles utilisées :** `Documentation/Cours/Cours124-142.pdf` (Pr K. Smaïli, diapositives 124 à 138) ; mise en pratique dans `Partie-2-Conception/03_modele_relationnel.md`.

---

## 1. Définitions mathématiques du modèle relationnel (slides 124–128)

Le modèle relationnel est fondé sur la **théorie mathématique des ensembles** (slide 124) :

- **Domaine** $D$ : ensemble de valeurs (ex. entiers, prénoms, âges).
- **Produit cartésien** $D_1 \times D_2 \times \dots \times D_n$ : ensemble des $n$-uplets $(v_1, \dots, v_n)$ tels que $v_i \in D_i$.
  - *Exemple du cours (slide 125) :* $D_1 = \{\text{Jean}, \text{Marie}\}$, $D_2 = \{17, 16, 22\} \implies D_1 \times D_2$ contient $2 \times 3 = 6$ couples.
- **Relation** (slide 126) : sous-ensemble du produit cartésien d'une liste de domaines — représentée par un tableau à deux dimensions dont les colonnes sont les attributs et les lignes sont les $n$-uplets.
- **Attribut** : colonne d'une relation, caractérisée par un nom.
- **Tuple ($n$-uplet)** : ligne d'une relation, correspondant à un enregistrement.
- **Schéma de relation** (slide 127) : nom de la relation suivi de la liste de ses attributs avec leurs domaines.
  - *Exemple du cours :* `Voiture(numéro: entier, marque: caractère, type: caractère, puissance: entier, couleur: Couleur)`.
- **Extension** : ensemble des $n$-uplets présents dans la relation à un instant donné.
- **Degré (arité)** : nombre d'attributs (colonnes) de la relation (degré de `Voiture` = 5).
- **Cardinal** : nombre de $n$-uplets (lignes) dans l'extension courante (slide 128 : table à 3 lignes $\implies$ cardinal = 3).

---

## 2. Notion de clé d'une relation (slide 131)

Soit $R(A_1, \dots, A_n)$ un schéma de relation. Un sous-ensemble d'attributs $X \subseteq \{A_1, \dots, A_n\}$ est une **clé** de $R$ si et seulement si :
1. **$X \to A_1, \dots, A_n$** ($X$ détermine tous les attributs de $R$, autrement dit $X$ distingue tous les $n$-uplets les uns des autres) ;
2. **Minimalité :** il n'existe aucun sous-ensemble strict $Y \subset X$ tel que $Y \to A_1, \dots, A_n$.

> **Remarque importante :** tout sur-ensemble d'une clé est appelé **superclé** (il vérifie la condition 1, mais pas forcément la condition 2 de minimalité).

---

## 3. Règles de passage E/A $\to$ Relationnel (slides 132–137)

Le cours décompose le passage en **trois étapes systématiques** :

### Étape 1 — Transformation brute (slide 132)
- **Chaque entité** devient une relation portant le nom de l'entité, sa liste d'attributs, et son identifiant souligné comme clé.
- **Chaque association** devient une relation portant le nom de l'association, les identifiants de toutes les entités participantes (formant sa clé initiale) et ses attributs propres éventuels.
  - *Exemple du cours (slide 132) :* `Personne(NumPerso, NomPerso)`, `Voiture(NumImat, Type, Marque)`, `Possède(NumPerso, NumImat, Date, PrixAchat)` (clé composite `(NumPerso, NumImat)` car `1,n` des deux côtés).

### Étape 2 — Examen et simplification des clés (slides 133–134)
- Vérifier que chaque clé d'association est bien **minimale** à l'aide des cardinalités maximales :
  - Si une branche possède une cardinalité maximale égale à **`1`** (`1,1` ou `0,1`), l'identifiant de cette entité détermine à lui seul les autres identifiants de l'association $\implies$ la clé de la relation-association se réduit à **cet unique identifiant**.
  - *Exemple 1 du cours (slide 134) :* `Client (1,1) — Représente — (0,n) Représentant` $\implies$ `Représente(NumClient, NumRep)` se simplifie en `Représente(NumClient, NumRep)` de clé **`NumClient`** seule.

### Étape 3 — Fusion des relations de même clé et synonymes (slides 133–137)
- **Fusion :** deux relations ayant exactement la même clé sont fusionnées en une seule relation (l'identifiant absorbé devient une **clé étrangère**, notée `#`).
  - *Suite Exemple 1 :* fusion de `Client(NumClient, NomClient)` et `Représente(NumClient, NumRep)` $\implies$ `Client(NumClient, NomClient, #NumRep)`.
- **Notion de synonyme (slide 135 — association réflexive) :**
  - `Personne (1,1)[Père] — EnfPère — (0,n)[Enfants] Personne`
  - Un enfant a un seul père $\implies$ `EnfPère(NumEnf, NumPère)` (clé `NumEnf`).
  - Fusion : **`Personne(NumEnf, Nom, #NumPère)`** (deux noms différents pour le même domaine d'identifiant).
- **Entité à un seul attribut (slide 137, schéma `Département`) :**
  - La relation `Date(Datechg)` (un seul attribut) est écartée après report de `Datechg` dans `ChangeSal(N°Employe, Datechg, salaire)`, car elle n'apporte aucune information utile seule.

---

## 4. Contraintes d'intégrité (slide 138)

Une **contrainte d'intégrité** est une propriété devant être vérifiée par toute extension associée à un schéma de relation. Elle s'exprime :
- sous forme de **dépendances** entre constituants (clés, dépendances fonctionnelles, clés étrangères) ;
- sous forme de **prédicats (fonctions)** portant sur les valeurs d'un ou plusieurs attributs des $n$-uplets (ex. du cours : `Salaire_net = Salaire_brut - retenues + primes`, traduit en SQL par `CHECK` ou `TRIGGER`).
