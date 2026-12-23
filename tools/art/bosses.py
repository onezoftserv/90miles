#!/usr/bin/env python3
"""Paints the face in each boss's bar (la-cara-del-jefe): `game/assets/art/ui/boss_<id>.png`, cells of 34x26 in a
row, which the bar's window shows beside the name (`scripts/ui/boss_plate.gd`).

A boss's cells are 0, what it looks like most of the time; 1, about to hurt; 2, out of the fight. The hurricane's
are 0, the sea going down, and 1, the sea coming up. Own work: the colours are those of the animal's own figure
(`el_tigre.png`, `el_viejo.png`), and every colour is the master palette's.

Usage: python3 -I tools/art/bosses.py [--out FOLDER]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import canvas, dot, key_at, line, noise, outline, over, polygon, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
CELL = (34, 26)
W, H = CELL


def shaded(image, body, light, dark, belly="."):
    """A body in three tones: lit along its top edge, dark over its belly's edge."""
    source = image.copy()
    for y in range(H):
        for x in range(W):
            if key_at(source, x, y) != body:
                continue
            if key_at(source, x, y - 1) == "." or key_at(source, x, y - 2) == ".":
                dot(image, x, y, light)
            elif key_at(source, x, y + 1) in (belly, ".") or key_at(source, x, y + 2) in (belly, "."):
                dot(image, x, y, dark)


def water(deep, mid, light, salt):
    """The water behind a head: deep, with a few short lights near its top."""
    image = canvas(W, H, deep)
    rect(image, 0, 0, W, 5, mid)
    for i in range(9):
        x, y = int(noise(i, salt) * W), 1 + int(noise(i, salt + 1) * 9)
        for dx in range(2 + int(noise(i, salt + 2) * 4)):
            dot(image, x + dx, y, light if y < 5 else mid)
    for i in range(6):
        x, y = int(noise(i, salt + 3) * W), 12 + int(noise(i, salt + 4) * 13)
        for dx in range(2 + int(noise(i, salt + 5) * 3)):
            dot(image, x + dx, y, mid)
    return image


# --- El tigre: the tiger shark of the reef. ---

