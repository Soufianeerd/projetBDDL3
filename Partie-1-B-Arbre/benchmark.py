"""Reproducible NBA B-tree benchmark suite (Part I).

Measures on authentic NBA box scores (136,189 records, 2020-2021 to 2024-2025):
1. Volume scaling (1k, 5k, 10k, 25k, 50k, 100k, full 136,189) at n = 2 (Strategy C).
2. Order impact (n = 2, 4, 8, 16, 32) on full dataset for Strategy C (unique composite key).
3. Strategy comparison (A: player_id, B: (player_id, season), C: (player_id, game_id))
   at n = 2 and n = 8, with equivalent sequential-scan timings and lookup vs aggregation split.

Archives exact outputs in `Partie-1-B-Arbre/results_benchmark.txt`.
"""

from __future__ import annotations

import gc
import platform
import random
import statistics
import sys
import time
from datetime import datetime
from pathlib import Path
from typing import Any

from loader import (
    CHEMIN_CSV_DEFAUT,
    construire_index_depuis_liste,
    extract_key,
    lire_enregistrements_nba,
)
from nba_analytics import compute_player_summary

RESULTS_FILE = Path(__file__).resolve().parent / "results_benchmark.txt"

VOLUMES = [1_000, 5_000, 10_000, 25_000, 50_000, 100_000, None]
ORDERS = [2, 4, 8, 16, 32]


def measure_lookups(
    tree,
    keys: list[Any],
    repetitions: int = 5,
) -> float:
    """Return average lookup latency in microseconds across repeated passes."""
    times = []
    for _ in range(repetitions):
        t0 = time.perf_counter()
        for k in keys:
            tree.rechercher(k)
        times.append((time.perf_counter() - t0) * 1e6 / len(keys))
    return statistics.median(times)


def measure_equivalent_sequential(
    records: list[dict[str, Any]],
    strategie: str,
    keys: list[Any],
) -> float:
    """Measure average equivalent sequential search time (us) returning the exact same results."""
    t0 = time.perf_counter()
    if strategie == "A":
        for pid in keys:
            _ = [r for r in records if r["player_id"] == pid]
    elif strategie == "B":
        for pid, seas in keys:
            _ = [r for r in records if r["player_id"] == pid and r["season"] == seas]
    else:  # Strategy C (unique key -> early exit allowed on hit!)
        for pid, gid in keys:
            found = None
            for r in records:
                if r["player_id"] == pid and r["game_id"] == gid:
                    found = [r]
                    break
            _ = found
    return (time.perf_counter() - t0) * 1e6 / len(keys)


