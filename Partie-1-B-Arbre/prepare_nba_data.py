"""Deterministic extraction, cleaning, and quality audit script for the NBA
player box-score dataset (seasons 2020-2021 through 2024-2025).

Source:
    Kaggle: eoinamoore/historical-nba-data-and-player-box-scores (v571, CC0)
    Pipeline docs: https://github.com/eoinmooremath/nba-data-pipeline
    File extracted: PlayerStatistics.csv (chronological 55 MB prefix slice)

Produces:
    - Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv
    - Partie-1-B-Arbre/results_dataset_stats.txt
"""

from __future__ import annotations

import csv
import hashlib
from collections import Counter
from datetime import datetime
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
DATA_DIR = BASE_DIR / "data"
RAW_SLICE = DATA_DIR / ".raw_slice_55mb.csv"
OUT_CSV = DATA_DIR / "nba_player_box_scores_2020_2025.csv"
STATS_OUT = BASE_DIR / "results_dataset_stats.txt"

TARGET_SEASONS = {
    "2020-2021",
    "2021-2022",
    "2022-2023",
    "2023-2024",
    "2024-2025",
}
COMPETITIVE_TYPES = {
    "Regular Season",
    "NBA Emirates Cup",
    "NBA Cup",
    "Playoffs",
    "Play-in Tournament",
}

TEAM_NORMALIZATION = {
    "LA Clippers": "Los Angeles Clippers",
}

OUTPUT_FIELDS = [
    "player_id",
    "player_name",
    "game_id",
    "game_date",
    "season",
    "game_type",
    "team",
    "opponent",
    "home",
    "win",
    "minutes",
    "points",
    "rebounds",
    "assists",
    "steals",
    "blocks",
    "turnovers",
    "fg_made",
    "fg_attempted",
    "fg3_made",
    "fg3_attempted",
    "ft_made",
    "ft_attempted",
    "plus_minus",
]


