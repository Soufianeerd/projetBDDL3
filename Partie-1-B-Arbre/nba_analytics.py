"""NBA player statistical analysis module (Part I).

All statistical aggregations are intentionally separated from B-tree index
lookup operations: the B-tree retrieves the list of matching game records,
and functions in this module compute totals, per-game averages, and global
shooting percentages strictly from summed makes divided by summed attempts.
"""

from __future__ import annotations

from collections import defaultdict
from pathlib import Path
from typing import Any

from loader import CHEMIN_CSV_DEFAUT, construire_index_depuis_liste, lire_enregistrements_nba

BASE_DIR = Path(__file__).resolve().parent
ANALYTICS_OUT = BASE_DIR / "results_nba_analytics.txt"

FEATURED_PLAYERS = [
    (2544, "LeBron James"),
    (201939, "Stephen Curry"),
    (1641705, "Victor Wembanyama"),
]


def compute_player_summary(records: list[dict[str, Any]]) -> dict[str, Any]:
    """Compute exact aggregate statistics from a non-empty list of box scores.

    Global FG%, 3P%, and FT% are computed from total made / total attempted
    (never by averaging per-game percentages).
    """
    n = len(records)
    if n == 0:
        return {}

    tot_min = sum(r["minutes"] for r in records)
    tot_pts = sum(r["points"] for r in records)
    tot_reb = sum(r["rebounds"] for r in records)
    tot_ast = sum(r["assists"] for r in records)
    tot_stl = sum(r["steals"] for r in records)
    tot_blk = sum(r["blocks"] for r in records)
    tot_tov = sum(r["turnovers"] for r in records)
    tot_pm = sum(r["plus_minus"] for r in records)
    tot_wins = sum(r["win"] for r in records)

    fgm = sum(r["fg_made"] for r in records)
    fga = sum(r["fg_attempted"] for r in records)
    fg3m = sum(r["fg3_made"] for r in records)
    fg3a = sum(r["fg3_attempted"] for r in records)
    ftm = sum(r["ft_made"] for r in records)
    fta = sum(r["ft_attempted"] for r in records)

    seasons = sorted({r["season"] for r in records})
    teams = sorted({r["team"] for r in records})
    best_pts_game = max(records, key=lambda r: (r["points"], r["rebounds"], r["assists"]))

    return {
        "player_id": records[0]["player_id"],
        "player_name": records[-1]["player_name"],
        "games": n,
        "wins": tot_wins,
        "win_pct": 100.0 * tot_wins / n,
        "seasons": seasons,
        "teams": teams,
        "mpg": tot_min / n,
        "ppg": tot_pts / n,
        "rpg": tot_reb / n,
        "apg": tot_ast / n,
        "spg": tot_stl / n,
        "bpg": tot_blk / n,
        "tov": tot_tov / n,
        "plus_minus_avg": tot_pm / n,
        "total_points": tot_pts,
        "fg_made": fgm,
        "fg_attempted": fga,
        "fg_pct": (100.0 * fgm / fga) if fga > 0 else 0.0,
        "fg3_made": fg3m,
        "fg3_attempted": fg3a,
        "fg3_pct": (100.0 * fg3m / fg3a) if fg3a > 0 else 0.0,
        "ft_made": ftm,
        "ft_attempted": fta,
        "ft_pct": (100.0 * ftm / fta) if fta > 0 else 0.0,
        "max_points": best_pts_game["points"],
        "max_points_date": best_pts_game["game_date"],
        "max_points_opp": best_pts_game["opponent"],
        "max_rebounds": max(r["rebounds"] for r in records),
        "max_assists": max(r["assists"] for r in records),
        "max_blocks": max(r["blocks"] for r in records),
        "max_steals": max(r["steals"] for r in records),
    }


