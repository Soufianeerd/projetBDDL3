"""Reproducible B-tree live demonstration script (Part I).

Run:
    python3 Partie-1-B-Arbre/demo.py

Produces and saves the authentic trace in `Partie-1-B-Arbre/results_demo.txt`:
1. Step-by-step trace of order n = 2 (initial structure, insertions of O, S, W,
   page overflow, median key promotion, and root splitting);
2. Full loading of the 39,192 French postal-code records (codes_postaux_france.csv);
3. Verification of the 35,007 distinct INSEE keys and all structural invariants;
4. Real lookups: Nancy (54395), Metz (57463), and a missing key (99999).
"""

from __future__ import annotations

import datetime
import time
from pathlib import Path

from btree import BArbre, Page
from loader import CHEMIN_CSV_DEFAUT, charger_csv


def demo_exemple_cours() -> list[str]:
    lignes = ["=== 1. Step-by-step B-tree trace (order n = 2, max 4 keys/page) ==="]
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

    lignes.append("-- Initial B-tree structure --")
    lignes.append(arbre.afficher())

    for cle, desc in [
        ("O", "insertion into a non-full leaf"),
        ("S", "leaf overflow -> split, median key 'R' promoted to parent"),
        ("W", "cascading split -> root split, new root ['R']"),
    ]:
        arbre.inserer(cle, cle)
        lignes.append(f"-- After inserting '{cle}' ({desc}) --")
        lignes.append(arbre.afficher())

    valide, erreurs = arbre.verifier_proprietes()
    lignes.append(
        f"Structural invariants valid: {valide} (errors={len(erreurs)}) | "
        f"Height={arbre.hauteur()} | Pages={arbre.compter_pages()}"
    )
    return lignes


def demo_dataset_complet() -> list[str]:
    lignes = [
        "",
        "=== 2. Loading the complete public dataset (codes_postaux_france.csv, n = 2) ===",
    ]
    t0 = time.perf_counter()
    arbre, nb_enr = charger_csv(CHEMIN_CSV_DEFAUT, "#Code_commune_INSEE", ordre=2)
    dt = time.perf_counter() - t0

    parcours = arbre.parcours_ordonne()
    nb_cles = len(parcours)
    total_vals = sum(len(v) for _, v in parcours)
    valide, erreurs = arbre.verifier_proprietes()

    lignes.append(f"Execution timestamp      : {datetime.datetime.now().isoformat(timespec='seconds')}")
    lignes.append(f"Records inserted         : {nb_enr}")
    lignes.append(f"Distinct INSEE keys      : {nb_cles}")
    lignes.append(f"Verified records         : {total_vals} (strictly sorted in-order traversal)")
    lignes.append(f"Loading time             : {dt:.4f} s")
    lignes.append(f"B-tree height            : {arbre.hauteur()}")
    lignes.append(f"Total number of pages    : {arbre.compter_pages()}")
    lignes.append(f"Structural invariants    : {valide} (errors={len(erreurs)})")

    lignes.append("")
    lignes.append("=== 3. Live search queries ===")
    for cle, label in [("54395", "Nancy"), ("57463", "Metz"), ("99999", "Missing key")]:
        res = arbre.rechercher(cle)
        if res is None:
            lignes.append(f"  rechercher('{cle}') [{label}] -> None (not found)")
        else:
            cps = [r["Code_postal"] for r in res]
            commune = res[0]["Nom_de_la_commune"]
            lignes.append(
                f"  rechercher('{cle}') [{label}] -> {len(res)} record(s): {commune}, postal codes={cps}"
            )

    return lignes


def main() -> None:
    sortie = demo_exemple_cours() + demo_dataset_complet()
    texte = "\n".join(sortie) + "\n"
    print(texte)
    out = Path(__file__).resolve().parent / "results_demo.txt"
    out.write_text(texte, encoding="utf-8")
    print(f"Authentic demonstration trace saved to: {out}")


if __name__ == "__main__":
    main()
