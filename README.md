# Projet de Base de Données — L3 MIAGE (2026–2027)

**Université de Lorraine — IDMC** | Enseignants : Pr K. Smaïli et A. Laggoun  
**Dépôt GitHub** : `https://github.com/Soufianeerd/projetBDDL3` (branche `main`)  
**Réalisation** : Projet individuel, mené à terme et vérifié localement.

## Contenu du projet

1. **Partie I — B-arbre en Python (`Partie-1-B-Arbre/`)** *(10 / 10 tests Python réussis)*
   - Jeu de données public réel : `Partie-1-B-Arbre/data/codes_postaux_france.csv` (La Poste / `data.gouv.fr`, Licence Ouverte v2.0, **39 192 enregistrements**, **35 007 clés `#Code_commune_INSEE` distinctes**, 2 298 communes multi-lignes dont Nancy `54395` et Metz `57463`).
   - Implémentation Python standard (`btree.py`, `loader.py`) : ordre $n = 2$ par défaut (au plus $2n = 4$ clés et $2n + 1 = 5$ enfants, au moins $n = 2$ clés hors racine, division après débordement avec promotion de la médiane, listes d'enregistrements par clé pour les doublons).
   - Validation et mesures : `tests/test_btree_etape1.py` (6/6 OK), `tests/test_btree_complet.py` (4/4 OK), `demo.py` (`results_demo.txt`), `benchmark.py` (`results_benchmark.txt` : chargement en 0,237 s à $n = 2$, $h = 9$, 17 500 pages, remplissage 50,01 % lié au tri natif du CSV, recherche moyenne en RAM à 2,46 µs contre 1 668,57 µs séquentiel $\approx 678\times$), et graphiques vectoriels (`plot_benchmarks.py` → `Rapport/figures/perf_scaling.pdf`, `perf_orders.pdf`).

2. **Partie II — Base de données des CSE (`Partie-2-Conception/`)** *(21 / 21 tests PostgreSQL 14.17 réussis)*
   - Analyse des 20 règles de gestion (`01_analyse_regles_gestion.md`) et dictionnaire des données (`02_dictionnaire_donnees_et_ea.md`).
   - Modèle Entité-Association (`modeles/schema_ea.pdf` et version harmonisée `Rapport/figures/schema_ea.pdf`) : **16 entités, 26 associations**.
   - Modèle relationnel (`03_modele_relationnel.md`) : **22 relations métier** vérifiées (18 strictement en BCNF — tout déterminant de DF non triviale est une superclé —, 3 à attribut temporel dérivé verrouillé par contrainte SQL, 1 en 3FN) + 1 table technique de sécurité `compte_utilisateur` = **23 tables physiques**.
   - Scripts PostgreSQL 14 (`sql/01_creation.sql` à `05_tests.sql`, `sql/run_all_pg14.sh`) peuplés avec un **jeu de données fictif de test** (59 personnes, 5 mandats complets, 2018–2026) : contraintes déclaratives, index partiels, déclencheurs PL/pgSQL, confidentialité par `session_user` et vues `SECURITY BARRIER` sur 5 comptes `psql -U`, résultats des **7 requêtes SQL** (`sql/resultats_requetes.txt`) et des **21 tests** (`sql/resultats_tests.txt`).

3. **Rapport LaTeX (`Rapport/`) et Soutenance (`Soutenance/`)**
   - `Rapport/main.tex` → `Rapport/main.pdf` (**25 pages**, 100 % en français, charte bleu pétrole IDMC `#005C64` avec logos originaux IDMC et Université de Lorraine, 6 schémas TikZ B-arbre, 2 vues E/A partielles, schéma E/A complet en paysage via `pdflscape`, extraits Python/SQL, graphiques réels et Annexe B complète des 54 lignes de la requête `d)`). Planche-contact globale : `Rapport/planche_contact.pdf`.
   - `Soutenance/presentation.tex` → `Soutenance/presentation.pdf` (**14 diapositives Beamer 16:9**, charte IDMC `#005C64` sur fond blanc, logos originaux, schémas TikZ et graphiques du rapport, durée cible 17 min 30).
   - `Soutenance/SCRIPT_ORAL_COMPLET.md` : script oral complet slide par slide (14 diapositives, version anglaise + traduction française pour l'apprentissage, minutage exact de 17 min 30 et 12 questions probables du jury avec réponses expliquées).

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

- [PLAN.md](PLAN.md) : Matrice des exigences et état d'avancement.
- [AVANCEMENT.md](AVANCEMENT.md) : Journal chronologique des séances et vérifications.
- [DECISIONS.md](DECISIONS.md) : Décisions techniques validées et hypothèses.
- [TESTS.md](TESTS.md) : Plan de tests et résultats réellement exécutés (10/10 Python + 21/21 PostgreSQL 14).
