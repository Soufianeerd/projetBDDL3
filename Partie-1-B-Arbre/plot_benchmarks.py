"""Generates 4 pure-vector TikZ/PDF charts directly from REAL archived results in:
- Partie-1-B-Arbre/results_benchmark.txt
- Partie-1-B-Arbre/results_nba_analytics.txt

Outputs (all in Rapport/figures/, IDMC petrol-blue #005C64 palette):
1. perf_scaling.pdf          : Volume scaling (1k..136,189, Strategy C, n=2)
2. perf_orders.pdf           : Order impact (n=2..32 on 136,189 rows, Strategy C)
3. nba_strategies_compare.pdf: Comparison of Strategies A, B, C (occupancy & speedup)
4. nba_stars_evolution.pdf   : Season-by-season PPG & shared 2023-25 profile (LeBron, Curry, Wembanyama)
"""

from __future__ import annotations

import re
import subprocess
import tempfile
from pathlib import Path

BASE_DIR = Path(__file__).resolve().parent
BENCH_FILE = BASE_DIR / "results_benchmark.txt"
STATS_FILE = BASE_DIR / "results_nba_analytics.txt"
FIG_DIR = BASE_DIR.parent / "Rapport" / "figures"


def compile_tikz_pdf(tikz_body: str, out_pdf: Path, width_cm: float = 14.2, height_cm: float = 7.4) -> None:
    tex = (
        f"\\documentclass[10pt]{{article}}\n"
        f"\\usepackage[paperwidth={width_cm}cm,paperheight={height_cm}cm,margin=0.25cm]{{geometry}}\n"
        r"""\usepackage[utf8]{inputenc}
\usepackage[T1]{fontenc}
\usepackage{lmodern}
\usepackage{xcolor}
\usepackage{tikz}
\usetikzlibrary{arrows.meta,calc}
\pagestyle{empty}
\definecolor{idmcpetrol}{HTML}{005C64}
\definecolor{idmcpetrolfonce}{HTML}{004248}
\definecolor{idmcbanner}{HTML}{EBF4F5}
\definecolor{idmcgris}{HTML}{4A5A5C}
\definecolor{idmcaccent}{HTML}{B85C00}
\definecolor{idmcgreen}{HTML}{1D6B4B}
\definecolor{idmcblue}{HTML}{2B5B84}
\begin{document}
\centering\sffamily
""" + tikz_body + "\n\\end{document}\n"
    )

    with tempfile.TemporaryDirectory() as tmp:
        td = Path(tmp)
        tf = td / "fig.tex"
        tf.write_text(tex, encoding="utf-8")
        res = subprocess.run(
            ["pdflatex", "-interaction=nonstopmode", "-halt-on-error", "fig.tex"],
            cwd=td,
            capture_output=True,
            text=True,
        )
        if res.returncode != 0:
            raise RuntimeError(f"pdflatex failed for {out_pdf.name}:\n{res.stdout[-1500:]}")
        tmp_out = out_pdf.with_suffix(".tmp.pdf")
        tmp_out.write_bytes((td / "fig.pdf").read_bytes())
        tmp_out.replace(out_pdf)
    print(f"[OK] Generated {out_pdf.relative_to(BASE_DIR.parent)}")


