"""Tests unitaires — Étape 1 : noyau du B-arbre (recherche, insertion, division).

Inclut la reproduction exacte de l'exemple du cours (Cours1-39.pdf, slides 18 à 24)
avec n = 2 (maximum 4 clés par page, minimum 2 clés hors racine).
"""

import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from btree import BArbre, Page


class TestBArbreEtape1(unittest.TestCase):
    """Vérifie le noyau du B-arbre avant passage aux 39 192 enregistrements."""

    def test_01_arbre_vide(self) -> None:
        arbre = BArbre(ordre=2)
        self.assertIsNone(arbre.rechercher("A"))
        self.assertEqual(arbre.racine.cles, [])
        self.assertTrue(arbre.racine.est_feuille)

    def test_02_premiere_insertion_et_recherche(self) -> None:
        arbre = BArbre(ordre=2)
        arbre.inserer("M", {"id": 1})
        self.assertEqual(arbre.racine.cles, ["M"])
        self.assertEqual(arbre.rechercher("M"), [{"id": 1}])
        self.assertIsNone(arbre.rechercher("A"))
        self.assertIsNone(arbre.rechercher("Z"))

    def test_03_insertion_page_non_pleine_ordre_maintenu(self) -> None:
        arbre = BArbre(ordre=2)
        for cle in ["U", "G", "M", "B"]:
            arbre.inserer(cle, cle)
        self.assertEqual(arbre.racine.cles, ["B", "G", "M", "U"])
        self.assertTrue(arbre.racine.est_feuille)

    def test_04_division_racine_premier_debordement(self) -> None:
        arbre = BArbre(ordre=2)
        for cle in ["B", "G", "M", "U", "R"]:
            arbre.inserer(cle, cle)
        self.assertFalse(arbre.racine.est_feuille)
        self.assertEqual(arbre.racine.cles, ["M"])
        self.assertEqual(len(arbre.racine.enfants), 2)
        self.assertEqual(arbre.racine.enfants[0].cles, ["B", "G"])
        self.assertEqual(arbre.racine.enfants[1].cles, ["R", "U"])

    def test_05_exemple_exact_du_cours_slides_18_a_24(self) -> None:
        """Reproduit pas à pas l'arbre de la slide 18 puis ajoute O, S, W."""
        arbre = BArbre(ordre=2)

        racine = Page(est_feuille=False)
        racine.cles = ["G", "M", "U"]
        racine.valeurs = [["G"], ["M"], ["U"]]

        f0 = Page(est_feuille=True)
        f0.cles = ["B", "D", "E"]
        f0.valeurs = [["B"], ["D"], ["E"]]

        f1 = Page(est_feuille=True)
        f1.cles = ["H", "J"]
        f1.valeurs = [["H"], ["J"]]

        f2 = Page(est_feuille=True)
        f2.cles = ["N", "R", "T"]
        f2.valeurs = [["N"], ["R"], ["T"]]

        f3 = Page(est_feuille=True)
        f3.cles = ["V", "X", "Y", "Z"]
        f3.valeurs = [["V"], ["X"], ["Y"], ["Z"]]

        racine.enfants = [f0, f1, f2, f3]
        arbre.racine = racine

        # Slide 19 : ajout de O (feuille non pleine)
        arbre.inserer("O", "O")
        self.assertEqual(arbre.racine.cles, ["G", "M", "U"])
        self.assertEqual(arbre.racine.enfants[2].cles, ["N", "O", "R", "T"])

        # Slides 20-22 : ajout de S (feuille pleine -> médiane R remonte)
        arbre.inserer("S", "S")
        self.assertEqual(arbre.racine.cles, ["G", "M", "R", "U"])
        self.assertEqual([e.cles for e in arbre.racine.enfants], [
            ["B", "D", "E"],
            ["H", "J"],
            ["N", "O"],
            ["S", "T"],
            ["V", "X", "Y", "Z"],
        ])

        # Slides 23-24 : ajout de W (feuille ET racine pleines -> X remonte puis R devient racine)
        arbre.inserer("W", "W")
        self.assertEqual(arbre.racine.cles, ["R"])
        self.assertEqual(len(arbre.racine.enfants), 2)

        gauche, droite = arbre.racine.enfants
        self.assertEqual(gauche.cles, ["G", "M"])
        self.assertEqual(droite.cles, ["U", "X"])
        self.assertEqual([e.cles for e in gauche.enfants], [
            ["B", "D", "E"],
            ["H", "J"],
            ["N", "O"],
        ])
        self.assertEqual([e.cles for e in droite.enfants], [
            ["S", "T"],
            ["V", "W"],
            ["Y", "Z"],
        ])

        for cle in "BDEGHJMNORSTUVWXYZ":
            self.assertEqual(arbre.rechercher(cle), [cle])
        self.assertIsNone(arbre.rechercher("A"))
        self.assertIsNone(arbre.rechercher("K"))
        self.assertIsNone(arbre.rechercher("Q"))

    def test_06_cles_dupliquees(self) -> None:
        """Hypothèse D-03 : une clé déjà présente cumule ses enregistrements."""
        arbre = BArbre(ordre=2)
        arbre.inserer("54395", {"commune": "NANCY", "cp": "54000"})
        arbre.inserer("54395", {"commune": "NANCY", "cp": "54100"})
        self.assertEqual(arbre.racine.cles, ["54395"])
        self.assertEqual(len(arbre.rechercher("54395")), 2)


if __name__ == "__main__":
    unittest.main(verbosity=2)
