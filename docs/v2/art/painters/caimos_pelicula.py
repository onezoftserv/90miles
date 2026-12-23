"""Paints the movie shoot you can land on (otros-cuatro-sitios): a raft that was never in the water, on two blocks, with
two film lights on it, a camera, a woman with a megaphone, a man who wets the raft and the woman of the wardrobe with
her rack; its data and its boards.

Things are seen from the front and a little from above, light from the top left; a line of ink round a thing, a black
one round a person. The raft has the plan of the players' own (structures/raft.png), so that it is told for what it is,
and nothing of its wear: every plank is one plank, down to the knot.

Usage: python3 -I docs/v2/art/painters/caimos_pelicula.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, rect, stamp  # noqa: E402

NAME = "landfall_pelicula"
WIDE = 336


def drawn(rows, key):
    """Hand-set rows with one clear pixel round them for a line of `key`."""
    image = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, key)


def rows_as(rows):
    """Hand-set rows that bring their own line."""
    image = canvas(max(len(row) for row in rows), len(rows))
    stamp(image, rows, 0, 0)
    return image


# ---- the raft

RAFT = (106, 110)
MAST = 53
PLANKS, PLANK, DECK_L, DECK_T, DECK_B = 6, 12, 17, 53, 88
POLES = (57, 79)
BOWS = (24, 43, 62, 81)


def tube(cx, cy):
    """An inner tube with no patch, blown up to the same pressure as the other three."""
    image = canvas(*RAFT)
    rx, ry = 12, 10.5
    for y in range(RAFT[1]):
        for x in range(RAFT[0]):
            nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            far = math.hypot(nx, ny)
            if not 0.42 <= far <= 1:
                continue
            lit = (-nx * 0.6 - ny * 0.8) / far * (far - 0.71) / 0.29
            dot(image, x, y, "C" if lit > 0.62 else "a" if lit > 0.35 else "q" if lit < -0.45 else "D")
    return outline(image, "n")


def drum(x):
    """A barrel fresh from the paint shop: three hoops, one long shine, not a scratch."""
    image = canvas(*RAFT)
    top = 86
    rect(image, x + 1, top, 31, 13, "U")
    rect(image, x, top + 2, 33, 9, "U")
    rect(image, x + 1, top, 31, 4, "l")
    rect(image, x + 1, top + 10, 31, 3, "i")
    for hoop in (9, 21):
        rect(image, x + hoop, top, 2, 13, "l")
        rect(image, x + hoop, top + 9, 2, 4, "U")
        rect(image, x + hoop + 2, top + 2, 1, 11, "i")
    rect(image, x + 3, top + 2, 5, 1, "w")
    rect(image, x + 13, top + 2, 4, 1, "w")
    return outline(image, "n")


def block(x):
    """One of the two blocks it stands on, so that nobody thinks it is about to sail."""
    image = canvas(*RAFT)
    rect(image, x, 97, 18, 12, "F")
    rect(image, x, 97, 18, 3, "E")
    rect(image, x + 15, 100, 3, 9, "a")
    for hole in (3, 9):
        rect(image, x + hole, 102, 4, 5, "D")
        rect(image, x + hole, 106, 4, 1, "d")
    return outline(image, "n")


def deck():
    """Six planks that are the same plank, with the same knot in the same place."""
    image = canvas(*RAFT)
    tall = DECK_B - DECK_T
    for index in range(PLANKS):
        x = DECK_L + index * PLANK
        rect(image, x, DECK_T, PLANK, tall, "t")
        rect(image, x, DECK_T, 2, tall, "T")
        rect(image, x + PLANK - 2, DECK_T, 1, tall, "6")
        rect(image, x + PLANK - 1, DECK_T, 1, tall, "B")
        rect(image, x, DECK_T, PLANK - 1, 1, "4")
        rect(image, x, DECK_B - 2, PLANK - 1, 2, "6")
        stamp(image, [".66.", "6BB6", ".66."], x + 4, 71)
    return outline(image, "n")


BOW = ("ww.....ww", "wCwwwwwCw", "wCCwCwCCw", "wwwwwwwww", "...wCw...", "..ww.ww..", ".wC...Cw.")


def pole(y):
    """A pole across, tied at four even places with a cord as white as a shoelace, in the bow of a shoe."""
    image = canvas(*RAFT)
    rect(image, 6, y, 94, 4, "6")
    rect(image, 6, y, 94, 1, "T")
    rect(image, 6, y + 1, 94, 1, "t")
    rect(image, 6, y + 3, 94, 1, "B")
    rect(image, 6, y, 1, 4, "4")
    rect(image, 99, y, 1, 4, "B")
    outline(image, "p")
    for x in BOWS:
        stamp(image, BOW, x - 4, y - 1)
    return image


def sail():
    """A sail that was never wet, on a mast with a gilded knob: its one patch is painted on, and the paint has run."""
    image = canvas(*RAFT)
    rect(image, MAST - 2, 7, 4, 55, "t")
    rect(image, MAST - 2, 7, 1, 55, "T")
    rect(image, MAST + 1, 7, 1, 55, "6")
    stamp(image, [".yy.", "ywyo", "yyyo", ".oo."], MAST - 2, 3)
    outline(image, "n")
    cloth = canvas(*RAFT)
    left, wide = MAST - 23, 46
    for x in range(wide):
        across = (x + 0.5) / wide * 2 - 1
        low = 40 + round(4 * across * across)
        for y in range(11, low):
            fold = x % 15
            key = "w" if fold < 11 else "C"
            if x > wide - 5 or fold == 14 or y >= low - 2 or y < 13:
                key = "s" if x > wide - 3 or y < 12 or y == low - 1 else "C"
            dot(cloth, left + x, y, key)
    over(image, outline(cloth, "n"))
    yard = canvas(*RAFT)
    rect(yard, left - 4, 8, wide + 8, 3, "t")
    rect(yard, left - 4, 8, wide + 8, 1, "T")
    rect(yard, left - 4, 10, wide + 8, 1, "6")
    over(image, outline(yard, "n"))
    for x in (3, 13, 31, 41):
        rect(image, left + x, 8, 2, 4, "w")
        rect(image, left + x + 1, 8, 1, 4, "C")
    x = left + 29
    rect(image, x, 18, 12, 11, "o")
    rect(image, x, 18, 12, 1, "t")
    rect(image, x + 10, 19, 2, 10, "B")
    for step in range(1, 12, 3):
        rect(image, x + step, 17, 1, 3, "p")
        rect(image, x + step, 27, 1, 3, "p")
        rect(image, x - 1, 18 + step, 3, 1, "p")
        rect(image, x + 10, 18 + step, 3, 1, "p")
    rect(image, x + 3, 29, 1, 5, "o")
    rect(image, x + 8, 29, 1, 3, "o")
    return image


def fridge():
    return drawn([
        ".wwwwwwwwwww.",
        "wwCCCCCCCCCss",
        "wCCCCCCCCCCss",
        "wCCCCCCCCaCss",
        "wCCCCCCCCaCss",
        "wCCCCCCCCaCss",
        "aaaaaaaaaaaad",
        "wwCCCCCCCCCss",
        "wCCCCCCCCaCss",
        "wCCCCCCCCaCss",
        "wCCGCCCCCaCss",
        "wCoytCCCCaCss",
        "wCootCCCCCCss",
        "wCCCCCCCCCCss",
        "wCCCCCCCCCCss",
        "wCCCCCCCCCCss",
        "wCCCCCCCCCsss",
        "wCCCCCCCCCsss",
        "wCCCCCCCCsssa",
        "ssssssssssssa",
        ".dd.......dd.",
    ], "n")


def shower():
    """The raft's bathroom: a round curtain with dots, drawn shut, and the rose of the shower over it."""
    image = canvas(20, 42)
    stamp(image, ["..aaaaa...", ".aCssssa..", ".as...as..", "sCCs..as..", "CwCsa.as..", "......as..", "......as..",
                  "......as.."], 5, 1)
    for y in range(11, 40):
        for x in range(1, 17):
            fold = (x * 2 + 1) % 7
            key = "x" if fold < 4 else "X" if fold < 6 else "Q"
            if x > 13:
                key = "Q"
            if y == 39 and x % 4 == 0:
                continue
            dot(image, x, y, key)
    for y in range(15, 38, 6):
        for x in range(3 + (y // 6 % 2) * 3, 15, 6):
            stamp(image, ["ww", "ww"], x, y)
    rect(image, 1, 9, 16, 1, "w")
    rect(image, 1, 10, 16, 1, "s")
    return outline(image, "n")


def mattress():
    """A bed made with its corners in, on a raft: the pillow, the sheet turned down, the good bedspread."""
    return drawn([
        "..wwwwwww..wwwmmmmmmmmmmmmmmmmm..",
        ".wwwwwwwwwCwwwmmmmmmmmmmmmmmmmmm.",
        ".wwwwwwwwwCwwCm1mmm1mmm1mmm1mmmm.",
        "wwwwwwwwwwCwwCmmmmmmmmmmmmmmmmmmP",
        "wwwwwwwwwCswwCmmm1mmm1mmm1mmm1mmP",
        "CwwwwwwwCsCwwCmmmmmmmmmmmmmmmmmmP",
        "CCCCCCCCCsCwwCPPPPPPPPPPPPPPPPPPP",
        "ssssssssssCwCCPmPPmPPmPPmPPmPPmPP",
        "wCwwCwwCwwCwCsPPPPPPPPPPPPPPPPPPP",
        "CsCCsCCsCCsCssCsCCsCCsCCsCCsCCsCs",
        "ssssssssssssssssssssssssssssssssa",
    ], "n")


def raft():
    image = canvas(*RAFT)
    for x in (24, 64):
        over(image, block(x))
    for cx in (13, 93):
        for cy in (62, 80):
            over(image, tube(cx, cy))
    for x in (19, 54):
        over(image, drum(x))
    over(image, deck())
    over(image, pole(POLES[0]))
    over(image, sail())
    over(image, shower(), 11, 22)
    over(image, fridge(), 77, 41)
    over(image, mattress(), 35, 65)
    over(image, pole(POLES[1]))
    return image


# ---- what makes a movie

LIGHT = (38, 64)


def film_light(lean=40):
    """A film light on its stand, turned `lean` degrees down to the right: a dark can, its glass and two flaps."""
    image = canvas(*LIGHT)
    rect(image, 17, 18, 2, 40, "s")
    rect(image, 18, 18, 1, 40, "d")
    rect(image, 16, 38, 4, 3, "a")
    line(image, 17, 51, 9, 62, "a")
    line(image, 18, 51, 26, 62, "d")
    rect(image, 17, 58, 2, 5, "d")
    outline(image, "n")
    along = math.cos(math.radians(lean)), math.sin(math.radians(lean))
    flaps, can, glass = canvas(*LIGHT), canvas(*LIGHT), canvas(*LIGHT)
    for y in range(LIGHT[1]):
        for x in range(LIGHT[0]):
            dx, dy = x + 0.5 - 17, y + 0.5 - 13
            out, across = dx * along[0] + dy * along[1] + 7, dy * along[0] - dx * along[1]
            if (0 <= out < 13 and abs(across) <= 6.5) or (out < 0 and (out / 3) ** 2 + (across / 6.5) ** 2 <= 1):
                level = 0 if across <= -5.5 else 1 if across <= -3 else 2 if across <= 4 else 3
                slot = 2 <= out < 3 or 5 <= out < 6  # where the heat gets out
                dot(can, x, y, ("aDqn" if slot else "saDq")[level])
            if 13.6 <= out < 17 and abs(across) <= 6.5 * (1 - max(0, out - 14.5) / 9):
                dot(glass, x, y, "w" if out > 15 else "y")
            for side in (-1, 1):
                if 12.5 <= out <= 22 and abs(across * side - 7.6 - (out - 12.5) * 0.5) <= 1:
                    dot(flaps, x, y, "a" if side < 0 else "D")
    for part in (flaps, can, glass):
        over(image, outline(part, "n"))
    return image


def camera():
    """A movie camera with its two reels, on wooden legs, its nose at the raft."""
    image = canvas(38, 42)
    for x0, y0, x1, y1 in ((16, 22, 6, 39), (18, 22, 29, 39), (17, 22, 17, 39)):
        line(image, x0, y0, x1, y1, "t")
        line(image, x0 + 1, y0, x1 + 1, y1, "6")
    outline(image, "n")
    body = canvas(38, 42)
    for cx, cy in ((11, 7), (22, 7)):
        ellipse(body, cx, cy, 5.5, 5.5, "d")
        ellipse(body, cx, cy, 4, 4, "a")
        for dx, dy in ((-2, -1), (1, -2), (0, 1)):
            rect(body, cx + dx, cy + dy, 1, 1, "n")
    outline(body, "n")
    box = canvas(38, 42)
    rect(box, 7, 12, 18, 9, "D")
    rect(box, 7, 12, 18, 2, "a")
    rect(box, 7, 19, 18, 2, "q")
    rect(box, 10, 15, 4, 3, "s")
    rect(box, 21, 15, 2, 2, "r")
    rect(box, 3, 14, 4, 3, "q")
    rect(box, 25, 14, 4, 5, "d")
    polygon(box, [(29, 13), (34, 10), (34, 22), (29, 20)], "q")
    rect(box, 33, 11, 1, 10, "a")
    rect(box, 14, 21, 7, 2, "a")
    outline(box, "n")
    over(image, body)
    return over(image, box)


## A castaway's shirt and the rip down its front: "-" is where one sees through, from the breast to the hem, which it
## opens in two tails, a short and a long. One lip has a line, the other hangs in shade: a gap, not a print on it.
SHIRT = (
    "......sa.......",
    ".....s..a......",
    "...111sa111....",
    ".1111WttW1111E.",
    "11111111111111E",
    "11E11111111WE1E",
    "WWE1111111n1EWE",
    "...11111nn-1E..",
    "...1111n--1WE..",
    "...11111n-1WE..",
    "...111nn--1WE..",
    "...11n---EE1E..",
    "...111n--E11E..",
    "...11n---E1WE..",
    "...1n---E11WE..",
    "...W.---E1WWE..",
    ".......-E1.WE..",
    ".........W..E..",
)


def rack():
    """The wardrobe: three shirts with the same rip in the same place. A rip like that takes her three weeks."""
    image = canvas(54, 44)
    for x in (2, 50):
        rect(image, x, 4, 1, 36, "s")
        rect(image, x + 1, 4, 1, 36, "d")
    rect(image, 1, 38, 6, 1, "a")
    rect(image, 47, 38, 6, 1, "a")
    for x in (1, 5, 47, 51):
        rect(image, x, 40, 2, 2, "D")
    rect(image, 2, 3, 50, 1, "C")
    rect(image, 2, 4, 50, 1, "a")
    outline(image, "n")
    for x in (4, 19, 34):
        shirt = canvas(54, 44)
        stamp(shirt, [row.replace("-", ".") for row in SHIRT], x, 5)
        outline(shirt, "n")
        for y, row in enumerate(SHIRT):
            for along, key in enumerate(row):
                if key == "-":
                    dot(shirt, x + along, 5 + y, ".")
        over(image, shirt)
    return image


# ---- the people

def still_directora():
    """She who yells "Cut!": the megaphone is at the party, the script is up, and the cap is the cap."""
    return rows_as([
        "........................................",
        ".................................kkkk...",
        "................kkkkkkk.........kwwCsk..",
        "..............kkxxNNNNNkk.......kwwCsk..",
        ".............kxxNNNNNNNNJk......kwwCsk..",
        "............kxxNNNNNNNNNNJk.....koooBk..",
        "............kxNNNNNNNNNNNJk....kTTwCsk..",
        "............kNNNNNNNNNNNNJkkk..kTTTT2k..",
        ".........kkkkJJJJJJJJJJJJJkB3kk.kT222k..",
        "........kNNNNNNNJJ3B33BBBBkB33Bk.kT2k...",
        ".........kkkkkkkTTTBB3BBBBkkB33k.kT2k...",
        "..kk.........kTTTTTTB3BBBk.kBB3kkTT2k...",
        ".kBok........kTkkTTTTB22k..kkBBkTT2k....",
        ".kBowkkkk....kTkwTTTT222k...kwkkTT2k....",
        ".kBowwwwokkkkk1TTTTTT22k...kwwwwTT2k....",
        ".kBowwwwowwwokk32TTT222k..kwwwwCC2k.....",
        ".kBowwwwowwwowwk32222Bkkkkwwwww2kk......",
        ".kBoCCCCoCCCoCCk22BBkOOwwwwwwCCk........",
        ".kBoCCCsBsssBkkkkkkkOOOOwwwCCCk.........",
        ".kBossskkkkkkTTTkkwOOOOOOhkkkk..........",
        ".kBBkkk....kkTT2wwwwOOOOhhk.............",
        "..kk........kkTT2wwwOOOhhhk.............",
        ".............kk222CCOOOhhhk.............",
        "...............kkkkhOhOhhk..............",
        "..................khhhhhhk..............",
        "..................kUUUiiik..............",
        "..................kUUkkiik..............",
        "..................kUik.kik..............",
        ".................kwwwkkwwwk.............",
        ".................kwwCkkwCCk.............",
        ".................kkkkk.kkkk.............",
    ])


def still_vestuario():
    """She who looks at the clothes and shakes her head: arms crossed, a tape round her neck, a pencil in her bun."""
    return rows_as([
        ".............kkkkk....kk........",
        "............kwCwCskk.kmk........",
        "...........kwCwwwCskkyyk........",
        "...........kwCwwwCsyyyk.........",
        "...........kwwCwCssyyk..........",
        "..........kykCCsssskk...........",
        ".........knyyksskkkk............",
        "........kkwwCwwwwCwCkk..........",
        ".......kwwCwwwwwwwCwCsk.........",
        ".......kwCwwwwwwwwwwCsk.........",
        ".......kwwwTTTTTTTTwCsk.........",
        ".......kwTTTTTTTTTTT2sk.........",
        ".......kwTRRRRTTRRRR2sk.........",
        "......kTTTRkkRRRRkkR2T2k........",
        ".......kkTRRRRTTRRRR2kk.........",
        "........kTTTTT22TTTT2k..........",
        ".........kTTTTBBTTT2k...........",
        "..........kk2TTT22kk............",
        "..........kyPkTT2Pyk............",
        ".........kPymPPPPPyik...........",
        ".........kmymPPPPiymk...........",
        ".........kPTTTPiiiiPk...........",
        ".........kPPiiTTT22Pk...........",
        "..........kyiiiiiiyk............",
        "..........kyPPPPPiyk............",
        "..........kyPPPPPiyk............",
        "..........kPPPPPPiik............",
        "...........kTTkkT2k.............",
        "...........kookkook.............",
        "...........kkk..kkk.............",
    ])


CUBO = (62, 46)


def bucket(lean, long=11, base=3.6, mouth=5.4):
    """A zinc pail of water tipped `lean` degrees up from the right: a cone seen across, its mouth at the far end."""
    image = canvas(26, 26)
    along = math.cos(math.radians(lean)), -math.sin(math.radians(lean))
    for y in range(26):
        for x in range(26):
            dx, dy = x - 14.5, y - 14.5
            up, across = dx * along[0] + dy * along[1] + 5, dy * along[0] - dx * along[1]
            half = base + (mouth - base) * up / long
            if ((up - long) / 2.2) ** 2 + (across / mouth) ** 2 <= 1:
                wet = ((up - long) / 1.4) ** 2 + (across / (mouth - 1.1)) ** 2 <= 1
                dot(image, x, y, ("z" if across > 0 else "c") if wet else "C")
            elif 0 <= up < long and abs(across) <= half:
                level = 0 if across > 0.45 * half else 1 if across > -0.35 * half else 2 if across > -0.75 * half else 3
                dot(image, x, y, "Csad"[level] if not 6.5 < up < 7.6 else "sadD"[level])
    return outline(image, "k")


def still_cubo():
    """He who wets a raft that has the sea thirty steps away, and enjoys it: the water is still in the air."""
    image = canvas(*CUBO)
    man = rows_as([
        "...........kkkkkk..........",
        ".........kkGGgGGGkk........",
        "........kGgGGGGGGGek.......",
        "........kGGGGGGGGGGek......",
        "........keeeeeeeeeeekkk....",
        "........k3333bbbbbbkkGek...",
        ".......k333333bbBbbk.kek...",
        ".......k33kk3BBBBbbk..k....",
        ".......k33wk3BBB3bk........",
        "......kB3333B33B3bk........",
        ".......k3wwbbB33Bk.........",
        ".......kbbbbbB33kk.........",
        "........kkbbbb3kddkk.......",
        "..kkk.kkkkkkkkkdddddk......",
        ".k333k3333333dddddDDk......",
        ".k333333333333dddddDDk.....",
        "..kBBBB333333ddddddDDk.....",
        "...kkkkkkBBBBddddddDDk.....",
        ".........kkkkkdddddDDk.....",
        ".............kddddDDDk.....",
        ".............kddddDDDk.....",
        ".............kbbbybbpk.....",
        "............kUUUUUiiik.....",
        "............kUUUkUUiiik....",
        "...........kUUik.kUUiik....",
        "...........kUik...kUiik....",
        "..........kttBk...kttBk....",
        ".........ktttBk..ktttBk....",
        ".........kkkkkk..kkkkkk....",
    ])
    # one arc of water, from the mouth of the pail up and over, thinner as it goes, and where it breaks
    path = ((31, 22), (22, 6), (12, 4), (8, 31))
    for spot in range(160):
        t = spot / 159
        x, y = (sum(c * p[i] for c, p in zip(((1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3), path))
                for i in (0, 1))
        ellipse(image, x, y + 0.5, 2.8 - 1.4 * t, 2.8 - 1.4 * t, "z")
    for spot in range(160):
        t = spot / 159
        x, y = (sum(c * p[i] for c, p in zip(((1 - t) ** 3, 3 * (1 - t) ** 2 * t, 3 * (1 - t) * t * t, t ** 3), path))
                for i in (0, 1))
        dot(image, round(x - 1), round(y - 1), "w")
        if t < 0.75 and key_at(image, round(x + 1), round(y + 1)) == "z":
            dot(image, round(x + 1), round(y + 1), "c")
    stamp(image, [".w...w...w...", "...w...w....w", "w.zwwzwwzwz..", ".zwCzwwzCwzw.", "..zCzCzzCzz.."], 1, 29)
    for x, y in ((2, 24), (14, 5), (4, 14), (16, 21), (22, 6), (13, 26), (1, 19)):
        stamp(image, ["w", "C"], x, y)
    over(image, man, CUBO[0] - man.width, CUBO[1] - man.height)
    over(image, bucket(150), 18, 13)
    hands = canvas(*CUBO)
    stamp(hands, ["kkk.", "k33k", "k3Bk", ".kk."], 31, 32)
    stamp(hands, [".kkk.", "k333k", "kB33k", ".kkk."], 40, 29)
    return over(image, hands)


# ---- the ground: all flat, all quiet

def monte():
    """The bushes behind the beach before it is day: round clumps in two dark greens that end in a line of shade."""
    wide, tall = WIDE, 32
    image = canvas(wide, tall)
    clumps = []
    for row, (foot, reach) in enumerate(((9, 9), (17, 10), (24, 10))):
        x, index = -8 - row * 5, row * 100
        while x < wide + 10:
            rx = 9 + noise(index, 1) * 7
            ry = reach * (0.75 + noise(index, 3) * 0.35)
            clumps.append((x + rx, foot - reach * 0.4 + noise(index, 2) * 4, rx, ry))
            x += rx * 1.45
            index += 1
    for cx, cy, rx, ry in clumps:
        ellipse(image, cx, cy, rx, ry, "q")
        ellipse(image, cx - 0.5, cy - 1.5, rx - 1.5, ry - 1.5, "v")
    rect(image, 0, 0, wide, 6, "v")
    for index, (cx, cy, rx, ry) in enumerate(clumps):
        # a few leaves on the side that faces the light
        for leaf in range(4):
            angle = math.radians(200 + leaf * 24 + noise(index, leaf, 7) * 14)
            x, y = round(cx + math.cos(angle) * rx * 0.66), round(cy + math.sin(angle) * ry * 0.6)
            if y > 1 and key_at(image, x, y) == "v":
                stamp(image, [".e", "e."] if leaf % 2 else ["ee"], x, y)
    low = [max((y for y in range(tall) if image.alpha(x, y)), default=0) for x in range(wide)]
    for x in range(wide):
        dot(image, x, low[x], "n")
        for y in (1, 2, 3):
            dot(image, x, low[x] + y, "Z")
    return image


GLOW = (196, 92)
## Where the light falls in the picture (its bottom centre), and the feet of the two that throw it.
GLOW_AT = (230, 120)
LAMPS_AT = ((152, 71), (301, 74))


def lamps():
    """The middle of each glass, in the picture: the first light looks right, the second is the same one flipped."""
    return tuple((x + side * 5, y - 45) for (x, y), side in zip(LAMPS_AT, (1, -1)))


def glow():
    """What the two lights do to the sand: the patch they make look dark, a cone from each and, where the two meet, one
    bright round floor under the raft."""
    image = canvas(*GLOW)
    wide = GLOW[0]
    middle = wide / 2
    from_x = [x - GLOW_AT[0] + wide // 2 for x, _y in lamps()]
    for y in range(GLOW[1]):
        for x in range(wide):
            dx, dy = (x + 0.5 - middle) / (middle - 1), (y + 0.5 - 50) / 41
            wave = 1 + 0.05 * math.sin(x / 9.0) + 0.04 * math.sin(y / 7.0 + 1)
            if (dx * dx * dx * dx + dy * dy * dy * dy) ** 0.25 * wave <= 1:
                dot(image, x, y, "Z")
    for grow, key in ((3, "S"), (0, "W")):
        for lamp in from_x:
            polygon(image, [(lamp - 2 - grow, 6), (lamp + 2 + grow, 6), (wide - 34 + grow, 66), (34 - grow, 66)], key)
        ellipse(image, middle, 68, 74 + grow * 1.5, 19 + grow, key)
    return image


# ---- the picture

PARTY = {"at": (54, 76), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
ROWS = ["." * 20] * 10 + ["........--------....", "-" * 20]
GLYPHS = {"-": 1, ".": 3}
SHEET, SHADOW = f"endings/{NAME}.png", "shadows/shadow_12x7.png"
RAFT_AT = (231, 109)
FEET = {"directora": (127, 86), "vestuario": (76, 44), "cubo": (282, 106)}
HOSTS = {"directora": "directora", "vestuario": "vestuario", "cubo": "el_del_cubo"}
## The people's cells end on their soles: the cell's bottom this far under their point, they stand as the party does.
FOOT_AT = 4
## How far each one's soles are from the middle of their cell.
SHADOW_OFF = {"directora": 2, "vestuario": 0, "cubo": 20}
CAMERA_AT = (160, 113)
TRAIL = ((20, 172), (24, 150), (22, 130), (28, 112), (40, 96), (56, 82))


def props():
    """(node, texture, region, at, flat, flip), in the order the flat ones are laid."""
    found = [("monte", SHEET, "monte", (160, 32), True, False),
             ("glow", SHEET, "glow", GLOW_AT, True, False),
             ("shadow_raft", "shadows/shadow_86x14.png", None, (RAFT_AT[0] + 3, RAFT_AT[1] + 4), True, False)]
    found += [(f"shadow_{who}", SHADOW, None, (FEET[who][0] + off, FEET[who][1] + stage.SHADOW_AT), True, False)
              for who, off in SHADOW_OFF.items()]
    found += [("shadow_camera", "shadows/shadow_23x5.png", None, (CAMERA_AT[0] + 1, CAMERA_AT[1] + 1), True, False)]
    found += [("rack", SHEET, "rack", (32, 46), False, False),
              ("light_0", SHEET, "light", LAMPS_AT[0], False, False),
              ("light_1", SHEET, "light", LAMPS_AT[1], False, True),
              ("raft", SHEET, "raft", RAFT_AT, False, False),
              ("camera", SHEET, "camera", CAMERA_AT, False, False)]
    found += [(who, SHEET, who, (x, y + FOOT_AT), False, False) for who, (x, y) in FEET.items()]
    return found


def built():
    """The finished sheet and where each piece lies on it."""
    return stage.sheet_of({
        "monte": (monte(), 0, 0), "raft": (raft(), 0, 32), "glow": (glow(), 118, 32),
        "directora": (still_directora(), 118, 126), "vestuario": (still_vestuario(), 158, 126),
        "cubo": (still_cubo(), 190, 126), "camera": (camera(), 0, 144), "rack": (rack(), 252, 126),
        "light": (film_light(), 40, 144)}, WIDE)


def composed(count, made=None, tint=stage.TINT):
    sheet, regions = made or built()
    return stage.picture(NAME, props(), {SHEET: sheet}, regions, PARTY, count, lamps(), tint, trail=TRAIL)


## What has no dark line round it on purpose: the bushes, the light on the sand, the lip of the rip that hangs
## in shade, and the water he throws.
OPEN = {"monte": "vqeZ", "glow": "ZSW", "rack": "1E", "cubo": "wzcC"}
## What the card says in the board of the whole screen: the first page and the first of its first scene (lines.md).
SAID = (
    "Todos.",
    "Más arriba en la playa hay una balsa nuevecita, con focos alrededor y un hombre que la moja con un cubo.",
    "«¡Corten!», grita una mujer con gorra. «¿Y ese personaje de qué agencia es? 'Tá demasiao creíble».")


def boards(made):
    """The picture with 1, 4 and 9 people and the box of the words; a whole screen with the game's landing card; the
    sheet; everything close, the rack where it hangs, since the bushes show through the three rips."""
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(composed(count, made)), 4), f"caimos_pelicula_{count}", kit.BOARDS)
    screen = kit.scaled(composed(4, made), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{caimos_a.CARD}.png"))
    caimos_a.words(screen, SAID[0], SAID[1:])
    kit.write(kit.scaled(screen, 2), "caimos_pelicula_pantalla", kit.BOARDS)
    sheet, regions = made
    back = canvas(sheet.width, sheet.height, "e")
    over(back, sheet)
    kit.write(kit.scaled(back, 4), "caimos_pelicula_hoja", kit.BOARDS)
    sand = kit.ground("beach", 64, 64)
    part = {name: kit.cut(sheet, *where) for name, where in regions.items()}
    player = kit.pose(kit.person(hair="hair_1"), "down")
    corner = canvas(202, 88, "n")
    for x, tint in ((0, (1, 1, 1)), (102, stage.TINT)):
        over(corner, kit.cut(composed(4, made, tint), 0, 0, 100, 88), x, 0)
    kit.write(kit.scaled(kit.stacked([
        stage.on_ground(sand, [player] + [part[name] for name in ("directora", "vestuario", "cubo", "camera")]),
        stage.on_ground(sand, [player] + [part[name] for name in ("raft", "light")], 7), corner], 2), 5),
        "caimos_pelicula_cerca", kit.BOARDS)


def main():
    made = built()
    caimos_a.check(made, OPEN)
    kit.write(made[0], NAME)
    stage.write_data(NAME, ROWS, GLYPHS, props(), made[1], PARTY, lamps(), HOSTS, TRAIL)
    if (stage.DATA / f"{NAME}_ground.png").is_file():
        boards(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
