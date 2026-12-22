"""Paints the game's icon (lo-que-faltaba): the raft under a patched sail with the miles written on it, the
low sun behind and a fin beside, in 64x64 with its corners cut. Everything is at least three pixels thick,
because a taskbar shows it at half that size.

Usage: python -I tools/art/app_icon.py [--out tools/art/fixes/ui]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, noise, outline, over, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parent / "fixes" / "ui"
SIZE = 64
HORIZON = 45
SAIL_LEFT, SAIL_WIDE, DECK_WIDE = 14, 36, 45

NINE = (".kkkkkk.", "kkkkkkkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkkkkkkk", ".kkkkkkk", ".....kkk", ".....kkk", "kkk..kkk", "kkkkkkkk", ".kkkkkk.")
ZERO = (".kkkkkk.", "kkkkkkkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkk..kkk", "kkkkkkkk", ".kkkkkk.")
# A balsero with a palm hat and an oar, from behind the drums up.
SAILOR = (
    "...SSSS...",
    "..SWWWSZ..",
    "SSWWWSSSZZ",
    ".666BBB66.",
    "..322223..",
    "..3n22n3..",
    "...3223...",
    ".gGGGGGe..",
    "gGGGGGGGe.",
    "3GGGGGGe33",
    "2.GGGGGe.2",
    "3.GGGGee.3",
    "..uuuu7...",
    "..uu.u7...",
)
FIN = ("....aa..", "...sad..", "..saad..", ".saadd..", "saaaddd.", "aaaadddd")


def behind(edge=0):
    """The sky, the sun and the sea alone, carried on `edge` pixels past the icon on every side."""
    side = SIZE + 2 * edge
    image = canvas(side, side)
    for y in range(-edge, HORIZON):
        rect(image, 0, y + edge, side, 1, "P" if y < 7 else ("r" if y < 15 else ("R" if y < 24 else "o")))
    # the bands of the sky meet in a row of dashes, not in a straight cut
    for row, key in ((7, "P"), (15, "r"), (24, "R")):
        for x in range(-edge, SIZE + edge):
            if noise(x // 5, row, 501) < 0.5:
                dot(image, x + edge, row + edge, key)
    ellipse(image, 32 + edge, 35 + edge, 25, 25, "t")
    ellipse(image, 32 + edge, 35 + edge, 23, 23, "y")
    for y in range(HORIZON, SIZE + edge):
        down = y - HORIZON
        rect(image, 0, y + edge, side, 1, "9" if down < 2 else ("K" if down < 9 else "J"))
        for x in range(-edge, SIZE + edge):
            wide = 20 - down * 0.4
            if abs(x - 31.5) < wide and noise(x // 4, y // 2, 502) < 0.42 and down % 2 == 0:
                dot(image, x + edge, y + edge, "y" if down < 9 else "o")
            elif noise(x // 5, y, 503) < 0.1:
                dot(image, x + edge, y + edge, "z")
    return image


def afloat():
    """What is on that water, alone: the raft, whoever rides it, and the fin, with the foam round them."""
    raft = canvas(SIZE, SIZE)
    rect(raft, 31, 4, 3, 46, "B")
    rect(raft, 31, 4, 1, 46, "6")
    stamp(raft, ("rrrrrrr.", "rRRRRrrr", "rRRRrr..", "rrrr...."), 34, 3)
    # the sail bellies out: cream cloth, a red patch and a blue one, the yard along its head
    for x in range(SAIL_LEFT, SAIL_LEFT + SAIL_WIDE):
        t = (x - SAIL_LEFT) / (SAIL_WIDE - 1)
        low = 33 + round(3 * math.sin(math.pi * t))
        for y in range(12, low):
            key = "W" if t < 0.3 else ("4" if t < 0.72 else "S")
            if y > low - 3:
                key = "Z" if t < 0.72 else "6"
            dot(raft, x, y, key)
    for x, y, wide, tall, key, edge in ((14, 14, 6, 6, "R", "r"), (43, 25, 6, 6, "l", "U")):
        rect(raft, x, y, wide, tall, key)
        rect(raft, x, y + tall - 1, wide, 1, edge)
        rect(raft, x + wide - 1, y, 1, tall, edge)
    rect(raft, SAIL_LEFT - 2, 9, SAIL_WIDE + 4, 1, "t")
    rect(raft, SAIL_LEFT - 2, 10, SAIL_WIDE + 4, 2, "B")
    stamp(raft, tuple(row.replace("k", "p") for row in NINE), 23, 16)
    stamp(raft, tuple(row.replace("k", "p") for row in ZERO), 33, 16)
    # the deck: planks across two drums and a truck tube
    rect(raft, 5, 46, DECK_WIDE, 1, "T")
    rect(raft, 5, 47, DECK_WIDE, 2, "6")
    rect(raft, 5, 49, DECK_WIDE, 1, "B")
    for x in range(10, 5 + DECK_WIDE, 7):
        rect(raft, x, 46, 1, 4, "b")
    for x, keys in ((6, "lUi"), (37, "toB")):
        rect(raft, x, 50, 12, 2, keys[0])
        rect(raft, x, 52, 12, 2, keys[1])
        rect(raft, x, 54, 12, 2, keys[2])
        rect(raft, x + 3, 50, 1, 6, keys[2])
        rect(raft, x + 8, 50, 1, 6, keys[2])
    for y, wide in ((50, 14), (51, 16), (52, 16), (53, 16), (54, 16), (55, 14)):
        rect(raft, 27 - wide // 2 + 1, y, wide, 1, "D" if y > 51 else "a")
    rect(raft, 22, 51, 7, 1, "s")
    outline(raft, "k")
    sailor = canvas(12, 16)
    stamp(sailor, SAILOR, 1, 1)
    outline(sailor, "k")
    over(raft, sailor, 5, 31)
    fin = canvas(10, 9)
    stamp(fin, FIN, 1, 1)
    outline(fin, "k")
    over(raft, fin, 52, 47)
    rect(raft, 50, 54, 13, 2, "z")
    rect(raft, 52, 56, 9, 1, "x")
    # the water closes over what floats
    for x in range(3, 52):
        if key_at(raft, x, 56) == "k":
            dot(raft, x, 56, "x")
        if key_at(raft, x, 55) == "k":
            dot(raft, x, 55, "J")
    return raft


def app_icon():
    image = behind()
    over(image, afloat())
    for y in range(SIZE):
        for x in range(SIZE):
            cx, cy = min(x, SIZE - 1 - x), min(y, SIZE - 1 - y)
            if cx + cy < 6 or (cx < 2 and cy < 7 and cx + cy < 7) or (cy < 2 and cx < 7 and cx + cy < 7):
                image.set(x, y, (0, 0, 0, 0))
    return image


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    args = parser.parse_args(argv)
    args.out.mkdir(parents=True, exist_ok=True)
    png.write_png(args.out / "app_icon.png", app_icon())
    print("app_icon ->", args.out)


if __name__ == "__main__":
    main()
