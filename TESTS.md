# Plan et journal des tests

> **Règle absolue** : aucun résultat n'est marqué « Réussi » tant qu'il n'a pas été réellement exécuté et vérifié.

## Partie I — B-arbre (`Partie-1-B-Arbre/tests/`)

| ID | Scénario de test | Statut | Détails / Preuve |
|---|---|---|---|
| T-B01 | Arbre vide (recherche, parcours, hauteur, comptage pages, invariants) | En attente impl. perso | `test_btree_etape1.py` & `test_btree_complet.py` prêts |
| T-B02 | Première insertion | En attente impl. perso | `test_btree_etape1.py` |
| T-B03 | Insertion dans une page non pleine | En attente impl. perso | `test_btree_etape1.py` |
| T-B04 | Débordement feuille + remontée médiane (slides 19–22 : `O`, `S`) | En attente impl. perso | `test_btree_etape1.py` |
| T-B05 | Division de la racine (slides 23–24 : `W`) | En attente impl. perso | `test_btree_etape1.py` |
| T-B06 | Divisions successives en cascade (hauteur $\ge 3$) | En attente impl. perso | `test_btree_complet.py` |
| T-B07 | Recherche existante (racine, interne, feuille) | En attente impl. perso | `test_btree_complet.py` |
| T-B08 | Recherche inexistante | En attente impl. perso | `test_btree_complet.py` |
| T-B09 | Gestion des clés dupliquées (D-03) | En attente impl. perso | `test_btree_etape1.py` & `test_btree_complet.py` |
| T-B10 | Insertion des 39 192 enregistrements (`codes_postaux_france.csv`) | En attente impl. perso | `test_btree_complet.py` |
| T-B11 | Vérification complète de l'équilibrage et des invariants | En attente impl. perso | `test_btree_complet.py` |
| T-B12 | Vérification de l'intégrité des données (35 007 clés / 39 192 lignes) | En attente impl. perso | `test_btree_complet.py` |

## Partie II — Base de données CSE (`Partie-2-Conception/sql/`) — **EXÉCUTÉ SOUS POSTGRESQL 14.17**

Preuves authentiques enregistrées le `2026-12-03` via `Partie-2-Conception/sql/run_all_pg14.sh` :
- `Partie-2-Conception/sql/resultats_requetes.txt`
- `Partie-2-Conception/sql/resultats_tests.txt`
- `Partie-2-Conception/sql/inventaire_tables.txt`

| ID | Scénario vérifié | Statut | Résultat réel observé |
|---|---|---|---|
| T-SQL-DDL | Exécution `01_creation.sql` + `02_contraintes.sql` + `03_insertion.sql` | **Réussi** | 21 tables créées et peuplées sans erreur (`ON_ERROR_STOP=1`) |
| T-DB01 | Parité 24 titulaires (12 `PR_DR` + 12 `MC_CR`) à Nancy et Grenoble | **Réussi** | 12/12 à Nancy (mandat 3) et 12/12 à Grenoble (mandat 4) |
| T-DB02 | Double avis négatif → `admis_audition = FALSE` automatique (RG-16) | **Réussi** | Candidature 14 (Hugo Lefevre) exclue automatiquement |
| T-DB03 | Rejet doublon de candidature (`UNIQUE id_personne, id_poste`) | **Réussi** | `unique_violation` levée |
| T-DB04 | Rejet d'un rang de classement $> 5$ (`CHECK`) | **Réussi** | `check_violation` levée |
| T-DB05 | Rejet d'un Assesseur qui n'est pas `MC` (RG-12) | **Réussi** | Rejeté par `trg_verif_siege` |
| T-DB06 | Rejet d'un suppléant de collège différent du titulaire (RG-13) | **Réussi** | Rejeté par `trg_verif_supplee` |
| T-DB07 | Formation restreinte PR (12) : rejet d'un rapporteur `MC` sur poste `PR` (RG-11) | **Réussi** | Rejeté par `trg_verif_rapport` (`RG-11`) |
| T-DB08 | Rejet d'un 3e rapport sur une même candidature (RG-16) | **Réussi** | Rejeté par `trg_verif_rapport` (`RG-16`) |
| T-DB09 | Formation restreinte PR (12) : rejet de 13 voix sur un tour `PR` (RG-11) | **Réussi** | Rejeté par `trg_verif_obtient_voix` (`RG-11`) |
| T-DB10 | Rejet du classement d'un candidat non admis à l'audition (RG-16) | **Réussi** | Rejeté par `trg_verif_candidature` (`RG-16`) |
| T-DB11 | Rejet de la suppression d'un poste de moins de 12 ans (RG-19) | **Réussi** | Rejeté par `trg_conservation_poste` (`RG-19`) |
| T-DB12 | Rejet d'un doctorant sans HDR candidat sur un poste `PR` (RG-07) | **Réussi** | Rejeté par `trg_verif_candidature` (`RG-07`) |
| T-DB13 | Présence d'universitaires (PR/MC) et d'extérieurs dans les CSE (RG-10) | **Réussi** | Vérifié sur Nancy (mandat 3) et Grenoble (mandat 4) |
| T-DB14 | Rejet d'un poste dont l'année est hors période du mandat (RG-09) | **Réussi** | Rejeté par `trg_verif_poste_mandat` (`RG-09`) |
| T-DB15 | Rejet d'un non-membre de CSE en réunion (RG-15) | **Réussi** | Rejeté par `trg_verif_participe_reunion` (`RG-15`) |
| T-REQ-a..g | Exécution des 7 requêtes obligatoires (`04_requetes.sql`) | **Réussi** | a: 5 MC (sans doublon), b: 3 MC, c: 3 pub. 2018, d: 54 lig., e: 4 communs, f: 2 classés 2018, g: 12 classés 2022–2026 |
| T-VUES | Vues confidentialité (`v_detail_votes_president`) & statistiques (`v_statistiques_recrutement`) | **Réussi** | 14 lignes de votes détaillés, 10 agrégats statistiques |
