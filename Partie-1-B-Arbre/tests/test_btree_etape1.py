"""Stage 1 unit tests: core B-tree mechanics (domain-independent + NBA duplicate key).

Preserves all original core tests, including the O, S, W split sequence,
and updates the duplicate-key test to use NBA player_id 2544 (LeBron James).
"""

from __future__ import annotations

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parents[1]))

from btree import BArbre, Page


class TestBArbreEtape1(unittest.TestCase):
    def test_01_arbre_vide(self) -> None:
        arbre = BArbre(ordre=2)
        self.assertIsNone(arbre.rechercher("A"))
        self.assertEqual(arbre.racine.cles, [])
        self.assertTrue(arbre.racine.est_feuille)

    def test_02_premiere_insertion_et_recherche(self) -> None:
        arbre = BArbre(ordre=2)
        arbre.inserer(2544, {"player_name": "LeBron James", "points": 28})
        res = arbre.rechercher(2544)
        self.assertIsNotNone(res)
        self.assertEqual(len(res), 1)
        self.assertEqual(res[0]["player_name"], "LeBron James")
        self.assertIsNone(arbre.rechercher(999999))

    def test_03_insertion_page_non_pleine_ordre_maintenu(self) -> None:
        arbre = BArbre(ordre=2)
        for cle in ["U", "G", "M", "B"]:
            arbre.inserer(cle, cle)
        self.assertEqual(arbre.racine.cles, ["B", "G", "M", "U"])
        self.assertTrue(arbre.racine.est_feuille)

    def test_04_division_racine_premier_debordement(self) -> None:
        arbre = BArbre(ordre=2)
        for cle in ["B", "G", "M", "U", "D"]:
            arbre.inserer(cle, cle)
        self.assertFalse(arbre.racine.est_feuille)
        self.assertEqual(arbre.racine.cles, ["G"])
        self.assertEqual(arbre.racine.enfants[0].cles, ["B", "D"])
        self.assertEqual(arbre.racine.enfants[1].cles, ["M", "U"])

    def test_05_sequence_insertions_o_s_w(self) -> None:
        """Reproduces step-by-step insertions of O, S, and W at order n = 2."""
        arbre = BArbre(ordre=2)
        racine = Page(est_feuille=False)
        racine.cles = ["G", "M", "U"]
        racine.valeurs = [["G"], ["M"], ["U"]]

        f0, f1, f2, f3 = Page(True), Page(True), Page(True), Page(True)
        f0.cles, f0.valeurs = ["B", "D", "E"], [["B"], ["D"], ["E"]]
        f1.cles, f1.valeurs = ["H", "J"], [["H"], ["J"]]
        f2.cles, f2.valeurs = ["N", "R", "T"], [["N"], ["R"], ["T"]]
        f3.cles, f3.valeurs = ["V", "X", "Y", "Z"], [["V"], ["X"], ["Y"], ["Z"]]
        racine.enfants = [f0, f1, f2, f3]
        arbre.racine = racine

        arbre.inserer("O", "O")
        self.assertEqual(arbre.racine.cles, ["G", "M", "U"])
        self.assertEqual(arbre.racine.enfants[2].cles, ["N", "O", "R", "T"])

        arbre.inserer("S", "S")
        self.assertEqual(arbre.racine.cles, ["G", "M", "R", "U"])
        self.assertEqual(arbre.racine.enfants[2].cles, ["N", "O"])
        self.assertEqual(arbre.racine.enfants[3].cles, ["S", "T"])

        arbre.inserer("W", "W")
        self.assertEqual(arbre.racine.cles, ["R"])
        self.assertEqual(arbre.racine.enfants[0].cles, ["G", "M"])
        self.assertEqual(arbre.racine.enfants[1].cles, ["U", "X"])
        self.assertEqual(arbre.racine.enfants[1].enfants[1].cles, ["V", "W"])
        self.assertEqual(arbre.racine.enfants[1].enfants[2].cles, ["Y", "Z"])

    def test_06_cles_dupliquees_nba(self) -> None:
        """Inserting multiple games for the same NBA player_id appends without key duplication."""
        arbre = BArbre(ordre=2)
        arbre.inserer(2544, {"game_id": "22300001", "points": 21})
        arbre.inserer(2544, {"game_id": "22300076", "points": 35})
        arbre.inserer(1641705, {"game_id": "22300072", "points": 15})
        res = arbre.rechercher(2544)
        self.assertIsNotNone(res)
        self.assertEqual(len(res), 2)
        self.assertEqual([r["points"] for r in res], [21, 35])
        self.assertEqual(arbre.racine.cles, [2544, 1641705])


if __name__ == "__main__":
    unittest.main(verbosity=2)
