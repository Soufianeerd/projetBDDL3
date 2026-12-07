# Fiche 03 — Suppression, redistribution (consolidation) et fusion dans un B-arbre

> **Sources disponibles utilisées :** `Documentation/Cours/Cours1-39.pdf` (Pr K. Smaïli, diapositives 25 à 38).

---

## 1. Les deux problèmes posés par la suppression (slide 25)

D'après `Cours1-39.pdf` (slide 25), supprimer une clé dans un B-arbre soulève deux problèmes distincts :
1. **Problème du séparateur (clé dans un nœud interne ou la racine)** : les deux sous-arbres gauche et droit n'ont plus de séparateur. Il faut remplacer la clé supprimée par une clé venant d'une **feuille**.
2. **Problème du sous-remplissage (page déficitaire)** : à force de supprimer des clés, une page peut descendre en dessous du minimum de **$n$ clés** (déficit). Il faut alors **consolider** l'arbre (redistribution avec une voisine excédentaire, ou fusion de deux pages).

---

## 2. Étape 1 : Ramener toute suppression interne à une feuille (slides 26–30)

Si la clé $k$ à supprimer se trouve dans un **nœud interne** (ou dans la **racine**) :
- On recherche un **candidat séparateur dans une feuille** :
  - soit la **plus grande clé du sous-arbre gauche** (prédécesseur infixe),
  - soit la **plus petite clé du sous-arbre droit** (successeur infixe).
- On remonte ce candidat à la place de $k$, puis on supprime son occurrence d'origine dans la feuille.

**Exemples exacts du cours (`Cours1-39.pdf`, slides 26–30, $n = 2$) :**
- Arbre : racine `[S]`, internes `[C, F, J, N]` et `[W, Z]`, feuilles `[A,B]`, `[D,E]`, `[G,H,I]`, `[K,L,M]`, `[O,Q,R]`, `[T,U,V]`, `[X,Y]`, `[a,b]`.
- **Suppression de `J` (slides 26–29) :** deux candidats possibles dans les feuilles encadrant `J` : **`I`** (max à gauche) et **`K`** (min à droite). Le cours remonte **`K`** $\implies$ interne `[C, F, K, N]`, feuille `[L, M]`.
- **Suppression de la racine `S` (slide 30) :** on doit remonter **`R`** (max du sous-arbre gauche, feuille `[O,Q,R]`) ou **`T`** (min du sous-arbre droit, feuille `[T,U,V]`), **et jamais `N` ni `W`**, car ils laisseraient un sous-arbre sans séparateur.

---

## 3. Étape 2 : Consolidation des pages — les trois cas (slides 31–33)

Une fois la clé retirée d'une feuille, trois situations se présentent (exemple du cours avec $n = 2$, racine `[E, H]`, feuilles `[A, B, C]`, `[F, G]`, `[M, N, O]`) :

### Cas 1 : La page contient strictement plus de $n$ clés avant suppression (slide 31)
- Exemple : effacement de **`B`** dans `[A, B, C]` (3 clés $> 2$).
- Il reste `[A, C]` (2 clés $\ge n$). **Aucune consolidation nécessaire.**

### Cas 2 : Page déficitaire ($n - 1$ clés) ET une voisine immédiate a un excédent ($> n$ clés) — Redistribution (slide 32)
- Exemple : effacement de **`G`** dans `[F, G]` (devient `[F]`, déficitaire). Sa voisine droite `[M, N, O]` possède 3 clés ($> 2$).
- **Règle générale :** on rassemble les clés de la page déficitaire, le séparateur parent et les clés de la voisine excédentaire, puis on répartit équitablement en faisant monter la nouvelle médiane comme séparateur parent :
  - `F G M N O - G + H = F H M N O`
  - Nouvelle feuille gauche : `[F, H]`, nouveau séparateur parent : **`M`** (racine `[E, M]`), nouvelle feuille droite : `[N, O]`.
- Les deux pages contiennent alors au moins $n$ clés chacune.

### Cas 3 : Page déficitaire ET les voisines immédiates ont exactement $n$ clés — Fusion (slide 33)
- Exemple (suite) : effacement de **`H`** dans `[F, H]` (devient `[F]`). Sa voisine droite `[N, O]` n'a que $2$ clés (aucun excédent à prêter).
- **Règle générale :** on **fusionne** la page déficitaire, sa voisine et le séparateur parent en une seule page (qui contient $(n - 1) + 1 + n = 2n$ clés, exactement pleine !) :
  - `F H N O - H + M = F M N O`
  - Le séparateur `M` disparaît du parent : racine `[E]`, feuilles `[A, C]` et `[F, M, N, O]`.

---

## 4. Généralisation aux nœuds internes et diminution de hauteur (slides 34–38)

Lorsqu'une fusion retire un séparateur d'un nœud interne, ce nœud interne peut à son tour devenir **déficitaire** ($< n$ clés). On applique exactement la même règle (redistribution ou fusion) au niveau supérieur !

**Trace exacte du cours (`Cours1-39.pdf`, slides 34–38, $n = 2$) :**
- **Situation initiale (slide 34) :** racine `[I]`, internes `[C, F]` et `[M, S, V]`, feuilles `[A,B]`, `[D,E]`, `[G,H]`, `[J,K,L]`, `[Q,R]`, `[T,U]`, `[W,X]`.
- **1re opération — Effacement de `G` (slides 35–36) :**
  1. Feuille `[G, H]` déficitaire, voisine `[D, E]` à $n = 2$ $\implies$ fusion avec séparateur `F` $\to$ feuille `[D, E, F, H]`.
  2. Le nœud interne gauche `[C]` devient déficitaire (1 clé $< 2$). Son frère droit `[M, S, V]` a 3 clés ($> 2$).
  3. **Redistribution entre nœuds internes :** `I` descend dans le nœud gauche (`[C, I]`), `M` monte à la racine (`[M]`), le nœud droit devient `[S, V]`, et le sous-arbre `[J, K, L]` (qui était à gauche de `M`) passe à droite de `I` sous `[C, I]` !
- **2e opération — Effacement de `U` (slides 37–38) :**
  1. Feuille `[T, U]` déficitaire, voisine `[W, X]` à $n = 2$ $\implies$ fusion avec séparateur `V` $\to$ feuille `[T, V, W, X]`.
  2. Le nœud interne droit `[S]` devient déficitaire, et son voisin gauche `[C, I]` n'a que $n = 2$ clés.
  3. **Fusion des deux pages internes avec la racine `M` :** la racine se vide et est remplacée par la page fusionnée **`[C, I, M, S]`** (avec les 5 feuilles `[A,B]`, `[D,E,F,H]`, `[J,K,L]`, `[Q,R]`, `[T,V,W,X]`).
  4. **La hauteur diminue de 3 à 2 !**

---

## 5. Récapitulatif décisionnel pour l'examen

| Situation après suppression dans une feuille | Action | Impact sur le parent |
|---|---|---|
| Page garde $\ge n$ clés | Aucune | Aucun |
| Page a $n - 1$ clés, voisine a $> n$ clés | **Redistribution (rotation via parent)** | Le séparateur change de valeur, nombre de clés du parent inchangé |
| Page a $n - 1$ clés, voisines ont $n$ clés | **Fusion** (page + séparateur + voisine $\to 2n$ clés) | Le parent perd 1 clé $\implies$ contrôler le parent récursivement |
| La racine perd sa dernière clé lors d'une fusion | La page fusionnée devient la **nouvelle racine** | Hauteur $h \leftarrow h - 1$ |
