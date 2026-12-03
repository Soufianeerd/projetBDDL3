# Journal d'avancement

## Séance 1 — Jour 1 (02/12/2026)
- Environnement vérifié : Python 3.15.2, Git 2.48.1, PostgreSQL 14.17, TeX Live 2025 (`pdflatex`).
- Lecture intégrale de `Cours1-39.pdf`, `Cours67-84.pdf`, `Cours124-142.pdf` et des 4 pages d'énoncé ; décisions D-01 à D-05 validées.
- Dataset public collecté et validé (`P1-01`) : `Partie-1-B-Arbre/data/codes_postaux_france.csv` (39 192 enregistrements, 35 007 clés INSEE, 0 anomalie, SHA-256 consigné).
- Harnais Partie I créé : `btree.py` (squelette personnel), `loader.py` (squelette personnel), `test_btree_etape1.py`, `test_btree_complet.py`, `benchmark.py`.
- Rapport LaTeX initialisé et compilé une première fois (`Rapport/main.pdf`).

## Séance 2 — Jours 3–4 anticipés sur la Partie II (03/12/2026)
- **Incident disque + iCloud résolu** : 23 Gio libérés ; fichiers `dataless` détectés lors du contrôle d'intégrité et réécrits localement pour toute la Partie II, le rapport et le suivi. *(Pense à faire clic droit → « Conserver le téléchargement » sur `Projet-BDD-L3` dans Finder pour matérialiser localement `Partie-1-B-Arbre/data/codes_postaux_france.csv` et `btree.py` avant d'exécuter Python.)*
- **Chantier 2 — Base de données CSE (TERMINÉ ET VÉRIFIÉ SOUS POSTGRESQL 14.17)** :
  - Audit exhaustif de l'énoncé : suppression du cycle transitif redondant (`Poste`/`Reunion` → `Mandat` → `CSE`), ajout de `StatutDiplome` (ATER), validation de la cohérence commission ordinaire (24 titulaires : 12 `PR_DR` + 12 `MC_CR`) vs formation restreinte `PR` (12 `PR_DR`).
  - **Schéma Entité-Association graphique vectoriel** conforme exclusivement à `Cours67-84.pdf` : `Partie-2-Conception/modeles/schema_ea.tex` → `schema_ea.pdf` (copié dans `Rapport/figures/schema_ea.pdf`), inspecté visuellement (15 entités, 25 associations, zéro chevauchement).
  - **Modèle relationnel complet** (`Partie-2-Conception/03_modele_relationnel.md`) : passage en 3 étapes (`Cours124-142.pdf`, slides 132–138), clés minimales, fusions justifiées, 21 relations en 3FN/BCNF.
  - **Scripts PostgreSQL 14** (`Partie-2-Conception/sql/01_creation.sql` à `05_tests.sql` + `run_all_pg14.sh`) exécutés intégralement sans erreur (`ON_ERROR_STOP=1`) :
    - 21 tables créées et peuplées (59 personnes, 115 sièges, 10 postes, 18 candidatures, 16 rapports, 6 tours de vote, 14 résultats de vote).
    - **7 / 7 requêtes obligatoires (`a` à `g`)** exécutées avec résultats authentiques dans `resultats_requetes.txt`.
    - **12 / 12 tests automatisés (`T-DB01` à `T-DB12`)** réussis dans `resultats_tests.txt`.
- **Chantier 3 — Rapport LaTeX** :
  - Chapitres Partie II intégralement rédigés avec figure vectorielle `schema_ea.pdf`, 21 relations, déclencheurs, résultats réels des 7 requêtes et des 12 tests ; compilation `pdflatex` vérifiée.
- **Chantier 4 — Soutenance** :
  - Guide complet créé dans `Soutenance/PEDAGOGIE.md` (traces exactes des 4 méthodes B-arbre, Q&R en anglais Partie I, cardinalités/relationnel/SQL/Q&R Partie II, exercices).

### Reste à faire (Chantier 1 — travail personnel B-arbre + finalisation rapport)
1. **Matérialiser localement** `Partie-1-B-Arbre/` dans Finder (clic droit → *Conserver le téléchargement*) si encore `dataless`.
2. **Intervention personnelle 1** : implémenter `rechercher`, `inserer`, `_inserer_recursif`, `_diviser_page` dans `Partie-1-B-Arbre/btree.py` (L60–125) → validation par `test_btree_etape1.py`.
3. **Intervention personnelle 2** : implémenter `parcours_ordonne`, `hauteur`, `compter_pages`, `afficher`, `verifier_proprietes` (`btree.py` L131–149) et `charger_csv` (`loader.py` L20–49) → validation par `test_btree_complet.py` (39 192 enregistrements) et `benchmark.py`.
4. Intégrer les extraits de code réels, sorties de tests et benchmarks de la Partie I dans `Rapport/sections/04_p1_design_impl.tex`, `05_p1_tests_perf.tex` et `09_conclusion_biblio.tex`, puis compiler le PDF final.
