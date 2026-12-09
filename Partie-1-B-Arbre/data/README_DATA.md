# NBA Player Box-Score Dataset (2020-2021 to 2024-2025)

## Provenance and License

- **Primary source**: [Historical NBA Data and Player Box Scores](https://www.kaggle.com/datasets/eoinamoore/historical-nba-data-and-player-box-scores) by Eoin A. Moore (Kaggle).
- **Pipeline documentation**: [eoinmooremath/nba-data-pipeline](https://github.com/eoinmooremath/nba-data-pipeline) (MIT License).
- **Source version**: Kaggle dataset **v571** (`lastUpdated: 2026-12-09T07:45:53.85Z`).
- **License & redistribution**: **`CC0: Public Domain`** (verified via Kaggle API metadata; unrestricted educational and research reuse and redistribution).
- **Retrieval date**: `2026-12-09`.
- **Extraction strategy**: Rather than downloading the full 1.88 GB multi-table archive, only the first **55 MiB** (`57,671,681` bytes, HTTP `206` range request) of `PlayerStatistics.csv` (stored in reverse chronological order) was retrieved (`SHA-256: e71ad920301e777ab528fa1b470b0d965ea07d9270a92e7a9a00647663391dc8`). This slice spans `2019-12-20` to `2026-12-08`, capturing 100% of seasons `2020-2021` through `2024-2025`.

## Filtering and Cleaning Rules (`prepare_nba_data.py`)

1. **Season window**: Official NBA `gameId` season prefix filtered to complete seasons `2020-2021`, `2021-2022`, `2022-2023`, `2023-2024`, and `2024-2025` (`181,510` raw rows).
2. **Competitive games only**: Excluded `11,980` exhibition rows (`11,835` Preseason and `145` All-Star Game). Kept `169,530` competitive rows (`Regular Season`, `Playoffs`, `Play-in Tournament`, `NBA Emirates Cup`, and `NBA Cup`).
3. **Technical duplicate check**: Verified `0` duplicate `(personId, gameId)` pairs across all `169,530` competitive rows.
4. **Non-played appearances (DNP) removed**: Excluded `32,190` rows with missing `numMinutes` and `1,151` rows with `numMinutes <= 0` (`33,341` DNP rows total), retaining only games where the player actually stepped onto the court.
5. **Franchise label normalization**: Normalized `49` player rows and `43` opponent rows labeled `"LA Clippers"` to `"Los Angeles Clippers"`, restoring the exact **30 NBA franchises**.
6. **Logical consistency check**: Verified `0` shooting anomalies (`fg_made > fg_attempted`, `fg3_made > fg3_attempted`, or `ft_made > ft_attempted`) and `0` missing numeric fields across all `136,189` cleaned records.
7. **Chronological ordering**: Sorted ascending by `(game_date, game_id, int(player_id))`.

## Cleaned Deliverable Summary

- **File**: `Partie-1-B-Arbre/data/nba_player_box_scores_2020_2025.csv`
- **Size**: `19,003,293` bytes (`18.12 MiB`), UTF-8, comma-delimited, 24 columns.
- **SHA-256**: `3806748d914ac802c6a842bdf39df5fcbb1dadc170e2e65a8dc6984d98224466`
- **Volume**: **136,189** authentic player-game box scores across **6,454** competitive games, **990** distinct players, **30** NBA franchises, and **5** complete seasons (`2020-12-22` to `2025-06-22`).
- **Indexing key cardinalities**:
  - Strategy A (`player_id`): **990** distinct keys (avg. `137.56` games/key, max `457` for Mikal Bridges).
  - Strategy B (`(player_id, season)`): **2,823** distinct keys (avg. `48.24` games/key, max `105` for Max Strus in `2022-2023`).
  - Strategy C (`(player_id, game_id)`): **136,189** distinct keys (100% unique, 0 duplicates).