def parse_benchmarks(text: str):
    scaling, orders, strats = [], [], []
    sec = 0
    ref_hit, ref_miss = 0.0, 0.0
    for line in text.splitlines():
        if "--- 1. Volume Scaling" in line:
            sec = 1
            continue
        if "--- 2. Impact of Order" in line:
            sec = 2
            continue
        if "--- 3. Indexing Strategy" in line:
            sec = 3
            continue
        if "--- 4. Separation" in line:
            sec = 4
            continue
        if line.startswith("Reference sequential search"):
            m = re.search(r"Hit\s*=\s*([0-9.]+).*Miss\s*=\s*([0-9.]+)", line)
            if m:
                ref_hit, ref_miss = float(m.group(1)), float(m.group(2))
            continue
        if "|" not in line or "Rows" in line or "Strat" in line or "2n" in line:
            continue
        parts = [p.strip().rstrip("%x") for p in line.split("|")]
        if sec == 1 and len(parts) == 10 and parts[0].isdigit():
            scaling.append({
                "rows": int(parts[0]),
                "height": int(parts[2]),
                "pages": int(parts[3]),
                "occ": float(parts[4]),
                "ins_s": float(parts[5]),
                "hit": float(parts[6]),
                "seq": float(parts[8]),
            })
        elif sec == 2 and len(parts) == 9 and parts[0].isdigit():
            orders.append({
                "n": int(parts[0]),
                "height": int(parts[2]),
                "pages": int(parts[3]),
                "occ": float(parts[4]),
                "ins_s": float(parts[5]),
                "hit": float(parts[6]),
                "miss": float(parts[7]),
            })
        elif sec == 3 and len(parts) == 14 and parts[0] in ("A", "B", "C"):
            strats.append({
                "strat": parts[0],
                "n": int(parts[1]),
                "keys": int(parts[2]),
                "avg_dup": float(parts[3]),
                "height": int(parts[6]),
                "pages": int(parts[7]),
                "occ": float(parts[8]),
                "ins_s": float(parts[9]),
                "hit": float(parts[10]),
                "seq": float(parts[12]),
                "speedup": float(parts[13]),
            })
    return scaling, orders, strats, ref_hit, ref_miss


def build_perf_scaling(scaling: list[dict]) -> str:
    W, H = 9.6, 4.4
    max_x = max(d["rows"] for d in scaling)
    max_y = max(d["ins_s"] for d in scaling) * 1.18

    pts_ins = []
    pts_occ = []
    labels = []
    for d in scaling:
        x = (d["rows"] / max_x) * W
        y = (d["ins_s"] / max_y) * H
        yo = ((d["occ"] - 45.0) / 30.0) * H
        pts_ins.append(f"({x:.3f},{y:.3f})")
        pts_occ.append(f"({x:.3f},{yo:.3f})")
        if d["rows"] in (1000, 25000, 50000, 100000, 136189):
            lbl = f"{d['rows']//1000}k" if d["rows"] < 136000 else "136.2k"
            labels.append((x, y, yo, d["height"], d["ins_s"], d["occ"], lbl))

    body = [r"\begin{tikzpicture}[font=\sffamily\scriptsize]"]
    body.append(f"\\node[font=\\sffamily\\small\\bfseries, text=idmcpetrolfonce] at ({W/2:.2f}, {H+0.75:.2f}) {{Volume Scaling: Insertion Time, Height \\& Page Occupancy (Strategy C, $n=2$)}};")
    # Grid
    for k in range(5):
        yg = k * H / 4
        yv = k * max_y / 4
        ocv = 45.0 + k * 30.0 / 4
        body.append(f"\\draw[gray!25] (0,{yg:.2f}) -- ({W:.2f},{yg:.2f});")
        body.append(f"\\node[left, text=idmcpetrolfonce] at (-0.1,{yg:.2f}) {{{yv:.2f}s}};")
        body.append(f"\\node[right, text=idmcaccent] at ({W+0.1:.2f},{yg:.2f}) {{{ocv:.0f}\\%}};")
    for xv in [0, 25000, 50000, 75000, 100000, 136189]:
        x = (xv / max_x) * W
        lbl = "0" if xv == 0 else (f"{xv//1000}k" if xv < 136000 else "136k")
        body.append(f"\\draw[gray!20] ({x:.2f},0) -- ({x:.2f},{H:.2f});")
        body.append(f"\\node[below] at ({x:.2f},-0.1) {{{lbl}}};")

    body.append(f"\\draw[->, thick, idmcpetrolfonce] (0,0) -- ({W+0.25:.2f},0) node[below left, yshift=-10pt] {{NBA Box Scores Inserted}};")
    body.append(f"\\draw[->, thick, idmcpetrolfonce] (0,0) -- (0,{H+0.25:.2f}) node[above, text=idmcpetrolfonce] {{Insert Time (s)}};")
    body.append(f"\\draw[->, thick, idmcaccent] ({W:.2f},0) -- ({W:.2f},{H+0.25:.2f}) node[above, text=idmcaccent] {{Occupancy (\\%)}};")

    body.append("\\draw[very thick, idmcpetrol] " + " -- ".join(pts_ins) + ";")
    body.append("\\draw[thick, dashed, idmcaccent] " + " -- ".join(pts_occ) + ";")
    for p in pts_ins:
        body.append(f"\\fill[idmcpetrol] {p} circle (2.2pt);")
    for p in pts_occ:
        body.append(f"\\fill[idmcaccent] {p} circle (2.0pt);")

    for x, y, yo, h, ins_s, occ, lbl in labels:
        pos = "above left" if x > W * 0.7 else "above"
        body.append(f"\\node[{pos}, font=\\sffamily\\tiny\\bfseries, text=idmcpetrolfonce] at ({x:.2f},{y+0.08:.2f}) {{$h={h}$}};")
        if lbl in ("1k", "136.2k"):
            opos = "right" if lbl == "1k" else "below left"
            body.append(f"\\node[{opos}, font=\\sffamily\\tiny, text=idmcaccent] at ({x:.2f},{yo:.2f}) {{{occ:.1f}\\%}};")

    # Legend
    body.append(f"\\draw[very thick, idmcpetrol] (1.6,{H-0.35:.2f}) -- (2.2,{H-0.35:.2f}) node[right, text=black] {{Insertion time (s) \\& height $h$}};")
    body.append(f"\\draw[thick, dashed, idmcaccent] (1.6,{H-0.75:.2f}) -- (2.2,{H-0.75:.2f}) node[right, text=black] {{Page occupancy (\\%): 69.4\\% $\\to$ 52.5\\%}};")
    body.append(r"\end{tikzpicture}")
    return "\n".join(body)


