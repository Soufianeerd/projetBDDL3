"""Démonstration reproductible du B-arbre pour la soutenance (Partie I).

Exécution :
    python3 Partie-1-B-Arbre/demo.py

Produit et sauvegarde la trace authentique dans `Partie-1-B-Arbre/results_demo.txt` :
1. Exemple exact du cours (Cours1-39.pdf, slides 18-24 : ajout de O, S, W) ;
2. Chargement complet des 39 192 enregistrements (codes_postaux_france.csv) ;
3. Vérification des 35 007 clés distinctes et de tous les invariants du B-arbre ;
4. Recherches réelles : Nancy (54395), Metz (57463), clé absente (99999).
"""

from __future__ import annotations

import datetime
import time
from pathlib import Path

from btree import BArbre, Page
from loader import CHEMIN_CSV_DEFAUT, charger_csv


def demo_exemple_cours() -> list[str]:
    lignes = ["=== 1. Trace exacte du cours (Cours1-39.pdf, slides 18-24, n = 2) ==="]
    arbre = BArbre(ordre=2)

    racine = Page(est_feuille=False)
    racine.cles = ["G", "M", "U"]
    racine.valeurs = [["G"], ["M"], ["U"]]

    for cles_f in [["B", "D", "E"], ["H", "J"], ["N", "R", "T"], ["V", "X", "Y", "Z"]]:
        f = Page(est_feuille=True)
        f.cles = list(cles_f)
        f.valeurs = [[c] for c in cles_f]
        racine.enfants.append(f)
    arbre.racine = racine

    lignes.append("-- Etat initial (slide 18) --")
    lignes.append(arbre.afficher())

    for cle, ref in [("O", "slide 19 : feuille non pleine"),
                     ("S", "slides 20-22 : division feuille, mediane R remonte"),
                     ("W", "slides 23-24 : division racine, nouvelle racine [R]")]:
        arbre.inserer(cle, cle)
        lignes.append(f"-- Apres ajout de '{cle}' ({ref}) --")
        lignes.append(arbre.afficher())

    valide, erreurs = arbre.verifier_proprietes()
    lignes.append(f"Proprietes valides : {valide} (erreurs={len(erreurs)}) | Hauteur={arbre.hauteur()} | Pages={arbre.compter_pages()}")
    return lignes


def demo_dataset_complet() -> list[str]:
    lignes = ["", "=== 2. Chargement complet du dataset public (codes_postaux_france.csv, n = 2) ==="]
    t0 = time.perf_counter()
    arbre, nb_enr = charger_csv(CHEMIN_CSV_DEFAUT, "#Code_commune_INSEE", ordre=2)
    dt = time.perf_counter() - t0

    parcours = arbre.parcours_ordonne()
    nb_cles = len(parcours)
    total_vals = sum(len(v) for _, v in parcours)
    valide, erreurs = arbre.verifier_proprietes()

    lignes.append(f"Date d'execution         : {datetime.datetime.now().isoformat(timespec='seconds')}")
    lignes.append(f"Enregistrements inseres  : {nb_enr}")
    lignes.append(f"Cles INSEE distinctes    : {nb_cles}")
    lignes.append(f"Enregistrements verifies : {total_vals} (parcours ordonne strictement trie)")
    lignes.append(f"Temps de chargement      : {dt:.4f} s")
    lignes.append(f"Hauteur du B-arbre       : {arbre.hauteur()}")
    lignes.append(f"Nombre total de pages    : {arbre.compter_pages()}")
    lignes.append(f"Invariants B-arbre       : {valide} (erreurs={len(erreurs)})")

    lignes.append("")
    lignes.append("=== 3. Recherches de demonstration ===")
    for cle, label in [("54395", "Nancy"), ("57463", "Metz"), ("99999", "Cle inexistante")]:
        res = arbre.rechercher(cle)
        if res is None:
            lignes.append(f"  rechercher('{cle}') [{label}] -> None (introuvable)")
        else:
            cps = [r["Code_postal"] for r in res]
            commune = res[0]["Nom_de_la_commune"]
            lignes.append(f"  rechercher('{cle}') [{label}] -> {len(res)} enregistrement(s) : {commune}, CP={cps}")

    return lignes


def main() -> None:
    sortie = demo_exemple_cours() + demo_dataset_complet()
    texte = "\n".join(sortie) + "\n"
    print(texte)
    out = Path(__file__).resolve().parent / "results_demo.txt"
    out.write_text(texte, encoding="utf-8")
    print(f"Trace authentique enregistree dans : {out}")


if __name__ == "__main__":
    main()
