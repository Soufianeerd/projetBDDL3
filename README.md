# Projet de Base de Données — L3 MIAGE (2026–2027)

**Université de Lorraine** — Enseignants : Pr K. Smaïli et A. Laggoun  
**Dépôt GitHub** : `https://github.com/Soufianeerd/projetBDDL3` (branche `main`)  
**Réalisation** : Projet individuel (format initial prévu pour 5 étudiants), mené à terme et entièrement vérifié.

## Contenu du projet

1. **Partie I — B-arbre (`Partie-1-B-Arbre/`)** *(terminée et validée — 10 / 10 tests Python réussis)*
   - Jeu de données public officiel : `Partie-1-B-Arbre/data/codes_postaux_france.csv` (La Poste / `data.gouv.fr`, Licence Ouverte v2.0, **39 192 enregistrements**, **35 007 clés `#Code_commune_INSEE` distinctes**, SHA-256 vérifié).
   - Implémentation Python (`btree.py`, `loader.py`) selon la convention du cours (`Cours1-39.pdf`, slides 16–24 et 39 : ordre $n=2$, au plus $2n=4$ clés et $2n+1=5$ sous-arbres par page, au moins $n=2$ clés hors racine, division après débordement avec remontée de la médiane, 9 méthodes `BArbre` + `charger_csv`).
   - Tests unitaires et d'intégrité (`tests/test_btree_etape1.py` : 6/6 OK ; `tests/test_btree_complet.py` : 4/4 OK), démonstration (`demo.py` → `results_demo.txt`), benchmarks (`benchmark.py` → `results_benchmark.txt` : $h=9$, 17 500 pages, 2,46 µs vs 1 668,57 µs séquentiel $\approx 678\times$ plus rapide), et graphiques vectoriels (`plot_benchmarks.py` → `Rapport/figures/perf_scaling.pdf`, `perf_orders.pdf`).
   - **Rapport et soutenance de la Partie I intégralement en anglais** (exigence explicite de l'énoncé).

2. **Partie II — Base de données des CSE (`Partie-2-Conception/`)** *(terminée et validée — 21 / 21 tests PostgreSQL 14.17 réussis)*
   - Analyse des besoins et 20 règles de gestion (`01_analyse_regles_gestion.md`).
   - Dictionnaire des données et schéma Entité-Association vectoriel conforme exclusivement à `Cours67-84.pdf` (`02_dictionnaire_donnees_et_ea.md`, `modeles/schema_ea.pdf` : **16 entités, 26 associations**).
   - Passage au modèle relationnel conforme à `Cours124-142.pdf` (`03_modele_relationnel.md` : **22 relations métier** vérifiées table par table — 18 BCNF, 3 à attribut temporel dérivé sécurisé, 1 en 3FN justifiée — plus 1 table technique de sécurité `compte_utilisateur` = **23 tables physiques**).
   - Scripts PostgreSQL 14 (`sql/01_creation.sql` à `05_tests.sql`, script portable `sql/run_all_pg14.sh`), confidentialité effective anti-usurpation via `session_user` et 5 connexions `psql -U`, résultats réels des **7 requêtes obligatoires** (`sql/resultats_requetes.txt`) et des **21 tests automatisés** (`sql/resultats_tests.txt`).

3. **Rapport LaTeX (`Rapport/`) et Soutenance (`Soutenance/`)**
   - `Rapport/main.tex` → `Rapport/main.pdf` (30 pages, compilé avec `pdflatex`, 0 erreur, 0 warning, 0 débordement, chaque page inspectée visuellement) : Partie I en anglais, Partie II en français.
   - `Soutenance/presentation.tex` → `Soutenance/presentation.pdf` (14 diapositives Beamer, 0 erreur, 0 warning, 0 débordement, chaque diapositive inspectée visuellement).
   - `Soutenance/ORAL_ANGLAIS_PARTIE1.md` et `Soutenance/PEDAGOGIE.md` : script oral anglais Partie I, explications des 10 méthodes, Q&R anglais/français et exercices.

## Exécution rapide (reproductible)

```bash
# Partie I — Tests, démo, benchmarks et graphiques (Python 3)
python3 Partie-1-B-Arbre/tests/test_btree_etape1.py
python3 Partie-1-B-Arbre/tests/test_btree_complet.py
python3 Partie-1-B-Arbre/demo.py
python3 Partie-1-B-Arbre/benchmark.py
python3 Partie-1-B-Arbre/plot_benchmarks.py

# Partie II — Déploiement, 7 requêtes et 21 tests (PostgreSQL 14)
bash Partie-2-Conception/sql/run_all_pg14.sh
```

## Fichiers de suivi

- [PLAN.md](PLAN.md) : Matrice des exigences et planning sur 5 jours (100 % réalisé).
- [AVANCEMENT.md](AVANCEMENT.md) : Journal d'avancement complet séance par séance.
- [DECISIONS.md](DECISIONS.md) : Décisions techniques validées, hypothèses et lacunes des cours.
- [TESTS.md](TESTS.md) : Plan de tests et résultats réellement exécutés (10/10 Python + 21/21 PostgreSQL 14).
