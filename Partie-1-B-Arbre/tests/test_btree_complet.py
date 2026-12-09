"""Full test suite for BArbre, invariant verifier robustness, and NBA dataset
indexing across Strategies A (player_id), B (player_id, season), and
C (player_id, game_id) on 136,189 authentic box scores.
"""

from __future__ import annotations

import random
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from btree import BArbre, Page
from loader import CHEMIN_CSV_DEFAUT, construire_index_depuis_liste, lire_enregistrements_nba
from nba_analytics import compute_player_summary


class TestBArbreCompletNBA(unittest.TestCase):
    def test_01_arbre_vide_observations(self) -> None:
        arbre = BArbre(ordre=2)
        self.assertEqual(arbre.hauteur(), 0)
        self.assertEqual(arbre.compter_pages(), 1)
        self.assertEqual(arbre.parcours_ordonne(), [])
        self.assertIn("Level 0 : []", arbre.afficher())
        ok, errs = arbre.verifier_proprietes()
        self.assertTrue(ok, f"Unexpected errors on empty tree: {errs}")

    def test_02_divisions_successives_et_invariants(self) -> None:
        rng = random.Random(42)
        cles = list(range(1, 501))
        rng.shuffle(cles)

        arbre = BArbre(ordre=2)
        for c in cles:
            arbre.inserer(c, {"id": c})

        self.assertGreaterEqual(arbre.hauteur(), 3)
        self.assertEqual([k for k, _ in arbre.parcours_ordonne()], sorted(cles))
        ok, errs = arbre.verifier_proprietes()
        self.assertTrue(ok, f"Invariant violations: {errs}")

    def test_03_robustesse_controleur_invariants(self) -> None:
        """Verify that verifier_proprietes() detects deliberately injected violations."""
        arbre = BArbre(ordre=2)
        for k in [10, 20, 30, 40, 50, 60, 70]:
            arbre.inserer(k, k)
        ok, _ = arbre.verifier_proprietes()
        self.assertTrue(ok)

        # Violation 1: unsorted keys inside a leaf
        arbre.racine.enfants[0].cles.reverse()
        ok1, errs1 = arbre.verifier_proprietes()
        self.assertFalse(ok1)
        self.assertTrue(any("ordonnées" in e for e in errs1))
        arbre.racine.enfants[0].cles.reverse()

        # Violation 2: underflow on a non-root page (< n keys)
        saved_k = arbre.racine.enfants[0].cles.pop()
        saved_v = arbre.racine.enfants[0].valeurs.pop()
        ok2, errs2 = arbre.verifier_proprietes()
        self.assertFalse(ok2)
        self.assertTrue(any("sous-remplissage" in e for e in errs2))
        arbre.racine.enfants[0].cles.append(saved_k)
        arbre.racine.enfants[0].valeurs.append(saved_v)

        # Violation 3: unbalanced leaf depths
        extra_leaf = Page(est_feuille=True)
        extra_leaf.cles, extra_leaf.valeurs = [1, 2], [[1], [2]]
        arbre.racine.enfants[0].est_feuille = False
        arbre.racine.enfants[0].enfants = [extra_leaf, Page(True), Page(True)]
        ok3, errs3 = arbre.verifier_proprietes()
        self.assertFalse(ok3)
        self.assertTrue(any("profondeurs" in e for e in errs3))

    def test_04_nba_dataset_strategies_a_b_c_et_integrite(self) -> None:
        """Full validation on 136,189 authentic NBA box scores across A, B, and C."""
        records = lire_enregistrements_nba(CHEMIN_CSV_DEFAUT)
        self.assertEqual(len(records), 136189)

        # Strategy A: player_id (990 distinct keys)
        idx_a = construire_index_depuis_liste(records, strategie="A", ordre=2)
        ok_a, errs_a = idx_a.verifier_proprietes()
        self.assertTrue(ok_a, f"Strategy A errors: {errs_a}")
        parcours_a = idx_a.parcours_ordonne()
        self.assertEqual(len(parcours_a), 990)
        self.assertEqual(sum(len(v) for _, v in parcours_a), 136189)

        # Verify featured players
        lebron = idx_a.rechercher(2544)
        curry = idx_a.rechercher(201939)
        wemby = idx_a.rechercher(1641705)
        self.assertEqual(len(lebron), 333)
        self.assertEqual(len(curry), 374)
        self.assertEqual(len(wemby), 117)
        self.assertIsNone(idx_a.rechercher(999999999))

        # Global FG% sanity check (total made / total attempted)
        s_curry = compute_player_summary(curry)
        self.assertAlmostEqual(
            s_curry["fg3_pct"],
            100.0 * s_curry["fg3_made"] / s_curry["fg3_attempted"],
            places=6,
        )

        # Strategy B: (player_id, season) (2,823 distinct keys)
        idx_b = construire_index_depuis_liste(records, strategie="B", ordre=2)
        ok_b, errs_b = idx_b.verifier_proprietes()
        self.assertTrue(ok_b, f"Strategy B errors: {errs_b}")
        parcours_b = idx_b.parcours_ordonne()
        self.assertEqual(len(parcours_b), 2823)
        self.assertEqual(sum(len(v) for _, v in parcours_b), 136189)
        self.assertEqual(len(idx_b.rechercher((1641705, "2023-2024"))), 71)
        self.assertEqual(len(idx_b.rechercher((1641705, "2024-2025"))), 46)
        self.assertIsNone(idx_b.rechercher((1641705, "2020-2021")))

        # Strategy C: (player_id, game_id) (136,189 unique keys, 0 duplicates)
        idx_c = construire_index_depuis_liste(records, strategie="C", ordre=2)
        ok_c, errs_c = idx_c.verifier_proprietes()
        self.assertTrue(ok_c, f"Strategy C errors: {errs_c}")
        parcours_c = idx_c.parcours_ordonne()
        self.assertEqual(len(parcours_c), 136189)
        self.assertTrue(all(len(v) == 1 for _, v in parcours_c))

        # Cross-check 500 sampled rows against Strategy C
        step = len(records) // 500
        for row in records[::step][:500]:
            hit = idx_c.rechercher((row["player_id"], row["game_id"]))
            self.assertIsNotNone(hit)
            self.assertEqual(len(hit), 1)
            self.assertEqual(hit[0]["points"], row["points"])


if __name__ == "__main__":
    unittest.main(verbosity=2)
