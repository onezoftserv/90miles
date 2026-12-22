#!/usr/bin/env python3
"""Paints the lobby's raft (cuatro-en-la-balsa): the game's own raft, long enough for four, on a blue sea.

`lobby_raft.png` (368x60) is seen as the game is seen, from above and a little in front: a deck of logs
tied with rope over two inner tubes, with the swell round it. The players stand on it in
`scenes/shell/lobby_crew.gd`. No outside pack.

Usage: python3 -I tools/art/lobby.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, line, noise, polygon, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
NAME = "lobby_raft.png"
SIZE = (368, 60)
# The deck: its left, top, right and bottom, and how tall a log is.
DECK = (26, 24, 342, 51)
LOG = 7
# Between the four places where the players stand (`lobby_crew.gd`).
ROPES = (33, 91, 183, 275, 332)


def sea(image):
    w, h = SIZE
    rect(image, 0, 0, w, h, "K")
    for y in range(h):
        for x in range(w):
            # Darker away from the raft, its edge in long streaks as the water lies.
            if y < 3 + int(noise((x + int(noise(y, 7) * 16)) // 16, y, 8) * 4):
                dot(image, x, y, "J")
    for i in range(46):
        x, y = int(noise(i, 1) * w), 4 + int(noise(i, 2) * (h - 7))
        long = 5 + int(noise(i, 3) * 9)
        for dx in range(long):
            dot(image, x + dx, y, "L" if dx in (0, long - 1) else "M")
        if i % 4 == 0:
            for dx in range(2, long - 2):
                dot(image, x + dx, y - 1, "z")


def tube(image, cx, cy, rx, ry):
    """An inner tube, seen as the raft's: a fat ring, lit at the top left."""
    for y in range(cy - ry - 1, cy + ry + 2):
        for x in range(cx - rx - 1, cx + rx + 2):
            far = math.hypot((x - cx) / rx, (y - cy) / ry)
            if far > 1.04 or far < 0.44:
                continue
            if far > 0.92 or far < 0.54:
                key = "q"
            else:
                light = (cx - x) / rx + (cy - y) / ry
                key = "s" if light > 0.75 else "a" if light > -0.35 else "d"
            dot(image, x, y, key)


def deck(image):
    left, top, right, bottom = DECK
    # The foam it pushes and its shade in the water.
    for x in range(left - 2, right + 3):
        dot(image, x, bottom + 3, "J")
        if noise(x // 3, 9) > 0.35:
            dot(image, x, bottom + 4, "1" if noise(x // 3, 5) > 0.5 else "z")
    logs = (bottom - top + 1) // LOG
    for n in range(logs):
        y0 = top + n * LOG
        # No two logs end at the same place.
        a, b = left + int(noise(n, 21) * 5), right - int(noise(n, 22) * 5)
        for y in range(y0, y0 + LOG):
            row = y - y0
            for x in range(a, b + 1):
                key = ("4", "t", "6", "6", "6", "B", "b")[row]
                grain = noise(x // 5, y, 31)
                if row in (2, 3, 4) and grain > 0.78:
                    key = "B"
                elif row in (1, 2) and grain < 0.16:
                    key = "t"
                if x - a < 2:
                    key = "T" if row < 5 else "6"
                dot(image, x, y, key)
        for y in range(y0 + 1, y0 + LOG - 1):
            dot(image, a - 1, y, "p")
            dot(image, b + 1, y, "p")
    first, last = top, top + logs * LOG - 1
    for x in range(left + 3, right - 3):
        dot(image, x, first - 1, "p")
        dot(image, x, last + 1, "p")
    # The front of the last log, over the water.
    for x in range(left + 3, right - 3):
        dot(image, x, last, "p" if noise(x // 6, 77) > 0.7 else "b")
    for rope in ROPES:
        for y in range(first, last + 1):
            twist = (y - first) % 4
            dot(image, rope, y, "4" if twist < 2 else "5")
            dot(image, rope + 1, y, "5" if twist < 2 else "6")
            dot(image, rope + 2, y, "b" if (y - first) % LOG > 4 else "B")


# What travels with them: a water jug, tied by its neck.
JUG = (
    "...ppp....",
    "..p44bp...",
    "...pp.p...",
    "..pCCp.p..",
    ".pCwwCpp..",
    "pCwccccCp.",
    "pCcccclsp.",
    "pCcccclsp.",
    "pCccclUsp.",
    ".pssssUp..",
    "..pppppp..",
)


def mast(image, x):
    """A pole with a bedsheet for a sail, patched, blown to the right."""
    rect(image, x - 1, 1, 1, 27, "p")
    rect(image, x, 1, 1, 27, "t")
    rect(image, x + 1, 1, 1, 27, "B")
    rect(image, x + 2, 1, 1, 27, "p")
    outline = [(x + 3, 2), (x + 11, 3), (x + 19, 8), (x + 27, 17), (x + 29, 21), (x + 3, 22)]
    polygon(image, outline, "1")
    for y in range(2, 23):
        for xx in range(x + 3, x + 31):
            if key_at(image, xx, y) == "1":
                fold = (xx - x) * 2 + y
                if y > 18 or fold % 23 in (0, 1):
                    dot(image, xx, y, "4")
    for a, b in zip(outline, outline[1:] + outline[:1]):
        line(image, *a, *b, "p")
    rect(image, x + 7, 11, 6, 6, "R")
    rect(image, x + 7, 16, 6, 1, "r")
    for i in range(0, 6, 2):
        dot(image, x + 7 + i, 10, "p")
        dot(image, x + 7 + i, 17, "p")
        dot(image, x + 6, 11 + i, "p")
        dot(image, x + 13, 11 + i, "p")
    # Its rope down to the deck.
    line(image, x - 1, 2, x - 14, 25, "4")


def oar(image, x, y):
    rect(image, x, y, 30, 3, "p")
    rect(image, x + 1, y + 1, 28, 1, "T")
    rect(image, x + 28, y - 1, 13, 5, "p")
    rect(image, x + 29, y, 11, 3, "T")
    rect(image, x + 29, y + 2, 11, 1, "t")
    rect(image, x + 33, y, 1, 3, "r")


def draw():
    image = canvas(*SIZE)
    sea(image)
    tube(image, 26, 41, 22, 13)
    tube(image, 341, 41, 22, 13)
    deck(image)
    oar(image, 74, 41)
    mast(image, 183)
    stamp(image, JUG, 251, 34)
    # The frame round the picture.
    w, h = SIZE
    rect(image, 0, 0, w, 1, "p")
    rect(image, 0, h - 1, w, 1, "p")
    rect(image, 0, 0, 1, h, "p")
    rect(image, w - 1, 0, 1, h, "p")
    return image


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    png.write_png(out / NAME, draw())
    print(f"lobby.py: wrote {out / NAME}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
