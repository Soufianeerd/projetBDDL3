"""Interactive English terminal interface for NBA Performance Analysis
powered by our custom Python B-tree indexing engine (`btree.py`).

Menu options:
    [1] Search player statistics          (B-tree Strategy A: player_id)
    [2] Explore a player's season         (B-tree Strategy B: (player_id, season))
    [3] Compare two players               (Strategy A & shared-window Strategy B)
    [4] Display season-by-season evolution
    [5] Find best performances
    [6] Inspect B-tree properties         (Strategies A, B, C invariants)
    [7] Compare search algorithms         (B-tree vs equivalent sequential scan)
    [0] Exit

Run interactively:
    python3 Partie-1-B-Arbre/nba_explorer.py
Run non-interactive reproducible showcase:
    python3 Partie-1-B-Arbre/nba_explorer.py --demo
"""

from __future__ import annotations

import sys
import time
from typing import Any

from loader import (
    CHEMIN_CSV_DEFAUT,
    construire_index_depuis_liste,
    construire_table_noms,
    lire_enregistrements_nba,
)
from nba_analytics import compute_player_summary, season_evolution, top_performances


class NBAExplorer:
    def __init__(self, ordre: int = 2) -> None:
        self.ordre = ordre
        t0 = time.perf_counter()
        self.records = lire_enregistrements_nba(CHEMIN_CSV_DEFAUT)
        t1 = time.perf_counter()
        self.index_a = construire_index_depuis_liste(self.records, "A", ordre=ordre)
        t2 = time.perf_counter()
        self.index_b = construire_index_depuis_liste(self.records, "B", ordre=ordre)
        t3 = time.perf_counter()
        self.index_c = construire_index_depuis_liste(self.records, "C", ordre=ordre)
        t4 = time.perf_counter()
        self.name_lookup, self.id_to_name = construire_table_noms(self.records)
        self.timings = {
            "csv_s": t1 - t0,
            "idx_a_s": t2 - t1,
            "idx_b_s": t3 - t2,
            "idx_c_s": t4 - t3,
        }

    def resolve_player(self, query: str) -> tuple[int, str] | None:
        q = query.strip()
        if not q:
            return None
        if q.isdigit():
            pid = int(q)
            if pid in self.id_to_name:
                return pid, self.id_to_name[pid]
            return None
        ql = q.lower()
        if ql in self.name_lookup:
            return self.name_lookup[ql][0]
        matches = [
            (pid, name)
            for pid, name in self.id_to_name.items()
            if ql in name.lower()
        ]
        matches.sort(key=lambda x: x[1])
        if len(matches) == 1:
            return matches[0]
        if len(matches) > 1:
            print("  Multiple players match your query:")
            for pid, name in matches[:8]:
                print(f"    - {name} (player_id={pid})")
            return matches[0]
        return None

    def show_player_stats(self, query: str) -> None:
        resolved = self.resolve_player(query)
        if not resolved:
            print(f"  Player '{query}' not found.")
            return
        pid, name = resolved

        t0 = time.perf_counter()
        recs = self.index_a.rechercher(pid)
        t1 = time.perf_counter()
        if not recs:
            print(f"  No records found for {name} ({pid}).")
            return
        summary = compute_player_summary(recs)
        t2 = time.perf_counter()

        print(f"\n  === {summary['player_name']} (player_id={pid}) ===")
        print(f"  Seasons covered : {', '.join(summary['seasons'])}")
        print(f"  Teams           : {', '.join(summary['teams'])}")
        print(f"  Games played    : {summary['games']} (W-L: {summary['wins']}-{summary['games']-summary['wins']}, {summary['win_pct']:.1f}%)")
        print(f"  Averages        : {summary['ppg']:.2f} PPG | {summary['rpg']:.2f} RPG | {summary['apg']:.2f} APG | {summary['spg']:.2f} SPG | {summary['bpg']:.2f} BPG | {summary['mpg']:.1f} MPG")
        print(f"  Global shooting : FG {summary['fg_pct']:.1f}% ({summary['fg_made']}/{summary['fg_attempted']}) | 3P {summary['fg3_pct']:.1f}% ({summary['fg3_made']}/{summary['fg3_attempted']}) | FT {summary['ft_pct']:.1f}% ({summary['ft_made']}/{summary['ft_attempted']})")
        print(f"  Career high (20-25): {summary['max_points']} PTS on {summary['max_points_date']} vs {summary['max_points_opp']}")
        print(f"  [Timing] B-tree lookup (Strategy A): {(t1 - t0) * 1e6:.2f} us | Stats aggregation: {(t2 - t1) * 1e6:.2f} us")

    def show_player_season(self, query: str, season: str) -> None:
        resolved = self.resolve_player(query)
        if not resolved:
            print(f"  Player '{query}' not found.")
            return
        pid, name = resolved
        season = season.strip()

        t0 = time.perf_counter()
        recs = self.index_b.rechercher((pid, season))
        t1 = time.perf_counter()
        if not recs:
            print(f"  No records for {name} in season '{season}'.")
            return
        s = compute_player_summary(recs)
        t2 = time.perf_counter()

        print(f"\n  === {name} — Season {season} (Strategy B key: ({pid}, '{season}')) ===")
        print(f"  Games: {s['games']} | Team(s): {', '.join(s['teams'])} | Win%: {s['win_pct']:.1f}%")
        print(f"  Stats: {s['ppg']:.2f} PPG | {s['rpg']:.2f} RPG | {s['apg']:.2f} APG | {s['spg']:.2f} SPG | {s['bpg']:.2f} BPG | +/- {s['plus_minus_avg']:+.2f}")
        print(f"  Shooting: FG {s['fg_pct']:.1f}% | 3P {s['fg3_pct']:.1f}% | FT {s['ft_pct']:.1f}% | Season high: {s['max_points']} PTS")
        print(f"  [Timing] B-tree lookup (Strategy B): {(t1 - t0) * 1e6:.2f} us | Stats aggregation: {(t2 - t1) * 1e6:.2f} us")

    def compare_two_players(self, q1: str, q2: str) -> None:
        r1 = self.resolve_player(q1)
        r2 = self.resolve_player(q2)
        if not r1 or not r2:
            print("  One or both players could not be resolved.")
            return
        recs1 = self.index_a.rechercher(r1[0]) or []
        recs2 = self.index_a.rechercher(r2[0]) or []
        s1 = compute_player_summary(recs1)
        s2 = compute_player_summary(recs2)

        print(f"\n  === Comparison: {s1['player_name']} vs {s2['player_name']} (Full Available Window) ===")
        shared = sorted(set(s1["seasons"]) & set(s2["seasons"]))
        if s1["seasons"] != s2["seasons"]:
            print(f"  Note: Different active windows ({s1['seasons'][0]}..{s1['seasons'][-1]} vs {s2['seasons'][0]}..{s2['seasons'][-1]}).")
        print(f"  {'Metric':16s} | {s1['player_name']:>20s} | {s2['player_name']:>20s}")
        print("  " + "-" * 62)
        for label, key, fmt in [
            ("Games Played", "games", "d"),
            ("PPG", "ppg", ".2f"),
            ("RPG", "rpg", ".2f"),
            ("APG", "apg", ".2f"),
            ("SPG", "spg", ".2f"),
            ("BPG", "bpg", ".2f"),
            ("Global FG%", "fg_pct", ".1f"),
            ("Global 3P%", "fg3_pct", ".1f"),
            ("Global FT%", "ft_pct", ".1f"),
            ("Single-game High", "max_points", "d"),
        ]:
            print(f"  {label:16s} | {format(s1[key], fmt):>20s} | {format(s2[key], fmt):>20s}")

        if shared and s1["seasons"] != s2["seasons"]:
            sh1 = [r for seas in shared for r in (self.index_b.rechercher((r1[0], seas)) or [])]
            sh2 = [r for seas in shared for r in (self.index_b.rechercher((r2[0], seas)) or [])]
            c1, c2 = compute_player_summary(sh1), compute_player_summary(sh2)
            print(f"\n  --- Fair Shared-Period Comparison ({', '.join(shared)}) ---")
            print(f"  {c1['player_name']}: {c1['games']} GP | {c1['ppg']:.2f} PPG | {c1['rpg']:.2f} RPG | {c1['apg']:.2f} APG | {c1['bpg']:.2f} BPG | FG {c1['fg_pct']:.1f}% | 3P {c1['fg3_pct']:.1f}%")
            print(f"  {c2['player_name']}: {c2['games']} GP | {c2['ppg']:.2f} PPG | {c2['rpg']:.2f} RPG | {c2['apg']:.2f} APG | {c2['bpg']:.2f} BPG | FG {c2['fg_pct']:.1f}% | 3P {c2['fg3_pct']:.1f}%")

    def show_season_evolution(self, query: str) -> None:
        resolved = self.resolve_player(query)
        if not resolved:
            print(f"  Player '{query}' not found.")
            return
        pid, name = resolved
        recs = self.index_a.rechercher(pid) or []
        print(f"\n  === Season-by-Season Evolution: {name} (player_id={pid}) ===")
        print(f"  {'Season':9s} | {'GP':>3s} | {'PPG':>5s} | {'RPG':>5s} | {'APG':>5s} | {'BPG':>4s} | {'FG%':>5s} | {'3P%':>5s} | {'FT%':>5s}")
        print("  " + "-" * 67)
        for ev in season_evolution(recs):
            print(
                f"  {ev['season']:9s} | {ev['games']:3d} | {ev['ppg']:5.2f} | {ev['rpg']:5.2f} | "
                f"{ev['apg']:5.2f} | {ev['bpg']:4.2f} | {ev['fg_pct']:5.1f} | {ev['fg3_pct']:5.1f} | {ev['ft_pct']:5.1f}"
            )

    def show_best_performances(self, metric: str = "points", top_k: int = 5) -> None:
        valid = {"points", "rebounds", "assists", "blocks", "steals"}
        m = metric.strip().lower()
        if m not in valid:
            m = "points"
        best = top_performances(self.records, metric=m, top_k=top_k)
        print(f"\n  === Top {top_k} Single-Game Performances by {m.upper()} (2020-2025) ===")
        abbr = {"points": "PTS", "rebounds": "REB", "assists": "AST", "blocks": "BLK", "steals": "STL"}[m]
        for idx, g in enumerate(best, 1):
            print(
                f"  {idx}. {g['player_name']:22s} | {g[m]:2d} {abbr} "
                f"({g['points']} PTS, {g['rebounds']} REB, {g['assists']} AST, {g['blocks']} BLK) | "
                f"{g['game_date']} {g['team']} vs {g['opponent']}"
            )

    def inspect_btree_properties(self) -> None:
        print(f"\n  === B-Tree Structural Properties (order n = {self.ordre}, max 2n = {2*self.ordre} keys/page) ===")
        for label, tree, key_desc in [
            ("Strategy A", self.index_a, "player_id"),
            ("Strategy B", self.index_b, "(player_id, season)"),
            ("Strategy C", self.index_c, "(player_id, game_id)"),
        ]:
            ok, errs = tree.verifier_proprietes()
            n_keys = len(tree.parcours_ordonne())
            pages = tree.compter_pages()
            occ = 100.0 * n_keys / (pages * tree.max_cles)
            print(
                f"  {label} [{key_desc:20s}] : keys={n_keys:7,} | h={tree.hauteur()} | "
                f"pages={pages:6,} | occupancy={occ:5.2f}% | valid={ok} (errors={len(errs)})"
            )

    def compare_search_algorithms(self, query: str = "Victor Wembanyama") -> None:
        resolved = self.resolve_player(query)
        if not resolved:
            resolved = (1641705, "Victor Wembanyama")
        pid, name = resolved
        sample_rec = (self.index_a.rechercher(pid) or self.records[:1])[-1]
        seas = sample_rec["season"]
        gid = sample_rec["game_id"]

        reps = 100
        # Strategy A equivalent search
        t0 = time.perf_counter()
        for _ in range(reps):
            bt_a = self.index_a.rechercher(pid)
        bt_a_us = (time.perf_counter() - t0) * 1e6 / reps

        t0 = time.perf_counter()
        seq_a = [r for r in self.records if r["player_id"] == pid]
        seq_a_us = (time.perf_counter() - t0) * 1e6

        # Strategy B equivalent search
        t0 = time.perf_counter()
        for _ in range(reps):
            bt_b = self.index_b.rechercher((pid, seas))
        bt_b_us = (time.perf_counter() - t0) * 1e6 / reps

        t0 = time.perf_counter()
        seq_b = [r for r in self.records if r["player_id"] == pid and r["season"] == seas]
        seq_b_us = (time.perf_counter() - t0) * 1e6

        # Strategy C equivalent search (single unique box score)
        t0 = time.perf_counter()
        for _ in range(reps):
            bt_c = self.index_c.rechercher((pid, gid))
        bt_c_us = (time.perf_counter() - t0) * 1e6 / reps

        t0 = time.perf_counter()
        seq_c = None
        for r in self.records:
            if r["player_id"] == pid and r["game_id"] == gid:
                seq_c = [r]
                break
        seq_c_us = (time.perf_counter() - t0) * 1e6

        assert len(bt_a or []) == len(seq_a)
        assert len(bt_b or []) == len(seq_b)
        assert len(bt_c or []) == len(seq_c or [])

        print(f"\n  === Equivalent Search Benchmark for {name} (n = {self.ordre}, 136,189 rows) ===")
        print(f"  Strategy A (all {len(seq_a):3d} games)        : B-tree = {bt_a_us:6.2f} us | Sequential = {seq_a_us:8.1f} us | Speedup = {seq_a_us/bt_a_us:7.1f}x")
        print(f"  Strategy B ({seas}, {len(seq_b):2d} games) : B-tree = {bt_b_us:6.2f} us | Sequential = {seq_b_us:8.1f} us | Speedup = {seq_b_us/bt_b_us:7.1f}x")
        print(f"  Strategy C (game {gid})      : B-tree = {bt_c_us:6.2f} us | Sequential = {seq_c_us:8.1f} us | Speedup = {seq_c_us/bt_c_us:7.1f}x")
        print("  Result equivalence verified: identical record counts returned by both methods.")

    def run_demo_script(self) -> None:
        print("=" * 72)
        print("  NBA PERFORMANCE ANALYSIS — B-TREE INDEXING ENGINE (L3 MIAGE)")
        print("=" * 72)
        print(
            f"  Loaded {len(self.records):,} box scores in {self.timings['csv_s']:.2f}s | "
            f"Index build times (n={self.ordre}): A={self.timings['idx_a_s']:.3f}s, "
            f"B={self.timings['idx_b_s']:.3f}s, C={self.timings['idx_c_s']:.3f}s"
        )
        self.show_player_stats("LeBron James")
        self.show_player_season("Stephen Curry", "2020-2021")
        self.compare_two_players("LeBron James", "Victor Wembanyama")
        self.show_season_evolution("Victor Wembanyama")
        self.show_best_performances("points", 5)
        self.inspect_btree_properties()
        self.compare_search_algorithms("Victor Wembanyama")

    def run_interactive(self) -> None:
        print("=" * 68)
        print("  NBA PERFORMANCE ANALYSIS — B-TREE INDEXING ENGINE (L3 MIAGE)")
        print("=" * 68)
        print(
            f"  Dataset ready: {len(self.records):,} competitive box scores "
            f"(2020-2021 to 2024-2025, B-tree order n={self.ordre})."
        )
        while True:
            print(
                "\n  [1] Search player statistics\n"
                "  [2] Explore a player's season\n"
                "  [3] Compare two players\n"
                "  [4] Display season-by-season evolution\n"
                "  [5] Find best performances\n"
                "  [6] Inspect B-tree properties\n"
                "  [7] Compare search algorithms\n"
                "  [0] Exit"
            )
            choice = input("\n  Select an option: ").strip()
            if choice == "0":
                print("  Goodbye.")
                break
            elif choice == "1":
                q = input("  Enter player name or ID (e.g. LeBron James): ")
                self.show_player_stats(q)
            elif choice == "2":
                q = input("  Enter player name or ID (e.g. Stephen Curry): ")
                s = input("  Enter season (e.g. 2023-2024): ")
                self.show_player_season(q, s)
            elif choice == "3":
                q1 = input("  First player (e.g. LeBron James): ")
                q2 = input("  Second player (e.g. Victor Wembanyama): ")
                self.compare_two_players(q1, q2)
            elif choice == "4":
                q = input("  Enter player name or ID (e.g. Victor Wembanyama): ")
                self.show_season_evolution(q)
            elif choice == "5":
                m = input("  Metric (points / rebounds / assists / blocks / steals) [points]: ") or "points"
                self.show_best_performances(m, 5)
            elif choice == "6":
                self.inspect_btree_properties()
            elif choice == "7":
                q = input("  Target player [Victor Wembanyama]: ") or "Victor Wembanyama"
                self.compare_search_algorithms(q)
            else:
                print("  Invalid option. Please choose 0-7.")


if __name__ == "__main__":
    explorer = NBAExplorer(ordre=2)
    if "--demo" in sys.argv:
        explorer.run_demo_script()
    else:
        explorer.run_interactive()
