#!/usr/bin/env python3
"""Paints the place each oficio comes from (cada-oficio-su-lugar): the picture beside its words in the oficio
window, where the player's own figure stands in it.

`game/assets/art/ui/oficio_<id>.png`, one 112x64 picture a background, seen as the game is seen. Whoever
plays stands with their feet at FEET (`scenes/shell/oficio_scene.gd`), so nothing tall is drawn behind that
place. No outside pack; no lettering, no real sign, no emblem.

Also `mark_*.png` (11x11), what each line under the picture is about; `oficio_sello.png` (16x16), the list
icon of the one oficio with no tool; `pinta_mirror.png` (36x40), the mirror of "Tu pinta", and `step_arrow.png`
(5x7), the arrow at the ends of its rows.

Usage: python3 -I tools/art/oficios.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import ball, canvas, dot, ellipse, key_at, line, noise, polygon, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"
SIZE = (112, 64)
FEET = (84, 57)
W, H = SIZE


def streaks(image, x, y, width, height, key, share):
    """`key` over part of a box in runs of pixels along each row: `share` is 1 (a quarter) to 3. Where two bands
    of a sky or a wall meet; no dithering (docs/ART_RULES.md)."""
    for yy in range(y, y + height):
        push = int(noise(yy, share, 71) * 16)
        for xx in range(x, x + width):
            if noise((xx + push) // (7 if yy % 2 else 11), yy, 73) * 4 < share:
                dot(image, xx, yy, key)


def box(image, x, y, width, height, body, light, dark, edge="p"):
    """A box with its line, lit along its top and left."""
    rect(image, x, y, width, height, edge)
    rect(image, x + 1, y + 1, width - 2, height - 2, body)
    rect(image, x + 1, y + 1, width - 2, 1, light)
    rect(image, x + 1, y + height - 2, width - 2, 1, dark)


def tiles(image, top, light, dark, seam):
    """A floor of tiles, a little shorter towards the wall."""
    y, row, tall = top, 0, 3
    while y < H:
        for x in range(W):
            dot(image, x, y, seam)
            for yy in range(y + 1, min(y + tall + 1, H)):
                dot(image, x, yy, light if ((x + row * 6) // 12) % 2 == 0 else dark)
        y, row, tall = y + tall + 1, row + 1, tall + 1


def shade_under(image, x, y, width, key):
    rect(image, x + 1, y, width - 2, 2, key)
    rect(image, x, y, width, 1, key)


def frame(image):
    rect(image, 0, 0, W, 1, "p")
    rect(image, 0, H - 1, W, 1, "p")
    rect(image, 0, 0, 1, H, "p")
    rect(image, W - 1, 0, 1, H, "p")
    return image


# --- The fisherman: at night off a fishing town, on a tractor's inner tube. ---

def pescador():
    image = canvas(W, H, "n")
    streaks(image, 0, 9, W, 3, "i", 1)
    streaks(image, 0, 12, W, 3, "i", 2)
    rect(image, 0, 15, W, 12, "i")
    for i in range(26):
        x, y = int(noise(i, 3) * W), 1 + int(noise(i, 4) * 12)
        dot(image, x, y, "C" if i % 4 == 0 else "a")
    ball(image, 25, 11, 7, 7, ["5", "4", "1", "w"], cut=(0.1, 0.35, 0.86))
    for x, y in ((22, 12), (23, 12), (27, 9), (26, 14), (27, 14), (29, 11)):
        dot(image, x, y, "5")
    # The town: roofs, a little old tower, a lamp here and there.
    roofs = [(44, 5), (49, 3), (56, 4), (61, 6), (67, 3), (73, 4), (80, 2), (88, 3), (96, 2), (104, 1)]
    rect(image, 40, 25, W - 40, 2, "n")
    for x, tall in roofs:
        rect(image, x, 25 - tall, 6, tall, "n")
    rect(image, 50, 17, 5, 8, "n")
    for x in (50, 52, 54):
        dot(image, x, 16, "n")
    for x, y in ((46, 23), (52, 20), (63, 22), (69, 24), (75, 23), (98, 25)):
        dot(image, x, y, "y")
    # The sea, lighter where the moon lies on it.
    rect(image, 0, 27, W, H - 27, "7")
    streaks(image, 0, 27, W, 5, "n", 1)
    rect(image, 0, 27, W, 1, "u")
    for i in range(34):
        x, y = int(noise(i, 11) * W), 30 + int(noise(i, 12) * (H - 32))
        long = 3 + (y - 27) // 6
        rect(image, x, y, long, 1, "u")
        if i % 3 == 0:
            rect(image, x + 1, y, max(long - 3, 1), 1, "9")
    for y in range(28, 61, 2):
        half = 2 + (y - 28) // 6
        shift = int(noise(y, 5) * 5) - 2
        for x in range(25 + shift - half, 25 + shift + half + 1):
            if noise(x // 2, y, 8) > 0.28:
                dot(image, x, y, "4" if y < 40 else "5" if noise(x, y) > 0.4 else "2")
    # The tube with a board across it.
    ellipse(image, 84, 57, 26, 9.5, "n")
    ellipse(image, 84, 54, 25, 9.5, "k")
    for y in range(44, 64):
        for x in range(58, W):
            across, down = (x + 0.5 - 84) / 24, (y + 0.5 - 54) / 8.5
            if across * across + down * down <= 1:
                light = -across - down
                dot(image, x, y, "s" if light > 1.02 else "a" if light > 0.55 else "d" if light > -0.35 else "D")
    ellipse(image, 84, 54, 13, 4, "k")
    ellipse(image, 84, 54.5, 12, 3.4, "7")
    box(image, 62, 53, 44, 7, "t", "T", "B")
    line(image, 72, 57, 99, 57, "6")
    line(image, 64, 55, 78, 55, "5")
    # A tin with the night's catch, and the line out in the water.
    box(image, 63, 45, 9, 9, "s", "C", "a")
    stamp(image, ["..k.k.", ".kckck", ".kcck.", "kczck.", "kcck.."], 64, 40)
    points = [(77, 44), (69, 38), (58, 39), (48, 44), (41, 52)]
    for a, b in zip(points, points[1:]):
        line(image, *a, *b, "C")
    for x, y, long in ((36, 52, 3), (43, 52, 3), (37, 53, 9), (38, 51, 7)):
        rect(image, x, y, long, 1, "9" if y != 53 else "u")
    dot(image, 41, 52, "R")
    dot(image, 41, 51, "w")
    return frame(image)


# --- The teacher: a classroom with a map in chalk. ---

def maestro():
    image = canvas(W, H, "4")
    rect(image, 0, 0, W, 3, "1")
    streaks(image, 0, 26, W, 4, "5", 1)
    rect(image, 0, 30, W, 13, "9")
    rect(image, 0, 30, W, 1, "8")
    rect(image, 0, 31, W, 1, "s")
    rect(image, 0, 42, W, 1, "u")
    tiles(image, 43, "5", "6", "3")
    # The board.
    box(image, 6, 5, 63, 32, "v", "v", "v", "p")
    rect(image, 7, 6, 61, 30, "b")
    rect(image, 8, 7, 59, 28, "p")
    rect(image, 9, 8, 57, 26, "v")
    streaks(image, 9, 27, 57, 7, "V", 1)
    # A long island in chalk, its way north and the stars that show it.
    stamp(image, [
        "....wwwwww......................",
        ".wwwEeEeEwwww...................",
        "wwEwwwwwEeEeEwww................",
        "......w.wwwEeEeEwwwww...........",
        "..........wwwwEeEeEeEwwww.......",
        "..ww..........wwwwwEeEeEEwwww...",
        "..ww...............wwwEeEeEeEw..",
        "....................wwwwwwwwwww.",
    ], 13, 22)
    for x, y in ((21, 20), (24, 17), (27, 14)):
        dot(image, x, y, "y")
        dot(image, x + 1, y - 1, "y")
    stamp(image, ["yyyyy", "...yy", "..y.y", ".y..y", "....y"], 28, 9)
    stars = [(40, 10), (45, 11), (49, 14), (53, 16), (53, 22), (60, 23), (62, 17)]
    for a, b in zip(stars, stars[1:]):
        line(image, *a, *b, "e")
    line(image, *stars[-1], *stars[3], "e")
    for x, y in stars:
        dot(image, x, y, "w")
        dot(image, x + 1, y, "w")
        dot(image, x, y + 1, "w")
        dot(image, x + 1, y + 1, "w")
    rect(image, 7, 36, 61, 2, "B")
    rect(image, 7, 36, 61, 1, "t")
    rect(image, 14, 35, 5, 1, "w")
    rect(image, 22, 35, 3, 1, "y")
    # Her table: the globe, books, a mango from a pupil.
    shade_under(image, 9, 59, 47, "3")
    rect(image, 11, 52, 3, 8, "p")
    rect(image, 50, 52, 3, 8, "p")
    rect(image, 12, 52, 1, 7, "B")
    rect(image, 51, 52, 1, 7, "B")
    box(image, 8, 46, 48, 8, "B", "t", "b")
    rect(image, 9, 47, 46, 3, "t")
    rect(image, 9, 47, 46, 1, "T")
    ball(image, 21, 39, 6.5, 6.5, ["7", "u", "l", "z"], cut=(0.0, 0.45, 0.85))
    for x, y in ((18, 36), (19, 36), (20, 37), (19, 37), (18, 38), (21, 40), (22, 40), (22, 41), (21, 42), (25, 38), (25, 37), (24, 36)):
        dot(image, x, y, "G")
    for x, y in ((15, 33), (14, 35), (14, 37), (14, 40), (15, 43), (17, 45), (19, 46), (22, 46), (27, 44)):
        dot(image, x, y, "p")
    rect(image, 17, 47, 9, 2, "p")
    rect(image, 18, 47, 7, 1, "y")
    for n, (key, light) in enumerate((("r", "R"), ("u", "l"), ("v", "G"))):
        x, y = 34 + (n % 2), 44 - n * 3 + 1
        rect(image, x - 1, y - 1, 14, 5, "p")
        rect(image, x, y, 12, 3, key)
        rect(image, x, y, 12, 1, light)
        rect(image, x + 9, y + 1, 3, 2, "1")
    ball(image, 50, 46, 2.6, 3, ["o", "y"], cut=(0.3,))
    dot(image, 50, 42, "v")
    dot(image, 51, 42, "G")
    # The window by the door side, with the palm outside.
    rect(image, 94, 5, 15, 21, "b")
    rect(image, 95, 6, 13, 19, "z")
    rect(image, 95, 19, 13, 6, "G")
    line(image, 103, 24, 101, 13, "b")
    for a in ((96, 13), (97, 10), (105, 10), (106, 14), (101, 9)):
        line(image, 101, 12, *a, "e")
    rect(image, 101, 6, 1, 19, "b")
    rect(image, 95, 15, 13, 1, "b")
    rect(image, 93, 25, 17, 2, "B")
    return frame(image)


# --- The mechanic: the old car with its bonnet up. ---

def mecanico():
    image = canvas(W, H, "6")
    # The workshop's wall: planks, a calendar, the tools on their nails.
    for x in range(0, W, 9):
        rect(image, x, 0, 9, 40, "6" if (x // 9) % 3 else "B")
        rect(image, x, 0, 1, 40, "b")
        for i in range(3):
            y = int(noise(x, i) * 38)
            rect(image, x + 3 + i, y, 1, 4, "B")
    rect(image, 0, 0, W, 2, "b")
    rect(image, 0, 38, W, 2, "b")
    tiles(image, 40, "F", "a", "d")
    for x, y, rx in ((20, 58, 9), (58, 60, 6)):
        ellipse(image, x, y, rx, 2, "d")
    stamp(image, ["kk..kk", "ksssk.", ".ksk..", ".ksk..", ".ksk..", ".ksk..", "ksssk.", "kk.kk."], 70, 6)
    stamp(image, ["..kk..", ".kssk.", "..kk..", "..kk..", ".krrk.", ".krrk.", ".krrk.", "..kk.."], 97, 7)
    rect(image, 78, 7, 13, 2, "p")
    rect(image, 79, 7, 11, 1, "s")
    for x in range(79, 90, 2):
        dot(image, x, 9, "s")
    # The car, seen from its side, looking right, with its nose open.
    shade_under(image, 4, 53, 66, "d")
    body = [(4, 40), (6, 34), (13, 31), (18, 22), (22, 19), (37, 19), (43, 23), (47, 31), (66, 33), (69, 37), (70, 49), (4, 49)]
    polygon(image, body, "X")
    polygon(image, [(18, 23), (22, 19), (37, 19), (43, 24), (41, 24), (36, 21), (23, 21), (20, 24)], "1")
    rect(image, 5, 42, 65, 7, "N")
    rect(image, 5, 46, 65, 3, "8")
    rect(image, 5, 36, 62, 1, "x")
    rect(image, 5, 40, 64, 1, "w")
    rect(image, 5, 41, 64, 1, "s")
    polygon(image, [(19, 30), (22, 23), (29, 22), (29, 30)], "7")
    polygon(image, [(32, 22), (36, 22), (41, 25), (44, 30), (32, 30)], "7")
    line(image, 21, 28, 24, 24, "z")
    line(image, 34, 28, 37, 24, "z")
    line(image, 30, 31, 30, 47, "u")
    rect(image, 25, 34, 4, 1, "w")
    points = body
    for a, b in zip(points, points[1:] + points[:1]):
        line(image, *a, *b, "p")
    line(image, 19, 31, 47, 31, "p")
    # The bonnet up on its stick, and the motor under it.
    polygon(image, [(47, 31), (50, 14), (54, 13), (52, 31)], "X")
    line(image, 47, 31, 50, 14, "p")
    line(image, 50, 13, 54, 12, "p")
    line(image, 54, 13, 52, 31, "p")
    line(image, 51, 15, 49, 29, "x")
    line(image, 53, 18, 62, 32, "p")
    rect(image, 53, 28, 12, 5, "p")
    rect(image, 54, 29, 10, 4, "a")
    for x in (55, 58, 61):
        rect(image, x, 29, 2, 1, "s")
    rect(image, 56, 27, 5, 2, "r")
    for i, (x, y) in enumerate(((59, 24), (60, 21), (58, 18), (60, 15))):
        dot(image, x, y, "E")
        dot(image, x + 1, y, "E" if i % 2 else "F")
        dot(image, x, y - 1, "F")
    # Lamps, bumpers and wheels.
    rect(image, 66, 35, 4, 4, "p")
    rect(image, 67, 36, 3, 2, "y")
    rect(image, 4, 37, 2, 3, "R")
    box(image, 65, 45, 9, 4, "s", "w", "a")
    box(image, 1, 45, 8, 4, "s", "w", "a")
    for x in (17, 56):
        ellipse(image, x, 48, 7, 7, "p")
        ellipse(image, x, 48, 5.6, 5.6, "1")
        ellipse(image, x, 48, 4, 4, "q")
        ellipse(image, x, 48, 2.6, 2.6, "s")
        dot(image, x - 1, 46, "w")
    # A tyre and the tool box.
    box(image, 95, 50, 14, 9, "r", "R", "r")
    rect(image, 99, 47, 6, 1, "p")
    rect(image, 98, 48, 1, 2, "p")
    rect(image, 105, 48, 1, 2, "p")
    rect(image, 96, 54, 12, 1, "p")
    rect(image, 101, 53, 2, 3, "y")
    return frame(image)


# --- The doctor: a family clinic with nothing on its shelves. ---

def medico():
    image = canvas(W, H, "C")
    rect(image, 0, 0, W, 2, "w")
    rect(image, 0, 24, W, 18, "X")
    rect(image, 0, 24, W, 1, "L")
    rect(image, 0, 25, W, 1, "x")
    rect(image, 0, 41, W, 1, "L")
    for x in (31, 32, 33):
        dot(image, x, 3, "s")
    tiles(image, 42, "E", "s", "a")
    # The cabinet: glass doors, one flask and a cobweb.
    shade_under(image, 5, 56, 26, "a")
    box(image, 5, 8, 26, 49, "w", "w", "s")
    rect(image, 7, 11, 10, 26, "u")
    rect(image, 19, 11, 10, 26, "u")
    rect(image, 8, 12, 8, 24, "9")
    rect(image, 20, 12, 8, 24, "9")
    for y in (19, 28):
        rect(image, 7, y, 10, 1, "w")
        rect(image, 19, y, 10, 1, "w")
    stamp(image, [".p.", "pRp", "p1p", "pRp"], 9, 15)
    stamp(image, [".p.", "pyp", "pyp"], 23, 25)
    stamp(image, [".p.p.", "pGpGp", ".pGp.", "pBBBp", ".ppp."], 21, 14)
    for x, y in ((20, 32), (21, 33), (22, 34), (20, 34), (22, 32), (21, 35)):
        dot(image, x, y, "C")
    line(image, 9, 24, 12, 21, "z")
    rect(image, 17, 9, 2, 46, "s")
    rect(image, 15, 41, 1, 4, "a")
    rect(image, 20, 41, 1, 4, "a")
    # The chart of letters is only marks, smaller and smaller.
    rect(image, 40, 5, 17, 18, "p")
    rect(image, 41, 6, 15, 16, "1")
    for y, marks in ((8, ((46, 4),)), (12, ((44, 3), (50, 3))), (15, ((43, 2), (47, 2), (51, 2))), (18, ((43, 1), (45, 1), (47, 1), (49, 1), (51, 1), (53, 1)))):
        for x, wide in marks:
            rect(image, x, y, wide, 2 if y < 15 else 1, "p")
    # The stretcher, its sheet and a fan that turns when there is current.
    shade_under(image, 35, 57, 36, "a")
    for x in (37, 66):
        rect(image, x, 47, 2, 11, "d")
        dot(image, x, 58, "k")
        dot(image, x + 1, 58, "k")
    line(image, 39, 56, 65, 48, "d")
    box(image, 34, 39, 37, 9, "w", "w", "C")
    rect(image, 35, 44, 35, 3, "C")
    rect(image, 35, 40, 9, 4, "1")
    rect(image, 43, 40, 1, 4, "s")
    for x in (48, 55, 63):
        line(image, x, 44, x + 1, 46, "s")
    stamp(image, [
        "...kkk...",
        "..kCsCk..",
        ".kCskCsk.",
        ".kskyksk.",
        ".kCskCsk.",
        "..kCsCk..",
        "...kkk...",
        "....k....",
        "....k....",
        "...kkk...",
    ], 98, 32)
    box(image, 95, 41, 15, 17, "T", "4", "t")
    rect(image, 97, 47, 11, 1, "B")
    dot(image, 102, 45, "p")
    dot(image, 102, 51, "p")
    # What she hears with, on its nail.
    stamp(image, ["k.....k", "k.....k", ".k...k.", ".k...k.", "..k.k..", "...k...", "...k...", "...k...", "..ksk..", "..kkk.."], 98, 7)
    return frame(image)


# --- The musician: a patio with its lamps lit. ---

def musico():
    image = canvas(W, H, "n")
    rect(image, 0, 0, W, 12, "i")
    streaks(image, 0, 0, W, 5, "n", 2)
    streaks(image, 0, 5, W, 5, "n", 1)
    for i in range(12):
        dot(image, int(noise(i, 31) * W), 1 + int(noise(i, 32) * 8), "C")
    # An old wall, pink once, with an arch and its door.
    rect(image, 0, 11, W, 32, "3")
    streaks(image, 0, 12, W, 14, "2", 2)
    rect(image, 0, 10, W, 2, "p")
    rect(image, 0, 12, W, 1, "5")
    for x, y, wide, tall in ((4, 30, 9, 5), (60, 17, 7, 4), (100, 27, 9, 6)):
        rect(image, x, y, wide, tall, "6")
        for i in range(3):
            rect(image, x + 1 + (i * 3) % wide, y + 1 + i % tall, 2, 1, "B")
    ellipse(image, 32, 27, 14, 13, "p")
    rect(image, 18, 27, 28, 16, "p")
    ellipse(image, 32, 27, 12.5, 11.5, "4")
    ellipse(image, 32, 27, 11, 10, "p")
    for y in range(17, 27):
        for x in range(21, 43):
            across, up = x + 0.5 - 32, 27 - y - 0.5
            far = math.hypot(across / 10.2, up / 9.2)
            if far > 1:
                continue
            slice_of = int(math.degrees(math.atan2(up, across)) / 180 * 5)
            if far < 0.42:
                dot(image, x, y, "y" if far < 0.24 else "o")
            else:
                dot(image, x, y, ("l", "R", "y", "G", "l")[min(slice_of, 4)] if (x + y) % 7 else "w")
    for x, y in ((25, 23), (28, 20), (35, 20), (38, 23)):
        line(image, 32, 26, x, y, "p")
    rect(image, 18, 26, 28, 2, "p")
    rect(image, 20, 28, 24, 15, "e")
    rect(image, 31, 28, 2, 15, "p")
    for x in (22, 34):
        rect(image, x, 30, 8, 12, "v")
        for y in range(31, 42, 2):
            rect(image, x, y, 8, 1, "G" if y < 35 else "e")
    tiles(image, 43, "3", "B", "b")
    # The lamps on their wire.
    previous = None
    for x in range(1, W - 1):
        t = (x % 37) / 36.0
        y = 4 + round(14 * t * (1 - t))
        if previous is not None:
            line(image, x - 1, previous, x, y, "k")
        previous = y
        if x % 9 == 5:
            key = ("y", "R", "G", "c")[(x // 9) % 4]
            rect(image, x - 1, y + 1, 3, 3, key)
            dot(image, x - 1, y + 1, "w")
            dot(image, x, y + 4, key)
    # The guitar on its chair (it stayed in Havana).
    shade_under(image, 14, 59, 20, "b")
    for x in (16, 29):
        rect(image, x, 50, 2, 10, "p")
    rect(image, 15, 33, 2, 18, "p")
    rect(image, 30, 33, 2, 18, "p")
    rect(image, 16, 34, 1, 16, "B")
    rect(image, 31, 34, 1, 16, "B")
    box(image, 14, 48, 19, 5, "t", "T", "B")
    guitar = [
        "....kk....", "....kBk...", "....kBk...", "....kbk...", "....kbk...", "....kbk...", "....kbk...", "....kbk...",
        "..kkkbkkk.", ".kttTbTttk", ".kttTbTttk", ".kttTbTtok", "..ktTbTok.", "..kttkttk.", ".kttkkkttk", "ktttkkktok",
        "ktttTkTtok", "kttttttook", "ktttbbbook", ".kttttook.", "..kkkkkk..",
    ]
    stamp(image, guitar, 19, 28)
    # Two drums and the refresco he was paid with.
    for x, wide in ((47, 11), (57, 9)):
        rect(image, x, 47, wide, 13, "p")
        rect(image, x + 1, 48, wide - 2, 11, "r")
        rect(image, x + 1, 48, 2, 11, "R")
        rect(image, x + 1, 52, wide - 2, 1, "s")
        rect(image, x + 1, 57, wide - 2, 1, "s")
        ellipse(image, x + wide / 2, 47, wide / 2, 2.4, "p")
        ellipse(image, x + wide / 2, 47, wide / 2 - 1, 1.5, "1")
    # The microphone in front of him.
    rect(image, 101, 35, 1, 23, "k")
    rect(image, 102, 35, 1, 23, "a")
    rect(image, 98, 58, 8, 2, "k")
    line(image, 101, 35, 97, 32, "k")
    stamp(image, [".kkk.", "kCsak", "ksCsk", ".kkk."], 93, 29)
    return frame(image)


# --- The ex-soldier: a trench for an invasion that never came. ---

def ex_militar():
    image = canvas(W, H, "z")
    rect(image, 0, 0, W, 9, "c")
    streaks(image, 0, 9, W, 4, "c", 2)
    streaks(image, 0, 19, W, 6, "1", 2)
    ball(image, 60, 10, 11, 4.5, ["C", "w"], cut=(0.2,))
    ball(image, 68, 12, 9, 3.5, ["C", "w"], cut=(0.2,))
    ball(image, 17, 6, 8, 2.8, ["C", "w"], cut=(0.2,))
    # The sea with nobody on it, and the shore.
    rect(image, 0, 21, W, 6, "L")
    rect(image, 0, 21, W, 1, "K")
    for i in range(9):
        rect(image, int(noise(i, 41) * W), 23 + i % 3, 5, 1, "M")
    rect(image, 0, 26, W, 1, "1")
    rect(image, 0, 27, W, 10, "S")
    streaks(image, 0, 31, W, 6, "Z", 2)
    # Wire on its crossed stakes.
    for x in range(1, W - 1):
        sag = (x - 8) % 24
        dot(image, x, 24 + (sag > 4) + (sag > 8) - (sag > 16) - (sag > 20), "q")
        if x % 6 == 0:
            dot(image, x, 23 + (sag > 4) + (sag > 8) - (sag > 16) - (sag > 20), "d")
    for x in (4, 28, 52, 76, 100):
        line(image, x, 32, x + 7, 20, "b")
        line(image, x + 7, 32, x, 20, "p")
        line(image, x + 1, 32, x + 8, 20, "B")
    # Sandbags.
    rect(image, 0, 32, W, 11, "p")
    for row, (y, shift) in enumerate(((31, 0), (36, -6))):
        for x in range(shift, W, 13):
            rect(image, x + 1, y, 12, 7, "p")
            rect(image, x, y + 1, 14, 5, "p")
            rect(image, x + 1, y + 1, 12, 5, "O" if (x // 13 + row) % 3 else "h")
            rect(image, x + 2, y + 1, 10, 1, "E")
            rect(image, x + 2, y + 5, 10, 1, "V")
            dot(image, x + 11, y + 3, "V")
            dot(image, x + 12, y + 3, "V")
    # The dug earth, its boards and the bottom.
    rect(image, 0, 43, W, H - 43, "B")
    rect(image, 0, 43, W, 1, "p")
    rect(image, 0, 44, W, 2, "b")
    for i in range(46):
        x, y = int(noise(i, 51) * W), 46 + int(noise(i, 52) * 17)
        rect(image, x, y, 2 + i % 3, 1, "b" if i % 3 else "6")
    for x in (3, 25, 47):
        box(image, x, 53, 21, 6, "t", "T", "6")
        dot(image, x + 2, 55, "p")
        dot(image, x + 18, 55, "p")
    # The spade, the tin cup and three years of days counted on a board.
    line(image, 62, 50, 67, 29, "p")
    line(image, 63, 50, 68, 29, "t")
    line(image, 64, 50, 69, 29, "p")
    rect(image, 66, 27, 6, 3, "p")
    rect(image, 67, 28, 4, 1, "B")
    polygon(image, [(57, 47), (67, 49), (64, 58), (58, 57)], "p")
    polygon(image, [(59, 49), (66, 50), (63, 56), (59, 55)], "s")
    line(image, 60, 50, 60, 54, "w")
    box(image, 7, 41, 34, 11, "t", "T", "6")
    for i in range(6):
        x = 10 + i * 5
        for n in range(3):
            rect(image, x + n, 44, 1, 5, "p") if n != 1 else None
        if i < 5:
            line(image, x - 1, 48, x + 3, 44, "r")
    # His helmet on a bag.
    ellipse(image, 101, 35, 8.5, 8, "p")
    ball(image, 101, 35, 7, 6.8, ["V", "v", "O", "g"], cut=(0.15, 0.7, 0.93))
    rect(image, 90, 39, 22, 4, "p")
    rect(image, 91, 39, 20, 3, "h")
    rect(image, 92, 39, 18, 1, "E")
    rect(image, 91, 35, 20, 4, "p")
    rect(image, 92, 36, 18, 1, "O")
    rect(image, 92, 37, 18, 1, "V")
    return frame(image)


# --- El Recomendado: a meeting hall, twenty years in. ---

def el_recomendado():
    image = canvas(W, H, "4")
    streaks(image, 0, 18, W, 10, "5", 1)
    # Red curtains at the back, and a banner nobody has read.
    for x in range(1, W - 1):
        fold = (x // 2) % 4
        rect(image, x, 1, 1, 40, ("r", "R", "r", "p")[fold] if x % 2 or fold != 3 else "r")
    rect(image, 1, 1, W - 2, 3, "p")
    for x in range(1, W - 1):
        if x % 8 in (0, 1, 2, 3, 4, 5):
            dot(image, x, 4, "y")
        if x % 8 in (1, 2, 3, 4):
            dot(image, x, 5, "o")
    rect(image, 10, 8, 66, 11, "p")
    rect(image, 11, 9, 64, 9, "1")
    rect(image, 11, 17, 64, 1, "E")
    x = 15
    for wide in (7, 3, 11, 5, 9, 2, 10):
        rect(image, x, 12, wide, 3, "r")
        for i in range(1, wide, 2):
            dot(image, x + i, 13, "1" if i % 4 == 1 else "r")
        x += wide + 2
    rect(image, 0, 40, W, 2, "b")
    # The boards of the stage.
    for y in range(42, H):
        rect(image, 0, y, W, 1, "6" if (y - 42) % 5 else "3")
    for i, y in enumerate(range(42, H, 5)):
        for x in range((i * 17) % 23, W, 23):
            rect(image, x, y, 1, 5, "3")
    # The long table with its cloth, three glasses and the minutes.
    shade_under(image, 5, 59, 56, "3")
    rect(image, 4, 36, 58, 24, "p")
    rect(image, 5, 37, 56, 6, "w")
    rect(image, 5, 42, 56, 1, "C")
    rect(image, 5, 43, 56, 16, "e")
    for x in range(8, 60, 7):
        rect(image, x, 44, 1, 15, "v")
        rect(image, x + 2, 44, 1, 15, "G")
    rect(image, 5, 43, 56, 1, "v")
    for x in (12, 30, 48):
        stamp(image, ["kkkk", "kCzk", "kczk", "kkkk"], x, 35)
    for i in range(6):
        rect(image, 19 - i % 2, 39 - i, 8, 1, "1" if i % 2 else "E")
    rect(image, 18, 33, 9, 1, "p")
    stamp(image, ["..kk...", ".kzzk..", "kCzzkk.", "kCcck.k", "kCcckk.", "kCcck..", ".kkkk.."], 37, 33)
    stamp(image, ["...pp", "..p..", "..p..", ".ppp."], 54, 35)
    dot(image, 58, 35, "a")
    # A plant that has heard it all.
    box(image, 97, 49, 11, 10, "3", "2", "b")
    for a, key in (((94, 38), "v"), ((98, 33), "G"), ((103, 31), "e"), ((108, 36), "v"), ((109, 42), "G"), ((94, 44), "e")):
        line(image, 102, 49, *a, "v")
        ellipse(image, a[0], a[1], 3.2, 2.6, "p")
        ellipse(image, a[0], a[1], 2.3, 1.7, key)
    return frame(image)


# --- What each line of the window is about, beside it. ---

MARKS = {
    # What they are good at.
    "skill": (
        ".....p.....", "....pyp....", "....pyp....", ".pppywyppp.", "pyyywwyyyyp", ".pyyyyyyyp.", "..pyyyyyp..",
        "..pyyyyyp..", ".pyyopoyyp.", ".pyop.poyp.", ".ppp...ppp.",
    ),
    # What only they know how to make.
    "knows": (
        "..ppppp....", ".psCsssp...", "pssssdddpp.", ".pdddppd.p.", "..pppTp.p..", "...ptBp....", "...ptBp....",
        "...ptBp....", "...ptBp....", "...ptBp....", "...pppp....",
    ),
    # What they carry from home: the jaba.
    "kit": (
        "...pppp....", "..p....p...", "..p....p...", ".pppppppp..", ".pCwCCCsp..", ".pwRRRRsp..", ".pCCCCCsp..",
        ".pCRRRRsp..", ".pCCCCCsp..", ".pCCCCssp..", ".pppppppp..",
    ),
    # Their mania: the little cloud over them.
    "mania": (
        "...pppp....", "..paaaap...", ".paasaaap..", "paasaaaaap.", "paaaaaaaaap", "pdaaaaaaadp", ".pppppppppp",
        "....pyp....", "...pyyp....", "....pyp....", "....pp.....",
    ),
    # A run of theirs that landed: a flag of no country.
    "landed": (
        ".pp........", ".pTppppp...", ".pTRRRRRpp.", ".pTRRRRRRRp", ".pTrRRRRpp.", ".pTrrrpp...", ".pTppp.....",
        ".pTp.......", ".pTp.......", ".pBp.......", ".ppp.......",
    ),
}

# El Recomendado has no tool: the office's rubber stamp is his icon in the list.
SELLO = (
    "................", "......kkkk......", ".....krRRrk.....", ".....krRRrk.....", ".....krrrrk.....", "......krrk......",
    "......kBtk......", "......kBtk......", ".....kBttBk.....", "...kkkkkkkkkk...", "..kBttttttttbk..", "..kBBBBBBBBBbk..",
    "..kkkkkkkkkkkk..", "...kddddddddk...", "...RR.RRRR.RR...", "................",
)

# Which way a row of "Tu pinta" steps; the game tints it as its words and turns it round for the left one.
STEP = ("1....", "111..", "1111.", "11111", "1111.", "111..", "1....")

# The wardrobe's mirror of "Tu pinta", shown three times its size, as the figure in it is.
MIRROR = (36, 40)
MIRROR_FEET = (18, 35)


def mirror():
    w, h = MIRROR
    image = canvas(w, h, "p")
    rect(image, 1, 1, w - 2, h - 2, "B")
    rect(image, 1, 1, w - 2, 1, "T")
    rect(image, 1, 1, 1, h - 2, "t")
    rect(image, w - 2, 2, 1, h - 3, "b")
    rect(image, 1, h - 2, w - 2, 1, "b")
    rect(image, 3, 3, w - 6, h - 6, "p")
    # The room it shows: the wall, its band and the floor.
    rect(image, 4, 4, w - 8, h - 8, "9")
    rect(image, 4, 4, w - 8, 13, "M")
    rect(image, 4, 17, w - 8, 1, "z")
    rect(image, 4, 28, w - 8, 1, "7")
    rect(image, 4, 29, w - 8, h - 33, "8")
    ellipse(image, MIRROR_FEET[0], MIRROR_FEET[1] - 1, 9, 2, "7")
    # The light on the glass.
    for x, long in ((7, 9), (9, 6), (27, 5)):
        for i in range(long):
            dot(image, x + long - 1 - i, 6 + i if x < 20 else 21 + i, "x" if x < 20 else "z")
    for x, y in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1)):
        image.set(x, y, (0, 0, 0, 0))
    return image


def rows_of(rows):
    image = canvas(len(rows[0]), len(rows))
    stamp(image, rows, 0, 0)
    return image


PICTURES = {
    "pescador": pescador, "maestro": maestro, "mecanico": mecanico, "medico": medico, "musico": musico,
    "ex_militar": ex_militar, "el_recomendado": el_recomendado,
}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, paint_it in PICTURES.items():
        png.write_png(out / f"oficio_{name}.png", paint_it())
    for name, rows in MARKS.items():
        png.write_png(out / f"mark_{name}.png", rows_of(rows))
    png.write_png(out / "oficio_sello.png", rows_of(SELLO))
    png.write_png(out / "step_arrow.png", rows_of(STEP))
    png.write_png(out / "pinta_mirror.png", mirror())
    print(f"oficios.py: wrote {len(PICTURES) + len(MARKS) + 3} pictures in {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
