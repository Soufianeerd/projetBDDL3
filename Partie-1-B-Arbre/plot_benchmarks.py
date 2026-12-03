"""Génère deux graphiques vectoriels TikZ/PDF à partir des mesures RÉELLES
de `Partie-1-B-Arbre/results_benchmark.txt` (aucune donnée inventée).

Sorties :
- Rapport/figures/perf_scaling.pdf : Temps d'insertion & hauteur vs volume (n = 2)
- Rapport/figures/perf_orders.pdf  : Temps de recherche & hauteur vs ordre n (39 192 lignes)
"""

from __future__ import annotations

import re
import subprocess
import tempfile
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
RESULTS_FILE = BASE_DIR / "results_benchmark.txt"
FIG_DIR = BASE_DIR.parent / "Rapport" / "figures"


def parse_results(text: str) -> tuple[list[dict], list[dict]]:
    scaling: list[dict] = []
    orders: list[dict] = []
    section = 0
    for line in text.splitlines():
        if "Montée en charge" in line:
            section = 1
            continue
        if "Impact de l'ordre" in line:
            section = 2
            continue
        if "Référence" in line:
            section = 0
            continue
        if "|" not in line or "Enreg." in line or "Rech.OK" in line:
            continue
        parts = [p.strip().rstrip("%") for p in line.split("|")]
        if section == 1 and len(parts) == 7 and parts[0].isdigit():
            scaling.append({
                "enreg": int(parts[0]),
                "cles": int(parts[1]),
                "hauteur": int(parts[2]),
                "pages": int(parts[3]),
                "rempl": float(parts[4]),
                "insert_s": float(parts[5]),
            })
        elif section == 2 and len(parts) == 8 and parts[0].isdigit():
            orders.append({
                "n": int(parts[0]),
                "max_cles": int(parts[1]),
                "hauteur": int(parts[2]),
                "pages": int(parts[3]),
                "rempl": float(parts[4]),
                "insert_s": float(parts[5]),
                "rech_ok": float(parts[6]),
                "rech_ko": float(parts[7]),
            })
    return scaling, orders


def compile_tikz(tex_code: str, out_pdf: Path) -> None:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory() as tmp:
        tex_path = Path(tmp) / "chart.tex"
        tex_path.write_text(tex_code, encoding="utf-8")
        subprocess.run(
            ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "chart.tex"],
            cwd=tmp,
            check=True,
            stdout=subprocess.DEVNULL,
            stderr=subprocess.STDOUT,
        )
        out_pdf.write_bytes((Path(tmp) / "chart.pdf").read_bytes())
    print(f"[OK] Graphique genere : {out_pdf}")


def build_scaling_tex(scaling: list[dict]) -> str:
    max_t = max(d["insert_s"] for d in scaling) * 1.15
    max_e = max(d["enreg"] for d in scaling)
    coords = []
    labels = []
    for idx, d in enumerate(scaling):
        x = 1.0 + 9.0 * (d["enreg"] / max_e)
        y = 0.8 + 4.8 * (d["insert_s"] / max_t)
        coords.append(f"({x:.2f},{y:.2f})")
        labels.append(
            f"\\fill[blue!70!black] ({x:.2f},{y:.2f}) circle (2.2pt);"
            f"\\node[above,font=\\scriptsize] at ({x:.2f},{y + 0.12:.2f}) {{{d['insert_s']:.3f}s (h={d['hauteur']})}};"
            f"\\node[below,font=\\scriptsize] at ({x:.2f},0.72) {{{d['enreg']:,}}};".replace(",", "\\,")
        )
    poly = " -- ".join(coords)
    return rf"""\documentclass[10pt]{{article}}
\usepackage[paperwidth=13.5cm,paperheight=7.5cm,margin=0.4cm]{{geometry}}
\usepackage[utf8]{{inputenc}}
\usepackage[T1]{{fontenc}}
\usepackage{{lmodern}}
\usepackage{{tikz}}
\pagestyle{{empty}}
\begin{{document}}
\centering
\begin{{tikzpicture}}[x=1cm,y=1cm,font=\sffamily\footnotesize]
  \node[font=\sffamily\bfseries] at (6.0,6.3) {{Insertion Time and Tree Height vs. Dataset Size ($n = 2$)}};
  \draw[->,thick] (0.8,0.8) -- (11.2,0.8) node[right] {{Records}};
  \draw[->,thick] (0.8,0.8) -- (0.8,5.9) node[above] {{Time (s)}};
  \draw[blue!70!black,very thick] {poly};
  {"".join(labels)}
\end{{tikzpicture}}
\end{{document}}
"""


