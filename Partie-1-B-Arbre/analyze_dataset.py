"""Reproducible statistical analysis of `codes_postaux_france.csv` (Part I).

Run:
    python3 Partie-1-B-Arbre/analyze_dataset.py

Outputs:
- Partie-1-B-Arbre/results_dataset_stats.txt : authentic computed dataset metrics
- Rapport/figures/dataset_duplicates.pdf     : vector TikZ bar chart of INSEE multiplicity
"""

from __future__ import annotations

import csv
import subprocess
import tempfile
from collections import Counter
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
CSV_PATH = BASE_DIR / "data" / "codes_postaux_france.csv"
STATS_OUT = BASE_DIR / "results_dataset_stats.txt"
FIG_OUT = BASE_DIR.parent / "Rapport" / "figures" / "dataset_duplicates.pdf"


def analyze() -> tuple[str, list[tuple[str, int, int, float]]]:
    with CSV_PATH.open(encoding="cp1252", newline="") as f:
        rows = list(csv.DictReader(f, delimiter=";"))

    total_rows = len(rows)
    insee_counts = Counter(r["#Code_commune_INSEE"].strip() for r in rows)
    cp_counts = Counter(r["Code_postal"].strip() for r in rows)
    commune_counts = Counter(r["Nom_de_la_commune"].strip() for r in rows)
    ach_counts = Counter(r["Libellé_d_acheminement"].strip() for r in rows)
    l5_nonempty = [r["Ligne_5"].strip() for r in rows if r["Ligne_5"].strip()]

    by_insee: dict[str, list[dict[str, str]]] = {}
    for r in rows:
        by_insee.setdefault(r["#Code_commune_INSEE"].strip(), []).append(r)

    bucket_defs = [
        ("1", lambda c: c == 1),
        ("2", lambda c: c == 2),
        ("3", lambda c: c == 3),
        ("4--5", lambda c: 4 <= c <= 5),
        ("6--10", lambda c: 6 <= c <= 10),
        (r"$\ge 11$", lambda c: c >= 11),
    ]
    buckets: list[tuple[str, int, int, float]] = []
    for label, pred in bucket_defs:
        k_cnt = sum(1 for c in insee_counts.values() if pred(c))
        r_cnt = sum(c for c in insee_counts.values() if pred(c))
        buckets.append((label, k_cnt, r_cnt, 100.0 * k_cnt / len(insee_counts)))

    multi_keys = sum(1 for c in insee_counts.values() if c > 1)
    multi_rows = sum(c for c in insee_counts.values() if c > 1)
    extra_rows = multi_rows - multi_keys

    insee_seq = [r["#Code_commune_INSEE"].strip() for r in rows]
    inversions = sum(1 for a, b in zip(insee_seq, insee_seq[1:]) if a > b)
    non_numeric = sorted(k for k in insee_counts if not k.isdigit())

    lines = [
        "=== AUTHENTIC DATASET STATISTICAL ANALYSIS (codes_postaux_france.csv) ===",
        f"File size (bytes)          : {CSV_PATH.stat().st_size}",
        f"Total records              : {total_rows}",
        f"Distinct INSEE keys        : {len(insee_counts)} (mean {total_rows / len(insee_counts):.4f} rows/key, max {max(insee_counts.values())})",
        f"Distinct Postal Codes      : {len(cp_counts)} (mean {total_rows / len(cp_counts):.4f} rows/key, max {max(cp_counts.values())})",
        f"Distinct Municipality names: {len(commune_counts)}",
        f"Distinct Routing labels    : {len(ach_counts)}",
        f"Non-empty Ligne_5 rows     : {len(l5_nonempty)} ({len(set(l5_nonempty))} distinct)",
        f"Alphanumeric INSEE codes   : {len(non_numeric)} (e.g., {', '.join(non_numeric[:5])})",
        f"File-order INSEE inversions: {inversions} (range {insee_seq[0]} .. {insee_seq[-1]})",
        "",
        "--- INSEE Key Multiplicity Breakdown ---",
        f"Single-record keys         : {total_rows - multi_rows} keys ({100.0 * (len(insee_counts) - multi_keys) / len(insee_counts):.2f}%)",
        f"Multi-record keys (>1 row) : {multi_keys} keys ({100.0 * multi_keys / len(insee_counts):.2f}%), covering {multi_rows} rows ({100.0 * multi_rows / total_rows:.2f}%), {extra_rows} extra duplicate rows",
    ]
    for label, k_cnt, r_cnt, pct in buckets:
        plain_lbl = label.replace("--", "-").replace(r"$\ge 11$", ">=11")
        lines.append(f"  {plain_lbl:>5} row(s): {k_cnt:>6} keys ({pct:>5.2f}%) | {r_cnt:>6} rows ({100.0 * r_cnt / total_rows:>5.2f}%)")

    lines.append("")
    lines.append("--- Top 10 Municipalities by INSEE Record Count ---")
    for code, cnt in insee_counts.most_common(10):
        name = sorted({r["Nom_de_la_commune"].strip() for r in by_insee[code]})[0]
        cps = sorted({r["Code_postal"].strip() for r in by_insee[code]})
        lines.append(f"  {code} | {name:<25} | {cnt:>2} rows | {len(cps)} distinct CP(s): {', '.join(cps[:4])}")

    return "\n".join(lines) + "\n", buckets


