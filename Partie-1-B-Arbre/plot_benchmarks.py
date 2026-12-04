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


def parse_results(text: str) -> tuple[list[dict], list[dict], float]:
    scaling: list[dict] = []
    orders: list[dict] = []
    linear_us = 0.0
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
            m = re.search(r":\s*([0-9]+(?:\.[0-9]+)?)", line)
            if m:
                linear_us = float(m.group(1))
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
    return scaling, orders, linear_us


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
    max_t = 0.30
    max_e = 40000.0
    x0, x_span = 1.2, 9.6
    y0, y_span = 1.0, 4.5

    coords = []
    points = []
    # Positions de labels sans chevauchement pour l'axe linéaire 0..40 000
    callouts = [
        (3.45, 1.22, "right"),
        (2.45, 2.15, "above"),
        (4.10, 2.95, "above"),
        (6.00, 3.85, "above"),
        (10.15, 5.08, "left"),
    ]
    for idx, d in enumerate(scaling):
        x = x0 + x_span * (d["enreg"] / max_e)
        y = y0 + y_span * (d["insert_s"] / max_t)
        coords.append(f"({x:.2f},{y:.2f})")
        enreg_lbl = f"{d['enreg']:,}".replace(",", "\\,")
        lbl = f"{enreg_lbl}: {d['insert_s']:.3f}\\,s ($h={d['hauteur']}$)"
        cx, cy, anchor = callouts[idx] if idx < len(callouts) else (x, y + 0.35, "above")
        points.append(
            f"  \\draw[gray!65,thin] ({x:.2f},{y:.2f}) -- ({cx:.2f},{cy:.2f});\n"
            f"  \\fill[idmcpetrol] ({x:.2f},{y:.2f}) circle (2.3pt);\n"
            f"  \\node[{anchor},font=\\scriptsize,fill=white,inner sep=1.2pt] at ({cx:.2f},{cy:.2f}) {{{lbl}}};\n"
        )

    grid_lines = []
    for t_val in [0.00, 0.05, 0.10, 0.15, 0.20, 0.25, 0.30]:
        yg = y0 + y_span * (t_val / max_t)
        if t_val > 0:
            grid_lines.append(f"  \\draw[gray!25,dashed] ({x0:.2f},{yg:.2f}) -- ({x0 + x_span:.2f},{yg:.2f});\n")
        grid_lines.append(
            f"  \\draw ({x0 - 0.08:.2f},{yg:.2f}) -- ({x0:.2f},{yg:.2f});\n"
            f"  \\node[left,font=\\scriptsize] at ({x0 - 0.10:.2f},{yg:.2f}) {{{t_val:.2f}}};\n"
        )

    xticks = []
    for e_val in [0, 10000, 20000, 30000, 40000]:
        xg = x0 + x_span * (e_val / max_e)
        e_fmt = f"{e_val:,}".replace(",", "\\,")
        xticks.append(
            f"  \\draw ({xg:.2f},{y0 - 0.08:.2f}) -- ({xg:.2f},{y0:.2f});\n"
            f"  \\node[below,font=\\scriptsize] at ({xg:.2f},{y0 - 0.10:.2f}) {{{e_fmt}}};\n"
        )

    poly = " -- ".join(coords)
    return rf"""\documentclass[10pt]{{article}}
\usepackage[paperwidth=14.0cm,paperheight=7.8cm,margin=0.25cm]{{geometry}}
\usepackage[utf8]{{inputenc}}
\usepackage[T1]{{fontenc}}
\usepackage{{lmodern}}
\usepackage{{xcolor}}
\usepackage{{tikz}}
\definecolor{{idmcpetrol}}{{HTML}}{{005C64}}
\pagestyle{{empty}}
\begin{{document}}
\centering
\begin{{tikzpicture}}[x=1cm,y=1cm,font=\sffamily\footnotesize]
  \node[font=\sffamily\bfseries,text=idmcpetrol] at (6.0,6.65) {{Temps d'insertion et hauteur selon le volume ($n = 2$, max 4 cl\'es/page)}};
{"".join(grid_lines)}{"".join(xticks)}  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- ({x0 + x_span + 0.45:.2f},{y0:.2f});
  \node[font=\sffamily\footnotesize] at (6.0,0.35) {{Taille du jeu de donn\'ees (nombre d'enregistrements)}};
  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- ({x0:.2f},{y0 + y_span + 0.35:.2f}) node[above=2pt] {{Temps (s)}};
  \draw[idmcpetrol,very thick] {poly};
{"".join(points)}\end{{tikzpicture}}
\end{{document}}
"""