def season_evolution(records: list[dict[str, Any]]) -> list[dict[str, Any]]:
    """Compute season-by-season statistical summaries from a player's records."""
    by_season: dict[str, list[dict[str, Any]]] = defaultdict(list)
    for r in records:
        by_season[r["season"]].append(r)

    result = []
    for s in sorted(by_season):
        summary = compute_player_summary(by_season[s])
        summary["season"] = s
        result.append(summary)
    return result


def top_performances(
    records: list[dict[str, Any]],
    metric: str = "points",
    top_k: int = 10,
) -> list[dict[str, Any]]:
    """Return the top-k single-game performances sorted by `metric` descending."""
    return sorted(
        records,
        key=lambda r: (r[metric], r["points"], r["rebounds"], r["assists"]),
        reverse=True,
    )[:top_k]


def top_season_leaders(
    records: list[dict[str, Any]],
    min_games: int = 100,
    top_k: int = 10,
) -> list[dict[str, Any]]:
    """Top scorers across the 2020-2025 window with at least `min_games` played."""
    by_player: dict[int, list[dict[str, Any]]] = defaultdict(list)
    for r in records:
        by_player[r["player_id"]].append(r)

    summaries = []
    for recs in by_player.values():
        if len(recs) >= min_games:
            summaries.append(compute_player_summary(recs))
    summaries.sort(key=lambda s: s["ppg"], reverse=True)
    return summaries[:top_k]


