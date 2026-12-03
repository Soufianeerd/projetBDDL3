"""Suite de tests complète du B-arbre (T-B01 à T-B12).

Couvre :
- Arbre vide, première insertion, page non pleine
- Débordement, division racine, divisions successives en cascade (hauteur >= 3)
- Recherche existante (racine, interne, feuille) et inexistante
- Gestion des clés dupliquées (hypothèse D-03)
- Chargement des 39 192 enregistrements réels (codes_postaux_france.csv)
- Vérification complète des invariants du B-arbre et de l'intégrité des données
"""

from __future__ import annotations

import csv
import random
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent))

from btree import BArbre
from loader import CHEMIN_CSV_DEFAUT, charger_csv


class TestBArbreComplet(unittest.TestCase):
    """Tests fonctionnels, d'invariants et d'intégrité sur 39 192 enregistrements."""

    def test_01_arbre_vide_observations(self) -> None:
        arbre = BArbre(ordre=2)
        self.assertIsNone(arbre.rechercher("54395"))
        self.assertEqual(arbre.parcours_ordonne(), [])
        self.assertEqual(arbre.hauteur(), 0)
        self.assertEqual(arbre.compter_pages(), 1)
        valide, erreurs = arbre.verifier_proprietes()
        self.assertTrue(valide, f"Erreurs inattendues sur arbre vide : {erreurs}")

    def test_02_divisions_successives_et_invariants(self) -> None:
        """Insère 500 clés mélangées et vérifie hauteur >= 3, ordre et invariants."""
        arbre = BArbre(ordre=2)
        cles = [f"K{i:04d}" for i in range(500)]
        rng = random.Random(42)
        rng.shuffle(cles)

        for cle in cles:
            arbre.inserer(cle, {"cle": cle})

        self.assertGreaterEqual(arbre.hauteur(), 3)
        valide, erreurs = arbre.verifier_proprietes()
        self.assertTrue(valide, f"Invariants violés : {erreurs}")

        parcours = arbre.parcours_ordonne()
        self.assertEqual([k for k, _ in parcours], sorted(cles))

        self.assertIsNotNone(arbre.rechercher(arbre.racine.cles[0]))
        self.assertIsNotNone(arbre.rechercher("K0000"))
        self.assertIsNotNone(arbre.rechercher("K0250"))
        self.assertIsNotNone(arbre.rechercher("K0499"))
        self.assertIsNone(arbre.rechercher("K0000_ABSENT"))
        self.assertIsNone(arbre.rechercher("A0000"))
        self.assertIsNone(arbre.rechercher("Z9999"))

        texte = arbre.afficher()
        self.assertIsInstance(texte, str)
        self.assertGreater(len(texte.strip()), 0)

    def test_03_cles_dupliquees_dans_arbre_multi_niveaux(self) -> None:
        arbre = BArbre(ordre=2)
        for i in range(60):
            cle = f"C{i % 15:02d}"
            arbre.inserer(cle, {"seq": i})

        valide, erreurs = arbre.verifier_proprietes()
        self.assertTrue(valide, f"Invariants violés avec doublons : {erreurs}")
        parcours = arbre.parcours_ordonne()
        self.assertEqual(len(parcours), 15)
        total_enr = sum(len(vals) for _, vals in parcours)
        self.assertEqual(total_enr, 60)
        self.assertEqual(len(arbre.rechercher("C00")), 4)

    def test_04_dataset_39192_enregistrements_equilibrage_et_integrite(self) -> None:
        """T-B10, T-B11, T-B12 : 39 192 enregistrements réels (codes_postaux_france.csv)."""
        self.assertTrue(CHEMIN_CSV_DEFAUT.exists(), "Dataset CSV introuvable.")

        arbre, nb_inseres = charger_csv(CHEMIN_CSV_DEFAUT, "#Code_commune_INSEE", ordre=2)
        self.assertEqual(nb_inseres, 39192)
        self.assertGreaterEqual(nb_inseres, 10000)

        valide, erreurs = arbre.verifier_proprietes()
        self.assertTrue(valide, f"Invariants violés sur le dataset complet : {erreurs[:5]}")

        parcours = arbre.parcours_ordonne()
        cles_parcours = [k for k, _ in parcours]
        self.assertEqual(cles_parcours, sorted(cles_parcours))
        self.assertEqual(len(parcours), 35007)
        self.assertEqual(sum(len(vals) for _, vals in parcours), 39192)

        nancy = arbre.rechercher("54395")
        self.assertIsNotNone(nancy)
        self.assertEqual(sorted(r["Code_postal"] for r in nancy), ["54000", "54100"])

        metz = arbre.rechercher("57463")
        self.assertIsNotNone(metz)
        self.assertEqual(sorted(r["Code_postal"] for r in metz), ["57000", "57050", "57070"])

        self.assertIsNone(arbre.rechercher("99999"))

        with open(CHEMIN_CSV_DEFAUT, encoding="cp1252", newline="") as f:
            toutes_lignes = list(csv.DictReader(f, delimiter=";"))
        rng = random.Random(2026)
        for ligne in rng.sample(toutes_lignes, 500):
            res = arbre.rechercher(ligne["#Code_commune_INSEE"].strip())
            self.assertIsNotNone(res)
            self.assertIn(ligne, res)


if __name__ == "__main__":
    unittest.main(verbosity=2)
