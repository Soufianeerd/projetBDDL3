# Projet de Base de Données — L3 MIAGE (2026–2027)

**Université de Lorraine** — Enseignants : Pr K. Smaïli et A. Laggoun  
**Dépôt GitHub** : `https://github.com/Soufianeerd/projetBDDL3` (branche `main`)  
**Réalisation** : Projet individuel (format initial prévu pour 5 étudiants), sur 5 jours (15 h).

## Contenu du projet

1. **Partie I — B-arbre (`Partie-1-B-Arbre/`)**
   - Jeu de données public officiel : `Partie-1-B-Arbre/data/codes_postaux_france.csv` (La Poste / `data.gouv.fr`, Licence Ouverte v2.0, **39 192 enregistrements**, **35 007 clés `#Code_commune_INSEE` distinctes**).
   - Implémentation personnelle en Python (`btree.py`, `loader.py`) selon la convention du cours (`Cours1-39.pdf`, slides 16–24 et 39 : ordre $n=2$, au plus $2n=4$ clés et $2n+1=5$ sous-arbres par page, au moins $n=2$ clés hors racine, division après débordement avec remontée de la médiane).
   - Suite de tests unitaires et d'intégrité (`tests/test_btree_etape1.py`, `tests/test_btree_complet.py`) et banc de mesures reproductible (`benchmark.py`).
   - **Rapport et soutenance de la Partie I en anglais** (exigence explicite de l'énoncé).

2. **Partie II — Base de données des CSE (`Partie-2-Conception/`)** *(terminée et validée sous PostgreSQL 14.17)*
   - Analyse des besoins et 20 règles de gestion (`01_analyse_regles_gestion.md`).
   - Dictionnaire des données et schéma Entité-Association vectoriel conforme exclusivement à `Cours67-84.pdf` (`02_dictionnaire_donnees_et_ea.md`, `modeles/schema_ea.pdf`).
   - Passage au modèle relationnel conforme à `Cours124-142.pdf` (`03_modele_relationnel.md` : 21 relations en 3FN/BCNF).
   - Scripts PostgreSQL 14 (`sql/01_creation.sql` à `05_tests.sql`, `sql/run_all_pg14.sh`), résultats réels des 7 requêtes (`sql/resultats_requetes.txt`) et des tests automatisés (`sql/resultats_tests.txt`).

3. **Rapport LaTeX (`Rapport/`) et Soutenance (`Soutenance/`)**
   - `Rapport/main.tex` → `Rapport/main.pdf` compilé directement avec `pdflatex` (TeX Live 2025) : Partie I en anglais, Partie II en français.
   - `Soutenance/PEDAGOGIE.md` : guide de soutenance, Q&R anglais/français, traces des algorithmes et exercices.

## Fichiers de suivi

- [PLAN.md](PLAN.md) : Matrice des exigences et planning sur 5 jours.
- [AVANCEMENT.md](AVANCEMENT.md) : Journal d'avancement séance par séance.
- [DECISIONS.md](DECISIONS.md) : Décisions techniques validées, hypothèses et lacunes des cours.
- [TESTS.md](TESTS.md) : Plan de tests et résultats réellement exécutés.