def build_orders_tex(orders: list[dict]) -> str:
    max_us = max(max(d["rech_ok"], d["rech_ko"]) for d in orders) * 1.2
    bars = []
    for idx, d in enumerate(orders):
        xc = 1.8 + idx * 2.0
        h_ok = 4.6 * (d["rech_ok"] / max_us)
        h_ko = 4.6 * (d["rech_ko"] / max_us)
        bars.append(
            f"\\fill[teal!70!black] ({xc - 0.35:.2f},0.8) rectangle ({xc - 0.02:.2f},{0.8 + h_ok:.2f});"
            f"\\fill[orange!80!black] ({xc + 0.02:.2f},0.8) rectangle ({xc + 0.35:.2f},{0.8 + h_ko:.2f});"
            f"\\node[above,font=\\tiny] at ({xc - 0.18:.2f},{0.8 + h_ok:.2f}) {{{d['rech_ok']:.1f}}};"
            f"\\node[above,font=\\tiny] at ({xc + 0.18:.2f},{0.8 + h_ko:.2f}) {{{d['rech_ko']:.1f}}};"
            f"\\node[below,font=\\scriptsize,align=center] at ({xc:.2f},0.72) {{$n={d['n']}$\\\\(h={d['hauteur']})}};"
        )
    return rf"""\documentclass[10pt]{{article}}
\usepackage[paperwidth=13.5cm,paperheight=7.8cm,margin=0.4cm]{{geometry}}
\usepackage[utf8]{{inputenc}}
\usepackage[T1]{{fontenc}}
\usepackage{{lmodern}}
\usepackage{{tikz}}
\pagestyle{{empty}}
\begin{{document}}
\centering
\begin{{tikzpicture}}[x=1cm,y=1cm,font=\sffamily\footnotesize]
  \node[font=\sffamily\bfseries] at (6.0,6.6) {{Average Lookup Time ($\mu$s) and Height by B-Tree Order (39\,192 records)}};
  \draw[->,thick] (0.8,0.8) -- (11.5,0.8);
  \draw[->,thick] (0.8,0.8) -- (0.8,6.0) node[above] {{$\mu$s / lookup}};
  {"".join(bars)}
  \fill[teal!70!black] (7.6,5.8) rectangle (7.95,6.05);
  \node[right,font=\scriptsize] at (8.0,5.92) {{Existing key}};
  \fill[orange!80!black] (9.8,5.8) rectangle (10.15,6.05);
  \node[right,font=\scriptsize] at (10.2,5.92) {{Missing key}};
\end{{tikzpicture}}
\end{{document}}
"""


def main() -> None:
    if not RESULTS_FILE.exists():
        raise FileNotFoundError(
            f"{RESULTS_FILE} introuvable : exécutez d'abord `python3 Partie-1-B-Arbre/benchmark.py`."
        )
    scaling, orders = parse_results(RESULTS_FILE.read_text(encoding="utf-8"))
    if not scaling or not orders:
        raise ValueError("Impossible d'extraire les tableaux de results_benchmark.txt.")
    compile_tikz(build_scaling_tex(scaling), FIG_DIR / "perf_scaling.pdf")
    compile_tikz(build_orders_tex(orders), FIG_DIR / "perf_orders.pdf")


if __name__ == "__main__":
    main()
