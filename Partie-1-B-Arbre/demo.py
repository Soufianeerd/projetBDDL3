"""Reproducible non-interactive demonstration script for the B-tree engine
and NBA player box-score dataset (Part I).

1. Domain-independent step-by-step trace (insertions O, S, W at order n = 2).
2. Full NBA dataset indexing across Strategies A, B, and C (136,189 records).
3. Featured player lookups (LeBron James, Stephen Curry, Victor Wembanyama)
   and missing-key verification.
"""

from __future__ import annotations

import time
from datetime import datetime
from pathlib import Path

from btree import BArbre, Page
from loader import CHEMIN_CSV_DEFAUT, construire_index_depuis_liste, lire_enregistrements_nba
from nba_analytics import compute_player_summary

RESULTS_OUT = Path(__file__).resolve().parent / "results_demo.txt"


def demo_osw_trace() -> list[str]:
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

    lines = [
        "=== 1. Step-by-Step B-Tree Split Trace (n = 2: insertions O, S, W) ===",
        "-- Initial state --",
        arbre.afficher(),
    ]
    arbre.inserer("O", "O")
    lines += ["-- After inserting 'O' (leaf not full) --", arbre.afficher()]
    arbre.inserer("S", "S")
    lines += ["-- After inserting 'S' (leaf split, median 'R' promoted) --", arbre.afficher()]
    arbre.inserer("W", "W")
    lines += ["-- After inserting 'W' (root split, new root ['R']) --", arbre.afficher()]
    ok, errs = arbre.verifier_proprietes()
    lines.append(
        f"Invariants valid: {ok} (errors={len(errs)}) | Height={arbre.hauteur()} | Pages={arbre.compter_pages()}"
    )
    return lines


def demo_nba_dataset() -> list[str]:
    t0 = time.perf_counter()
    records = lire_enregistrements_nba(CHEMIN_CSV_DEFAUT)
    csv_time = time.perf_counter() - t0

    lines = [
        "",
        "=== 2. Full NBA Dataset Indexing (2020-2021 to 2024-2025, n = 2) ===",
        f"Execution timestamp      : {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        f"CSV load time            : {csv_time:.4f} s ({len(records):,} played box scores)",
    ]

    indexes = {}
    for strat, desc in [
        ("A", "player_id"),
        ("B", "(player_id, season)"),
        ("C", "(player_id, game_id)"),
    ]:
        ts = time.perf_counter()
        tree = construire_index_depuis_liste(records, strategie=strat, ordre=2)
        dt = time.perf_counter() - ts
        ok, errs = tree.verifier_proprietes()
        n_keys = len(tree.parcours_ordonne())
        pages = tree.compter_pages()
        occ = 100.0 * n_keys / (pages * tree.max_cles)
        indexes[strat] = tree
        lines.append(
            f"Strategy {strat} [{desc:20s}] : keys={n_keys:7,} | time={dt:.4f}s | "
            f"h={tree.hauteur()} | pages={pages:6,} | occ={occ:5.2f}% | valid={ok} (errors={len(errs)})"
        )

    lines.append("")
    lines.append("=== 3. Real Player Lookups via B-Tree (Strategies A, B, C) ===")
    for pid, label in [
        (2544, "LeBron James"),
        (201939, "Stephen Curry"),
        (1641705, "Victor Wembanyama"),
    ]:
        recs = indexes["A"].rechercher(pid) or []
        s = compute_player_summary(recs)
        lines.append(
            f"  Strategy A rechercher({pid:7d}) [{label:18s}] -> {s['games']:3d} games | "
            f"{s['ppg']:.2f} PPG, {s['rpg']:.2f} RPG, {s['apg']:.2f} APG, {s['bpg']:.2f} BPG | "
            f"FG {s['fg_pct']:.1f}%, 3P {s['fg3_pct']:.1f}%"
        )

    w_24 = indexes["B"].rechercher((1641705, "2024-2025")) or []
    sw = compute_player_summary(w_24)
    lines.append(
        f"  Strategy B rechercher((1641705, '2024-2025')) [Wembanyama 24-25] -> "
        f"{sw['games']} games | {sw['ppg']:.2f} PPG, {sw['rpg']:.2f} RPG, {sw['bpg']:.2f} BPG"
    )
    sample_game = w_24[-1]
    c_hit = indexes["C"].rechercher((1641705, sample_game["game_id"])) or []
    lines.append(
        f"  Strategy C rechercher((1641705, '{sample_game['game_id']}')) -> "
        f"{len(c_hit)} exact box score ({c_hit[0]['game_date']} vs {c_hit[0]['opponent']}: "
        f"{c_hit[0]['points']} PTS, {c_hit[0]['rebounds']} REB, {c_hit[0]['blocks']} BLK)"
    )
    miss = indexes["A"].rechercher(999999999)
    lines.append(f"  Strategy A rechercher(999999999) [Missing key] -> {miss}")
    return lines


def main() -> None:
    text = "\n".join(demo_osw_trace() + demo_nba_dataset()) + "\n"
    RESULTS_OUT.write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