def build_perf_orders(orders: list[dict], ref_hit: float) -> str:
    W, H = 9.6, 4.4
    max_lat = max(max(d["hit"], d["miss"]) for d in orders) * 1.22
    bw = 0.42
    body = [r"\begin{tikzpicture}[font=\sffamily\scriptsize]"]
    body.append(f"\\node[font=\\sffamily\\small\\bfseries, text=idmcpetrolfonce] at ({W/2:.2f}, {H+0.78:.2f}) {{Impact of Order $n$ on Full NBA Dataset (136,189 Unique Keys, Strategy C)}};")
    body.append(f"\\node[font=\\sffamily\\tiny, text=idmcgris] at ({W/2:.2f}, {H+0.42:.2f}) {{Equivalent sequential search (RAM): {ref_hit:,.1f} $\\mu$s hit (thousands of times slower than B-tree)}};")

    for k in range(5):
        yg = k * H / 4
        yv = k * max_lat / 4
        body.append(f"\\draw[gray!25] (0,{yg:.2f}) -- ({W:.2f},{yg:.2f});")
        body.append(f"\\node[left] at (-0.1,{yg:.2f}) {{{yv:.1f}}};")

    body.append(f"\\draw[->, thick, idmcpetrolfonce] (0,0) -- ({W+0.25:.2f},0);")
    body.append(f"\\draw[->, thick, idmcpetrolfonce] (0,0) -- (0,{H+0.25:.2f}) node[above, text=idmcpetrolfonce] {{Lookup ($\\mu$s)}};")

    step = W / len(orders)
    for idx, d in enumerate(orders):
        cx = (idx + 0.5) * step
        yh = (d["hit"] / max_lat) * H
        ym = (d["miss"] / max_lat) * H
        body.append(f"\\fill[idmcpetrol] ({cx-bw-0.04:.2f},0) rectangle ({cx-0.04:.2f},{yh:.2f});")
        body.append(f"\\fill[idmcaccent!85] ({cx+0.04:.2f},0) rectangle ({cx+bw+0.04:.2f},{ym:.2f});")
        body.append(f"\\node[above, font=\\sffamily\\tiny, text=idmcpetrolfonce] at ({cx-bw/2-0.04:.2f},{yh:.2f}) {{{d['hit']:.2f}}};")
        body.append(f"\\node[above, font=\\sffamily\\tiny, text=idmcaccent] at ({cx+bw/2+0.04:.2f},{ym:.2f}) {{{d['miss']:.2f}}};")
        body.append(f"\\node[below, align=center, font=\\sffamily\\tiny] at ({cx:.2f},-0.08) {{\\textbf{{$n={d['n']}$}}\\\\$h={d['height']}$, {d['pages']:,}p}};")

    body.append(f"\\fill[idmcpetrol] (0.3,{H-0.32:.2f}) rectangle (0.6,{H-0.12:.2f}); \\node[right] at (0.65,{H-0.22:.2f}) {{Successful lookup ($\\mu$s)}};")
    body.append(f"\\fill[idmcaccent!85] (4.3,{H-0.32:.2f}) rectangle (4.6,{H-0.12:.2f}); \\node[right] at (4.65,{H-0.22:.2f}) {{Unsuccessful lookup ($\\mu$s)}};")
    body.append(r"\end{tikzpicture}")
    return "\n".join(body)