def sha256_file(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def infer_season(game_id: str) -> str:
    s = str(game_id).strip().zfill(10)
    yy = s[3:5]
    if yy.isdigit():
        y = 2000 + int(yy)
        return f"{y}-{y + 1}"
    return "UNKNOWN"


def parse_minutes(raw: str | None) -> float | None:
    s = (raw or "").strip()
    if not s:
        return None
    if ":" in s:
        mins, secs = s.split(":", 1)
        return float(mins) + float(secs) / 60.0
    return float(s)


def parse_int(raw: str | None) -> int:
    s = (raw or "").strip()
    if not s:
        return 0
    return int(round(float(s)))


def normalize_team(city: str, name: str) -> tuple[str, bool]:
    full = f"{city.strip()} {name.strip()}".strip()
    if full in TEAM_NORMALIZATION:
        return TEAM_NORMALIZATION[full], True
    return full, False


def main() -> None:
    if not RAW_SLICE.exists():
        raise FileNotFoundError(f"Raw slice missing: {RAW_SLICE}")

    raw_sha = sha256_file(RAW_SLICE)
    raw_size = RAW_SLICE.stat().st_size

    with open(RAW_SLICE, encoding="utf-8", errors="replace", newline="") as f:
        raw_lines = f.readlines()

    # Drop final line in case HTTP byte-range cut mid-record
    raw_lines = raw_lines[:-1]
    reader = csv.DictReader(raw_lines)
    raw_fieldnames = list(reader.fieldnames or [])

    total_slice_rows = 0
    in_season_all_types = 0
    excluded_exhibition = Counter()
    competitive_raw = 0
    dnp_missing_min = 0
    dnp_zero_min = 0
    tech_duplicates = 0
    team_norm_count = 0
    opp_norm_count = 0
    bad_shot_anomalies = 0

    seen_pairs: set[tuple[str, str]] = set()
    cleaned_rows: list[dict] = []

    for row in reader:
        total_slice_rows += 1
        gid = (row.get("gameId") or "").strip()
        season = infer_season(gid)
        if season not in TARGET_SEASONS:
            continue
        in_season_all_types += 1

        gtype = (row.get("gameType") or "").strip()
        if gtype not in COMPETITIVE_TYPES:
            excluded_exhibition[gtype or "<empty>"] += 1
            continue
        competitive_raw += 1

        pid = (row.get("personId") or "").strip()
        pair = (pid, gid)
        if pair in seen_pairs:
            tech_duplicates += 1
            continue

        mins = parse_minutes(row.get("numMinutes"))
        if mins is None:
            dnp_missing_min += 1
            continue
        if mins <= 0.0:
            dnp_zero_min += 1
            continue

        seen_pairs.add(pair)

        team, t_norm = normalize_team(row.get("playerteamCity", ""), row.get("playerteamName", ""))
        opp, o_norm = normalize_team(row.get("opponentteamCity", ""), row.get("opponentteamName", ""))
        if t_norm:
            team_norm_count += 1
        if o_norm:
            opp_norm_count += 1

        fgm = parse_int(row.get("fieldGoalsMade"))
        fga = parse_int(row.get("fieldGoalsAttempted"))
        fg3m = parse_int(row.get("threePointersMade"))
        fg3a = parse_int(row.get("threePointersAttempted"))
        ftm = parse_int(row.get("freeThrowsMade"))
        fta = parse_int(row.get("freeThrowsAttempted"))
        if fgm > fga or fg3m > fg3a or ftm > fta:
            bad_shot_anomalies += 1

        dt_raw = (row.get("gameDateTimeEst") or row.get("gameDate") or "").strip()
        game_date = dt_raw[:10]
        pname = f"{(row.get('firstName') or '').strip()} {(row.get('lastName') or '').strip()}".strip()

        cleaned_rows.append({
            "player_id": pid,
            "player_name": pname,
            "game_id": gid,
            "game_date": game_date,
            "season": season,
            "game_type": gtype,
            "team": team,
            "opponent": opp,
            "home": parse_int(row.get("home")),
            "win": parse_int(row.get("win")),
            "minutes": f"{mins:.2f}",
            "points": parse_int(row.get("points")),
            "rebounds": parse_int(row.get("reboundsTotal")),
            "assists": parse_int(row.get("assists")),
            "steals": parse_int(row.get("steals")),
            "blocks": parse_int(row.get("blocks")),
            "turnovers": parse_int(row.get("turnovers")),
            "fg_made": fgm,
            "fg_attempted": fga,
            "fg3_made": fg3m,
            "fg3_attempted": fg3a,
            "ft_made": ftm,
            "ft_attempted": fta,
            "plus_minus": parse_int(row.get("plusMinusPoints")),
        })

    # Sort chronologically ascending by (game_date, game_id, int(player_id))
    cleaned_rows.sort(key=lambda r: (r["game_date"], r["game_id"], int(r["player_id"])))

    with open(OUT_CSV, "w", encoding="utf-8", newline="") as f:
        writer = csv.DictWriter(f, fieldnames=OUTPUT_FIELDS)
        writer.writeheader()
        writer.writerows(cleaned_rows)

    out_sha = sha256_file(OUT_CSV)
    out_size = OUT_CSV.stat().st_size

    # Compute summary stats on cleaned dataset
    players = {r["player_id"] for r in cleaned_rows}
    games = {r["game_id"] for r in cleaned_rows}
    teams = {r["team"] for r in cleaned_rows}
    seasons_cnt = Counter(r["season"] for r in cleaned_rows)
    gtype_cnt = Counter(r["game_type"] for r in cleaned_rows)
    player_cnt = Counter(r["player_id"] for r in cleaned_rows)
    ps_cnt = Counter((r["player_id"], r["season"]) for r in cleaned_rows)
    pg_cnt = Counter((r["player_id"], r["game_id"]) for r in cleaned_rows)

    min_date = cleaned_rows[0]["game_date"]
    max_date = cleaned_rows[-1]["game_date"]

    # Distribution of games per player (Strategy A)
    multi_players = sum(1 for v in player_cnt.values() if v > 1)
    max_p_id, max_p_n = player_cnt.most_common(1)[0]
    max_p_name = next(r["player_name"] for r in cleaned_rows if r["player_id"] == max_p_id)
    multi_ps = sum(1 for v in ps_cnt.values() if v > 1)
    max_ps_key, max_ps_n = ps_cnt.most_common(1)[0]
    max_ps_name = next(r["player_name"] for r in cleaned_rows if r["player_id"] == max_ps_key[0])

    lines = [
        "=== NBA PLAYER BOX-SCORES DATASET AUDIT (2020-2021 TO 2024-2025) ===",
        f"Extraction date            : {datetime.now().strftime('%Y-%m-%d %H:%M:%S')}",
        "Kaggle source              : eoinamoore/historical-nba-data-and-player-box-scores (v571)",
        "License                    : CC0: Public Domain",
        "Pipeline docs              : https://github.com/eoinmooremath/nba-data-pipeline",
        f"Raw slice size             : {raw_size:,} bytes (SHA-256: {raw_sha})",
        f"Raw slice total rows       : {total_slice_rows:,} (columns: {len(raw_fieldnames)})",
        f"Rows in seasons 2020-2025  : {in_season_all_types:,}",
        f"Excluded exhibition rows   : {sum(excluded_exhibition.values()):,} ({dict(sorted(excluded_exhibition.items()))})",
        f"Competitive raw rows       : {competitive_raw:,}",
        f"Technical duplicates (p,g) : {tech_duplicates:,}",
        f"Excluded DNP (empty min)   : {dnp_missing_min:,}",
        f"Excluded non-played (<=0)  : {dnp_zero_min:,}",
        f"Team name normalized       : {team_norm_count:,} player rows, {opp_norm_count:,} opponent rows ('LA Clippers' -> 'Los Angeles Clippers')",
        f"Shot logic anomalies       : {bad_shot_anomalies:,} (made > attempted)",
        "",
        "--- Cleaned Dataset Summary ---",
        f"Output file                : Partie-1-B-Arbre/data/{OUT_CSV.name}",
        f"Output size                : {out_size:,} bytes ({out_size / (1024 * 1024):.2f} MiB)",
        f"Output SHA-256             : {out_sha}",
        f"Cleaned played records     : {len(cleaned_rows):,}",
        f"Date span                  : {min_date} to {max_date}",
        f"Distinct players (Strat A) : {len(players):,} (multi-game players: {multi_players:,}, avg: {len(cleaned_rows)/len(players):.2f}, max: {max_p_n} [{max_p_name}, id={max_p_id}])",
        f"Distinct (p,seas) (Strat B): {len(ps_cnt):,} (multi-game keys: {multi_ps:,}, avg: {len(cleaned_rows)/len(ps_cnt):.2f}, max: {max_ps_n} [{max_ps_name}, {max_ps_key[1]}])",
        f"Distinct (p,game) (Strat C): {len(pg_cnt):,} (100.00% unique, 0 duplicate keys)",
        f"Distinct games             : {len(games):,}",
        f"Distinct NBA franchises    : {len(teams):,}",
        f"Distinct seasons           : {len(seasons_cnt):,}",
        "",
        "--- Records per Season ---",
    ]
    for s in sorted(seasons_cnt):
        s_games = len({r["game_id"] for r in cleaned_rows if r["season"] == s})
        s_players = len({r["player_id"] for r in cleaned_rows if r["season"] == s})
        lines.append(f"  {s} : {seasons_cnt[s]:6,} records | {s_games:4,} games | {s_players:3,} distinct players")

    lines.append("")
    lines.append("--- Records per Competitive Game Type ---")
    for gt, c in sorted(gtype_cnt.items(), key=lambda x: -x[1]):
        lines.append(f"  {gt:20s} : {c:6,} records ({100.0 * c / len(cleaned_rows):5.2f}%)")

    report = "\n".join(lines) + "\n"
    STATS_OUT.write_text(report, encoding="utf-8")
    print(report)


if __name__ == "__main__":
    main()