def main() -> None:
    records = lire_enregistrements_nba(CHEMIN_CSV_DEFAUT)
    total = len(records)
    rng = random.Random(2026)

    lines: list[str] = [
        "=== NBA B-TREE BENCHMARK SUITE (AUTHENTIC MEASURED RESULTS) ===",
        f"Date        : {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        f"Python      : {sys.version.split()[0]}",
        f"Machine     : {platform.system()} {platform.machine()}",
        f"Dataset     : nba_player_box_scores_2020_2025.csv ({total:,} played box scores, 2020-2025)",
        "",
        "--- 1. Volume Scaling (Strategy C: (player_id, game_id), order n = 2) ---",
        "   Rows | Distinct Keys | Height |  Pages |  Occ.% | Insert(s) | Hit(us) | Miss(us) | SeqHit(us) | Valid",
    ]

    for vol in VOLUMES:
        gc.collect()
        subset = records if vol is None else records[:vol]
        n_rows = len(subset)
        t0 = time.perf_counter()
        tree = construire_index_depuis_liste(subset, strategie="C", ordre=2)
        ins_s = time.perf_counter() - t0
        ok, _ = tree.verifier_proprietes()
        n_keys = len(tree.parcours_ordonne())
        pages = tree.compter_pages()
        occ = 100.0 * n_keys / (pages * tree.max_cles)

        hit_keys = [extract_key(r, "C") for r in rng.sample(subset, min(1000, n_rows))]
        miss_keys = [(9_000_000 + i, f"999{i:05d}") for i in range(1000)]
        hit_us = measure_lookups(tree, hit_keys, repetitions=5)
        miss_us = measure_lookups(tree, miss_keys, repetitions=5)
        seq_us = measure_equivalent_sequential(subset, "C", hit_keys[:50])

        lines.append(
            f" {n_rows:6d} | {n_keys:13d} | {tree.hauteur():6d} | {pages:6d} | "
            f"{occ:5.2f}% | {ins_s:9.4f} | {hit_us:7.2f} | {miss_us:8.2f} | {seq_us:10.2f} | {str(ok):>5s}"
        )
        del tree

    lines.extend([
        "",
        "--- 2. Impact of Order n on Full Dataset (136,189 rows, Strategy C: 136,189 unique keys) ---",
        "   n |  2n | Height |  Pages |  Occ.% | Insert(s) | Hit(us) | Miss(us) | Valid",
    ])
    hit_c_full = [extract_key(r, "C") for r in rng.sample(records, 2000)]
    miss_c_full = [(9_000_000 + i, f"999{i:05d}") for i in range(2000)]
    gc.collect()
    seq_c_hit_us = measure_equivalent_sequential(records, "C", hit_c_full[:60])
    seq_c_miss_us = measure_equivalent_sequential(records, "C", miss_c_full[:60])

    for n in ORDERS:
        gc.collect()
        t0 = time.perf_counter()
        tree = construire_index_depuis_liste(records, strategie="C", ordre=n)
        ins_s = time.perf_counter() - t0
        ok, _ = tree.verifier_proprietes()
        pages = tree.compter_pages()
        occ = 100.0 * total / (pages * tree.max_cles)
        hit_us = measure_lookups(tree, hit_c_full, repetitions=5)
        miss_us = measure_lookups(tree, miss_c_full, repetitions=5)
        lines.append(
            f" {n:3d} | {2*n:3d} | {tree.hauteur():6d} | {pages:6d} | "
            f"{occ:5.2f}% | {ins_s:9.4f} | {hit_us:7.2f} | {miss_us:8.2f} | {str(ok):>5s}"
        )
        del tree

    lines.append(
        f"Reference sequential search (Strategy C, 60 keys): Hit = {seq_c_hit_us:.2f} us | Miss = {seq_c_miss_us:.2f} us"
    )

    lines.extend([
        "",
        "--- 3. Indexing Strategy Comparison (Full 136,189 rows, n = 2 and n = 8) ---",
        " Strat |   n | Distinct | AvgDup | MedDup | MaxDup | Height |  Pages |  Occ.% | Insert(s) | BTreeHit(us) | BTreeMiss(us) | SeqEquiv(us) | Speedup",
    ])

    for strat in ("A", "B", "C"):
        all_keys_pool = list({extract_key(r, strat) for r in records})
        sample_hit = rng.sample(all_keys_pool, min(500, len(all_keys_pool)))
        if strat == "A":
            sample_miss = [9_000_000 + i for i in range(500)]
        elif strat == "B":
            sample_miss = [(9_000_000 + i, "2024-2025") for i in range(500)]
        else:
            sample_miss = [(9_000_000 + i, f"999{i:05d}") for i in range(500)]
        seq_equiv_us = measure_equivalent_sequential(records, strat, sample_hit[:40])

        for n in (2, 8):
            t0 = time.perf_counter()
            tree = construire_index_depuis_liste(records, strategie=strat, ordre=n)
            ins_s = time.perf_counter() - t0
            parcours = tree.parcours_ordonne()
            dup_counts = [len(v) for _, v in parcours]
            n_keys = len(parcours)
            pages = tree.compter_pages()
            occ = 100.0 * n_keys / (pages * tree.max_cles)
            hit_us = measure_lookups(tree, sample_hit, repetitions=5)
            miss_us = measure_lookups(tree, sample_miss, repetitions=5)
            speedup = seq_equiv_us / hit_us
            lines.append(
                f"   {strat:3s} | {n:3d} | {n_keys:8d} | {statistics.mean(dup_counts):6.2f} | "
                f"{statistics.median(dup_counts):6.1f} | {max(dup_counts):6d} | "
                f"{tree.hauteur():6d} | {pages:6d} | {occ:5.2f}% | {ins_s:9.4f} | "
                f"{hit_us:12.2f} | {miss_us:13.2f} | {seq_equiv_us:12.2f} | {speedup:6.1f}x"
            )

    # Section 4: Lookup time vs statistical aggregation time breakdown
    idx_a = construire_index_depuis_liste(records, strategie="A", ordre=2)
    lines.extend([
        "",
        "--- 4. Separation of Index Lookup Time vs Statistical Aggregation Time (Strategy A, n = 2) ---",
        " Player               | Games | Lookup(us) | Aggregation(us) | Ratio (Agg/Lookup)",
    ])
    for pid, name in [(2544, "LeBron James"), (201939, "Stephen Curry"), (1641705, "Victor Wembanyama")]:
        reps = 200
        t0 = time.perf_counter()
        for _ in range(reps):
            recs = idx_a.rechercher(pid)
        lk_us = (time.perf_counter() - t0) * 1e6 / reps
        t0 = time.perf_counter()
        for _ in range(reps):
            _ = compute_player_summary(recs)
        agg_us = (time.perf_counter() - t0) * 1e6 / reps
        lines.append(
            f" {name:20s} | {len(recs):5d} | {lk_us:10.2f} | {agg_us:15.2f} | {agg_us / lk_us:17.1f}x"
        )

    output = "\n".join(lines) + "\n"
    RESULTS_FILE.write_text(output, encoding="utf-8")
    print(output)


if __name__ == "__main__":
    main()