def build_strategies_compare(strats: list[dict]) -> str:
    s2 = [d for d in strats if d["n"] == 2]
    body = [r"\begin{tikzpicture}[font=\sffamily\scriptsize]"]
    body.append(r"\node[font=\sffamily\small\bfseries, text=idmcpetrolfonce] at (5.2, 4.95) {Comparison of Indexing Strategies A, B, and C ($n=2$, 136,189 NBA Box Scores)};")

    # Left panel: Page occupancy (%)
    body.append(r"\node[font=\sffamily\scriptsize\bfseries, text=idmcgris] at (2.1, 4.4) {Page Occupancy (\%) \& Height $h$};")
    for k in [0, 25, 50, 75, 100]:
        y = (k / 100.0) * 3.6
        body.append(f"\\draw[gray!25] (0,{y:.2f}) -- (4.3,{y:.2f});")
        body.append(f"\\node[left, font=\\sffamily\\tiny] at (-0.05,{y:.2f}) {{{k}\\%}};")
    body.append(r"\draw[thick, idmcpetrolfonce] (0,0) -- (4.3,0); \draw[thick, idmcpetrolfonce] (0,0) -- (0,3.8);")
    colors = {"A": "idmcpetrol", "B": "idmcgreen", "C": "idmcaccent"}
    labels = {"A": "Strat. A\\newline(990 keys)", "B": "Strat. B\\newline(2,823 keys)", "C": "Strat. C\\newline(136k keys)"}
    for i, d in enumerate(s2):
        cx = 0.75 + i * 1.4
        yh = (d["occ"] / 100.0) * 3.6
        c = colors[d["strat"]]
        body.append(f"\\fill[{c}] ({cx-0.42:.2f},0) rectangle ({cx+0.42:.2f},{yh:.2f});")
        body.append(f"\\node[above, font=\\sffamily\\tiny\\bfseries, text={c}] at ({cx:.2f},{yh:.2f}) {{{d['occ']:.1f}\\% ($h={d['height']}$)}};")
        body.append(f"\\node[below, align=center, font=\\sffamily\\tiny] at ({cx:.2f},-0.08) {{Strat. {d['strat']}\\\\({d['keys']:,})}};")

    # Right panel: Speedup vs equivalent sequential search (log10 visual bar or scaled)
    ox = 5.9
    body.append(f"\\node[font=\\sffamily\\scriptsize\\bfseries, text=idmcgris] at ({ox+2.1:.2f}, 4.4) {{Equivalent Lookup Speedup (B-Tree vs Scan)}};")
    max_sp = max(d["speedup"] for d in s2) * 1.18
    for k in range(5):
        y = k * 3.6 / 4
        v = k * max_sp / 4
        body.append(f"\\draw[gray!25] ({ox:.2f},{y:.2f}) -- ({ox+4.3:.2f},{y:.2f});")
        body.append(f"\\node[left, font=\\sffamily\\tiny] at ({ox-0.05:.2f},{y:.2f}) {{{v:,.0f}x}};")
    body.append(f"\\draw[thick, idmcpetrolfonce] ({ox:.2f},0) -- ({ox+4.3:.2f},0); \\draw[thick, idmcpetrolfonce] ({ox:.2f},0) -- ({ox:.2f},3.8);")
    for i, d in enumerate(s2):
        cx = ox + 0.75 + i * 1.4
        yh = (d["speedup"] / max_sp) * 3.6
        c = colors[d["strat"]]
        body.append(f"\\fill[{c}] ({cx-0.42:.2f},0) rectangle ({cx+0.42:.2f},{yh:.2f});")
        body.append(f"\\node[above, font=\\sffamily\\tiny\\bfseries, text={c}] at ({cx:.2f},{yh:.2f}) {{{d['speedup']:,.0f}$\\times$}};")
        body.append(f"\\node[below, align=center, font=\\sffamily\\tiny] at ({cx:.2f},-0.08) {{Strat. {d['strat']}\\\\({d['hit']:.2f}$\\mu$s)}};")

    body.append(r"\end{tikzpicture}")
    return "\n".join(body)


