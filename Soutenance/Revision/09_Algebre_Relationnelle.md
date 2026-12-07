# Fiche 09 — Algèbre relationnelle

> **Transparence sur les sources :** le plan du cours (`Cours1-39.pdf`, slide 2) mentionne *« Algèbre relationnelle pour SQL »* et *« Division et algèbre relationnelle »*, mais les diapositives de ce chapitre ne sont pas présentes dans `Documentation/Cours/`. Cette fiche rassemble les opérateurs standards de niveau L3 MIAGE et leur correspondance directe en SQL (sans inventer de contenu attribué au professeur).

---

## 1. Principe général

L'algèbre relationnelle est un langage **procédural** fondé sur la théorie des ensembles : chaque opérateur prend une ou deux relations en entrée et produit une **nouvelle relation** en sortie (propriété de fermeture, qui permet de composer les opérateurs).

---

## 2. Les cinq opérateurs de base (primitifs)

| Opérateur | Notation | Effet | Équivalent SQL |
|---|---|---|---|
| **Sélection (Restriction)** | $\sigma_{\text{cond}}(R)$ | Garde les **lignes** (tuples) vérifiant la condition `cond` | `SELECT * FROM R WHERE cond` |
| **Projection** | $\pi_{A_1, \dots, A_k}(R)$ | Garde les **colonnes** $A_1, \dots, A_k$ (sans doublons) | `SELECT DISTINCT A1, ..., Ak FROM R` |
| **Union** | $R \cup S$ | Tuples présents dans $R$ **ou** dans $S$ *(mêmes schémas)* | `SELECT ... UNION SELECT ...` |
| **Différence** | $R - S$ | Tuples présents dans $R$ **et pas** dans $S$ *(mêmes schémas)* | `SELECT ... EXCEPT SELECT ...` |
| **Produit cartésien** | $R \times S$ | Toutes les paires $(t_R, t_S)$ *(cardinal $= |R| \times |S|$)* | `SELECT * FROM R CROSS JOIN S` |

---

## 3. Les opérateurs dérivés essentiels

### Intersection ($R \cap S$)
- Définition : $R \cap S = R - (R - S)$ (tuples communs à $R$ et $S$, mêmes schémas).
- SQL : `INTERSECT` *(utilisé dans les requêtes `b)` et `e)` de notre projet CSE !)*

### Jointure ($\bowtie$)
- **Thêta-jointure :** $R \bowtie_{\text{cond}} S = \sigma_{\text{cond}}(R \times S)$.
- **Équijointure :** condition d'égalité $R.A = S.B$.
- **Jointure naturelle :** $R \bowtie S$ — égalité sur tous les attributs de même nom, sans dupliquer les colonnes communes.
- **SQL :** `FROM R JOIN S ON R.A = S.B`.

### Renommage ($\rho$)
- $\rho_{S(B_1, \dots, B_n)}(R)$ renomme une relation et/ou ses attributs (indispensable pour une auto-jointure ou avant une union/intersection).

---

## 4. La division relationnelle ($R \div S$) — point classique d'examen L3

La division répond aux questions du type **« pour TOUS les ... »** (quantificateur universel $\forall$).

Soit $R(A, B)$ et $S(B)$ :
$$R \div S = \{ a \mid \forall b \in S,\; (a, b) \in R \}.$$

**Expression à l'aide des opérateurs de base (à connaître par cœur !) :**
$$R \div S \;=\; \pi_A(R) \;-\; \pi_A\Big( \big(\pi_A(R) \times S\big) - R \Big)$$

**Lecture intuitive :**
1. $\pi_A(R) \times S$ fabrique toutes les associations attendues (chaque $a$ avec tous les $b$ de $S$).
2. On soustrait $R$ : il ne reste que les **paires manquantes**.
3. $\pi_A(\dots)$ récupère les $a$ auxquels il manque **au moins un** $b \in S$.
4. On les enlève de $\pi_A(R)$ : il ne reste que les $a$ liés à **tous** les $b \in S$ !

**Traduction SQL standard de la division (double `NOT EXISTS`) :**
*Exemple : candidats ayant postulé à TOUS les postes `PR` de Nancy en 2026 :*
```sql
SELECT p.id_personne, p.nom
FROM personne p
WHERE NOT EXISTS (
    SELECT 1 FROM poste po
    WHERE po.type_poste = 'PR' AND po.annee_recrutement = 2026
      AND NOT EXISTS (
          SELECT 1 FROM candidature ca
          WHERE ca.id_personne = p.id_personne AND ca.id_poste = po.id_poste
      )
);
```

---

## 5. Règles d'optimisation algébrique de base

1. **Pousser les sélections ($\sigma$) au plus tôt** (avant les jointures et produits cartésiens) pour réduire le nombre de tuples intermédiaires.
2. **Pousser les projections ($\pi$)** dès que possible (en gardant les attributs nécessaires aux jointures et sélections ultérieures).
3. Remplacer $\sigma_{\text{cond}}(R \times S)$ par une **jointure** $R \bowtie_{\text{cond}} S$.
4. Commutativité et associativité : $R \bowtie S = S \bowtie R$, et $(R \bowtie S) \bowtie T = R \bowtie (S \bowtie T)$ (commencer par les jointures les plus sélectives).
