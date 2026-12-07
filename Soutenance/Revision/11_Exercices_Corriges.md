# Fiche 11 — Exercices corrigés (Annale 2012 + Exercices du cours)

> **Sources authentiques utilisées :**
> - `Documentation/Examens/ExamBDD2012.pdf` (Examen Bases de Données — Promotion MIAGE L3 2011–2012, 2h30)
> - `Documentation/Cours/Cours1-39.pdf` (B-arbres)
> - `Documentation/Cours/Cours67-84.pdf` (E/A)
> - `Documentation/Cours/Cours124-142.pdf` (Passage relationnel et Armstrong)

---

## Partie A — Corrigé intégral de l'examen `ExamBDD2012.pdf`

### Exercice 1 (3 pts) — Requête SQL avec `EXISTS`, algorithme et complexité

**Énoncé :**
```sql
SELECT NomClient, DateCommande
FROM client c
WHERE EXISTS (
    SELECT *
    FROM commande co
    WHERE c.numclient = co.numclient
);
```
*(Note de lecture rigoureuse : dans l'énoncé scanné, `DateCommande` apparaît dans le `SELECT` alors que seul `client c` est dans le `FROM` externe — en SQL strict, `DateCommande` provient de `commande`, ce qui suppose soit une jointure `client JOIN commande`, soit une coquille d'énoncé où l'on projette `NomClient` seul. Il est bon de le signaler sobrement sur la copie tout en donnant les algorithmes !)*

**1. Algorithme par boucles imbriquées (sans index) :**
- Soit $N = |\text{client}|$ et $M = |\text{commande}|$.
- Version `EXISTS` (semi-jointure, pour `SELECT NomClient`) :
  ```text
  Pour chaque tuple c de client (i = 1..N):
      trouve <- Faux
      Pour chaque tuple co de commande (j = 1..M) tant que non trouve:
          Si c.numclient == co.numclient:
              Afficher(c.NomClient)
              trouve <- Vrai   // arrêt anticipé
  ```
- Version jointure complète (si l'on veut `NomClient, DateCommande` pour chaque commande) : on ne s'arrête pas à la première correspondance, on parcourt tout `commande` pour chaque client.

**2. Complexité en nombre d'itérations :**
- **Jointure par boucles imbriquées :** exactement **$N \times M$** itérations, soit **$O(N \cdot M)$**.
- **Sous-requête `EXISTS` sans index :** au pire **$N \times M$** itérations (si aucun client n'a de commande ou si la correspondance est en fin de table), en moyenne $\approx \frac{N \cdot M}{2}$, au mieux $N$ itérations.
- **Avec index B-arbre sur `commande(numclient)` :** **$O(N \log M)$** (et **$O(N + M)$** en moyenne par hachage).

---

### Exercice 1 bis (2 pts) — `R(NumExpert, Langue, Compétence)` en formes normales supérieures

**Énoncé :** Chaque expert parle plusieurs langues et possède plusieurs compétences (de façon indépendante).

**Analyse :**
- Aucune DF non triviale $\implies$ la seule clé candidate est `(NumExpert, Langue, Compétence)`. La relation est donc déjà en 1FN, 2FN, 3FN et BCNF.
- En revanche, `Langue` et `Compétence` étant indépendantes pour un expert donné, on a deux **dépendances multivaluées (DMV) non triviales** :
  - `NumExpert ->> Langue`
  - `NumExpert ->> Compétence`
- `NumExpert` n'est pas une superclé $\implies$ **violation de la 4FN** (produit cartésien local redondant : un expert parlant 3 langues et ayant 4 compétences occupe $3 \times 4 = 12$ lignes !).

**Décomposition en 4FN (sans perte) :**
1. `ExpertLangue(NumExpert, Langue)` *(clé composite `(NumExpert, Langue)`)*
2. `ExpertCompetence(NumExpert, Compétence)` *(clé composite `(NumExpert, Compétence)`)*

---

### Exercice 2 (2 pts) — Dépendances fonctionnelles et normalisation de `R(A, Z, E)`

**Tableau donné :**

| A | Z | E |
|---|---|---|
| A1 | Z1 | E1 |
| A1 | Z1 | E2 |
| A1 | Z1 | E4 |
| A1 | Z2 | E3 |
| A2 | Z1 | E3 |
| A3 | Z2 | E1 |

**1. Dépendances fonctionnelles vérifiées dans cette extension :**
- **Singletons :**
  - $A \not\to Z$ (A1 donne Z1 et Z2) ; $A \not\to E$ (A1 donne E1, E2, E4, E3).
  - $Z \not\to A$ (Z1 donne A1 et A2) ; $Z \not\to E$ (Z1 donne E1, E2, E4, E3).
  - $E \not\to A$ (E1 donne A1 et A3 ; E3 donne A1 et A2) ; $E \not\to Z$ (E1 donne Z1 et Z2 ; E3 donne Z2 et Z1).
- **Paires :**
  - $(A, Z) \not\to E$ : `(A1, Z1)` donne `E1`, `E2` et `E4` !
  - **$(A, E) \to Z$ : VRAI !** Les 6 paires `(A, E)` — `(A1,E1)`, `(A1,E2)`, `(A1,E4)`, `(A1,E3)`, `(A2,E3)`, `(A3,E1)` — sont toutes distinctes, donc chacune détermine une unique valeur de $Z$.
  - **$(Z, E) \to A$ : VRAI !** Les 6 paires `(Z, E)` — `(Z1,E1)`, `(Z1,E2)`, `(Z1,E4)`, `(Z2,E3)`, `(Z1,E3)`, `(Z2,E1)` — sont toutes distinctes, donc chacune détermine une unique valeur de $A$.

**2. Formes normales :**
- Les deux clés candidates sont **`(A, E)`** et **`(Z, E)`**.
- Pour toute DF non triviale ($(A, E) \to Z$ et $(Z, E) \to A$), la partie gauche est une clé candidate (donc une **superclé**).
- Conclusion : **`R(A, Z, E)` est déjà en 1FN, 2FN, 3FN et BCNF** (et aucune DMV non triviale n'est vérifiée sur cette extension). Aucune décomposition supplémentaire n'est nécessaire !

---

### Exercice 3 (3 pts) — Relation `Train(...)` en 4e Forme Normale (4FN)

**Énoncé :**
`Train(NumTrain, Heure, destination, VilleDépart, VilleArrêt, TempsArrêt, NbPlaces, NomContrôleur, NbheuretravailContrôleur, NbheureTotalTravailContrôleur)`
Un train a plusieurs arrêts et plusieurs contrôleurs procèdent au contrôle ; `NbHeureTotalTravailContrôleur` est le nombre total d'heures de travail d'un contrôleur.

**1. Dépendances fonctionnelles et multivaluées identifiées :**
- `NumTrain -> Heure, destination, VilleDépart, NbPlaces` *(caractéristiques propres au train)*
- `(NumTrain, VilleArrêt) -> TempsArrêt` *(temps d'arrêt dans une gare pour un train donné)*
- `NomContrôleur -> NbheureTotalTravailContrôleur` *(total d'heures propre au contrôleur)*
- `(NumTrain, NomContrôleur) -> NbheuretravailContrôleur` *(heures effectuées par ce contrôleur sur ce train)*
- **DMV (indépendance entre arrêts et contrôleurs d'un même train) :**
  - `NumTrain ->> VilleArrêt` et `NumTrain ->> NomContrôleur`.

**2. Décomposition propre en 4FN (et BCNF) :**
1. **`Train`**(`NumTrain`, `Heure`, `destination`, `VilleDépart`, `NbPlaces`)
2. **`ArretTrain`**(`#NumTrain`, `VilleArrêt`, `TempsArrêt`) — *clé `(NumTrain, VilleArrêt)`*
3. **`Controleur`**(`NomContrôleur`, `NbheureTotalTravailContrôleur`) *(ou `IdControleur` si homonymes)*
4. **`ControleTrain`**(`#NumTrain`, `#NomContrôleur`, `NbheuretravailContrôleur`) — *clé `(NumTrain, NomContrôleur)`*

*Vérification :* chaque table est en BCNF et en 4FN (plus aucune DF partielle/transitive, plus aucun produit cartésien entre arrêts et contrôleurs).

---

### Exercice 3 (10 pts) — Étude de cas : Préfecture de police de Meurthe-et-Moselle (E/A $\to$ 3FN)

**Analyse des règles de gestion de l'énoncé :**
- **Personne / Étranger (`Etranger`) :** `IdEtranger`, `Nom`, `Prenom`, `Adresse`, `Nationalite`, `Photo`, `DateEntreeFrance`, `Statut` (`Travailleur` / `Etudiant` / `DemandeurAsile`), `DateDepartTerritoire`, `DateDestructionPrevue` (`+10 ans` après départ).
- **Liens familiaux :** association réflexive `LienFamilial` entre `Etranger` (`0,n` — `0,n`) avec `TypeLien` (`Conjoint`, `Enfant`, etc.) + information si conjoint travaille (`ConjointTravaille` ou via ses emplois) pour vérifier le seuil financier ($4000\,€$ seul, $8000\,€$ si conjoint sans emploi, $+1000\,€$ par enfant/an).
- **Demande de titre (`DemandeTitre`) :** `IdDemande`, `DateDemande`, `TypeDemande`, `RevenuAnnuelJustifie`, `CopiePasseport`, `JustifDomicile`, `JustifInscription`, `StatutDecision`.
- **Récépissé (`Recepisse`) :** `NumRecepisse`, `DateDebut`, `DateValidite` (3 mois, renouvelable), `EstRestitue` (obligatoirement restitué pour recevoir la carte de séjour), relié en `(1,1)` à `DemandeTitre` (ou `Etranger`).
- **Carte de séjour (`CarteSejour`) :** `NumCarte`, `DateDelivrance`, `DureeValidite` (`1`, `3` ou `10` ans), `DateExpiration`, reliée en `(0,1)` à `DemandeTitre` et `(1,1)` à `Etranger`.
- **Scolarité post-bac (`ScolaritePostBac`) :** `IdScolarite`, `AnneeUniv`, `Etablissement`, `IntituleDiplome`, `NiveauDiplome` (entier $n$, pour contrôler la progression : refus possible si niveau $n-1$ après fin de niveau $n$), `Resultat`, reliée `(1,1)`--`(0,n)` à `Etranger`.
- **Emploi (`Emploi`) :** `IdEmploi`, `Employeur`, `IntitulePoste`, `TypeContrat` (`CDI`, `CDD`, ...), `DateDebut`, `DateFin` (permet de calculer la durée et vérifier CDI $> 3$ ans pour prétendre à une carte de 10 ans), reliée `(1,1)`--`(0,n)` à `Etranger`.

**Schéma relationnel en 3FN/BCNF (8 relations) :**
1. `Etranger`(\underline{IdEtranger}, Nom, Prenom, Adresse, Nationalite, Photo, DateEntreeFrance, Statut, DateDepartTerritoire)
2. `LienFamilial`(\underline{#IdEtranger1, #IdEtranger2}, TypeLien)
3. `DemandeTitre`(\underline{IdDemande}, DateDemande, RevenuAnnuel, RefPasseport, RefJustifDomicile, RefJustifInscription, Decision, #IdEtranger)
4. `Recepisse`(\underline{NumRecepisse}, DateDebut, DateValidite, EstRestitue, #IdDemande)
5. `CarteSejour`(\underline{NumCarte}, DateDelivrance, DureeAns, DateValidite, #IdDemande, #IdEtranger)
6. `ScolaritePostBac`(\underline{IdScolarite}, AnneeUniv, Etablissement, IntituleDiplome, NiveauNum, EstValide, #IdEtranger)
7. `Emploi`(\underline{IdEmploi}, Employeur, IntitulePoste, TypeContrat, DateDebut, DateFin, #IdEtranger)
8. *(Optionnel)* `PieceJustificative`(\underline{IdPiece}, TypePiece, DateDepot, EstValide, #IdDemande) si l'on veut normaliser la liste des justificatifs.

*Règles de gestion vérifiées par contraintes / triggers :* `DureeAns IN (1, 3, 10)`, restitution du récépissé avant délivrance de `CarteSejour`, calcul de ressource minimale selon `LienFamilial`, progression de `NiveauNum` dans `ScolaritePostBac`, CDI $> 3$ ans pour 10 ans, archivage 10 ans après `DateDepartTerritoire`.

---

## Partie B — Exercices rapides tirés des supports de cours

### Exercice B1 — Construction d'un B-arbre d'ordre $n = 1$ (max 2 clés/page, min 1 clé/page)
**Énoncé :** Insérer successivement `10, 20, 30, 40, 50` dans un B-arbre initialement vide d'ordre $n = 1$.

**Corrigé :**
1. `10`, `20` $\to$ racine `[10, 20]`.
2. `+ 30` $\to$ `[10, 20, 30]` déborde ($> 2$) $\to$ médiane `20` monte : racine `[20]`, feuilles `[10]` | `[30]`.
3. `+ 40` $\to$ feuille droite `[30, 40]`.
4. `+ 50` $\to$ `[30, 40, 50]` déborde $\to$ médiane `40` monte dans la racine :
   - **Niveau 0 :** `[20, 40]`
   - **Niveau 1 :** `[10]` | `[30]` | `[50]` *(hauteur 2, 4 pages, tous invariants vérifiés)*.

### Exercice B2 — Fermeture et clés candidates (type `Cours124-142.pdf`)
**Énoncé :** Soit $R(A, B, C, D, E)$ avec $F = \{A \to B,\; B, C \to D,\; D \to E,\; E \to C\}$. Trouver toutes les clés candidates.

**Corrigé :**
- $A$ n'apparaît jamais à droite $\implies$ $A$ est dans toute clé.
- $A^+ = \{A, B\} \neq R$.
- Testons d'ajouter un second attribut :
  - $(A, C)^+ = \{A, B, C, D, E\} = R$ $\implies$ **`(A, C)` est clé candidate**.
  - $(A, D)^+ = \{A, B, D, E, C\} = R$ $\implies$ **`(A, D)` est clé candidate**.
  - $(A, E)^+ = \{A, B, E, C, D\} = R$ $\implies$ **`(A, E)` est clé candidate**.
- Les 3 clés candidates sont **`(A, C)`**, **`(A, D)`**, et **`(A, E)`**.
- *Bonus normalisation :* `A -> B` viole la 2FN (dépendance partielle sur une partie stricte de la clé) ; `D -> E` et `E -> C` ne violent pas la 3FN (car `E` et `C` sont attributs clés), mais violent la **BCNF** (car ni `D` ni `E` n'est une superclé).