def parse_star_evolution(text: str):
    evo: dict[str, list[dict]] = {}
    shared: dict[str, dict] = {}
    cur = None
    in_shared = False
    for line in text.splitlines():
        if "--- 2. Fair Shared-Period" in line:
            in_shared = True
            continue
        if "--- 3. Season-by-Season" in line:
            in_shared = False
            continue
        if in_shared and "|" in line and not line.startswith("Player") and not line.startswith("-"):
            p = [x.strip() for x in line.split("|")]
            if len(p) >= 10:
                shared[p[0]] = {
                    "gp": int(p[1]), "ppg": float(p[3]), "rpg": float(p[4]),
                    "apg": float(p[5]), "bpg": float(p[7]), "fg": float(p[8]), "p3": float(p[9]),
                }
        m = re.match(r"^\[(.+?)\s+\(player_id=", line)
        if m:
            cur = m.group(1)
            evo[cur] = []
            continue
        if cur and "|" in line and re.match(r"^\s*20\d\d-20\d\d", line):
            p = [x.strip() for x in line.split("|")]
            evo[cur].append({
                "season": p[0], "gp": int(p[1]), "ppg": float(p[2]),
                "rpg": float(p[3]), "apg": float(p[4]), "bpg": float(p[6]),
                "fg": float(p[7]), "p3": float(p[8]),
            })
    return evo, shared


