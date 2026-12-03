"""Mesures de performances reproductibles du B-arbre sur codes_postaux_france.csv.

Exécution :
    python3 Partie-1-B-Arbre/benchmark.py

Enregistre les résultats réels dans `Partie-1-B-Arbre/results_benchmark.txt`
afin de les citer authentiquement dans le rapport LaTeX (aucune valeur inventée).
"""

from __future__ import annotations

import csv
import datetime
import platform
import random
import statistics
import time
from pathlib import Path

from btree import BArbre
from loader import CHEMIN_CSV_DEFAUT, charger_csv


def compter_cles_et_remplissage(arbre: BArbre) -> tuple[int, int, float]:
    """Calcule (nb_cles_distinctes, nb_pages, taux_remplissage_moyen_pct)."""
    nb_cles = 0
    nb_pages = 0

    def _parcourir(page) -> None:
        nonlocal nb_cles, nb_pages
        nb_pages += 1
        nb_cles += len(page.cles)
        for enfant in page.enfants:
            _parcourir(enfant)

    _parcourir(arbre.racine)
    capacite_totale = nb_pages * arbre.max_cles
    taux = (100.0 * nb_cles / capacite_totale) if capacite_totale else 0.0
    return nb_cles, nb_pages, taux


def mesurer_recherches(
    arbre: BArbre, cles_existantes: list[str], cles_absentes: list[str], repetitions: int = 5
) -> tuple[float, float]:
    """Retourne les temps moyens (en microsecondes) par recherche existante / absente."""
    temps_ex = []
    temps_ab = []

    for _ in range(repetitions):
        t0 = time.perf_counter()
        for c in cles_existantes:
            assert arbre.rechercher(c) is not None
        t1 = time.perf_counter()
        temps_ex.append((t1 - t0) / len(cles_existantes) * 1e6)

        t2 = time.perf_counter()
        for c in cles_absentes:
            assert arbre.rechercher(c) is None
        t3 = time.perf_counter()
        temps_ab.append((t3 - t2) / len(cles_absentes) * 1e6)

    return statistics.mean(temps_ex), statistics.mean(temps_ab)


def main() -> None:
    with open(CHEMIN_CSV_DEFAUT, encoding="cp1252", newline="") as f:
        lignes = list(csv.DictReader(f, delimiter=";"))

    cles_uniques = sorted({r["#Code_commune_INSEE"].strip() for r in lignes})
    rng = random.Random(2026)
    echantillon_existant = rng.sample(cles_uniques, 2000)
    echantillon_absent = [f"ZZ{i:04d}" for i in range(2000)]

    sortie: list[str] = []
    sortie.append("=== BENCHMARK B-ARBRE (mesures réelles reproductibles) ===")
    sortie.append(f"Date        : {datetime.datetime.now().isoformat(timespec='seconds')}")
    sortie.append(f"Python      : {platform.python_version()}")
    sortie.append(f"Machine     : {platform.system()} {platform.machine()}")
    sortie.append(f"Dataset     : {CHEMIN_CSV_DEFAUT.name} ({len(lignes)} enregistrements, {len(cles_uniques)} clés INSEE)")
    sortie.append("")

    sortie.append("--- 1. Montée en charge (ordre n = 2, max 4 clés/page) ---")
    sortie.append(f"{'Enreg.':>8} | {'Clés':>7} | {'Hauteur':>7} | {'Pages':>7} | {'Rempl.%':>7} | {'Insert (s)':>10} | {'Valide':>6}")
    for taille in [1000, 5000, 10000, 20000, len(lignes)]:
        t0 = time.perf_counter()
        arbre, n_ins = charger_csv(CHEMIN_CSV_DEFAUT, "#Code_commune_INSEE", ordre=2, limite=taille)
        dt = time.perf_counter() - t0
        nb_cles, nb_pages, taux = compter_cles_et_remplissage(arbre)
        valide, _ = arbre.verifier_proprietes()
        sortie.append(
            f"{n_ins:>8} | {nb_cles:>7} | {arbre.hauteur():>7} | {nb_pages:>7} | {taux:>6.2f}% | {dt:>10.4f} | {str(valide):>6}"
        )

    sortie.append("")
    sortie.append("--- 2. Impact de l'ordre n sur l'ensemble complet (39 192 enregistrements) ---")
    sortie.append(
        f"{'n':>4} | {'2n':>4} | {'Hauteur':>7} | {'Pages':>7} | {'Rempl.%':>7} | {'Insert (s)':>10} | {'Rech.OK(µs)':>11} | {'Rech.KO(µs)':>11}"
    )
    for ordre in [2, 4, 8, 16, 32]:
        t0 = time.perf_counter()
        arbre, _ = charger_csv(CHEMIN_CSV_DEFAUT, "#Code_commune_INSEE", ordre=ordre)
        dt = time.perf_counter() - t0
        _, nb_pages, taux = compter_cles_et_remplissage(arbre)
        valide, erreurs = arbre.verifier_proprietes()
        assert valide, f"Invariants violés pour n={ordre}: {erreurs[:3]}"
        t_ok, t_ko = mesurer_recherches(arbre, echantillon_existant, echantillon_absent)
        sortie.append(
            f"{ordre:>4} | {2 * ordre:>4} | {arbre.hauteur():>7} | {nb_pages:>7} | {taux:>6.2f}% | {dt:>10.4f} | {t_ok:>11.2f} | {t_ko:>11.2f}"
        )

    t0 = time.perf_counter()
    for cle in echantillon_existant[:200]:
        _ = [r for r in lignes if r["#Code_commune_INSEE"] == cle]
    t_lin = (time.perf_counter() - t0) / 200 * 1e6
    sortie.append("")
    sortie.append(f"Référence — recherche séquentielle linéaire moyenne (200 clés) : {t_lin:.2f} µs")

    texte = "\n".join(sortie) + "\n"
    print(texte)

    fichier_sortie = Path(__file__).resolve().parent / "results_benchmark.txt"
    fichier_sortie.write_text(texte, encoding="utf-8")
    print(f"Résultats enregistrés dans : {fichier_sortie}")


if __name__ == "__main__":
    main()
