#!/usr/bin/env python3
"""Plot the ns-3 lena-dual-stripe network (sites, sector cells, UEs) from the
gnuplot label files ues.txt and enbs.txt written by the simulation.

Usage:  python3 plot_topology.py ues.txt enbs.txt [output_prefix]
Needs:  matplotlib
"""
import math
import re
import sys

import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from matplotlib.lines import Line2D
from matplotlib.patches import Circle, FancyBboxPatch, Patch, Polygon, Wedge

ues_file = sys.argv[1] if len(sys.argv) > 1 else "ues.txt"
enbs_file = sys.argv[2] if len(sys.argv) > 2 else "enbs.txt"
out = sys.argv[3] if len(sys.argv) > 3 else "lte_network_topology"


def read_labels(path):
    """Return {label number: (x, y)} from lines like: set label "7" at 12.3,45.6 ..."""
    d = {}
    for line in open(path):
        m = re.match(r'set label "(\d+)" at ([-\d.e+]+),([-\d.e+]+)', line)
        if m:
            d[int(m[1])] = (float(m[2]), float(m[3]))
    return d


ues = read_labels(ues_file)
enbs = read_labels(enbs_file)
n_sites = len(enbs) // 3

# eNBs 3k+1..3k+3 share one site. The 0.5 m offsets between them give the sector direction.
sites = []
for k in range(n_sites):
    ids = [3 * k + 1, 3 * k + 2, 3 * k + 3]
    cx = sum(enbs[i][0] for i in ids) / 3
    cy = sum(enbs[i][1] for i in ids) / 3
    az = [math.degrees(math.atan2(enbs[i][1] - cy, enbs[i][0] - cx)) % 360 for i in ids]
    sites.append((k + 1, ids, cx, cy, az))

# axis limits follow the data, so the same script works for other topologies
xs = [s[2] for s in sites] + [p[0] for p in ues.values()]
ys = [s[3] for s in sites] + [p[1] for p in ues.values()]
margin = 360
xlim = (min(xs) - margin, max(xs) + margin)
ylim = (min(ys) - margin, max(ys) + margin)

fig, ax = plt.subplots(figsize=(9.2, 8.6))
ax.set_aspect("equal")
ax.set_xlim(*xlim)
ax.set_ylim(*ylim)
ax.grid(True, color="#e6e6e6", lw=0.6, zorder=0)
for s in ax.spines.values():
    s.set_color("#bbbbbb")
ax.tick_params(colors="#555555", labelsize=9)
ax.set_xlabel("x [m]", color="#444444")
ax.set_ylabel("y [m]", color="#444444")

# fading sector lobes (schematic: the signal weakens away from the antenna)
R, BW = 300, 100          # lobe radius [m] and angular width [deg]
for k, ids, cx, cy, az in sites:
    for a in az:
        for i in range(16):
            r = R * (1 - i / 16)
            ax.add_patch(Wedge((cx, cy), r, a - BW / 2, a + BW / 2,
                               fc="#f0a81c", ec="none", alpha=0.045, zorder=1))

# antenna towers (triangle + red beacon) and site labels
for k, ids, cx, cy, az in sites:
    ax.add_patch(Polygon([(cx - 19.5, cy - 33), (cx + 19.5, cy - 33), (cx, cy + 39)],
                         closed=True, fc="#3a3a3a", ec="#3a3a3a", zorder=5))
    ax.add_patch(Circle((cx, cy + 48), 9, fc="#c62828", ec="none", zorder=6))
    ax.text(cx - 34, cy, f"Site {k}\n(eNB {ids[0]}–{ids[-1]})",
            ha="right", va="center", fontsize=8, color="#333333", zorder=7)

# UEs as phones at their initial positions, numbered by label (= IMSI)
for i, (x, y) in sorted(ues.items()):
    ax.add_patch(FancyBboxPatch((x - 9, y - 15), 18, 30,
                                boxstyle="round,pad=0,rounding_size=4",
                                fc="#4d79b3", ec="#2c4a73", lw=0.8, zorder=8))
    ax.add_patch(FancyBboxPatch((x - 6, y - 9), 12, 18,
                                boxstyle="round,pad=0,rounding_size=2",
                                fc="#dce8f7", ec="none", zorder=9))
    ax.text(x + 13, y - 4, str(i), fontsize=6, color="#555555", zorder=10)

handles = [
    Line2D([0], [0], marker="^", color="w", markerfacecolor="#3a3a3a", markersize=15,
           label=f"Macro site (3 sector cells, {len(enbs)} eNBs in total)"),
    Patch(fc="#f0a81c", alpha=0.35, label="Sector coverage (schematic)"),
    Patch(fc="#4d79b3", ec="#2c4a73", label=f"UE, initial position ({len(ues)} UEs)"),
]
ax.legend(handles=handles, loc="upper center", bbox_to_anchor=(0.5, -0.09),
          ncol=2, frameon=False, fontsize=9)
fig.tight_layout()

for ext in ("png", "pdf", "svg"):
    fig.savefig(f"{out}.{ext}", dpi=200 if ext == "png" else None, bbox_inches="tight")
print(f"{len(sites)} sites, {len(enbs)} eNBs, {len(ues)} UEs -> {out}.png/.pdf/.svg")
