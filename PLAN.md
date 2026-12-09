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
| P1-01 | Collecter un jeu de données public d'au moins 10 000 enregistrements | Énoncé p. 1 | `Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv` (136 189 matchs joués, 990 joueurs, 30 franchises, Kaggle `CC0`, SHA-256 vérifié) | **Fait** |
| P1-02 | Implémenter le programme B-arbre en Python (10 méthodes `BArbre` + `charger_csv` multi-stratégies A/B/C) | Énoncé p. 1 | `Partie-1-B-Arbre/btree.py`, `loader.py`, `nba_analytics.py`, `nba_explorer.py` complets et vérifiés (10/10 tests) | **Fait** |
| P1-03 | Convention du cours : $n=2$, max $2n=4$ clés, max $2n+1=5$ enfants, min $n=2$ clés hors racine | Cours1-39 slides 16–17, 31 | `verifier_proprietes()` : `True`, `0` erreur sur 136 189 lignes (Stratégies A/B/C) | **Fait** |
| P1-04 | Clés ordonnées et séparation `gauche < clé < droite` | Cours1-39 slide 17 | `parcours_ordonne()` strictement trié sur 990 / 2 823 / 136 189 clés | **Fait** |
| P1-05 | Toutes les feuilles au même niveau (équilibrage) | Cours1-39 slides 16–24 | `verifier_proprietes()` : profondeur uniforme ($h=5, 6, 10$ à $n=2$) | **Fait** |
| P1-06 | Insertion avec division après débordement ($2n+1$), remontée de la médiane, division racine | Cours1-39 slides 19–24 | `test_btree_etape1.py` (6/6 OK, trace exacte `O`, `S`, `W`) | **Fait** |
| P1-07 | Recherche existante/inexistante et gestion documentée des clés répétées | Énoncé p. 1 + D-03 | `test_btree_etape1.py` & `test_btree_complet.py` (10/10 OK, LeBron/Curry/Wembanyama/inexistant) | **Fait** |
| P1-08 | Lecture CSV, affichage, parcours, hauteur, comptage pages, invariants, benchmarks et graphiques | Consignes projet | `demo.py`, `nba_explorer.py`, `benchmark.py`, `plot_benchmarks.py` exécutés (`results_*.txt`, 4 figures PDF) | **Fait** |
| P1-09 | Rédaction du rapport approfondi intégralement en anglais (≤ 50 pages annexes comprises) | Énoncé p. 1 / Version finale EN | `Rapport/main.pdf` (**49 pages**, 100 % anglais, 14 sections + intro/concl./biblio/annexes A–C, 0 erreur, 0 warning, 0 overfull box, schémas & graphiques EN) | **Fait** |
| P1-10 | Soutenance intégrale en anglais (14 slides + script oral 18 min avec démos) | Énoncé p. 1 / Version finale EN | `Soutenance/presentation.pdf` (14 slides 16:9 EN, 0 warning) + `Soutenance/English/` (scripts complet & simplifié 18 min) + `Soutenance/Revision/` + guides d'examen FR | **Fait** |
| P1-11 | *(Optionnel)* Suppression avec remplacement de séparateur et consolidation | Cours1-39 slides 25–38 | Expliquée à l'oral (`ORAL_ANGLAIS_PARTIE1.md` Q8) | Optionnel |

### Partie II — Base de données des CSE (Énoncé p. 1–4 + `Cours67-84.pdf` + `Cours124-142.pdf`)

| ID | Exigence | Source | Critère de validation | Statut |
|---|---|---|---|---|
| P2-01 | Analyse complète (20 règles de gestion, contraintes, hypothèses) | Énoncé p. 1–3 | `Partie-2-Conception/01_analyse_regles_gestion.md` | **Fait** |
| P2-02 | Modèle E/A graphique strictement conforme au cours (sans duplication d'identité) | Énoncé p. 3 §6.1 + Cours67-84 | `schema_ea.pdf` (16 entités, 26 associations, inspecté visuellement) | **Fait** |
| P2-03 | Passage au modèle relationnel (`Cours124-142.pdf`, slides 132–142) | Énoncé p. 4 §6.2 | `03_modele_relationnel.md` (22 relations métier : 18 BCNF, 2 en 2FN\*, 2 en 1FN\* verrouillées en SQL) | **Fait** |
| P2-04 | Implémentation PostgreSQL 14 + contraintes, triggers, vues confidentialité anti-usurpation | Énoncé p. 4 §6.3 | `01_creation.sql`, `02_contraintes.sql` (23 tables physiques, `session_user`) | **Fait** |
| P2-05 | Peuplement cohérent (Nancy, Grenoble, Paris, Georges Dupont 2018, 2022–2026) | Énoncé p. 4 §6.4 | `03_insertion.sql` exécuté sans erreur | **Fait** |
| P2-06 | Exécution réelle des 7 requêtes SQL (`a`–`g`) et tests automatisés | Énoncé p. 4 §6.4 | `04_requetes.sql`, `05_tests.sql` : **21 / 21 tests réussis**, `resultats_*.txt` | **Fait** |
| P2-07 | Conservation 12 ans et confidentialité (classements, votes président, rapports, stats) | Énoncé p. 3 §5 | Triggers sur 8 tables + vues `SECURITY BARRIER` + 5 connexions `psql -U` | **Fait** |

---

## 3. Planning sur 5 jours (15 heures) — **100 % RÉALISÉ**

| Jour | Objectifs | État |
|---|---|---|
| **Jour 1** | Environnement, sources, dataset 39 192 lignes, squelettes/tests/benchmark Partie I | **Fait** |
| **Jour 2** | Implémentation B-arbre (10 méthodes) + 10/10 tests + démo + benchmarks + graphiques | **Fait** |
| **Jour 3** | Analyse métier + dictionnaire + schéma E/A graphique vectoriel (notation cours) | **Fait** |
| **Jour 4** | Modèle relationnel + scripts PostgreSQL `01` à `03` + triggers + anti-usurpation | **Fait** |
| **Jour 5** | 7 requêtes SQL + 21/21 tests BDD, rapport LaTeX 30 p., soutenance Beamer 14 slides | **Fait** |
