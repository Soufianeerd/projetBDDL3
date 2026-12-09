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

## Séance 3 — Récupération des 11 fichiers iCloud, corrections d'audit et synchronisation GitHub (03/12/2026)
- **Récupération complète sans suppression d'aucun fichier original** :
  - Les 11 stubs iCloud `dataless` inaccessibles ont été déplacés dans `.icloud_dataless_backup/` (ignoré par `.gitignore`).
  - Restauration locale intégrale des 10 fichiers texte/Python (`README.md`, `PLAN.md`, `DECISIONS.md`, `01_analyse_regles_gestion.md`, `btree.py`, `loader.py`, `benchmark.py`, `README_DATA.md`, `test_btree_etape1.py`, `test_btree_complet.py`, tous vérifiés par `py_compile`).
  - Récupération du dataset officiel `Partie-1-B-Arbre/data/codes_postaux_france.csv` : empreinte SHA-256 bit-à-bit identique (`f921ac020ca3b9efebd8f0d01782555fb70d63d1ae36535109c67e4a74bd6e22`), **39 192 enregistrements** et **35 007 clés INSEE distinctes** vérifiés.
- **Corrections d'audit appliquées et re-testées sous PostgreSQL 14.17** :
  - `02_contraintes.sql` : ajout contrainte `chk_rapport_defavorable_negatif`, blocage explicite des collèges 100 % DR/CR (`RG-10`), ajout des triggers `trg_verif_poste_mandat`, `trg_verif_reunion_mandat` et `trg_verif_participe_reunion`.
  - `04_requetes.sql` : dédoublonnage propre de la requête `a)` (5 MC distincts avec `STRING_AGG` des candidatures Nancy).
  - `05_tests.sql` : suite étendue et validée à **15 / 15 tests réussis**.
  - Rapport LaTeX : 100 % anglais dans l'introduction et toute la Partie I, correction mineure dans `07_p2_ea_relationnel.tex`, mise à jour `08_p2_sql_contraintes.tex` (15/15 tests + requête `a`), coquille corrigée dans `Soutenance/PEDAGOGIE.md` ; `Rapport/main.pdf` recompilé sans erreur ni warning.

## Séance 4 — Audit complémentaire phase finale (12/12 points corrigés et validés, 03/12/2026)
- **Modèle E/A & Relationnel synchronisés** :
  - Ajout de `HistoriqueGrade` (`DetientGrade`) avec suppression de `Personne.CorpsActuel` (zéro redondance) et ajout de `DateSoutenancePrevue` sur `Diplome` (ATER) → **16 entités, 26 associations** dans `schema_ea.pdf` (inspecté visuellement), **22 relations** dans `03_modele_relationnel.md` avec démonstration table par table des DF et formes normales (18 BCNF, 3 à attribut temporel dérivé contrôlé, 1 en 3FN justifiée).
