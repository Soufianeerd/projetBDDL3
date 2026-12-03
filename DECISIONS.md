# Décisions techniques validées, hypothèses et lacunes des cours

Ce document distingue explicitement les **exigences universitaires** (énoncé et cours) des **hypothèses techniques validées**.

---

### D-01 — Langage Python, ordre $n = 2$ et structure d'une `Page` (**Validée**)
- **Exigence du cours (`Cours1-39.pdf`, slides 16–24, 31, 39)** : au plus $2n$ clés et $2n+1$ enfants par page, au moins $n$ clés hors racine, division **après débordement** ($2n+1$ clés) avec remontée de la médiane d'indice $n$.
- **Lacune du cours** : `struct Cellule` (slide 39, C++) ne montre pas le stockage de l'enregistrement complet associé à chaque clé.
- **Décision validée** : Python 3 standard, `ordre = 2` par défaut (`max_cles = 4`), `Page` stockant `est_feuille`, `cles`, `valeurs` (listes d'enregistrements) et `enfants` (`enfants[0]` $\equiv$ `pt0` ; `(cles[i], enfants[i+1])` $\equiv$ `tab_cellules[i]`).

### D-02 — Langue du rapport et compilation LaTeX (**Validée**)
- **Exigence de l'énoncé (p. 1)** : Partie I obligatoirement en anglais (rapport et soutenance) ; aucune exigence d'anglais pour la Partie II.
- **Décision validée** : Partie I en **anglais**, Partie II en **français**, compilation directe avec **`pdflatex`** (`TeX Live 2025`).

### D-03 — Gestion des clés dupliquées dans le B-arbre (**Validée**)
- **Lacune du cours** : `Cours1-39.pdf` n'utilise que des clés distinctes.
- **Décision validée** : chaque clé dans `page.cles[i]` pointe vers une **liste d'enregistrements** `page.valeurs[i]`. En cas d'insertion d'une clé déjà présente, l'enregistrement est ajouté à `page.valeurs[i]` sans dupliquer la clé, préservant strictement `enfants[i] < cles[i] < enfants[i+1]` (slide 17) sans aucune perte de donnée.

### D-04 — Jeu de données public ($\ge 10\,000$ enregistrements) (**Validée**)
- **Décision validée** : **Base officielle des codes postaux** (La Poste via `data.gouv.fr`, Licence Ouverte v2.0), fichier `Partie-1-B-Arbre/data/codes_postaux_france.csv` (**39 192 enregistrements**, **35 007 clés `#Code_commune_INSEE` distinctes**, encodage `cp1252`, séparateur `;`, 2 298 clés multi-enregistrements dont Nancy `54395` et Metz `57463`).

### D-05 — Suppression dans le B-arbre (**Validée**)
- **Décision validée** : fonctionnalité complémentaire (bonus uniquement après validation complète de l'insertion, recherche, invariants, benchmarks et rapport).

### D-06 — SGBD PostgreSQL 14 local et règles métier inter-tables (**Validée**)
- **Décision validée** : PostgreSQL 14.17 local (`01_creation.sql` à `05_tests.sql`). Les règles impossibles à exprimer par clés ou `CHECK` (parité 12/12, non-exclusivité DR/CR, formation restreinte PR 12 membres, suppléant de même collège, éligibilité diplôme/CNU, double avis négatif, conservation 12 ans) sont garanties par **déclencheurs PL/pgSQL**, et les règles d'accès par **vues dédiées**.