def build_orders_tex(orders: list[dict], linear_us: float) -> str:
    max_us = 10.0
    x0 = 1.15
    y0, y_span = 1.15, 4.5
    grid_lines = []
    for u_val in [0, 2, 4, 6, 8, 10]:
        yg = y0 + y_span * (u_val / max_us)
        if u_val > 0:
            grid_lines.append(f"  \\draw[gray!25,dashed] ({x0:.2f},{yg:.2f}) -- (11.75,{yg:.2f});\n")
        grid_lines.append(
            f"  \\draw ({x0 - 0.08:.2f},{yg:.2f}) -- ({x0:.2f},{yg:.2f});\n"
            f"  \\node[left,font=\\scriptsize] at ({x0 - 0.10:.2f},{yg:.2f}) {{{u_val}}};\n"
        )

    bars = []
    for idx, d in enumerate(orders):
        xc = 2.25 + idx * 2.15
        h_ok = y_span * (d["rech_ok"] / max_us)
        h_ko = y_span * (d["rech_ko"] / max_us)
        pages_fmt = f"{d['pages']:,}".replace(",", "\\,")
        bars.append(
            f"  \\fill[idmcpetrol] ({xc - 0.44:.2f},{y0:.2f}) rectangle ({xc - 0.04:.2f},{y0 + h_ok:.2f});\n"
            f"  \\fill[orange!80!black] ({xc + 0.04:.2f},{y0:.2f}) rectangle ({xc + 0.44:.2f},{y0 + h_ko:.2f});\n"
            f"  \\node[above,font=\\tiny,xshift=-2pt] at ({xc - 0.24:.2f},{y0 + h_ok + 0.02:.2f}) {{{d['rech_ok']:.2f}}};\n"
            f"  \\node[above,font=\\tiny,xshift=2pt] at ({xc + 0.24:.2f},{y0 + h_ko + 0.02:.2f}) {{{d['rech_ko']:.2f}}};\n"
            f"  \\node[below,font=\\scriptsize,align=center] at ({xc:.2f},{y0 - 0.08:.2f}) {{$n={d['n']}$\\\\$h={d['hauteur']}$ ({pages_fmt}\\,p.)}};\n"
        )
    speedup = int(round(linear_us / orders[0]["rech_ok"])) if (linear_us > 0 and orders) else 0
    lin_fmt = f"{linear_us:,.2f}".replace(",", "\\,")
    baseline_note = (
        f"  \\node[right,font=\\scriptsize,text=gray!45!black] at (1.65,4.45) "
        f"{{Balayage s\\'equentiel lin\\'eaire : {lin_fmt}\\,$\\mu$s ($\\approx {speedup}\\times$ plus lent \\`a $n=2$)}};\n"
        if linear_us > 0
        else ""
    )
    return rf"""\documentclass[10pt]{{article}}
\usepackage[paperwidth=14.0cm,paperheight=8.0cm,margin=0.25cm]{{geometry}}
\usepackage[utf8]{{inputenc}}
\usepackage[T1]{{fontenc}}
\usepackage{{lmodern}}
\usepackage{{xcolor}}
\usepackage{{tikz}}
\definecolor{{idmcpetrol}}{{HTML}}{{005C64}}
\pagestyle{{empty}}
\begin{{document}}
\centering
\begin{{tikzpicture}}[x=1cm,y=1cm,font=\sffamily\footnotesize]
  \node[font=\sffamily\bfseries,text=idmcpetrol] at (6.45,6.85) {{Temps moyen de recherche ($\mu$s), hauteur et pages selon l'ordre $n$ (39\,192 lignes)}};
{"".join(grid_lines)}  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- (11.95,{y0:.2f});
  \draw[->,thick] ({x0:.2f},{y0:.2f}) -- ({x0:.2f},{y0 + y_span + 0.35:.2f}) node[above=2pt] {{$\mu$s / recherche}};
{"".join(bars)}  \fill[idmcpetrol] (1.65,5.25) rectangle (2.00,5.50);
  \node[right,font=\scriptsize] at (2.08,5.375) {{Cl\'e existante (moyenne sur 2\,000 cl\'es)}};
  \fill[orange!80!black] (1.65,4.82) rectangle (2.00,5.07);
  \node[right,font=\scriptsize] at (2.08,4.945) {{Cl\'e absente (moyenne sur 2\,000 cl\'es)}};
{baseline_note}\end{{tikzpicture}}
\end{{document}}
"""


def main() -> None:
    if not RESULTS_FILE.exists():
        raise FileNotFoundError(
            f"{RESULTS_FILE} introuvable : exécutez d'abord `python3 Partie-1-B-Arbre/benchmark.py`."
        )
    scaling, orders, linear_us = parse_results(RESULTS_FILE.read_text(encoding="utf-8"))
    if not scaling or not orders:
        raise ValueError("Impossible d'extraire les tableaux de results_benchmark.txt.")
    compile_tikz(build_scaling_tex(scaling), FIG_DIR / "perf_scaling.pdf")
    compile_tikz(build_orders_tex(orders, linear_us), FIG_DIR / "perf_orders.pdf")


if __name__ == "__main__":
    main()
