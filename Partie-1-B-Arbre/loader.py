"""Chargement du jeu de données CSV dans le B-arbre (Partie I).

Source : Partie-1-B-Arbre/data/codes_postaux_france.csv
- Encodage : cp1252
- Séparateur : ';'
- 39 192 enregistrements, 35 007 clés #Code_commune_INSEE distinctes.
"""

from __future__ import annotations

import csv
from pathlib import Path

from btree import BArbre

CHEMIN_CSV_DEFAUT = Path(__file__).resolve().parent / "data" / "codes_postaux_france.csv"


def charger_csv(
    chemin: str | Path = CHEMIN_CSV_DEFAUT,
    colonne_cle: str = "#Code_commune_INSEE",
    ordre: int = 2,
    limite: int | None = None,
) -> tuple[BArbre, int]:
    """Lit le fichier CSV et insère chaque ligne dans un BArbre.

    Retourne : (arbre, nb_enregistrements_inseres)
    """
    arbre = BArbre(ordre=ordre)
    nb_lignes = 0

    with open(chemin, encoding="cp1252", newline="") as fichier:
        lecteur = csv.DictReader(fichier, delimiter=";")

        for enregistrement in lecteur:
            if limite is not None and nb_lignes >= limite:
                break

            cle = enregistrement[colonne_cle].strip()
            arbre.inserer(cle, enregistrement)
            nb_lignes += 1

    return arbre, nb_lignes
