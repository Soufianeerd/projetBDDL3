# Plan et journal des tests

> **Règle absolue** : aucun résultat n'est marqué « Réussi » tant qu'il n'a pas été réellement exécuté et vérifié.

## Partie I — B-arbre (`Partie-1-B-Arbre/tests/`)

| ID | Scénario de test | Statut | Détails / Preuve |
|---|---|---|---|
| T-B01..T-B05 | Arbre vide, 1re insertion, page non pleine, débordement (`O`, `S`), division racine (`W`) | **Réussi** | `test_btree_etape1.py` : **6 / 6 tests OK** (`0.000 s`, exécuté le 04/12/2026) |
| T-B09 (noyau) | Clés dupliquées (`54395` Nancy → 2 enregistrements) | **Réussi** | `test_06_cles_dupliquees` OK dans `test_btree_etape1.py` |
| T-B06..T-B08 | Divisions en cascade ($\ge 3$), recherches existante/inexistante multi-niveaux | En attente Étape 2 | `test_btree_complet.py` (5 méthodes d'observation restantes) |
| T-B10..T-B12 | Ingestion des 39 192 enregistrements (35 007 clés), équilibrage, intégrité CSV | En attente Étape 2 | Chargement + recherches Nancy/Metz vérifiés ; invariants complets en attente de l'Étape 2 |

## Partie II — Base de données CSE (`Partie-2-Conception/sql/`) — **21 / 21 TESTS RÉUSSIS SOUS POSTGRESQL 14.17**

Preuves authentiques enregistrées le `2026-12-03` via `Partie-2-Conception/sql/run_all_pg14.sh` (instance isolée `mktemp -d`, zéro suppression de données existantes) :
- `Partie-2-Conception/sql/resultats_requetes.txt`
- `Partie-2-Conception/sql/resultats_tests.txt`
- `Partie-2-Conception/sql/inventaire_tables.txt`

| ID | Scénario vérifié | Statut | Résultat réel observé |
|---|---|---|---|
| T-SQL-DDL | `01_creation.sql` + `02_contraintes.sql` + `03_insertion.sql` (`ON_ERROR_STOP=1`) | **Réussi** | **23 tables physiques** (22 relations métier + table technique `compte_utilisateur`) créées et peuplées sans erreur |
| T-DB01 | Parité 24 titulaires (12 `PR_DR` + 12 `MC_CR`), bureau complet, universitaires et extérieurs sur les 5 mandats | **Réussi** | `fn_verifier_mandat_complet(1..5)` validé |
| T-DB02 | Double avis négatif → `admis_audition = FALSE` automatique (RG-16) | **Réussi** | Candidature 14 (Hugo Lefevre) éliminée |
| T-DB03..T-DB10 | Rejets doublon (`UNIQUE`), rang $> 5$ (`CHECK`), bureau invalide, suppléant hors collège, rapporteur MC sur PR, 3e rapport, $> 12$ voix PR, classement d'éliminé | **Réussi** | 8/8 violations rejetées avec le code métier attendu |
| T-DB11 | Conservation 12 ans complète (`poste`, `tour_vote`, `obtient_voix`) (RG-19) | **Réussi** | `DELETE` rejeté (`RG-19`) sur les 3 tables |
| T-DB12 | Éligibilité HDR + date prévisionnelle de soutenance ATER obligatoire (RG-07) | **Réussi** | Rejet doctorant sans HDR + rejet `EnCours` sans `date_soutenance_prevue` |
| T-DB13 | Historisation des grades (`MC` 2018 → `PR` 2026) + rejet chevauchement | **Réussi** | `fn_corps_a_date` exacte + chevauchement rejeté |
| T-DB14 | Rejet poste hors période du mandat (RG-09) et mandat incomplet $< 24$ titulaires (RG-10) | **Réussi** | Rejetés par `trg_verif_poste_mandat` |
| T-DB15 | Rejet d'un non-membre de CSE en réunion (RG-15) | **Réussi** | Rejeté par `trg_verif_participe_reunion` |
| T-DB16 | Présélection **non automatique** + exactement 2 rapporteurs distincts + blocage forçage après double négatif | **Réussi** | 1 rapport rejeté ; 2 favorables restent `NULL` ; forçage sur cand. 14 rejeté |
| T-DB17 | 3 réunions obligatoires et ordre chronologique `Preselection < Audition < SelectionClassement` | **Réussi** | `Audition < Preselection` rejetée ; vote à 2/3 réunions rejeté |
| T-DB18 | Affectation successive après refus du 1er classé — sans faux positif (RG-18) | **Réussi** | Drapeau `v_rejete` hors bloc `EXCEPTION` ; rang 2 bloqué par `RG-18` ; `NCY-2022-PR-01` affecté au rang 2 |
| T-DB19 | Anti-usurpation `session_user` : `u_cand_dupont` vs `u_cand_laurent` (connexions `psql -U` distinctes) | **Réussi** | `u_cand_dupont` voit ses 4 rapports, `u_cand_laurent` ses 3 rapports ; `SET SESSION AUTHORIZATION`, `SET ROLE`, `compte_utilisateur` et votes refusés |
| T-DB20 | Confidentialité `session_user=u_membre_dubois` (connexion `psql -U`) | **Réussi** | Voit les 32 rapports de sa CSE Nancy ; accès aux votes refusé (`insufficient_privilege`) |
| T-DB21 | Cloisonnement & anti-usurpation `u_pres_nancy` vs `u_pres_grenoble` (connexions `psql -U`) | **Réussi** | `u_pres_nancy` voit ses 14 votes ; `u_pres_grenoble` en voit 0 et `SET SESSION AUTHORIZATION u_pres_nancy` est refusé |
| T-REQ-a..g | 7 requêtes obligatoires (`04_requetes.sql`) avec périmètres dynamiques | **Réussi** | a: 5 MC, b: 3 MC, c: 3 pub. 2018, d: 54 lig. (mandat actif), e: 4 communs simultanés, f: 2 classés 2018, g: 13 classés 2022–2026 |