def shark_head(open_mouth):
    head = canvas(W, H)
    if open_mouth:
        polygon(head, [(-1, 4), (8, 3), (17, 1), (25, 2), (31, 6), (32, 9), (29, 11), (22, 11), (17, 15), (17, 20), (12, 24), (-1, 24)], "a")
        polygon(head, [(-1, 16), (10, 16), (17, 16), (19, 20), (27, 22), (25, 25), (15, 27), (-1, 27)], "4")
        gape = [(29, 11), (21, 11), (17, 14), (17, 18), (20, 21), (27, 22)]
    else:
        polygon(head, [(-1, 5), (8, 4), (17, 4), (25, 7), (31, 11), (32, 14), (29, 16), (20, 17), (10, 17), (-1, 17)], "a")
        polygon(head, [(-1, 16), (10, 16), (20, 16), (28, 16), (26, 19), (17, 22), (6, 24), (-1, 24)], "4")
        gape = []
    shaded(head, "a", "F", "d", "4")
    if gape:
        polygon(head, gape, "p")
        polygon(head, [(27, 13), (22, 13), (19, 15), (19, 18), (22, 20), (26, 20)], "r")
    outline(head, "k")
    # The stripes she is named for, and the gills to hit.
    for x, y, tall in ((2, 6, 6), (6, 5, 5), (10, 6, 4), (14, 5, 3)):
        rise = -2 if open_mouth else 0
        for i in range(tall):
            if key_at(head, x + i // 3, y + rise + i) != "k":
                dot(head, x + i // 3, y + rise + i, "q")
                dot(head, x + 1 + i // 3, y + rise + i, "q")
    for x in (4, 7, 10):
        line(head, x, 14, x - 1, 19, "D")
    if open_mouth:
        for x in (20, 23, 26, 29):
            dot(head, x, 12, "w")
            dot(head, x, 13, "w")
            dot(head, x - 1, 12, "w")
        for x in (20, 23, 26):
            dot(head, x, 20, "w")
            dot(head, x, 21, "w")
        eye = (22, 6)
    else:
        line(head, 17, 18, 27, 17, "k")
        for x in (19, 22, 25):
            dot(head, x, 18, "w")
        dot(head, 29, 12, "k")
        eye = (21, 10)
    # A flat black eye with one light in it.
    rect(head, eye[0] - 1, eye[1] - 1, 3, 3, "k")
    dot(head, eye[0] - 1, eye[1] - 1, "w")
    line(head, eye[0] - 2, eye[1] - 3, eye[0] + 2, eye[1] - 2, "D")
    return head


def shark_gone():
    """Only her fin, on the way out."""
    image = canvas(W, H, "J")
    rect(image, 0, 0, W, 9, "z")
    rect(image, 0, 8, W, 1, "C")
    rect(image, 0, 9, W, 5, "K")
    for i in range(12):
        x, y = int(noise(i, 21) * W), 10 + int(noise(i, 22) * 15)
        for dx in range(3 + int(noise(i, 23) * 4)):
            dot(image, x + dx, y, "M" if y < 14 else "K")
    fin = canvas(W, H)
    polygon(fin, [(12, 17), (14, 10), (18, 5), (20, 6), (20, 11), (23, 17)], "a")
    shaded(fin, "a", "F", "d")
    outline(fin, "k")
    over(image, fin)
    rect(image, 8, 17, 19, 1, "C")
    rect(image, 10, 18, 14, 1, "M")
    rect(image, 25, 16, 3, 1, "C")
    rect(image, 6, 18, 3, 1, "C")
    return image


def el_tigre():
    cells = []
    for open_mouth in (False, True):
        cell = water("J", "K", "M", 31)
        over(cell, shark_head(open_mouth))
        cells.append(cell)
    cells.append(shark_gone())
    return cells


# --- El Viejo: the old crocodile of the mangrove. ---

def croc_head(open_mouth, eye_shut):
    head = canvas(W, H)
    if open_mouth:
        polygon(head, [(-1, 9), (5, 7), (9, 5), (13, 6), (20, 5), (26, 2), (30, 1), (32, 4), (29, 7), (21, 10), (14, 14), (12, 18), (-1, 22)], "v")
        polygon(head, [(-1, 18), (12, 17), (22, 19), (32, 19), (32, 22), (22, 23), (10, 24), (-1, 24)], "6")
        gape = [(29, 7), (21, 10), (14, 14), (12, 17), (22, 19), (30, 19), (28, 14)]
    else:
        polygon(head, [(-1, 8), (5, 7), (8, 5), (13, 5), (16, 8), (24, 10), (28, 9), (32, 10), (33, 14), (31, 16), (14, 16), (-1, 17)], "v")
        polygon(head, [(-1, 16), (14, 16), (31, 16), (30, 19), (18, 20), (8, 22), (-1, 22)], "6")
        gape = []
    shaded(head, "v", "O", "V", "6")
    if gape:
        polygon(head, gape, "p")
        polygon(head, [(26, 10), (20, 12), (15, 15), (15, 17), (23, 18), (27, 17)], "r")
    outline(head, "k")
    # The ridges of his back.
    for x in (0, 3):
        dot(head, x, 6 if not open_mouth else 7, "v")
        dot(head, x, 5 if not open_mouth else 6, "k")
    if open_mouth:
        for x, y in ((28, 8), (25, 9), (21, 11), (17, 13)):
            dot(head, x, y, "w")
            dot(head, x, y + 1, "w")
        for x in (17, 20, 23, 26, 29):
            dot(head, x, 18, "w")
            dot(head, x, 17, "w")
        dot(head, 30, 3, "k")
        eye, scar = (11, 8), [(15, 8), (16, 9), (17, 10)]
    else:
        line(head, 14, 16, 31, 16, "k")
        for x in (16, 19, 22, 25, 28):
            dot(head, x, 17, "w")
            dot(head, x, 16, "w")
        for x in (17, 23, 29):
            dot(head, x, 15, "w")
        dot(head, 30, 11, "k")
        eye, scar = (11, 8), [(15, 10), (16, 11), (17, 11), (18, 12)]
    # The scar across his snout that nobody has explained.
    for x, y in scar:
        dot(head, x, y, "2")
    x, y = eye
    if eye_shut:
        line(head, x - 2, y + 1, x + 2, y + 1, "k")
        rect(head, x - 1, y, 3, 1, "O")
    else:
        rect(head, x - 1, y - 1, 4, 3, "k")
        rect(head, x, y - 1, 2, 3, "y")
        dot(head, x + 1, y - 1, "k")
        dot(head, x + 1, y, "k")
        dot(head, x - 1, y - 1, "o")
    return head


def el_viejo():
    cells = []
    for open_mouth, eye_shut in ((False, False), (True, False), (False, True)):
        cell = water("q", "q" if eye_shut else "e", "e" if eye_shut else "G", 51)
        head = croc_head(open_mouth, eye_shut)
        over(cell, head, 0, 2 if eye_shut else 0)
        if eye_shut:
            stamp(cell, ("1111", "..1.", ".1..", "1111"), 19, 5)
            stamp(cell, ("11111", "...1.", "..1..", ".1...", "11111"), 26, 1)
        cells.append(cell)
    return cells


# --- The hurricane of the storm key. ---

def storm(rising):
    image = canvas(W, H, "q")
    for i in range(16):
        x, y = int(noise(i, 61) * W) - 4, int(noise(i, 62) * 13)
        for dx in range(6 + int(noise(i, 63) * 9)):
            dot(image, x + dx, y, "v" if noise(i, 64) > 0.5 else "n")
    # A palm bent as far as a palm bends, every leaf to one side.
    palm = canvas(W, H)
    for i, x in enumerate((9, 9, 10, 10, 11, 12, 13, 14, 15, 17)):
        rect(palm, x, 23 - i, 2, 2, "B")
        dot(palm, x, 23 - i, "t" if i % 2 else "B")
    for points in (((17, 13), (22, 15), (25, 19)), ((18, 12), (25, 13), (30, 16)), ((18, 11), (25, 9), (31, 10)), ((17, 11), (20, 7), (26, 5))):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            line(palm, x0, y0 + 1, x1, y1 + 1, "e")
            line(palm, x0, y0, x1, y1, "G")
    outline(palm, "k")
    over(image, palm)
    # The rain, as good as level.
    for i in range(11):
        x, y = int(noise(i, 65) * (W + 6)) - 6, int(noise(i, 66) * 20)
        line(image, x, y + 1, x + 4, y, "s")
    if rising:
        crest = [15, 13, 12, 11, 11, 12, 13, 15, 16, 17, 18, 18, 19, 19, 19, 19, 18, 18, 17, 17, 17, 17, 18, 18, 19, 19, 19, 18, 18, 17, 17, 18, 18, 19]
    else:
        crest = [22, 22, 21, 21, 21, 22, 22, 23, 23, 23, 22, 22, 22, 23, 23, 23, 23, 22, 22, 21, 21, 22, 22, 23, 23, 23, 23, 22, 22, 22, 22, 23, 23, 23]
        rect(image, 0, 21, W, 5, "6")
        rect(image, 0, 21, W, 1, "5")
    for x in range(W):
        top = crest[x]
        rect(image, x, top, 1, H - top, "7")
        rect(image, x, top, 1, 1, "w")
        dot(image, x, top + 1, "C")
        dot(image, x, top + 2, "l" if (x // 3) % 2 else "8")
    for i in range(7 if rising else 0):
        x, y = int(noise(i, 67) * W), 20 + int(noise(i, 68) * 5)
        for dx in range(3 + int(noise(i, 69) * 4)):
            dot(image, x + dx, y, "8")
    if rising:
        for x, y in ((2, 9), (5, 8), (8, 11), (10, 14), (21, 15), (30, 15)):
            dot(image, x, y, "w")
    return image


def el_ciclon():
    return [storm(False), storm(True)]


SHEETS = {"boss_el_tigre.png": el_tigre, "boss_el_viejo.png": el_viejo, "boss_huracan.png": el_ciclon}


def sheet(cells):
    image = canvas(W * len(cells), H)
    for i, cell in enumerate(cells):
        over(image, cell, i * W, 0)
    return image


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, paint in SHEETS.items():
        png.write_png(out / name, sheet(paint()))
    print(f"bosses.py: wrote {len(SHEETS)} pictures to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
