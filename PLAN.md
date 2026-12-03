# Plan de projet et Matrice des exigences

## 1. Sources pédagogiques analysées

- `Documentation/Cours/Cours1-39.pdf` (slides 1–39 / 215, Pr K. Smaïli) : SGF/SGBD, accès physique, hachage, indexation, B-arbre (convention $2n$ clés / $2n+1$ sous-arbres, division après débordement, suppression/consolidation, `struct Page` C++ slide 39).
- `Documentation/Cours/Cours67-84.pdf` (slides 67–84 / 215, Pr K. Smaïli) : Modèle Entité-Association (rectangles, ovales, identifiants soulignés, cardinalités `min,max`, rôles, associations multiples).
- `Documentation/Cours/Cours124-142.pdf` (slides 124–142 / 215, Pr K. Smaïli) : Modèle relationnel, dépendances fonctionnelles, clés minimales, passage E/A → relationnel en 3 étapes, contraintes d'intégrité, axiomes d'Armstrong.
- Énoncé du projet (4 pages, Pr K. Smaïli et A. Laggoun, L3 MIAGE 2026–2027).

---

## 2. Matrice des exigences

### Partie I — B-arbre (Énoncé p. 1 + `Cours1-39.pdf` slides 15–39)

| ID | Exigence | Source | Critère de validation | Statut |
|---|---|---|---|---|
| P1-01 | Collecter un jeu de données public d'au moins 10 000 enregistrements | Énoncé p. 1 | `Partie-1-B-Arbre/data/codes_postaux_france.csv` (39 192 lignes, 35 007 clés INSEE, SHA-256 vérifié) | **Fait** |
| P1-02 | Écrire personnellement le programme B-arbre (maîtrisé ligne par ligne) | Énoncé p. 1 | Implémentation personnelle dans `btree.py` et `loader.py` | **En cours (intervention perso)** |
| P1-03 | Convention du cours : $n=2$, max $2n=4$ clés, max $2n+1=5$ enfants, min $n=2$ clés hors racine | Cours1-39 slides 16–17, 31 | Vérificateur d'invariants (`verifier_proprietes`) | En attente impl. perso |
| P1-04 | Clés ordonnées et séparation `gauche < clé < droite` | Cours1-39 slide 17 | `parcours_ordonne()` strictement trié | En attente impl. perso |
| P1-05 | Toutes les feuilles au même niveau (équilibrage) | Cours1-39 slides 16–24 | `verifier_proprietes()` | En attente impl. perso |
| P1-06 | Insertion avec division après débordement ($2n+1$), remontée de la médiane, division racine | Cours1-39 slides 19–24 | `test_btree_etape1.py` (reproduction exacte slides 18–24) | En attente impl. perso |
| P1-07 | Recherche existante/inexistante et gestion documentée des clés dupliquées | Énoncé p. 1 + D-03 | `test_btree_etape1.py` & `test_btree_complet.py` | En attente impl. perso |
| P1-08 | Lecture CSV, affichage, parcours, hauteur, comptage pages, invariants, benchmarks | Consignes projet | `test_btree_complet.py` + `benchmark.py` exécutés | En attente impl. perso |
| P1-09 | Rapport de la Partie I rédigé en anglais | Énoncé p. 1 | Sections 1–4 du rapport en anglais (`Rapport/sections/02..05`) | **En cours (structure & théorie rédigées)** |
| P1-10 | Soutenance de la Partie I présentée en anglais | Énoncé p. 1 | `Soutenance/PEDAGOGIE.md` (Q&R anglais prêtes) | **En cours** |
| P1-11 | *(Optionnel)* Suppression avec remplacement de séparateur et consolidation | Cours1-39 slides 25–38 | Bonus si planning libre après validation complète | Optionnel |

### Partie II — Base de données des CSE (Énoncé p. 1–4 + `Cours67-84.pdf` + `Cours124-142.pdf`)

| ID | Exigence | Source | Critère de validation | Statut |
|---|---|---|---|---|
| P2-01 | Analyse complète (20 règles de gestion, contraintes, hypothèses) | Énoncé p. 1–3 | `Partie-2-Conception/01_analyse_regles_gestion.md` | **Fait** |
| P2-02 | Modèle E/A graphique strictement conforme au cours (sans duplication d'identité) | Énoncé p. 3 §6.1 + Cours67-84 | `schema_ea.pdf` (15 entités, 25 associations, inspecté) | **Fait** |
| P2-03 | Passage au modèle relationnel (`Cours124-142.pdf`, slides 132–142) | Énoncé p. 4 §6.2 | `03_modele_relationnel.md` (21 relations en 3FN/BCNF) | **Fait** |
| P2-04 | Implémentation PostgreSQL 14 + contraintes, triggers, vues confidentialité | Énoncé p. 4 §6.3 | `01_creation.sql`, `02_contraintes.sql` exécutés sans erreur | **Fait** |
| P2-05 | Peuplement cohérent (Nancy, Grenoble, Paris, Georges Dupont 2018, 2022–2026) | Énoncé p. 4 §6.4 | `03_insertion.sql` exécuté sans erreur | **Fait** |
| P2-06 | Exécution réelle des 7 requêtes SQL (`a`–`g`) et tests automatisés | Énoncé p. 4 §6.4 | `04_requetes.sql`, `05_tests.sql`, preuves dans `resultats_*.txt` | **Fait** |
| P2-07 | Conservation 12 ans et confidentialité (classements, votes président, rapports, stats) | Énoncé p. 3 §5 | Triggers de rétention + 6 vues testés dans `05_tests.sql` | **Fait** |

---

## 3. Planning sur 5 jours (15 heures)

| Jour | Objectifs | État |
|---|---|---|
| **Jour 1** | Environnement, sources, dataset 39 192 lignes, squelettes/tests/benchmark Partie I | **Fait** (sauf implémentation perso `btree.py`) |
| **Jour 2** | Implémentation perso B-arbre + tests + benchmarks + finalisation Partie I du rapport | **Prochaine étape prioritaire** |
| **Jour 3** | Analyse métier + dictionnaire + schéma E/A graphique vectoriel (notation cours) | **Fait (anticipé)** |
| **Jour 4** | Modèle relationnel + scripts PostgreSQL `01` à `03` + triggers et vues | **Fait (anticipé)** |
| **Jour 5** | 7 requêtes SQL + tests BDD (fait), intégration finale Partie I au PDF, répétition soutenance | **Partie II faite ; reste finalisation Partie I + soutenance** |