def build_stars_evolution(evo: dict, shared: dict) -> str:
    seasons = ["2020-2021", "2021-2022", "2022-2023", "2023-2024", "2024-2025"]
    s_short = ["20-21", "21-22", "22-23", "23-24", "24-25"]
    body = [r"\begin{tikzpicture}[font=\sffamily\scriptsize]"]
    body.append(r"\node[font=\sffamily\small\bfseries, text=idmcpetrolfonce] at (5.3, 4.95) {NBA Stars: Season PPG Evolution (2020--2025) \& Shared Profile (2023--2025)};")

    # Left panel: PPG evolution 2020-25
    W1, H = 5.0, 3.6
    body.append(f"\\node[font=\\sffamily\\scriptsize\\bfseries, text=idmcgris] at ({W1/2:.2f}, 4.35) {{Points per Game (PPG) by Season}};")
    for v in [18, 22, 26, 30, 34]:
        y = ((v - 18) / 16.0) * H
        body.append(f"\\draw[gray!25] (0,{y:.2f}) -- ({W1:.2f},{y:.2f});")
        body.append(f"\\node[left, font=\\sffamily\\tiny] at (-0.05,{y:.2f}) {{{v}}};")
    for i, sl in enumerate(s_short):
        x = 0.4 + i * ((W1 - 0.8) / 4.0)
        body.append(f"\\node[below, font=\\sffamily\\tiny] at ({x:.2f},-0.08) {{{sl}}};")
    body.append(f"\\draw[thick, idmcpetrolfonce] (0,0) -- ({W1:.2f},0); \\draw[thick, idmcpetrolfonce] (0,0) -- (0,{H+0.15:.2f});")

    styles = {
        "LeBron James": ("idmcpetrol", "solid"),
        "Stephen Curry": ("idmcaccent", "dashed"),
        "Victor Wembanyama": ("idmcgreen", "solid"),
    }
    for name, (col, st) in styles.items():
        pts = []
        for row in evo.get(name, []):
            idx = seasons.index(row["season"])
            x = 0.4 + idx * ((W1 - 0.8) / 4.0)
            y = ((row["ppg"] - 18.0) / 16.0) * H
            pts.append((x, y, row["ppg"]))
        if pts:
            path = " -- ".join(f"({x:.2f},{y:.2f})" for x, y, _ in pts)
            body.append(f"\\draw[very thick, {col}, {st}] {path};")
            for x, y, val in pts:
                body.append(f"\\fill[{col}] ({x:.2f},{y:.2f}) circle (2.1pt);")
            lx, ly, lv = pts[-1]
            off = 0.22 if name == "Stephen Curry" else (0.0 if name == "LeBron James" else -0.22)
            body.append(f"\\node[right, font=\\sffamily\\tiny\\bfseries, text={col}] at ({lx+0.08:.2f},{ly+off:.2f}) {{{lv:.1f}}};")

    body.append(r"\draw[very thick, idmcpetrol] (0.2,3.45) -- (0.6,3.45) node[right, font=\sffamily\tiny, text=black] {LeBron};")
    body.append(r"\draw[very thick, dashed, idmcaccent] (1.65,3.45) -- (2.05,3.45) node[right, font=\sffamily\tiny, text=black] {Curry};")
    body.append(r"\draw[very thick, idmcgreen] (3.0,3.45) -- (3.4,3.45) node[right, font=\sffamily\tiny, text=black] {Wembanyama (23--25)};")

    # Right panel: Fair 2023-2025 comparison (PPG, RPG, APG, BPG)
    ox = 6.2
    W2 = 4.4
    body.append(f"\\node[font=\\sffamily\\scriptsize\\bfseries, text=idmcgris] at ({ox+W2/2:.2f}, 4.35) {{Shared Window 2023--2025 (RPG, APG, BPG)}};")
    for v in [0, 3, 6, 9, 12]:
        y = (v / 12.0) * H
        body.append(f"\\draw[gray!25] ({ox:.2f},{y:.2f}) -- ({ox+W2:.2f},{y:.2f});")
        body.append(f"\\node[left, font=\\sffamily\\tiny] at ({ox-0.05:.2f},{y:.2f}) {{{v}}};")
    body.append(f"\\draw[thick, idmcpetrolfonce] ({ox:.2f},0) -- ({ox+W2:.2f},0); \\draw[thick, idmcpetrolfonce] ({ox:.2f},0) -- ({ox:.2f},{H+0.15:.2f});")

    metrics = [("rpg", "RPG"), ("apg", "APG"), ("bpg", "BPG")]
    plist = [("LeBron James", "idmcpetrol"), ("Stephen Curry", "idmcaccent"), ("Victor Wembanyama", "idmcgreen")]
    bw = 0.28
    for mi, (mk, ml) in enumerate(metrics):
        gx = ox + 0.85 + mi * 1.4
        body.append(f"\\node[below, font=\\sffamily\\tiny\\bfseries] at ({gx:.2f},-0.08) {{{ml}}};")
        for pi, (pn, col) in enumerate(plist):
            val = shared[pn][mk]
            bx = gx + (pi - 1) * (bw + 0.04)
            yh = (val / 12.0) * H
            body.append(f"\\fill[{col}] ({bx-bw/2:.2f},0) rectangle ({bx+bw/2:.2f},{yh:.2f});")
            body.append(f"\\node[above, font=\\sffamily\\tiny, text={col}] at ({bx:.2f},{yh:.2f}) {{{val:.1f}}};")

    body.append(r"\end{tikzpicture}")
    return "\n".join(body)


def main() -> None:
    FIG_DIR.mkdir(parents=True, exist_ok=True)
    scaling, orders, strats, ref_hit, _ = parse_benchmarks(BENCH_FILE.read_text(encoding="utf-8"))
    evo, shared = parse_star_evolution(STATS_FILE.read_text(encoding="utf-8"))

    compile_tikz_pdf(build_perf_scaling(scaling), FIG_DIR / "perf_scaling.pdf")
    compile_tikz_pdf(build_perf_orders(orders, ref_hit), FIG_DIR / "perf_orders.pdf")
    compile_tikz_pdf(build_strategies_compare(strats), FIG_DIR / "nba_strategies_compare.pdf")
    compile_tikz_pdf(build_stars_evolution(evo, shared), FIG_DIR / "nba_stars_evolution.pdf")


if __name__ == "__main__":
    main()
