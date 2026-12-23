#!/usr/bin/env python3
"""Paints what the Recuerdos page keeps (la-vitrina), into `game/assets/art/ui/`:

- `vitrina_cays.png`: every cay of the journey as a picture of 22x16, in CAYS' order; the second row is the same
  ones not seen yet, a dark shape against the night.
- `vitrina_ways.png`: every way off a cay, in WAYS' order; the second row not used yet.
- `vitrina_endings.png`: every ending as its little stamp, in ENDINGS' order, and at the end the empty place of one
  not read yet.
- `vitrina_boosts.png`: the two boosts that are no item to carry, 16x16 each.
- `vitrina_case.png`: the case the keepsake looked at stands in, 48x46, stretched between its posts.

`game/resources/vitrina_art.tres` says which is whose. Own work, in the master palette, light from the top left.

Usage: python3 -I tools/art/vitrina.py [--out FOLDER]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import png  # noqa: E402
from paint import KEYS, canvas, dot, ellipse, key_at, line, noise, polygon, rect, stamp  # noqa: E402,F401

OUT = pathlib.Path(__file__).resolve().parents[2] / "game/assets/art/ui"

CELL = (22, 16)
HORIZON = 10
# A row a key, from the top of the sky to the nearest water.
SKIES = {
    "day": "ccczzzzCCC" + "KLLMNX",
    "dusk": "iPPRRooTT4" + "7uJKLL",
    "storm": "DDdddaaass" + "7u8899",
    "night": "nnnnniiiii" + "nn77uu",
    "dawn": "McczzCC1WW" + "JKLLMM",
    # The blue hole's shallows start nearer the sky.
    "lagoon": "cczzCC" + "MYYYYxxYYx",
}
# One not seen yet: the shape is the darkest, over a sky and a sea with nothing in them.
UNSEEN_SKY, UNSEEN_SEA, UNSEEN = "i", "7", "n"


def background(image, mood, x0=0):
    for y, key in enumerate(SKIES[mood]):
        rect(image, x0, y, CELL[0], 1, key)
    # The water's light, in short dashes.
    glint = {"day": "Yx", "dusk": "oT", "storm": "9s", "night": "7u", "dawn": "MC", "lagoon": "YY"}[mood]
    for y in range(HORIZON + 1, CELL[1]):
        for x in range(0, CELL[0], 3):
            if noise(x, y, 77) > 0.78:
                rect(image, x0 + x, y, 2, 1, glint[y % 2])


CROWN = (
    "..GG.GG..",
    ".GgGGgGG.",
    "GGeeBGeGG",
    "Ge.GBe.eG",
    "e...B...e",
)
BENT_CROWN = (
    ".eGG.....",
    "GGgGGGGGg",
    "..BeGGgGG",
    ".BB..eeGe",
    ".B.......",
)
SMALL_CROWN = (
    ".GGgG.",
    "GgeBGG",
    "e.B..e",
)


def palm(image, x, foot, tall=8, crown=CROWN):
    """A palm with the foot of its trunk at x, foot."""
    top = foot - tall
    wide = len(crown[0])
    for y in range(top + 2, foot + 1):
        dot(image, x, y, "B" if (y - top) % 3 else "b")
    stamp(image, crown, x - wide // 2, top)


def sand(image, left, right, top=11, foam=True):
    """A bank of sand, its light from the left, and the foam at its foot."""
    for y in range(top, 14):
        grow = (y - top) * 2
        a, b = max(left - grow, 0), min(right + grow, CELL[0] - 1)
        for x in range(a, b + 1):
            dot(image, x, y, "W" if y == top or x < a + 2 else "Z" if noise(x // 2, y, 5) > 0.72 or x > b - 2 else "S")
    if foam:
        a, b = max(left - 6, 0), min(right + 6, CELL[0] - 1)
        for x in range(a, b + 1):
            if noise(x // 2, 9) > 0.3:
                dot(image, x, 14, "w" if noise(x // 2, 8) > 0.5 else "x")


def green(image, left, right, top):
    """Low bushes along the sand's top."""
    for x in range(left, right + 1):
        tall = 1 + int(noise(x // 2, 21) * 2.4)
        for y in range(top - tall, top + 1):
            dot(image, x, y, "G" if y == top - tall else "e" if noise(x, y, 3) > 0.35 else "v")


def house(image, x, y, wall, shade, roof="r"):
    """A small house of 6x6 with its foot at y."""
    stamp(image, (
        "..RR..".replace("R", roof), ".RRRR.".replace("R", roof), "RRRRRR".replace("R", roof),
        ".wwws.".replace("w", wall).replace("s", shade), ".nwbs.".replace("w", wall).replace("s", shade),
        ".wwbs.".replace("w", wall).replace("s", shade)), x, y - 5)


def rock(image, points):
    polygon(image, points, "F")
    for y in range(CELL[1]):
        for x in range(CELL[0]):
            if key_at(image, x, y) != "F":
                continue
            up, left, right = key_at(image, x, y - 1), key_at(image, x - 1, y), key_at(image, x + 1, y)
            if up not in "FEad":
                dot(image, x, y, "E")
            elif right not in "FEad":
                dot(image, x, y, "d")
            elif noise(x // 2, y // 2, 31) > 0.7 and left in "FE":
                dot(image, x, y, "a")


def skyline(image):
    """Miami, very far."""
    for x, tall in ((1, 2), (2, 4), (4, 3), (5, 5), (7, 2), (8, 4), (10, 3), (12, 6), (13, 2), (15, 4), (17, 3), (18, 5), (20, 2)):
        rect(image, x, HORIZON - tall, 1, tall, "9")


def cay_sandbar(image):
    sand(image, 4, 18)
    palm(image, 15, 11, 8)
    stamp(image, ("..tt...", ".tTtBb.", "tTtBtBb", ".bn.nb.", ".bn.nb."), 4, 7)


def cay_twins(image):
    sand(image, 1, 5, 12)
    sand(image, 15, 20, 12)
    rect(image, 10, 12, 2, 3, "N")
    palm(image, 17, 12, 6, SMALL_CROWN)
    palm(image, 3, 12, 7, SMALL_CROWN)
    stamp(image, ("BbB",), 6, 13)


def cay_coast(image):
    sand(image, 3, 18)
    green(image, 2, 19, 11)
    palm(image, 6, 11, 9)
    palm(image, 15, 11, 8)
    palm(image, 11, 11, 6, SMALL_CROWN)


def cay_village(image):
    sand(image, 2, 19)
    house(image, 1, 11, "C", "s", "r")
    house(image, 7, 11, "4", "t", "o")
    house(image, 15, 11, "g", "e", "B")
    palm(image, 14, 11, 9, SMALL_CROWN)
    rect(image, 8, 12, 7, 1, "B")
    for x in (9, 11, 13):
        rect(image, x, 13, 1, 2, "b")


def cay_reef(image):
    sand(image, 11, 17)
    palm(image, 14, 11, 8)
    for x, y, key in ((1, 12, "m"), (3, 13, "o"), (5, 12, "P"), (7, 14, "m"), (2, 15, "o"), (9, 15, "P")):
        rect(image, x, y, 2, 1, key)
        dot(image, x, y - 1, key)
    for x in (0, 1, 2, 4, 5, 7, 8):
        dot(image, x, 10, "w")


def cay_blue_hole(image):
    ellipse(image, 12, 11.5, 8.6, 3.6, "X")
    ellipse(image, 12, 11.5, 8, 3.1, "K")
    ellipse(image, 12.4, 11.9, 6.6, 2.3, "J")
    ellipse(image, 12.6, 12.2, 4.6, 1.4, "n")
    stamp(image, SMALL_CROWN, 1, 1)
    rect(image, 3, 4, 1, 2, "B")
    rect(image, 1, 5, 6, 1, "W")
    rect(image, 0, 6, 8, 1, "S")


def cay_mangrove(image):
    for x in range(1, 21):
        tall = 4 + int(noise(x // 3, 14) * 4)
        for y in range(10 - tall, 10):
            up = y == 10 - tall
            dot(image, x, y, "g" if up and noise(x, 2) > 0.5 else "G" if up or noise(x // 2, y // 2, 6) > 0.62 else "e" if y < 8 else "v")
    for x in (2, 5, 8, 11, 14, 17, 19):
        line(image, x, 9, x - 1, 13, "b")
        line(image, x, 9, x + 1, 13, "B")
    for x in range(0, 22, 4):
        rect(image, x, 14, 2, 1, "x")


def cay_river(image):
    cay_mangrove(image)
    for y in range(3, 16):
        half = 1 + max(y - 6, 0) // 2
        for x in range(11 - half, 11 + half + 1):
            if y < HORIZON - 2:
                dot(image, x, y, SKIES["day"][y])
            else:
                dot(image, x, y, "O" if noise(x // 2, y, 4) > 0.35 else "h")
    # What waits in it.
    stamp(image, ("..d", ".dd", "ddd"), 10, 11)
    rect(image, 9, 14, 5, 1, "x")


def cay_rock(image):
    rock(image, [(1, 14), (2, 9), (5, 5), (8, 4), (10, 7), (12, 3), (16, 2), (19, 5), (21, 14)])
    for x, y, long in ((5, 4, 4), (12, 2, 5), (16, 1, 2)):
        rect(image, x, y, long, 1, "G")
        rect(image, x, y + 1, long, 1, "e")
    for x in range(0, 22, 3):
        rect(image, x, 14, 2, 1, "w" if x % 2 else "x")


def cay_quarry(image):
    rock(image, [(0, 14), (0, 3), (5, 2), (9, 2), (9, 5), (13, 5), (13, 8), (17, 8), (17, 11), (22, 11), (22, 14)])
    for x, y, tall in ((9, 2, 3), (13, 5, 3), (17, 8, 3)):
        rect(image, x - 1, y, 1, tall, "d")
        rect(image, x, y + tall, 3, 1, "4")
    for y in (5, 8, 11):
        for x in range(1, 8, 4):
            rect(image, x + y % 2, y, 2, 1, "D")
    # The derrick and the block it lifted.
    line(image, 14, 7, 14, 1, "b")
    line(image, 14, 1, 19, 1, "B")
    line(image, 14, 4, 17, 1, "b")
    rect(image, 19, 2, 1, 3, "D")
    rect(image, 18, 5, 3, 2, "4")
    rect(image, 18, 6, 3, 1, "Z")
    rect(image, 0, 14, 22, 1, "x")


LIGHTHOUSE = (
    "..dd..",
    ".dyyd.",
    ".dyyd.",
    "dddddd",
    ".wwEs.",
    ".rrrd.",
    ".wwEs.",
    ".wwEs.",
    ".rrrd.",
    ".wwEs.",
    "wwwEss",
)


def cay_lighthouse(image):
    for y in range(1, 4):
        rect(image, 14, y, 8, 1, "y" if y == 2 else "W")
    rect(image, 14, 0, 8, 1, "4")
    rock(image, [(3, 14), (5, 11), (17, 11), (20, 14)])
    stamp(image, LIGHTHOUSE, 8, 0)
    house(image, 1, 11, "w", "s", "r")
    for x in range(1, 21, 4):
        rect(image, x, 14, 3, 1, "4")


def cay_dark_lighthouse(image):
    for x, y in ((2, 2), (6, 5), (18, 6), (4, 7)):
        dot(image, x, y, "C")
    stamp(image, (".CC.", "CC..", "CC..", "CCCC", ".CC."), 17, 1)
    rock(image, [(3, 14), (5, 11), (17, 11), (20, 14)])
    dark = {"w": "s", "E": "a", "s": "d", "r": "p", "d": "k", "y": "n"}
    stamp(image, ["".join(dark.get(key, key) for key in row) for row in LIGHTHOUSE], 8, 0)
    rect(image, 1, 14, 20, 1, "u")


def rain(image):
    for x, y in ((1, 1), (5, 4), (9, 0), (14, 3), (18, 1), (20, 6), (3, 8), (12, 6)):
        line(image, x, y, x - 1, y + 2, "C")


def cay_storm(image):
    rain(image)
    sand(image, 3, 18)
    house(image, 3, 11, "z", "9", "B")
    rect(image, 5, 9, 1, 1, "y")
    palm(image, 15, 11, 9, BENT_CROWN)


def cay_hotel(image):
    rain(image)
    sand(image, 3, 18)
    for floor in range(3):
        y = 2 + floor * 3
        rect(image, 5, y, 13 if floor else 9, 1, "E")
        for x in range(5, 18 if floor else 14, 4):
            rect(image, x, y + 1, 1, 2, "a")
            rect(image, x + 1, y + 1, 3 if x < 17 else 0, 2, "n")
    for x in (6, 9, 15, 17):
        rect(image, x, 0 if x < 14 else 3, 1, 2, "B")
    rect(image, 9, 9, 3, 2, "c")


def cay_wreck(image):
    # The freighter on its side, its bow out of the water.
    polygon(image, [(2, 13), (1, 5), (4, 5), (18, 9), (21, 8), (19, 13)], "B")
    for y in range(4, 14):
        for x in range(22):
            if key_at(image, x, y) == "B":
                dot(image, x, y, "o" if key_at(image, x, y - 1) not in "Bobr" else "r" if y > 10 else "b" if noise(x // 2, y, 8) > 0.66 else "B")
    stamp(image, ("EEEs", "wnws", "wwws", "EEEs"), 11, 3)
    rect(image, 7, 2, 1, 5, "D")
    line(image, 7, 2, 11, 4, "D")
    rect(image, 0, 14, 22, 1, "x")
    for x, key in ((0, "m"), (5, "o"), (16, "P"), (19, "m")):
        rect(image, x, 15, 2, 1, key)


YACHT = (
    "....s....",
    "....s....",
    "....sw...",
    "....sww..",
    "....swww.",
    "ww..s...w",
    "Cwwwwwww.",
    ".uuuuuu..",
)


def cay_yachts(image):
    stamp(image, YACHT, 12, 5)
    line(image, 4, 1, 7, 9, "s")
    line(image, 4, 2, 10, 8, "a")
    stamp(image, ("....www", ".wwwwCC", "wwCnCs.", "rrrrr.."), 2, 8)
    stamp(image, ("s....", "sR...", "ssww.", ".bbb."), 8, 11)
    for x in (0, 9, 14, 19):
        rect(image, x, 14, 3, 1, "x")


def cay_last_bank(image):
    skyline(image)
    sand(image, 4, 17, 12)
    rect(image, 14, 4, 2, 9, "B")
    rect(image, 14, 4, 1, 9, "t")
    stamp(image, ("44444", "4p4p4", "ttttt"), 12, 5)
    stamp(image, ("t.t", "BBb"), 6, 11)


def cay_buoy(image):
    skyline(image)
    stamp(image, (
        "....yy....", "....oo....", "...pppp...", "...R..r...", "...RRRr...", "..R.Rr.r..", "..RRRrrr..", ".R...R..r.", "RRRRRRRrrr", "11111EEEEr", ".RRRRRrrr.",
    ), 6, 2)
    rect(image, 4, 13, 14, 1, "x")
    rect(image, 7, 14, 8, 1, "w")


# --- The ways off. ---

RAFT = (
    "..tTTTTTTTTTTt..",
    ".BBbBBBbBBBbBBb.",
    "..sd..sd...sd...",
)


def way_raft(image):
    rect(image, 9, 1, 1, 10, "b")
    for y in range(2, 9):
        rect(image, 10, y, y - 1, 1, "1" if y < 8 else "E")
    stamp(image, RAFT, 3, 11)


def way_swim(image):
    stamp(image, (
        ".ddd..ddd.", "dssd..dssd", "dssdnndssd", "ddddnndddd", ".dDDddDDd.", ".DccD.DccD", ".DccD.DccD", "..DD...DD.",
    ), 1, 1)
    stamp(image, (".bbb", ".b22", "..22", "UU..", "UUU2"), 13, 9)
    line(image, 17, 9, 20, 11, "2")
    for x in (10, 12, 18):
        rect(image, x, 14, 3, 1, "x")


def way_fishing_boat(image):
    rect(image, 13, 1, 1, 9, "b")
    line(image, 13, 1, 19, 6, "B")
    for x in range(15, 20):
        rect(image, x, x - 11, 1, 3, "s" if x % 2 else "a")
    stamp(image, ("rrrrr", "wnwns", "wwwws", "wwwws"), 6, 6)
    stamp(image, ("w................", "wwwwwwwwwwwwwwwww", ".JJJJJJJJJJJJJJJ.", "..777777777777.."), 2, 9)
    rect(image, 1, 13, 19, 1, "x")


def way_esperanza(image):
    rect(image, 8, 2, 1, 9, "b")
    stamp(image, ("44b...", "444b..", "ttttb."), 9, 4)
    stamp(image, ("U................U", "UllllllllllllllllU", ".Uwwlwwlwwlwwlww.", "..UUUUUUUUUUUUUU."), 2, 9)
    stamp(image, ("tBt", "BtB"), 14, 7)
    rect(image, 1, 13, 20, 1, "x")


def way_car(image):
    stamp(image, (
        "......cccccccc....", ".....c11c.111cc...", "....c111c.1111cc..", "..zcccccccccccccz.", ".cXXcccccccccXcccy", ".sXXXXXXXXXXXXXXss",
        "..NnnNNNNNNNNnnN..", ".uUUUdduUUUUdduUU.", ".7uuuuu777uuuuu77.",
    ), 2, 5)
    rect(image, 1, 14, 20, 1, "x")


def way_dolphins(image):
    stamp(image, (
        "....a.......", "..sssaa.....", ".sCssssaa...", "sskssCCsaa..", "ssCCC..Csaa.", "s........aa.", "..........aa", "..........a.",
    ), 1, 2)
    stamp(image, (".....a....", "...sssaa..", "..sCsssaa.", ".sskCC.saa", "sCC.....aa"), 11, 8)
    for x, y in ((1, 9), (10, 12), (12, 14), (18, 13), (3, 11)):
        rect(image, x, y, 2, 1, "w")


def way_turtle(image):
    stamp(image, (
        "......GGGGG.......", "....GGeGGeGGG.....", "...GeGGeeGGeGG.gg.", "..GGeGGGGGGeGGvgkg", "..veeveeeveeevvgGg", "...vvvvvvvvvvv.gg.",
        "..GGg.....GGg.....", ".Gg........Gg.....",
    ), 2, 6)
    for x in (0, 7, 15):
        rect(image, x, 14, 4, 1, "x")


def way_tarp(image):
    rect(image, 7, 1, 1, 10, "b")
    for y, wide in ((2, 5), (3, 8), (4, 10), (5, 11), (6, 11), (7, 10), (8, 7)):
        rect(image, 8, y, wide, 1, "l" if y < 4 else "U")
        dot(image, 8 + wide - 1, y, "i")
    rect(image, 11, 5, 3, 2, "l")
    stamp(image, RAFT, 3, 11)
    for y in (3, 6, 9):
        rect(image, 0, y, 4, 1, "w")


def way_launch(image):
    sand(image, 6, 15, 12)
    stamp(image, (
        ".......cc........", "......c..wwww....", "wwwwwwwwwwwwwwwww", "wwRRRRRRRRRRRRRw.", ".wwwtBtwwwwwwww..", "..ssBtBsssssss...", "....bb....bb.....",
    ), 2, 5)
    stamp(image, ("DD", "Dd", ".d"), 19, 6)


def way_current(image):
    for y, left, long in ((10, 0, 12), (12, 5, 16), (14, 0, 18), (11, 14, 7), (13, 1, 5), (15, 8, 13)):
        rect(image, left, y, long, 1, "x" if y % 2 else "Y")
    for y in (4, 12):
        stamp(image, ("w..", "ww.", "www", "ww.", "w.."), 17, y - 1)
        rect(image, 12, y + 1, 5, 1, "w")
    ellipse(image, 7, 10.5, 5.5, 3, "n")
    ellipse(image, 7, 10, 4.4, 2, "d")
    ellipse(image, 7, 10.2, 2.6, 1.1, "K")
    stamp(image, (".bbb.", ".b22.", "..22.", "2RRR2", ".RRR."), 4, 5)


def way_board(image):
    line(image, 9, 0, 8, 12, "b")
    for y in range(1, 10):
        wide = min(1 + y, 9)
        rect(image, 10, y, wide, 1, "R" if y in (3, 4, 7) else "1")
        dot(image, 10 + wide, y, "r")
    stamp(image, (".bb", ".22", "UU2", "UU2", "2.2"), 5, 7)
    stamp(image, ("11111111111111111", ".EEEEEEEEEEEEEE.."), 2, 12)
    rect(image, 1, 14, 18, 1, "x")


def way_skiff(image):
    for x in range(22):
        tall = 3 + int(noise(x // 3, 41) * 3)
        rect(image, x, 9 - tall, 1, tall + 1, "e")
        dot(image, x, 9 - tall, "G")
        if x % 3 == 0:
            line(image, x, 9, x + 1, 11, "b")
    line(image, 14, 2, 17, 13, "t")
    stamp(image, ("tt..............tt", "BttttttttttttttttB", ".bBBBBBBBBBBBBBBb.", "..bbbbbbbbbbbbbb.."), 2, 10)


def way_rowboat(image):
    stamp(image, ("w................w", "wwwwwwwwwwwwwwwwww", ".eeeeeeeeeeeeeeee.", "..vvvvvvvvvvvvvv.."), 2, 9)
    line(image, 9, 8, 1, 14, "t")
    line(image, 13, 8, 20, 14, "t")
    rect(image, 0, 14, 3, 1, "T")
    rect(image, 19, 14, 3, 1, "T")
    stamp(image, (".44.", ".22.", "RRRR", "RRRR"), 9, 5)


def way_family_boat(image):
    stamp(image, ("yyyyyyyyyy", "R........R", "b.22..22.b", "b.UU..mm.b", "b.UU..mm.b"), 6, 4)
    stamp(image, ("y................y", "yyyyyyyyyyyyyyyyyy", ".rrrrrrrrrrrrrrrr.", "..pppppppppppppp.."), 2, 9)
    rect(image, 1, 13, 20, 1, "x")


def way_dinghy(image):
    stamp(image, ("DDD", "dnD", ".d.", ".d.", ".d."), 1, 8)
    stamp(image, (
        "............aaa.", "..........aassa.", "aaaaaaaaaassssa.", "sssssssssssssaa.", "dddddrrdddddd...", ".DDDDDDDDDDD....",
    ), 4, 7)
    stamp(image, ("wwnn", ".22.", "nnnn"), 8, 6)
    rect(image, 1, 14, 19, 1, "x")


# --- The endings' stamps: a perforated edge, and what is on each. ---

def person(image, x, foot, hair, shirt, legs="7", tall=6, arms=""):
    """Someone small from behind or before: 3 px wide, their feet at `foot`."""
    top = foot - tall + 1
    rect(image, x, top, 3, 1, hair)
    rect(image, x, top + 1, 3, 1, "2")
    rect(image, x, top + 2, 3, tall - 4, shirt)
    dot(image, x, foot - 1, legs)
    dot(image, x + 2, foot - 1, legs)
    dot(image, x, foot, legs)
    dot(image, x + 2, foot, legs)
    if "l" in arms:
        dot(image, x - 1, top + 1, "2")
        dot(image, x - 1, top + 2, shirt)
    if "r" in arms:
        dot(image, x + 3, top + 1, "2")
        dot(image, x + 3, top + 2, shirt)


def shore(image, mood):
    background(image, mood)
    rect(image, 0, 10, 22, 6, "S")
    rect(image, 0, 9, 22, 1, "x")
    for x in range(0, 22, 3):
        dot(image, x + 1, 12 + x % 4, "Z")
        dot(image, x, 10, "W")


def end_everyone(image):
    shore(image, "dawn")
    ellipse(image, 11, 9, 4, 4, "y")
    ellipse(image, 11, 9, 2.6, 2.6, "w")
    rect(image, 5, 9, 12, 1, "x")
    rect(image, 0, 10, 22, 1, "W")
    for x, hair, shirt, arms in ((2, "n", "r", "l"), (7, "b", "U", ""), (12, "p", "o", ""), (17, "n", "e", "r")):
        person(image, x, 14, hair, shirt, "7", 6, arms)


def end_some(image):
    shore(image, "dusk")
    person(image, 4, 14, "n", "r")
    person(image, 9, 14, "b", "U")
    # Whoever is missing left their steps.
    for x, y in ((15, 14), (17, 13), (16, 12), (18, 11)):
        dot(image, x, y, "6")


def end_alone(image):
    shore(image, "dusk")
    stamp(image, ("dddddd", "dCCCCd", "dCnnCd", "dCnsCd", "dCCsCd", "dCCCCd", "dddddd", "..dd..", "..dd..", "..dd.."), 13, 4)
    person(image, 5, 14, "n", "r")
    rect(image, 4, 15, 6, 1, "6")


def end_returned(image):
    background(image, "storm")
    stamp(image, (
        ".......s.........", "......ws..wwww...", "......wwwwnwnw...", "..wwwwwwwwwwwwww.", "wwwwwwwRRwwwwwwww", ".wwwwwwRRwwwwwwU.", "..ssssssRRsssss..",
    ), 3, 5)
    rect(image, 1, 12, 20, 1, "C")
    rect(image, 0, 14, 9, 1, "s")
    rect(image, 12, 13, 8, 1, "s")
    dot(image, 6, 7, "2")
    dot(image, 6, 6, "n")


def end_the_boy(image):
    shore(image, "dawn")
    person(image, 6, 14, "n", "r", "7", 7, "r")
    person(image, 11, 14, "b", "y", "B", 5, "l")
    palm(image, 18, 13, 9, SMALL_CROWN)


def end_stayed(image):
    background(image, "dusk")
    rect(image, 0, 10, 22, 6, "e")
    rect(image, 0, 10, 22, 1, "G")
    stamp(image, ("...BBBBB...", "..BBBBBBB..", ".BBBBBBBBB.", "BbbbbbbbbbB", ".444444444.", ".4yy4bb4yy.", ".4yy4bb4yy.", ".4444bb444.", ".tttt11ttt."), 1, 4)
    stamp(image, ("b..", "b..", "bbb", "b.b", "b.b"), 15, 9)


CAYS = {
    "sandbar": ("day", cay_sandbar), "sandbar.gemelos": ("day", cay_twins),
    "coast_cay": ("day", cay_coast), "coast_cay.caserio": ("day", cay_village),
    "reef_traps": ("day", cay_reef), "reef_traps.hoyo": ("lagoon", cay_blue_hole),
    "mangrove_maze": ("day", cay_mangrove), "mangrove_maze.rio": ("day", cay_river),
    "rock_colony": ("day", cay_rock), "rock_colony.cantera": ("day", cay_quarry),
    "lighthouse_caridad": ("dusk", cay_lighthouse), "lighthouse_caridad.apagado": ("night", cay_dark_lighthouse),
    "storm_family": ("storm", cay_storm), "storm_family.hotel": ("storm", cay_hotel),
    "wreck_freighter": ("day", cay_wreck), "wreck_freighter.yates": ("day", cay_yachts),
    "final_sandbar": ("dawn", cay_last_bank), "final_sandbar.boya": ("dawn", cay_buoy),
}
WAYS = {
    "route_raft": ("day", way_raft), "route_binoculars_swim": ("day", way_swim), "route_fishing_boat": ("day", way_fishing_boat),
    "route_esperanza_ii": ("dawn", way_esperanza), "route_almendron": ("day", way_car), "route_dolphins": ("dawn", way_dolphins),
    "route_turtle": ("day", way_turtle), "route_tarp_sail": ("dawn", way_tarp), "route_wreck_repair": ("day", way_launch),
    "route_gulf_stream": ("day", way_current), "route_tabla": ("day", way_board), "route_esquife": ("day", way_skiff),
    "route_bote_remos": ("day", way_rowboat), "route_bote_familia": ("storm", way_family_boat), "route_chalupa": ("dawn", way_dinghy),
}
ENDINGS = {
    "ending_todos": end_everyone, "ending_los_que_llegamos": end_some, "ending_solo": end_alone, "ending_devuelto": end_returned,
    "ending_el_nino": end_the_boy, "ending_se_quedaron": end_stayed,
}

BOOSTS = {
    # A heart that was mended and goes on.
    "aguante": (
        "................", "...nnn..nnn.....", "..nRRRnnRRRn....", ".nRmmRRRRRRRn...", ".nRmRRRRRRRrn...", ".nRRRRRRRRRrn...", ".n4444RRRRRrn...",
        ".nRt4444RRRrn...", "..nRRt4444rn....", "...nRRRt44n.....", "....nRRRrn......", ".....nRrn.......", "......nn........", "................",
        "................", "................",
    ),
    # A hide stretched to dry.
    "cuero": (
        "................", ".nn...nnn...nn..", "nBBnnnttTnnnBBn.", "nBttttttTTtttbn.", ".nBttTTTTtttbn..", "..nBtTTTttBbn...", "..nBttTTttBbn...",
        "..nBtttTttBbn...", "..nBttttttBbn...", ".nBtttttttBBbn..", "nBttBBttBBttBbn.", "nBBnnnBBnnnBBbn.", ".nn...nbn...nn..", "......nn........",
        "................", "................",
    ),
}


def cell(mood, paint):
    image = canvas(*CELL)
    background(image, mood)
    paint(image)
    return image


def shape(mood, paint):
    """The same one not seen yet: what stands on the water, dark, and nothing else said."""
    bare = canvas(*CELL)
    background(bare, mood)
    drawn = cell(mood, paint)
    image = canvas(*CELL)
    rect(image, 0, 0, CELL[0], HORIZON, UNSEEN_SKY)
    rect(image, 0, HORIZON, CELL[0], CELL[1] - HORIZON, UNSEEN_SEA)
    for y in range(CELL[1]):
        for x in range(CELL[0]):
            if drawn.get(x, y) != bare.get(x, y):
                dot(image, x, y, UNSEEN)
    return image


def paste(sheet, image, x0, y0):
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y):
                sheet.set(x0 + x, y0 + y, image.get(x, y))


def sheet_of(pictures):
    sheet = canvas(CELL[0] * len(pictures), CELL[1] * 2)
    for n, (mood, paint) in enumerate(pictures.values()):
        paste(sheet, cell(mood, paint), n * CELL[0], 0)
        paste(sheet, shape(mood, paint), n * CELL[0], CELL[1])
    return sheet


def blank_stamp():
    image = canvas(CELL[0], CELL[1], "T")
    for x in range(1, CELL[0] - 1, 3):
        rect(image, x, 1, 2, 1, "6")
        rect(image, x, CELL[1] - 2, 2, 1, "6")
    for y in range(1, CELL[1] - 1, 3):
        rect(image, 1, y, 1, 2, "6")
        rect(image, CELL[0] - 2, y, 1, 2, "6")
    stamp(image, (".333.", "3...3", "...3.", "..3..", ".....", "..3.."), 9, 5)
    return image


def endings():
    sheet = canvas(CELL[0] * (len(ENDINGS) + 1), CELL[1])
    for n, paint in enumerate(ENDINGS.values()):
        image = canvas(*CELL)
        paint(image)
        paste(sheet, image, n * CELL[0], 0)
    paste(sheet, blank_stamp(), len(ENDINGS) * CELL[0], 0)
    return sheet


def boosts():
    sheet = canvas(16 * len(BOOSTS), 16)
    for n, rows in enumerate(BOOSTS.values()):
        stamp(sheet, rows, n * 16 + 1, 1)
    return sheet


def case():
    """A glass case: a post at each side, a lamp's light on the cloth and a shelf to stand on."""
    w, h = 48, 46
    image = canvas(w, h, "p")
    rect(image, 1, 1, w - 2, h - 2, "B")
    rect(image, 1, 1, w - 2, 1, "t")
    rect(image, 1, 1, 1, h - 2, "t")
    rect(image, 3, 3, w - 6, h - 6, "p")
    rect(image, 4, 4, w - 8, h - 8, "7")
    rect(image, 4, 4, w - 8, 3, "n")
    # The glass takes the light at its corner.
    for x, y, long in ((6, 14, 7), (9, 16, 5)):
        for i in range(long):
            dot(image, x + i, y - i, "u")
    rect(image, 4, h - 10, w - 8, 1, "T")
    rect(image, 4, h - 9, w - 8, 3, "B")
    rect(image, 4, h - 6, w - 8, 2, "b")
    return image


PICTURES = {
    "vitrina_cays.png": lambda: sheet_of(CAYS),
    "vitrina_ways.png": lambda: sheet_of(WAYS),
    "vitrina_endings.png": endings,
    "vitrina_boosts.png": boosts,
    "vitrina_case.png": case,
}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    for name, paint in PICTURES.items():
        png.write_png(out / name, paint())
    print(f"vitrina.py: wrote {len(PICTURES)} pictures to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
