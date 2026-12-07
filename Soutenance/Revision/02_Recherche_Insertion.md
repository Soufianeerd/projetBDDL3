# Fiche 02 — Recherche et insertion dans un B-arbre

> **Sources disponibles utilisées :** `Documentation/Cours/Cours1-39.pdf` (Pr K. Smaïli, diapositives 18 à 24) ; implémentation vérifiée dans `Partie-1-B-Arbre/btree.py`.

---

## 1. Algorithme de recherche

La recherche d'une clé $c$ part toujours de la racine et descend d'un niveau à chaque itération :

1. Dans la page courante (qui contient $x$ clés $k_0 < k_1 < \dots < k_{x-1}$), trouver le plus petit indice $i$ tel que $c \le k_i$ (ou $i = x$ si $c > k_{x-1}$).
2. Si $i < x$ et $k_i = c$ : **clé trouvée** (on retourne l'enregistrement / la liste d'enregistrements).
3. Sinon, si la page courante est une **feuille** : **clé absente** (retour `None`).
4. Sinon : descendre dans le sous-arbre `enfants[i]` et recommencer.

**Complexité :**
- Au plus $h$ pages visitées, donc **$O(\log_{n+1} K)$** accès page.
- Dans chaque page : au plus $2n$ comparaisons en balayage linéaire (ou $O(\log_2(2n))$ par dichotomie).

---

## 2. Algorithme d'insertion (stratégie après débordement du cours)

L'insertion se fait **toujours dans une feuille** (jamais directement dans un nœud interne) :

1. **Descente** : localiser la feuille cible comme pour une recherche.
2. **Insertion locale** : insérer la clé à sa position triée dans la feuille.
3. **Test de débordement** :
   - **Cas A — Feuille non pleine** ($\text{nb\_cles} \le 2n$) : terminé !
   - **Cas B — Débordement** ($\text{nb\_cles} = 2n + 1$) : **division (éclatement / split)** :
     - La **clé médiane** (indice $n$, soit la $(n+1)$-ème clé) est **promue** (remontée) dans la page parente.
     - Les **$n$ premières clés** (`0 .. n-1`) restent dans la page gauche.
     - Les **$n$ dernières clés** (`n+1 .. 2n`) vont dans une nouvelle page droite.
     - Si la page divisée est une **page interne** (elle possède alors $2n + 2$ enfants), ses enfants sont répartis en deux groupes de $n + 1$ : `0 .. n` à gauche, `n+1 .. 2n+1` à droite.
4. **Propagation** : l'insertion de la médiane dans le parent peut faire déborder le parent à son tour (division en cascade).
5. **Division de la racine** : si la racine déborde, on crée une **nouvelle racine** contenant uniquement la clé médiane et ayant pour seuls enfants les deux moitiés (gauche et droite). **C'est le seul cas où la hauteur $h$ augmente de $+1$.**

---

## 3. Trace complète de l'exemple du cours (`Cours1-39.pdf`, slides 18 à 24, $n = 2$)

### État initial (slide 18)
- **Niveau 0 (racine) :** `[G, M, U]`
- **Niveau 1 (feuilles) :** `[B, D, E]` | `[H, J]` | `[N, R, T]` | `[V, X, Y, Z]`

### Étape 1 : Ajout de `O` (slide 19 — feuille non pleine)
- `M < O < U` $\implies$ descente dans la 3e feuille `[N, R, T]` (3 clés $< 4$).
- Insertion directe : `[N, O, R, T]`. Aucune division.
- **Niveau 0 :** `[G, M, U]`
- **Niveau 1 :** `[B, D, E]` | `[H, J]` | `[N, O, R, T]` | `[V, X, Y, Z]`

### Étape 2 : Ajout de `S` (slides 20–22 — division d'une feuille)
- `M < S < U` $\implies$ descente dans `[N, O, R, T]`, qui passe à 5 clés : `[N, O, R, S, T]` (débordement $> 4$).
- Médiane (indice $n = 2$) : **`R`** remonte dans la racine `[G, M, U]` $\to$ `[G, M, R, U]` (4 clés, valide).
- La feuille se scinde en `[N, O]` (gauche) et `[S, T]` (droite).
- **Niveau 0 :** `[G, M, R, U]`
- **Niveau 1 :** `[B, D, E]` | `[H, J]` | `[N, O]` | `[S, T]` | `[V, X, Y, Z]`

### Étape 3 : Ajout de `W` (slides 23–24 — feuille ET racine pleines)
- `W > U` $\implies$ descente dans `[V, X, Y, Z]`, qui passe à 5 clés : `[V, W, X, Y, Z]`.
- Division de la feuille : médiane **`X`** remonte, feuilles `[V, W]` et `[Y, Z]`.
- La racine devient `[G, M, R, U, X]` (5 clés, 6 enfants) $\implies$ **débordement de la racine** !
- Division de la racine : médiane **`R`** devient la nouvelle racine ; moitié gauche `[G, M]` (3 enfants : `[B,D,E]`, `[H,J]`, `[N,O]`), moitié droite `[U, X]` (3 enfants : `[S,T]`, `[V,W]`, `[Y,Z]`).
- **Résultat final ($h = 3$, 9 pages) :**
  - **Niveau 0 :** `[R]`
  - **Niveau 1 :** `[G, M]` | `[U, X]`
  - **Niveau 2 :** `[B, D, E]` | `[H, J]` | `[N, O]` | `[S, T]` | `[V, W]` | `[Y, Z]`

---

## 4. Points de vigilance pour l'écrit

- **La clé médiane ne reste JAMAIS dans une feuille en B-arbre classique** (contrairement au B$^+$-arbre où la médiane est copiée en feuille droite).
- **Vérification rapide après chaque dessin :**
  1. Toutes les feuilles sont-elles à la même profondeur ?
  2. Chaque page hors racine a-t-elle entre $n$ et $2n$ clés ?
  3. Chaque page interne à $x$ clés a-t-elle bien $x + 1$ fils ?
  4. Le parcours infixe redonne-t-il toutes les clés dans l'ordre strictement croissant ?
- **Effet d'insertions déjà triées** : chaque division se produit dans la feuille la plus à droite, laissant les pages gauches à exactement $n$ clés (taux de remplissage $\approx 50\,\%$ et hauteur proche de $h_{\max}$).