def main() -> None:
    records = lire_enregistrements_nba(CHEMIN_CSV_DEFAUT)
    index_a = construire_index_depuis_liste(records, strategie="A", ordre=2)
    index_b = construire_index_depuis_liste(records, strategie="B", ordre=2)

    out: list[str] = [
        "=== NBA PLAYER PERFORMANCE ANALYSIS (2020-2021 TO 2024-2025) ===",
        f"Total competitive played box scores: {len(records):,}",
        "Note: Global FG%, 3P%, and FT% are computed from total made / total attempted.",
        "Note: Victor Wembanyama entered the NBA in 2023-2024 (2 seasons, 117 games),",
        "whereas LeBron James and Stephen Curry cover all 5 seasons (2020-2025).",
        "A dedicated shared-window comparison (2023-2025) is provided below.",
        "",
        "--- 1. Featured Players: Full Available Window (via B-Tree Strategy A) ---",
        f"{'Player':20s} | {'Seasons':9s} | {'GP':>3s} | {'MPG':>5s} | {'PPG':>5s} | {'RPG':>5s} | {'APG':>5s} | {'SPG':>4s} | {'BPG':>4s} | {'FG%':>5s} | {'3P%':>5s} | {'FT%':>5s} | {'High':>4s}",
        "-" * 116,
    ]

    for pid, _ in FEATURED_PLAYERS:
        recs = index_a.rechercher(pid) or []
        s = compute_player_summary(recs)
        span = f"{s['seasons'][0][:4]}-{s['seasons'][-1][-2:]}"
        out.append(
            f"{s['player_name']:20s} | {span:9s} | {s['games']:3d} | {s['mpg']:5.1f} | "
            f"{s['ppg']:5.2f} | {s['rpg']:5.2f} | {s['apg']:5.2f} | {s['spg']:4.2f} | "
            f"{s['bpg']:4.2f} | {s['fg_pct']:5.1f} | {s['fg3_pct']:5.1f} | {s['ft_pct']:5.1f} | "
            f"{s['max_points']:4d}"
        )

    out.extend([
        "",
        "--- 2. Fair Shared-Period Comparison: Seasons 2023-2024 & 2024-2025 (via Strategy B) ---",
        f"{'Player':20s} | {'GP':>3s} | {'MPG':>5s} | {'PPG':>5s} | {'RPG':>5s} | {'APG':>5s} | {'SPG':>4s} | {'BPG':>4s} | {'FG%':>5s} | {'3P%':>5s} | {'FT%':>5s} | {'+/-':>5s}",
        "-" * 105,
    ])
    for pid, _ in FEATURED_PLAYERS:
        recs_23_25 = (index_b.rechercher((pid, "2023-2024")) or []) + (
            index_b.rechercher((pid, "2024-2025")) or []
        )
        s = compute_player_summary(recs_23_25)
        out.append(
            f"{s['player_name']:20s} | {s['games']:3d} | {s['mpg']:5.1f} | {s['ppg']:5.2f} | "
            f"{s['rpg']:5.2f} | {s['apg']:5.2f} | {s['spg']:4.2f} | {s['bpg']:4.2f} | "
            f"{s['fg_pct']:5.1f} | {s['fg3_pct']:5.1f} | {s['ft_pct']:5.1f} | {s['plus_minus_avg']:+5.2f}"
        )

    out.append("")
    out.append("--- 3. Season-by-Season Evolution (Featured Players) ---")
    for pid, name in FEATURED_PLAYERS:
        recs = index_a.rechercher(pid) or []
        out.append(f"\n[{name} (player_id={pid})]")
        out.append(
            f"  {'Season':9s} | {'GP':>3s} | {'PPG':>5s} | {'RPG':>5s} | {'APG':>5s} | {'SPG':>4s} | {'BPG':>4s} | {'FG%':>5s} | {'3P%':>5s} | {'FT%':>5s}"
        )
        for ev in season_evolution(recs):
            out.append(
                f"  {ev['season']:9s} | {ev['games']:3d} | {ev['ppg']:5.2f} | {ev['rpg']:5.2f} | "
                f"{ev['apg']:5.2f} | {ev['spg']:4.2f} | {ev['bpg']:4.2f} | "
                f"{ev['fg_pct']:5.1f} | {ev['fg3_pct']:5.1f} | {ev['ft_pct']:5.1f}"
            )

    out.extend(["", "--- 4. Top 10 Single-Game Scoring Performances (2020-2025) ---"])
    for idx, g in enumerate(top_performances(records, "points", 10), 1):
        out.append(
            f"  {idx:2d}. {g['player_name']:22s} | {g['points']:2d} PTS, {g['rebounds']:2d} REB, "
            f"{g['assists']:2d} AST | {g['fg_made']:2d}/{g['fg_attempted']:2d} FG, "
            f"{g['fg3_made']:2d}/{g['fg3_attempted']:2d} 3P | {g['game_date']} ({g['team']} vs {g['opponent']}, {g['game_type']})"
        )

    out.extend(["", "--- 5. Top 5 Single-Game Blocks & Rebounds ---"])
    for idx, g in enumerate(top_performances(records, "blocks", 5), 1):
        out.append(
            f"  BLK {idx}. {g['player_name']:22s} | {g['blocks']:2d} BLK, {g['points']:2d} PTS, "
            f"{g['rebounds']:2d} REB | {g['game_date']} ({g['team']} vs {g['opponent']})"
        )
    for idx, g in enumerate(top_performances(records, "rebounds", 5), 1):
        out.append(
            f"  REB {idx}. {g['player_name']:22s} | {g['rebounds']:2d} REB, {g['points']:2d} PTS | "
            f"{g['game_date']} ({g['team']} vs {g['opponent']})"
        )

    out.extend(["", "--- 6. Top 10 Scoring Averages (Min. 100 Games Played, 2020-2025) ---"])
    for idx, s in enumerate(top_season_leaders(records, min_games=100, top_k=10), 1):
        out.append(
            f"  {idx:2d}. {s['player_name']:24s} | GP={s['games']:3d} | PPG={s['ppg']:5.2f} | "
            f"RPG={s['rpg']:5.2f} | APG={s['apg']:5.2f} | FG%={s['fg_pct']:5.1f} | 3P%={s['fg3_pct']:5.1f}"
        )

    text = "\n".join(out) + "\n"
    ANALYTICS_OUT.write_text(text, encoding="utf-8")
    print(text)


if __name__ == "__main__":
    main()
