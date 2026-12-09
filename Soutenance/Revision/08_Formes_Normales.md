# Fiche 08 — Formes normales (1FN, 2FN, 3FN, BCNF, 4FN, 5FN)

> **Transparence sur les sources :** le plan du cours (`Cours1-39.pdf`, slide 2) mentionne explicitement les chapitres *« Les formes normales »* et *« Forme normale BCNF, 4FN et 5FN »*, mais les diapositives correspondantes ne figurent pas dans `Documentation/Cours/`. Cette fiche présente donc les définitions standards de niveau L3 MIAGE (sans inventer de citations attribuées au professeur), directement appliquées aux exercices de `Documentation/Examens/ExamBDD2012.pdf` et au schéma CSE du projet.

---

## 1. Objectif de la normalisation

La normalisation vise à supprimer les **redondances** et les trois **anomalies** classiques :
- **Anomalie d'insertion :** impossible d'enregistrer un fait sans en connaître un autre indépendant.
- **Anomalie de mise à jour :** modifier une valeur dupliquée sur plusieurs lignes risque de créer des incohérences.
- **Anomalie de suppression :** supprimer un enregistrement fait perdre involontairement une autre information utile.

Une décomposition doit préserver :
1. la **jointure sans perte d'information** (propriété indispensable) ;
2. si possible, les **dépendances fonctionnelles** (toujours possible jusqu'en 3FN ; parfois un compromis existe en BCNF).

---

## 2. Hiérarchie des formes normales

### 1FN — Première Forme Normale
- **Définition :** chaque attribut prend une valeur **atomique** (indivisible, pas de liste ni de groupe répétitif dans une cellule) et la relation possède une clé.
- *Exemple projet :* au lieu d'une liste de grades ou de co-auteurs dans `Personne` / `Publication`, on crée `HistoriqueGrade` et `EstAuteur`.

### 2FN — Deuxième Forme Normale
- **Définition :** relation en 1FN et **aucun attribut non clé ne dépend d'une partie stricte d'une clé candidate** (toute DF vers un attribut non clé est **élémentaire** / pleine).
- *Remarque :* toute relation dont toutes les clés candidates sont constituées d'un seul attribut est automatiquement en 2FN.
- *Contre-exemple classique :* `CommandeProduit(NumCom, NumProd, Quantite, NomProd)` viole la 2FN car `NumProd -> NomProd` (dépendance partielle).

### 3FN — Troisième Forme Normale
- **Définition :** relation en 2FN et **aucun attribut non clé ne dépend transitivement d'une clé candidate** (autrement dit, pour toute DF non triviale $X \to A$, soit $X$ est une superclé, soit $A$ appartient à une clé candidate).
- *Exemple projet :* ne pas stocker `#IdCSE` dans `Poste` évite la DF transitive `IdPoste -> #IdMandat -> #IdCSE`.

### BCNF — Forme Normale de Boyce-Codd
- **Définition exacte :** pour **toute** dépendance fonctionnelle non triviale $X \to Y$, le déterminant $X$ doit être une **superclé** (c'est-à-dire contenir une clé candidate).
- **Différence 3FN vs BCNF :** la BCNF est strictement plus forte que la 3FN ; elle interdit même qu'un attribut *appartenant à une clé candidate* soit déterminé par un ensemble qui n'est pas une superclé.
- **Bilan projet CSE (22 relations métier) :**
  - **18 relations strictement en BCNF** (`Personne`, `Siege`, `Supplee`, `Poste`, etc.).
  - **2 relations en 2FN\*** (`Qualification`, `Reunion`) : clé candidate mono-attribut + colonne temporelle dérivée (`DateFin`, `AnneeSession`, DF transitive verrouillée par `CHECK`/trigger ; BCNF si calculée à la volée).
  - **2 relations en 1FN\*** (`Mandat`, `TourVote`) : DF partielle sur une clé candidate composite (`DateDebutMandat -> DateFinMandat` dans `(IdCSE, DateDebutMandat)` ; `IdPoste -> IdReunion` dans `(IdPoste, RangVise, NumeroTour)` sous la règle d'une seule réunion de classement par poste), volontairement conservées pour les requêtes d'intervalle et l'audit FK, et verrouillées par `chk_mandat_4ans` et `trg_verif_tour_vote`.

---

## 3. Dépendances multivaluées et 4FN (très présent dans `ExamBDD2012.pdf`)

### Dépendance multivaluée (DMV), notée $X \twoheadrightarrow Y$
Dans $R(X, Y, Z)$, on dit que $X \twoheadrightarrow Y$ si l'ensemble des valeurs de $Y$ associées à une valeur de $X$ est **indépendant** des valeurs de $Z$ (ce qui produit un produit cartésien local entre les valeurs de $Y$ et celles de $Z$ pour chaque valeur de $X$).
- Si $X \twoheadrightarrow Y$ dans $R(X, Y, Z)$, alors symétriquement $X \twoheadrightarrow Z$.
- Une DMV $X \twoheadrightarrow Y$ est **triviale** si $Y \subseteq X$ ou $X \cup Y = R$.

### 4FN — Quatrième Forme Normale
- **Définition :** relation en BCNF telle que pour **toute DMV non triviale $X \twoheadrightarrow Y$**, $X$ est une **superclé**.
- **Exemple direct d'`ExamBDD2012.pdf` (Exo 1 bis) :**
  - `R(NumExpert, Langue, Compétence)` où chaque expert parle plusieurs langues et possède plusieurs compétences **indépendamment**.
  - Aucune DF non triviale $\implies$ la relation est en BCNF (clé complète `(NumExpert, Langue, Compétence)`), **mais pas en 4FN** à cause des DMV non triviales `NumExpert ->> Langue` et `NumExpert ->> Compétence` !
  - **Décomposition en 4FN :**
    - `ExpertLangue(NumExpert, Langue)`
    - `ExpertCompetence(NumExpert, Compétence)`

---

## 4. 5FN — Cinquième Forme Normale (aperçu synthétique)
- **Définition :** une relation est en 5FN (PJNF, *Project-Join Normal Form*) si toute dépendance de jointure non triviale est impliquée par les clés candidates — autrement dit, la relation ne peut pas être décomposée sans perte en trois relations ou plus (cas typique d'une ternaire `Fournisseur-Pièce-Projet` soumise à une contrainte cyclique) sans être reconstituable par les clés.

---

## 5. Tableau récapitulatif rapide

| Forme normale | Condition clé | Ce qu'elle élimine |
|---|---|---|
| **1FN** | Valeurs atomiques + clé | Attributs multivalués / groupes répétitifs |
| **2FN** | 1FN + aucune DF partielle sur une clé | Dépendances partielles (clé composite) |
| **3FN** | 2FN + aucune DF transitive vers un non-clé | Dépendances transitives entre non-clés |
| **BCNF** | Toute DF non triviale $X \to Y$ a $X$ **superclé** | Toute redondance issue d'une DF |
| **4FN** | BCNF + toute DMV non triviale $X \twoheadrightarrow Y$ a $X$ **superclé** | Redondance par produit cartésien indépendant (DMV) |
| **5FN** | 4FN + aucune dépendance de jointure non impliquée par les clés | Redondances de jointure $n$-aires ($n \ge 3$) |
