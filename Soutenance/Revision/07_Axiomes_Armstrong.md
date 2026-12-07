# Fiche 07 — Axiomes d'Armstrong et fermeture d'attributs

> **Sources disponibles utilisées :** `Documentation/Cours/Cours124-142.pdf` (Pr K. Smaïli, diapositives 139, 140 et 141).

---

## 1. Les trois règles d'inférence d'Armstrong (`Cours124-142.pdf`, slide 139)

Les axiomes d'Armstrong forment un système **valide** (toute DF déduite est vraie) et **complet** (toute DF vraie peut être déduite) permettant de dériver de nouvelles dépendances fonctionnelles à partir d'un ensemble initial $F$ :

1. **Réflexivité :**
   $$\text{si } Y \subseteq X, \text{ alors } X \to Y$$
2. **Augmentation :**
   $$X \to Y \implies X, Z \to Y \quad (\text{et plus généralement } X, Z \to Y, Z)$$
   *(Note : la slide 139 du cours écrit explicitement la forme $X \to Y \implies X, Z \to Y$, et l'exercice de la slide 141 utilise $A \to C \implies A, D \to C, D$.)*
3. **Transitivité :**
   $$X \to Y \text{ et } Y \to Z \implies X \to Z$$

---

## 2. Les règles dérivées présentées dans le cours (slide 139)

À partir des 3 axiomes d'Armstrong, le cours énonce explicitement quatre règles dérivées très pratiques en examen :

4. **Pseudo-transitivité :**
   $$X \to Y \text{ et } Y, W \to Z \implies X, W \to Z$$
5. **Additivité (Union) :**
   $$X \to Y \text{ et } X \to Z \implies X \to Y, Z$$
6. **Auto-détermination :**
   $$X \to X \quad (\text{cas particulier de la réflexivité})$$
7. **Décomposition (Projectivité) :**
   $$X \to Y, Z \implies X \to Y \text{ et } X \to Z$$

> **Attention piège :** la décomposition ne s'applique **jamais à gauche** ! $A, B \to C$ n'implique **pas** $A \to C$.

---

## 3. Exercice corrigé exact du cours (`Cours124-142.pdf`, slides 140–141)

**Énoncé (slide 140) :**
Soit $R(A, B, C, D, E, F)$ et l'ensemble de DF :
- (1) $A \to B, C$
- (2) $B \to E$
- (3) $C, D \to E, F$

**Question :** Montrer que $A, D \to F$.

**Preuve exacte du cours (slide 141) :**
1. $A \to B, C$ *(donnée 1)*
2. $A \to C$ *(décomposition de 1)*
3. $A, D \to C, D$ *(augmentation de 2 par $D$)*
4. $A, D \to E, F$ *(transitivité de 3 avec la donnée $C, D \to E, F$)*
5. $A, D \to F$ *(décomposition de 4)* $\blacksquare$

*(Alternative immédiate par pseudo-transitivité : de $A \to C$ et $C, D \to E, F$, on obtient directement $A, D \to E, F$, puis $A, D \to F$ par décomposition.)*

---

## 4. Algorithme de fermeture d'un ensemble d'attributs $X^+$ (outil rapide)

Pour vérifier rapidement si $X \to Y$ est déductible de $F$ ou pour trouver les clés candidates d'une relation $R$ :

1. Initialiser $X^+ \leftarrow X$.
2. Tant qu'il existe une DF $U \to V \in F$ telle que $U \subseteq X^+$ et $V \not\subseteq X^+$ :
   - ajouter $V$ à $X^+$ ($X^+ \leftarrow X^+ \cup V$).
3. À l'arrêt :
   - **$X \to Y$ est déductible $\iff Y \subseteq X^+$**.
   - **$X$ est une superclé de $R$ $\iff X^+ = \text{attributs}(R)$**.
   - **$X$ est une clé candidate de $R$** $\iff$ $X$ est une superclé et aucun sous-ensemble strict $X' \subset X$ n'a $(X')^+ = \text{attributs}(R)$.

**Vérification sur l'exercice ci-dessus :**
Calculons $(A, D)^+$ :
- Départ : $\{A, D\}$
- Par (1) $A \to B, C$ : $\{A, B, C, D\}$
- Par (2) $B \to E$ : $\{A, B, C, D, E\}$
- Par (3) $C, D \to E, F$ : $\{A, B, C, D, E, F\} = R$ !
- Donc $F \in (A, D)^+$ (ce qui confirme $A, D \to F$), et en plus $(A, D)$ est une **clé candidate** de $R$ (puisque ni $A$ ni $D$ n'apparaissent en partie droite d'aucune DF, ils font obligatoirement partie de toute clé !).

---

## 5. Astuce examen pour trouver toutes les clés candidates en 30 secondes

Classer les attributs de $R$ en 3 catégories selon les parties gauches et droites de $F$ :
- **Uniquement à gauche ou absents de $F$ :** obligatoirement présents dans **toute** clé candidate.
- **Uniquement à droite :** **jamais** dans une clé candidate.
- **Des deux côtés :** à tester uniquement si le premier groupe seul ne couvre pas tout $R$.