- **PostgreSQL 14.17 — 12/12 points d'audit implémentés et prouvés (21/21 tests réussis)** :
  - Confidentialité effective par rôles PostgreSQL (`role_public`, `role_candidat`, `role_membre_cse`, `role_president_cse`, `REVOKE PUBLIC`) et vues `SECURITY BARRIER` filtrées par `app.current_personne_id` (`T-DB19`..`T-DB21`).
  - Présélection non automatique (double avis négatif élimine, sinon `NULL` jusqu'à décision explicite) et exigence stricte de 2 rapporteurs distincts (`T-DB16`).
  - Validation complète des 24 titulaires (12/12), universitaires, extérieurs et bureau complet (`fn_verifier_mandat_complet`) sur les 5 mandats (`T-DB01`, `T-DB14`).
  - Contrôle des 3 réunions obligatoires et de l'ordre chronologique strict (`T-DB17`).
  - Conservation 12 ans étendue à toutes les tables historiques, dont `tour_vote` et `obtient_voix` (`T-DB11`).
  - Affectation successive après refus du 1er classé (`v_affectation_postes`, `NCY-2022-PR-01`, `T-DB18`).
  - Périmètres temporels dynamiques vérifiés sur `d)`, `e)` (`CURRENT_DATE BETWEEN ...`) et `g)` (5 années inclusives 2022–2026).
  - Script `run_all_pg14.sh` 100 % portable (`dirname "$0"`, `mktemp -d`, option `--use-existing-db`, zéro suppression de données utilisateur).
- **Rapport LaTeX** synchronisé et recompilé sans erreur ni warning (`Rapport/main.pdf`).

- **Correctifs ciblés finaux Partie II (Clôture SQL — 03/12/2026)** :
  - **Anomalie A corrigée (`session_user` + `compte_utilisateur`)** : suppression totale de `current_setting('app.current_personne_id')` au profit d'une table physique protégée `cse.compte_utilisateur` (inaccessible aux comptes applicatifs) et de 5 comptes PostgreSQL `LOGIN NOSUPERUSER` distincts (`u_cand_dupont`, `u_cand_laurent`, `u_membre_dubois`, `u_pres_nancy`, `u_pres_grenoble`), testés par connexions `psql -U` séparées avec tentatives explicites d'usurpation (`SET SESSION AUTHORIZATION`, `SET ROLE`, lecture `compte_utilisateur`) toutes rejetées.
  - **Anomalie B corrigée (zéro faux positif dans `05_tests.sql`)** : réécriture uniforme de tous les tests négatifs (dont `T-DB06` et `T-DB18`) avec drapeau `v_rejete` vérifié **hors** du bloc `EXCEPTION`.
  - Bilan SQL final : **21 / 21 tests réussis** (Partie II clôturée ; distinction explicite documentée : **22 relations métier** + 1 table technique `compte_utilisateur` = **23 tables physiques**).
- **Soutenance initialisée (`S-01`, `S-02`, `S-03`)** :
  - Support Beamer compilé : `Soutenance/presentation.tex` → `Soutenance/presentation.pdf` (Partie I en anglais, Partie II en français avec `schema_ea.pdf`, résultats B-arbre marqués en attente d'exécution).
  - Script oral anglais + 8 questions pièges de soutenance Partie I : `Soutenance/ORAL_ANGLAIS_PARTIE1.md`.

## Séance 5 — Noyau B-arbre Étape 1 validé (04/12/2026)
- Intégration dans `Partie-1-B-Arbre/btree.py` des 3 méthodes d'insertion : `inserer`, `_inserer_recursif` et `_diviser_page` (sans modifier `rechercher` ni `loader.py`).
- Validation réelle : `python3 Partie-1-B-Arbre/tests/test_btree_etape1.py` → **6 / 6 tests réussis** (arbre vide, 1re insertion, page non pleine, division racine, reproduction exacte des slides 18–24 `O`, `S`, `W`, doublons `54395`).
- Test d'ingestion réelle sur `codes_postaux_france.csv` : **39 192 enregistrements chargés** sans erreur, recherches `54395` (Nancy : `54000`, `54100`), `57463` (Metz : `57000`, `57050`, `57070`) et `99999` (`None`) vérifiées.

## Séance 6 — Clôture complète du projet (Partie I + Rapport + Soutenance, 04/12/2026)
- **Finalisation complète du B-arbre (`Partie-1-B-Arbre/btree.py`, 10/10 méthodes complètes)** :
  - Intégration des 5 dernières méthodes d'observation et d'invariants (`parcours_ordonne`, `hauteur`, `compter_pages`, `afficher`, `verifier_proprietes`) et suppression des commentaires `TODO` devenus obsolètes dans `btree.py` et `loader.py`.
  - **10 / 10 tests Python réussis** sans affaiblir aucune assertion :
    - `test_btree_etape1.py` : **6 / 6 OK** (`0.001 s`, sauvegardé dans `results_tests_etape1.txt`).
    - `test_btree_complet.py` : **4 / 4 OK** (`0.358 s`, sauvegardé dans `results_tests_complet.txt`).
  - **Démonstration réelle exécutée (`demo.py` → `results_demo.txt`)** :
    - Trace exacte du cours (`Cours1-39.pdf`, slides 18–24 : `O`, `S`, `W`) : racine `['R']`, niveau 1 `['G', 'M'] | ['U', 'X']`, 6 feuilles, $h = 3$, 9 pages, `0` erreur.
    - Jeu de données complet ($n = 2$) : **39 192 enregistrements**, **35 007 clés INSEE distinctes**, chargement en **0.2370 s**, hauteur **$h = 9$**, **17 500 pages**, `0` erreur d'invariant ; recherches Nancy (`54395` → `['54000', '54100']`), Metz (`57463` → `['57000', '57050', '57070']`), `99999` → `None`.
  - **Benchmarks reproductibles et graphiques vectoriels réels (`benchmark.py` → `results_benchmark.txt`, `plot_benchmarks.py`)** :
    - Montée en charge ($n = 2$) : `1 000` (`0.0048 s`, $h=6$) → `39 192` (`0.2722 s`, $h=9$, `17 500` pages, remplissage `50.01%`).
    - Impact de l'ordre $n \in \{2, 4, 8, 16, 32\}$ : hauteur $9 \to 3$, pages `17 500` $\to$ `1 093` ($16\times$ moins de pages), recherche `2.46 µs` ($n=2$) / `2.28 µs` ($n=4$) vs **`1 668.57 µs`** en recherche séquentielle linéaire (**$\approx 678\times$ plus rapide** à $n=2$, **$\approx 732\times$** à $n=4$).
    - Génération et inspection visuelle de `Rapport/figures/perf_scaling.pdf` et `Rapport/figures/perf_orders.pdf`.
- **Rapport LaTeX finalisé (`Rapport/main.pdf`, 30 pages)** :
  - Chapitres 3 et 4 (Partie I en anglais) complétés avec extraits authentiques de `btree.py`/`loader.py`, logs des 10/10 tests, trace `demo.py`, tableaux et graphiques réels, et analyse critique (tri natif du CSV expliquant le taux de 50,01 % et la borne haute $h=9$, compromis RAM vs disque).
  - Conclusion et annexes finalisées ; compilation `pdflatex` (3 passes) avec **0 erreur, 0 warning, 0 débordement (`Overfull`)** ; **inspection visuelle des 30 pages**.
- **Présentation Beamer et guides de soutenance finalisés (`Soutenance/presentation.pdf`, 14 diapositives)** :
  - Diapositives 7 et 8 (tests 10/10, démo réelle, graphiques vectoriels et analyse critique) et Conclusion actualisées ; compilation `pdflatex` avec **0 erreur, 0 warning, 0 débordement** ; **inspection visuelle des 14 diapositives**.
  - `Soutenance/ORAL_ANGLAIS_PARTIE1.md` et `Soutenance/PEDAGOGIE.md` mis à jour avec les chiffres mesurés et les explications des 5 méthodes de l'Étape 2.
- **Hygiène Git et suivi** :
  - Fichiers temporaires LaTeX `.nav` et `.snm` retirés du suivi Git (`git rm --cached`) et exclus par `.gitignore`.
  - `README.md`, `PLAN.md`, `TESTS.md` et `AVANCEMENT.md` synchronisés à **100 %**.

## Séance 7 — Refonte éditoriale du rapport, audit global de cohérence et reconstruction de la soutenance (05/12/2026)
- **Rapport LaTeX finalisé (`Rapport/main.pdf`, 25 pages, 0 erreur / 0 warning / 0 débordement)** :
  - Mise en page compacte `article`, logos originaux IDMC et Université de Lorraine sur fond blanc, palette bleu pétrole `#005C64`, 6 schémas TikZ B-arbre, 2 vues E/A partielles, schéma E/A complet régénéré et présenté directement en paysage (`pdflscape`), 4 extraits PostgreSQL authentiques (`01_creation.sql`, `02_contraintes.sql`) et Annexe B contenant l'intégralité des 54 lignes de la requête `d)` (données fictives).
  - Relecture intégrale des 9 sections : suppression totale des références pédagogiques au cours dans le corps du texte (sources académiques conservées en bibliographie), définitions posées avant usage, style naturel et sobre.
  - Corrections de cohérence ciblées : définition rigoureuse de la BCNF (**tout déterminant d'une DF non triviale doit être une superclé**), distinction explicite entre taux mesuré (50,01 % sur CSV trié) et rappel théorique de la littérature (~69 % non mesuré ici), présentation de `bisect` comme hypothèse à vérifier, distinction RAM vs avantages théoriques sur disque, précision exacte sur la contribution personnelle et l'assistance IA, en-tête exact `Libellé_d_acheminement` vérifié sur le CSV.
- **Audit global de cohérence vérifié sur preuves** :
  - Réexécution live des 10/10 tests Python (`test_btree_etape1.py` + `test_btree_complet.py`) et contrôle programmatique du CSV (`1 555 485` octets, `39 192` lignes, `35 007` clés INSEE, `2 298` communes multi-lignes, Nancy/Metz/`14371`).
  - Vérification croisée des sorties PostgreSQL 14.17 (`inventaire_tables.txt` : 23 tables physiques ; `resultats_requetes.txt` : 7 requêtes ; `resultats_tests.txt` : 21/21 tests).
- **Soutenance entièrement reconstruite (`Soutenance/presentation.pdf`, 14 diapositives 16:9)** :
  - Identité visuelle harmonisée avec le rapport (logos IDMC/UL, `#005C64` sur fond blanc, zéro référence aux slides/PDF du cours, zéro annonce de vidéo non demandée), réutilisant les vrais schémas TikZ, extraits Python/SQL, graphiques de benchmarks et `schema_ea.pdf`.
  - Script oral bilingue complet (`Soutenance/SCRIPT_ORAL_COMPLET.md`) aligné sur les 14 diapositives pour une durée cible de **17 min 30** (version anglaise accessible + traduction française + 12 questions probables du jury avec réponses expliquées).
  - Contrôle visuel complet par planches-contact dans `Rapport/.verification/` et `Soutenance/.verification/` (dossiers exclus par `.gitignore`).

**État global : PROJET COHÉRENT, VÉRIFIÉ ET LIVRÉ (Partie I : 10/10 tests Python ; Partie II : 21/21 tests PostgreSQL 14 ; Rapport 25 p. ; Soutenance 14 slides 16:9 + script oral EN/FR 17 min 30).**


---

## Séance finale — Version anglaise complète, démonstrations live EN, kit oral 18 min et fiches de révision (2026-12-07)

- **Rapport LaTeX intégralement en anglais (`Rapport/main.tex` → `Rapport/main.pdf`) :**
  - Traduction complète en anglais académique naturel de la couverture, table des matières, titres, 9 sections, schémas TikZ, tableaux, extraits commentés, conclusion, bibliographie et annexes (Annexe A + Annexe B 54 lignes), tout en conservant intacts tous les identifiants Python et SQL ainsi que les logos IDMC/UL et la charte `#005C64`.
  - Régénération en anglais des graphiques vectoriels (`perf_scaling.pdf`, `perf_orders.pdf` via `plot_benchmarks.py`) et du schéma E/A paysage (`Rapport/figures/schema_ea.pdf` via `build_schema_ea.py`).
  - Recompilation (`3` passes `pdflatex`) : **25 pages** (strictement $\le 50$), **0 erreur, 0 warning, 0 overfull box, 0 référence parasite au cours**. Contrôle visuel intégral sur les 5 planches-contact (`Rapport/.verification/sheet_1..5.png` et `planche_contact.png`).
- **Diaporama Beamer 16:9 intégralement en anglais (`Soutenance/presentation.tex` → `Soutenance/presentation.pdf`) :**
  - 14 diapositives harmonisées avec les 14 titres demandés, charte `#005C64` sur fond blanc, logos IDMC/UL, schémas et graphiques EN.
  - Recompilation (`2` passes `pdflatex`) : **14 slides, 0 erreur, 0 warning, 0 overfull box**. Contrôle visuel complet dans `Soutenance/.verification/slides_sheet_1..3.png` et `slides_all.png`.
- **Démonstrations en direct en anglais vérifiées localement :**
  - Python (`Partie-1-B-Arbre/demo.py` + `btree.py` `Level`) : trace `O, S, W`, 39 192 enregistrements / 35 007 clés / $h=9$ / 17 500 pages / 0 erreur d'invariant, recherches Nancy/Metz/`99999`, **10 / 10 tests Python réussis**.
  - PostgreSQL 14 (`Partie-2-Conception/sql/run_all_pg14.sh`, `04_requetes.sql`, `05_tests.sql`) : messages live en anglais, 23 tables physiques, 7 requêtes SQL, **21 / 21 tests PostgreSQL réussis** (dont anti-usurpation `session_user` sur 5 comptes `psql -U`).
- **Kit oral anglais (`Soutenance/English/`) :** `ORAL_SCRIPT.md` (18 min exactes avec démos, transitions, commandes terminal, Q&A et fiche de secours), `TECHNICAL_VOCABULARY.md`, `LIVE_DEMO.md`, `JURY_QUESTIONS.md`, `SHORT_ANSWERS.md`, `MOCK_DEFENSE.md`.
- **Fiches de révision écrites en français (`Soutenance/Revision/`) :** 11 fiches (`01_B_Arbres.md` à `11_Exercices_Corriges.md`) appuyées sur `Cours1-39.pdf`, `Cours67-84.pdf`, `Cours124-142.pdf` et `ExamBDD2012.pdf`, sans aucun contenu inventé attribué au professeur.

**État global final : VERSION ANGLAISE COMPLÈTE VÉRIFIÉE ET PRÊTE POUR LIVRAISON (Rapport EN 25 p. | Slides EN 14 p. | Démos EN Python 10/10 + PostgreSQL 21/21 | Kit oral EN 18 min | 11 fiches révision FR).**

---

## Séance d'approfondissement — Extension universitaire du rapport anglais à 44 pages (2026-12-07)

- **Analyse statistique réelle du jeu de données CSV (`Partie-1-B-Arbre/analyze_dataset.py`) :**
  - Exécution réelle sur `codes_postaux_france.csv` (`results_dataset_stats.txt`) : 39 192 lignes, 35 007 clés INSEE (1,1195 lig./clé, max 22), 6 328 codes postaux (6,1934 lig./clé, max 46), 32 709 clés uniques (93,44 %) vs 2 298 clés multi-lignes (6,56 %, couvrant 6 483 lignes dont 4 185 doublons préservés), 360 codes alphanumériques (`2A`/`2B`), 0 inversion d'ordre (`01001`..`99138`).
  - Génération du graphique vectoriel `Rapport/figures/dataset_duplicates.pdf` et contrôle visuel.
- **Refonte complète en 13 sections approfondies (`Rapport/main.tex` + `sections/00_intro.tex` à `14_conclusion_appendices.tex`) :**
  - **Partie I (Sections 1–6) :** provenance/colonnes/doublons CSV, limites des structures classiques + bornes de hauteur + exemples illustrés ordres $n \in \{1, 2, 3\}$, architecture logicielle (arborescence + schéma TikZ + classes `Page`/`BArbre`), documentation exhaustive des **10 méthodes implémentées** (code authentique, rôle, paramètres, retours, algorithme, instructions clés, cas limites, complexité) + trace 4 états `O`/`S`/`W`, fiche détaillée de chacun des **10 tests Python** + sortie `demo.py`, analyse métrique par métrique des 8 indicateurs de performance et compromis RAM vs disque.
  - **Partie II (Sections 7–13) :** domaine CSE + 6 acteurs + schéma TikZ du cycle de recrutement, 20 règles de gestion (`RG-01`..`RG-20`) séparées des hypothèses de conception, dictionnaire structuré des 16 entités / 26 associations + **5 vues E/A partielles TikZ** + schéma E/A complet paysage, transformation vers 22 relations métier + distinction de la 23e table technique `compte_utilisateur`, audit individuel de normalisation des **22 relations** (définition exacte BCNF + anomalies évitées), extraits réels des 5 scripts PostgreSQL 14 + matrice des permissions, analyse individuelle des **7 requêtes SQL** (SQL + résultats authentiques) et des **21 tests PostgreSQL** (18 métier + 3 confidentialité).
  - **Conclusion, Bibliographie et Annexes A–C :** synthèse, limites/perspectives (dont théorie de la suppression sans prétendre qu'elle est codée), déclaration transparente contribution personnelle / assistance IA, Annexe A (organisation fichiers), Annexe B (commandes reproductibles), Annexe C (54 lignes complètes de la requête `d)`).
- **Validation compilation & contrôle visuel intégral :**
  - `pdflatex` (3 passes) : **44 pages** (cible 40–45 p., strictement $\le 50$), **0 erreur, 0 warning, 0 overfull box, 0 référence parasite au cours**.
  - Inspection visuelle intégrale sur les 8 planches-contact (`Rapport/.verification/sheet_1..8.png`) et la vue d'ensemble (`Rapport/planche_contact.pdf`, grille 9×5) : correction d'un titre orphelin (Section 9), des espacements des Vues E/A partielles 1 et 2, de la pagination de la TDM sur 1 page et de l'équilibre des annexes.
  - Suppression des 9 anciens fichiers de sections obsolètes (`01_intro.tex`..`09_conclusion_biblio.tex`), réexécution des 10/10 tests Python (`OK`).

**État global final : RAPPORT UNIVERSITAIRE APPROFONDI LIVRÉ (Rapport EN 44 p. | Slides EN 14 p. | Démos EN Python 10/10 + PostgreSQL 21/21 | Kit oral EN 18 min | 11 fiches révision FR).**


---

## Séance finale NBA — Migration complète Partie I vers la NBA, approfondissement E/A → relationnel et clôture (2026-12-09)

- **Sauvegarde Git préservée :** tag et branche locale `backup-codes-postaux-9375fb7` pointant sur l'état précédent (`9375fb7`).
- **Collecte, audit et nettoyage NBA authentiques (`Partie-1-B-Arbre/prepare_nba_data.py` → `results_dataset_stats.txt`) :**
  - Source : Kaggle *Historical NBA Data and Player Box Scores* (Eoin A. Moore, v571, licence `CC0: Public Domain`).
  - Tranche chronologique ciblée de 55 Mio (`250 398` lignes brutes) filtrée sur 5 saisons complètes (`2020-2021` à `2024-2025`), excluant `11 980` matchs amicaux/All-Star et `33 341` lignes DNP (`minutes <= 0`), avec **0 doublon technique** sur `(player_id, game_id)`, **0 anomalie de tir** et normalisation `"LA Clippers"` $\to$ `"Los Angeles Clippers"` (**30 franchises**).
  - Fichier nettoyé : `Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv` (**136 189 matchs joués**, 6 454 rencontres, 990 joueurs, 24 colonnes typées, 18,12 Mio, SHA-256 archivé dans `data/README_DATA.md`).
- **Moteur B-arbre préservé (`btree.py`), chargeur multi-stratégies (`loader.py`), analyses sportives (`nba_analytics.py`) et CLI anglais (`nba_explorer.py`) :**
  - Comparaison des 3 stratégies d'indexation : **A (`player_id`, 990 clés, $h=5$, 366 pages, 67,62 %)**, **B (`(player_id, season)`, 2 823 clés, $h=6$, 1 044 pages, 67,60 %)** et **C (`(player_id, game_id)`, 136 189 clés uniques, $h=10$, 64 828 pages, 52,52 %)**.
  - Analyses sportives authentiques (`results_nba_analytics.txt`) sur LeBron James, Stephen Curry et Victor Wembanyama (dont comparaison équitable sur fenêtre commune `2023-2025` via Stratégie B, pourcentages globaux calculés depuis les totaux, record 73 PTS de Luka Doncic et 3 des 4 meilleurs matchs aux contres pour Wembanyama).
  - Interface terminal anglaise 8 options (`nba_explorer.py` + mode `--demo`), démo `demo.py` (`O, S, W` + NBA), **10 / 10 tests Python réussis** (dont injection de fautes dans `verifier_proprietes()`), benchmarks complets (`results_benchmark.txt` : jusqu'à **14 394×** en Stratégie A, optimum RAM à $n=4$ en Stratégie C à **5,22 µs** / **2 728×**, séparation recherche pure `0,47 µs` vs agrégation `2 905 µs` pour Curry) et 4 graphiques vectoriels PDF générés (`perf_scaling.pdf`, `perf_orders.pdf`, `nba_strategies_compare.pdf`, `nba_stars_evolution.pdf`).
- **Approfondissement Partie II (E/A → relationnel, normalisation, conservation 12 ans, hypothèses ATER) :**
  - Vérification stricte de l'absence de clés étrangères dans les 16 entités du modèle E/A, justification des 26 cardinalités, ajout d'un **schéma vectoriel visuel de passage E/A → relationnel** (`fig:er-to-rel`) illustrant 1:N (`Personne`–`Candidature`), N:N (`Personne`–`Publication` $\to$ `EstAuteur`) et ternaire (`Supplee`), ainsi que la justification des clés composées et `UNIQUE`.
  - Correction mathématique rigoureuse de la normalisation : **18 relations en BCNF**, **2 en 2FN\*** (`Qualification`, `Reunion`), **2 en 1FN\*** (`Mandat` et `TourVote`, DF partielles sur clés candidates composites verrouillées en SQL) ; clarification des hypothèses ATER, des limites de conservation 12 ans et de la fusion théorique B-arbre $(n-1) + n + 1 = 2n$.
  - Réexécution complète sous PostgreSQL 14.17 (`run_all_pg14.sh`) : **21 / 21 tests réussis**, 7 requêtes SQL, 23 tables physiques.
- **Livrables finaux compilés et vérifiés visuellement :**
  - Rapport anglais : `Rapport/main.pdf` (**49 pages**, $\le 50$, 0 erreur / 0 warning / 0 overfull, 0 référence résiduelle aux codes postaux en Partie I, vérifié sur planches-contact dans `Rapport/.verification/`).
  - Diaporama anglais : `Soutenance/presentation.pdf` (**14 diapositives 16:9**, 18 min démos comprises, intégrant l'exemple visuel E/A → relationnel sur la diapositive 11, vérifié dans `Soutenance/.verification/`).
  - Kit oral anglais actualisé (`Soutenance/English/*.md` + `SCRIPT_ORAL_COMPLET.md`) et 11 fiches de révision écrites françaises (`Soutenance/Revision/*.md`) actualisées sur les exemples NBA et la normalisation.

**État global final : MIGRATION NBA ET VALIDATION ACADÉMIQUE COMPLÈTES (Python 10/10 | PostgreSQL 21/21 | Rapport EN 49 p. | Slides EN 14 p. | Oral EN 18 min | Fiches écrites FR).**
