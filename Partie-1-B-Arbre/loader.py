"""NBA CSV data loader and multi-strategy B-tree builder (Part I).

Source dataset:
    Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv
    - Encoding: UTF-8, comma-delimited (',')
    - 136,189 authentic player box scores (seasons 2020-2021 to 2024-2025)
    - 990 distinct players, 6,454 competitive games, 30 NBA franchises

Supported indexing strategies:
    - 'A' (player_id)           : int key `player_id` -> all games of a player
    - 'B' (player_id, season)   : tuple `(int(player_id), str(season))` -> player season logs
    - 'C' (player_id, game_id)  : tuple `(int(player_id), str(game_id))` -> unique single box score
"""

from __future__ import annotations

import csv
from pathlib import Path
from typing import Any

from btree import BArbre

CHEMIN_CSV_DEFAUT = (
    Path(__file__).resolve().parent / "data" / "nba_player_box_scores_2020_2025.csv"
)

STRATEGIES = ("A", "B", "C")


def parse_nba_row(row: dict[str, str]) -> dict[str, Any]:
    """Convert raw CSV string fields into compact typed Python values."""
    return {
        "player_id": int(row["player_id"]),
        "player_name": row["player_name"],
        "game_id": row["game_id"],
        "game_date": row["game_date"],
        "season": row["season"],
        "game_type": row["game_type"],
        "team": row["team"],
        "opponent": row["opponent"],
        "home": int(row["home"]),
        "win": int(row["win"]),
        "minutes": float(row["minutes"]),
        "points": int(row["points"]),
        "rebounds": int(row["rebounds"]),
        "assists": int(row["assists"]),
        "steals": int(row["steals"]),
        "blocks": int(row["blocks"]),
        "turnovers": int(row["turnovers"]),
        "fg_made": int(row["fg_made"]),
        "fg_attempted": int(row["fg_attempted"]),
        "fg3_made": int(row["fg3_made"]),
        "fg3_attempted": int(row["fg3_attempted"]),
        "ft_made": int(row["ft_made"]),
        "ft_attempted": int(row["ft_attempted"]),
        "plus_minus": int(row["plus_minus"]),
    }


def extract_key(enregistrement: dict[str, Any], strategie: str = "A") -> Any:
    """Build the comparable B-tree key for strategy A, B, or C."""
    s = strategie.upper()
    if s == "A":
        return enregistrement["player_id"]
    if s == "B":
        return (enregistrement["player_id"], enregistrement["season"])
    if s == "C":
        return (enregistrement["player_id"], enregistrement["game_id"])
    raise ValueError(f"Unknown indexing strategy '{strategie}'. Expected one of {STRATEGIES}.")


def lire_enregistrements_nba(
    chemin: str | Path = CHEMIN_CSV_DEFAUT,
    limite: int | None = None,
) -> list[dict[str, Any]]:
    """Load typed NBA box-score records from CSV into memory."""
    enregistrements: list[dict[str, Any]] = []
    with open(chemin, encoding="utf-8", newline="") as fichier:
        lecteur = csv.DictReader(fichier)
        for row in lecteur:
            if limite is not None and len(enregistrements) >= limite:
                break
            enregistrements.append(parse_nba_row(row))
    return enregistrements


def charger_csv(
    chemin: str | Path = CHEMIN_CSV_DEFAUT,
    colonne_cle: str = "player_id",
    ordre: int = 2,
    limite: int | None = None,
    strategie: str | None = None,
) -> tuple[BArbre, int]:
    """Read the NBA CSV file and insert each row into a BArbre.

    Preserves the original `charger_csv` signature while adding `strategie`
    ('A', 'B', 'C'). If `strategie` is omitted, infers it from `colonne_cle`
    ('player_id' -> 'A', 'player_season' -> 'B', 'player_game' -> 'C').

    Returns:
        (arbre, nb_enregistrements_inseres)
    """
    if strategie is None:
        col_map = {
            "player_id": "A",
            "player_season": "B",
            "player_game": "C",
        }
        strategie_eff = col_map.get(colonne_cle, None)
    else:
        strategie_eff = strategie.upper()

    arbre = BArbre(ordre=ordre)
    nb_lignes = 0

    with open(chemin, encoding="utf-8", newline="") as fichier:
        lecteur = csv.DictReader(fichier)
        for raw_row in lecteur:
            if limite is not None and nb_lignes >= limite:
                break
            enr = parse_nba_row(raw_row)
            if strategie_eff is not None:
                cle = extract_key(enr, strategie_eff)
            else:
                cle = raw_row[colonne_cle].strip()
            arbre.inserer(cle, enr)
            nb_lignes += 1

    return arbre, nb_lignes


def construire_index_depuis_liste(
    enregistrements: list[dict[str, Any]],
    strategie: str = "A",
    ordre: int = 2,
) -> BArbre:
    """Build a BArbre directly from an already-loaded list of typed NBA records."""
    arbre = BArbre(ordre=ordre)
    for enr in enregistrements:
        arbre.inserer(extract_key(enr, strategie), enr)
    return arbre


def construire_table_noms(
    enregistrements: list[dict[str, Any]],
) -> tuple[dict[str, list[tuple[int, str]]], dict[int, str]]:
    """Map normalized lowercase player names to (player_id, display_name) pairs."""
    id_to_name: dict[int, str] = {}
    for enr in enregistrements:
        id_to_name[enr["player_id"]] = enr["player_name"]

    name_lookup: dict[str, list[tuple[int, str]]] = {}
    for pid, name in sorted(id_to_name.items()):
        key = name.lower()
        name_lookup.setdefault(key, []).append((pid, name))
    return name_lookup, id_to_name
