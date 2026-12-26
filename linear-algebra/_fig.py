import numpy as np
import matplotlib.pyplot as plt
from matplotlib_inline.backend_inline import set_matplotlib_formats

set_matplotlib_formats("svg")
plt.rcParams.update({"font.size": 12, "mathtext.fontset": "cm", "figure.facecolor": "white"})
BLUE, RED, GREEN, GRAY = "#2f6f8f", "#c2513b", "#3f8f5f", "#8a8f94"


def plane(ax, x=(-3, 3), y=(-3, 3)):
    ax.axhline(0, color="#c9cdd1", lw=1)
    ax.axvline(0, color="#c9cdd1", lw=1)
    ax.set_xlim(*x); ax.set_ylim(*y); ax.set_aspect("equal")
    ax.set_xticks([]); ax.set_yticks([])
    for s in ax.spines.values():
        s.set_visible(False)


def arrow(ax, p, q, c):
    ax.annotate("", xy=q, xytext=p,
                arrowprops=dict(arrowstyle="-|>", color=c, lw=2, shrinkA=0, shrinkB=0))