def build_chart_tex(buckets: list[tuple[str, int, int, float]]) -> str:
    # Bar chart focusing on the 2,298 multi-record INSEE keys (counts 2, 3, 4-5, 6-10, >=11)
    dup_buckets = buckets[1:]
    max_k = 1600.0
    x0 = 1.4
    y0, y_span = 1.15, 4.35

    grid_lines = []
    for v in [0, 400, 800, 1200, 1600]:
        yg = y0 + y_span * (v / max_k)
        if v > 0:
            grid_lines.append(f"  \\draw[gray!25,dashed] ({x0:.2f},{yg:.2f}) -- (11.7,{yg:.2f});\n")
        v_fmt = f"{v:,}"
        grid_lines.append(
            f"  \\draw ({x0 - 0.08:.2f},{yg:.2f}) -- ({x0:.2f},{yg:.2f});\n"
            f"  \\node[left,font=\\scriptsize] at ({x0 - 0.10:.2f},{yg:.2f}) {{{v_fmt}}};\n"
        )

    bars = []
    for idx, (label, k_cnt, r_cnt, _) in enumerate(dup_buckets):
        xc = 2.45 + idx * 2.05
        bh = y_span * (k_cnt / max_k)
        k_fmt = f"{k_cnt:,}"
        r_fmt = f"{r_cnt:,}"
        color = "idmcpetrol" if idx < 3 else "idmcaccent"
        bars.append(
            f"  \\fill[{color}] ({xc - 0.48:.2f},{y0:.2f}) rectangle ({xc + 0.48:.2f},{y0 + bh:.2f});\n"
            f"  \\node[above,font=\\scriptsize\\bfseries,text={color}] at ({xc:.2f},{y0 + bh + 0.04:.2f}) {{{k_fmt}}};\n"
            f"  \\node[below,font=\\scriptsize,align=center] at ({xc:.2f},{y0 - 0.08:.2f}) {{{label} rows\\\\({r_fmt} rec.)}};\n"
        )

    return rf"""\documentclass[10pt]{{article}}
\usepackage[paperwidth=14.0cm,paperheight=7.9cm,margin=0.25cm]{{geometry}}
\usepackage[utf8]{{inputenc}}
\usepackage[T1]{{fontenc}}
\usepackage{{lmodern}}
\usepackage{{xcolor}}
\usepackage{{tikz}}
\definecolor{{idmcpetrol}}{{HTML}}{{005C64}}
\definecolor{{idmcaccent}}{{HTML}}{{B85C00}}
\pagestyle{{empty}}
\begin{{document}}
\centering
\begin{{tikzpicture}}[x=1cm,y=1cm,font=\sffamily\footnotesize]
  \node[font=\sffamily\bfseries,text=idmcpetrol] at (6.55,6.75) {{Distribution of the 2,298 Multi-Record INSEE Keys (6,483 Records Total)}};
{"".join(grid_lines)}  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- (11.95,{y0:.2f});
  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- ({x0:.2f},{y0 + y_span + 0.35:.2f}) node[above=2pt] {{Distinct INSEE keys}};
{"".join(bars)}  \node[draw=idmcpetrol!45,rounded corners=2.5pt,fill=idmcpetrol!5,align=left,font=\scriptsize,inner sep=4.5pt] at (9.15,4.65) {{\textbf{{Context (35,007 keys total):}}\\32,709 single-record keys (93.44\%)\\2,298 multi-record keys (6.56\%)\\4,185 extra rows preserved by lists}};
\end{{tikzpicture}}
\end{{document}}
"""


def main() -> None:
    report_txt, buckets = analyze()
    STATS_OUT.write_text(report_txt, encoding="utf-8")
    print(report_txt)

    FIG_OUT.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        tex_path = Path(tmp) / "dup_chart.tex"
        tex_path.write_text(build_chart_tex(buckets), encoding="utf-8")
        subprocess.run(
            ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "dup_chart.tex"],
            cwd=tmp,
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.STDOUT,
        )
        FIG_OUT.write_bytes((Path(tmp) / "dup_chart.pdf").read_bytes())
    print(f"[OK] Chart generated: {FIG_OUT}")


if __name__ == "__main__":
    main()
