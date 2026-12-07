# Fiche 06 — Dépendances fonctionnelles (DF)

> **Sources disponibles utilisées :** `Documentation/Cours/Cours124-142.pdf` (Pr K. Smaïli, diapositives 129, 130, 131 et 142) ; `Documentation/Examens/ExamBDD2012.pdf` (Exercice 2).

---

## 1. Définition formelle (`Cours124-142.pdf`, slide 129)

Soit $R(A_1, \dots, A_n)$ un schéma de relation et $X, Y \subseteq \{A_1, \dots, A_n\}$ deux sous-ensembles d'attributs.

On dit que **$X \to Y$** (*« $X$ détermine $Y$ »*, ou *« $Y$ dépend fonctionnellement de $X$ »*) si et seulement si à une même valeur de $X$ correspond toujours **une valeur unique** de $Y$ :
$$\forall t_1, t_2 \in R,\quad t_1[X] = t_2[X] \implies t_1[Y] = t_2[Y].$$

- $X$ est appelé la **partie gauche** (ou **déterminant**).
- $Y$ est appelé la **partie droite** (ou **déterminé**).

---

## 2. Exemple du cours (`Cours124-142.pdf`, slides 129–130)

Soit la relation :
`propriétaire(numVoiture, marque, type, puissance, couleur, numSécu, nom, prénom, date, prixAchat)`

Analyse des DF :
- `numVoiture -> couleur` : **VRAI** (un véhicule donné n'a qu'une couleur).
- `type -> marque` : **VRAI** (un modèle comme « Clio » appartient à une seule marque « Renault »).
- `type -/-> puissance` : **FAUX** (un même modèle existe en plusieurs motorisations).
- `puissance -/-> type` : **FAUX** (plusieurs modèles partagent la même puissance).
- `type -/-> couleur` : **FAUX** (un même modèle existe en plusieurs couleurs).

> **Règle d'or pour l'examen :** une DF est une **propriété sémantique** qui doit être vraie pour *toute* extension valide de la relation, pas seulement sur un petit tableau d'exemple. En revanche, un **seul contre-exemple** dans une table suffit à **réfuter** une DF !

---

## 3. Définitions complémentaires du cours (`Cours124-142.pdf`, slide 142)

Soit une dépendance fonctionnelle $X \to Y$ :

1. **DF Élémentaire (pleine / complète) :**
   Sa partie gauche $X$ ne peut être remplacée par aucun sous-ensemble strict $X' \subset X$ tout en gardant la DF valide.
   - *Exemple :* si `IdPersonne -> Nom`, alors `(IdPersonne, Prenom) -> Nom` n'est **pas** élémentaire (`Prenom` est superflu à gauche).
   - *Lien normalisation :* la 2FN élimine les DF non élémentaires (dépendances partielles) vis-à-vis d'une clé composite.

2. **DF Canonique :**
   Sa partie droite $Y$ ne comporte qu'**un seul attribut** ($X \to A$).
   - Par la règle de décomposition, toute DF $X \to A_1, A_2, \dots, A_k$ se réécrit en $k$ DF canoniques $X \to A_1, \dots, X \to A_k$.

3. **DF Directe :**
   Elle est **élémentaire** et $Y$ ne dépend pas **transitivement** de $X$ (il n'existe pas d'attribut ou ensemble $Z$ tel que $X \to Z$ et $Z \to Y$ sans que $Z \to X$).
   - *Exemple projet CSE :* `IdPoste -> IdMandat` et `IdMandat -> IdCSE` ; donc `IdPoste -> IdCSE` est **transitive** (non directe).
   - *Lien normalisation :* la 3FN élimine les DF transitives entre attributs non clés.

4. **DF Triviale :**
   $X \to Y$ est triviale si $Y \subseteq X$ (toujours vraie par réflexivité, ex. `A, B -> A`).

---

## 4. Méthode pour lire les DF dans un tableau d'extension (type `ExamBDD2012.pdf`, Exo 2)

Pour tester si $X \to Y$ est **compatible** avec un tableau donné :
1. Regrouper les lignes ayant la **même valeur de $X$**.
2. Vérifier si, dans chaque groupe, la valeur de $Y$ est **constante**.
   - Si deux lignes ont même $X$ mais deux valeurs différentes de $Y$ $\implies$ **$X \not\to Y$** (réfutée !).
   - Si toutes les lignes de même $X$ ont même $Y$ $\implies$ **$X \to Y$ est vérifiée** sur cette extension.
3. Tester systématiquement :
   - Les singletons : $A \to B$, $A \to C$, $B \to A$, $B \to C$, $C \to A$, $C \to B$.
   - Les paires : $(A, B) \to C$, $(A, C) \to B$, $(B, C) \to A$.
4. En déduire la ou les **clés candidates** (plus petits ensembles dont la fermeture contient tous les attributs).
