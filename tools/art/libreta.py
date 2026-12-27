#!/usr/bin/env python3
"""Paints what a player reads (las-paginas): the libreta, the chart and the marks of the route.

- `libreta_open.png` (580x322): a school notebook open on a table, its cover showing round the paper, sewn
  with wire down the middle, a red margin on the left page and squared paper on the right one.
- `chart_sheet.png` (580x322): a chart that was folded in eight, with its frame marked off in degrees.
- `chart_rose.png` (31x31): the rose that says where north is.
- `chart_*.png` and `route_*.png`: what stands on the chart and on the route.
- `chart_ground_*.png` (8x8, repeated): the pattern over the grounds that matter and that not every eye tells apart.
- `route_cuba.png` (96x14) and `route_land.png` (96x14): the two shores of the route, as seen from above.

No outside pack. Usage: python3 -I tools/art/libreta.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, noise, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
SIZE = (580, 322)
# The paper inside the cover: left, top, right, bottom (the page's own 568x310 and its edges).
PAPER = (6, 6, 573, 315)
MIDDLE = 290
SHORE = (96, 14)


def cover(image, dark, base, light):
    """The two boards of the cover, showing 5 px round the paper, with rounded corners."""
    w, h = SIZE
    rect(image, 0, 0, w, h, "p")
    rect(image, 1, 1, w - 2, h - 2, base)
    rect(image, 1, 1, w - 2, 1, light)
    rect(image, 1, 1, 1, h - 2, light)
    rect(image, 1, h - 2, w - 2, 1, dark)
    rect(image, w - 2, 1, 1, h - 2, dark)
    for x, y in ((0, 0), (1, 0), (0, 1), (w - 1, 0), (w - 2, 0), (w - 1, 1),
                 (0, h - 1), (1, h - 1), (0, h - 2), (w - 1, h - 1), (w - 2, h - 1), (w - 1, h - 2)):
        clear(image, x, y)
    for x, y in ((1, 1), (w - 2, 1), (1, h - 2), (w - 2, h - 2)):
        dot(image, x, y, "p")


def clear(image, x, y):
    image.set(x, y, (0, 0, 0, 0))


def page(image, left, right, spine_on_right):
    """One page of the notebook: the edges of the pages under it, and a shade as it goes into the wire."""
    top, bottom = PAPER[1], PAPER[3]
    # The edges of the ones below, a step out each.
    for step, key in ((2, "Z"), (1, "4")):
        x0 = left - step if not spine_on_right else left - step
        rect(image, x0 if spine_on_right else left, top, right - left + 1 + step, bottom - top + 1 + step, key)
    rect(image, left, top, right - left + 1, bottom - top + 1, "1")
    for i, key in enumerate(("Z", "4", "4", "W", "W", "W")):
        x = right - i if spine_on_right else left + i
        rect(image, x, top, 1, bottom - top + 1, key)
    # The corner that everybody's thumb turns.
    corner = left if spine_on_right else right
    for i in range(7):
        for j in range(7 - i):
            x = corner + i if spine_on_right else corner - i
            dot(image, x, bottom - j, "4" if i + j < 6 else "Z")


def wire(image):
    """The wire that sews it: a loop every 11 px, through a hole in each page."""
    for y in range(PAPER[1] + 7, PAPER[3] - 6, 11):
        for side in (-7, 6):
            rect(image, MIDDLE + side, y, 2, 3, "p")
        for x in range(MIDDLE - 6, MIDDLE + 7):
            lift = 1 if abs(x - MIDDLE) < 4 else 0
            dot(image, x, y - lift, "C" if x < MIDDLE else "s")
            dot(image, x, y + 1 - lift, "a")
            dot(image, x, y + 2 - lift, "d" if abs(x - MIDDLE) < 6 else "p")


def libreta():
    image = canvas(*SIZE)
    cover(image, "7", "u", "8")
    page(image, PAPER[0], MIDDLE - 2, True)
    page(image, MIDDLE + 1, PAPER[2], False)
    top, bottom = PAPER[1], PAPER[3]
    # Squared paper on the right.
    for x in range(MIDDLE + 9, PAPER[2], 10):
        for y in range(top, bottom + 1):
            if key_at(image, x, y) == "1":
                dot(image, x, y, "W")
    for y in range(top + 8, bottom, 10):
        for x in range(MIDDLE + 7, PAPER[2] + 1):
            if key_at(image, x, y) == "1":
                dot(image, x, y, "W")
    # The red margin on the left.
    for y in range(top, bottom + 1):
        if key_at(image, PAPER[0] + 8, y) == "1":
            dot(image, PAPER[0] + 8, y, "2")
    rect(image, MIDDLE - 1, top, 2, bottom - top + 1, "p")
    wire(image)
    return image


def chart():
    image = canvas(*SIZE)
    left, top, right, bottom = PAPER[0] - 5, PAPER[1] - 5, PAPER[2] + 5, PAPER[3] + 5
    rect(image, left, top, right - left + 1, bottom - top + 1, "p")
    rect(image, left + 1, top + 1, right - left - 1, bottom - top - 1, "1")
    # Wear along its edge.
    for x in range(left + 1, right):
        for y, salt in ((top + 1, 3), (bottom - 1, 4)):
            dot(image, x, y, "4" if noise(x // 4, salt) > 0.4 else "W")
    for y in range(top + 1, bottom):
        for x, salt in ((left + 1, 5), (right - 1, 6)):
            dot(image, x, y, "4" if noise(y // 4, salt) > 0.4 else "W")
    # The folds: a light side and a shaded one.
    for n in (1, 2, 3):
        x = left + (right - left) * n // 4
        rect(image, x, top + 1, 1, bottom - top - 1, "4")
        rect(image, x + 1, top + 1, 1, bottom - top - 1, "W")
    y = (top + bottom) // 2
    rect(image, left + 1, y, right - left - 1, 1, "4")
    rect(image, left + 1, y + 1, right - left - 1, 1, "W")
    for x, y in ((left, top), (right, top), (left, bottom), (right, bottom)):
        clear(image, x, y)
    return image


def rose():
    """Four long points and four short ones, each half lit and half inked, with an N over it."""
    image = canvas(31, 31)
    cx, cy = 15, 17
    for i in range(3, 8):
        for sx, sy in ((1, 1), (-1, 1), (1, -1), (-1, -1)):
            dot(image, cx + sx * i, cy + sy * i, "3")
            if i < 6:
                dot(image, cx + sx * i, cy + sy * (i - 1), "T")
                dot(image, cx + sx * (i - 1), cy + sy * i, "b")
    long = 12
    for i in range(long + 1):
        wide = (long - i + 2) // 4
        for j in range(-wide, wide + 1):
            for quarter, (x, y) in enumerate(((cx + j, cy - i), (cx + i, cy + j), (cx - j, cy + i), (cx - i, cy - j))):
                key = "p" if j > 0 or (j == 0 and wide == 0) else "R" if quarter == 0 else "T"
                dot(image, x, y, "p" if abs(j) == wide else key)
    stamp(image, ("p..p", "pp.p", "p.pp", "p..p"), 13, 0)
    return image


def shore(land_below):
    """A strip of coast: sand, green behind it and a pale line of shallow water along it."""
    w, h = SHORE
    image = canvas(w, h)
    for x in range(w):
        edge = 5 + round(1.6 * math.sin(x / 7.0) + 1.2 * math.sin(x / 3.1 + 1.0) + 1.5 * (abs(x - w / 2) / (w / 2)) ** 3 * 3)
        for i in range(h):
            y = i if land_below else h - 1 - i
            if i < edge - 1:
                key = "."
            elif i == edge - 1:
                key = "c" if noise(x // 3, 2) > 0.25 else "z"
            elif i == edge:
                key = "p"
            elif i <= edge + 2:
                key = "S" if i == edge + 1 else "Z"
            else:
                key = "G" if noise(x // 2, i // 2, 8) > 0.35 else "e"
            if key != ".":
                dot(image, x, y, key)
    return image


# What stands on the route and on the chart, a row of keys a line.
MARKS = {
    "route_isle.png": (
        "...vGGv....",
        "..vGvBvG...",
        ".....B.....",
        "..pppBppp..",
        ".pSSSSSSZp.",
        "pSWSSSZZZZp",
        ".ppppppppp.",
    ),
    "route_raft.png": (
        "....pp.....",
        "....pRp....",
        "....pRRp...",
        "....pRRRp..",
        "....prrrrp.",
        ".ppppppppp.",
        "ptTtTtTtTtp",
        ".pBbBbBbBp.",
        "..ppppppp..",
    ),
    "chart_you.png": (
        ".ppppp.",
        "pRRRRrp",
        "pR11Rrp",
        "pR11Rrp",
        "pRRRrrp",
        ".pRrrp.",
        "..prp..",
        "...p...",
    ),
    "chart_raft.png": (
        "...pp....",
        "...p1p...",
        "...p11p..",
        "...p114p.",
        "ppppppppp",
        "ptTtTtTtp",
        "pBbBbBbBp",
        ".ppppppp.",
    ),
    "chart_shelter.png": (
        "....p....",
        "...pOp...",
        "..pOOhp..",
        ".pOOOhhp.",
        "pOOOOhhhp",
        "ppTpppbpp",
        ".pTpqpbp.",
        ".ppppppp.",
    ),
    "chart_bench.png": (
        "......pp.",
        ".....pssp",
        "ppppppppp",
        "pttttttbp",
        "ppppppppp",
        ".pb...pb.",
        ".pb...pb.",
    ),
    "chart_water.png": (
        "...p...",
        "..plp..",
        "..plp..",
        ".pllUp.",
        "plwllUp",
        "plwlUUp",
        ".pUUUp.",
        "..ppp..",
    ),
    "chart_palm.png": (
        "GG.GG",
        "vGGGv",
        "v.B.v",
        "..B..",
        "..b..",
    ),
    "chart_pool.png": (
        ".uuu.",
        "uzccu",
        "ucccu",
        ".uuu.",
    ),
    "chart_sign.png": (
        "bbbbb",
        "bTTtb",
        "bbbbb",
        "..b..",
        "..b..",
    ),
}


# sin-fiarse-del-color: a friend on the chart, a shape for each of the four places in the party: a square, a disc, a
# diamond, a triangle, of about as much colour each. The page fills the white with the colour of their clothes.
MATES = {
    "chart_mate_1.png": (
        "nnnnnnnn",
        "nwwwwwwn",
        "nwwwwwwn",
        "nwwwwwwn",
        "nwwwwwwn",
        "nwwwwwwn",
        "nwwwwwwn",
        "nnnnnnnn",
    ),
    "chart_mate_2.png": (
        "..nnnnn..",
        ".nwwwwwn.",
        "nwwwwwwwn",
        "nwwwwwwwn",
        "nwwwwwwwn",
        "nwwwwwwwn",
        "nwwwwwwwn",
        ".nwwwwwn.",
        "..nnnnn..",
    ),
    "chart_mate_3.png": (
        ".....n.....",
        "....nwn....",
        "...nwwwn...",
        "..nwwwwwn..",
        ".nwwwwwwwn.",
        "nwwwwwwwwwn",
        ".nwwwwwwwn.",
        "..nwwwwwn..",
        "...nwwwn...",
        "....nwn....",
        ".....n.....",
    ),
    "chart_mate_4.png": (
        "....nnn....",
        "....nwn....",
        "...nwwwn...",
        "...nwwwn...",
        "..nwwwwwn..",
        "..nwwwwwn..",
        ".nwwwwwwwn.",
        ".nwwwwwwwn.",
        "nwwwwwwwwwn",
        "nnnnnnnnnnn",
    ),
}
# How a paper chart says which ground is which without its colours, 8x8 px that repeat: dots
# for the brush, little crowns for the trees, strokes that lean for a cliff, short lines that lie down for the water one
# stands up in. White: the page draws them dark on a light
# ground and light on a dark one.
GROUNDS = {
    "chart_ground_brush.png": (
        "........",
        ".w......",
        "........",
        ".....w..",
        "........",
        ".w......",
        "........",
        ".....w..",
    ),
    "chart_ground_trees.png": (
        "..w.....",
        ".w.w....",
        "........",
        "........",
        "......w.",
        ".....w.w",
        "........",
        "........",
    ),
    "chart_ground_cliff.png": (
        "w...w...",
        "w...w...",
        ".w...w..",
        "........",
        "w...w...",
        "w...w...",
        ".w...w..",
        "........",
    ),
    "chart_ground_shallows.png": (
        "........",
        "wwww....",
        "........",
        "........",
        "........",
        "....wwww",
        "........",
        "........",
    ),
}


def mark(rows):
    image = canvas(len(rows[0]), len(rows))
    stamp(image, rows, 0, 0)
    return image


PICTURES = {
    "libreta_open.png": libreta,
    "chart_sheet.png": chart,
    "chart_rose.png": rose,
    "route_cuba.png": lambda: shore(True),
    "route_land.png": lambda: shore(False),
}
PICTURES.update({name: (lambda rows=rows: mark(rows)) for name, rows in {**MARKS, **MATES, **GROUNDS}.items()})


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, draw in PICTURES.items():
        png.write_png(out / name, draw())
        print(f"libreta.py: wrote {out / name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
