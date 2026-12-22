"""Paints the things people use, leave and read on the beach (los-trastos-de-la-playa, docs/ART_RULES.md):
the bench, the chests, the pot, the still, the signs, the bed, the fridge and the rest, each at its size
beside a person of 16x28. A bench is as wide as two people, a chest reaches a knee, a fridge is taller
than a shoulder.

Everything is seen from the front and a little from above, so a thing shows its top face over its front.
The light comes from the top left: tops are lightest, fronts are the body's tone, right ends and feet are
in shade. Colours are the letters of paint.KEYS. Each picture is a row of frames; the sheets go in
fixes/structures/ (and fixes/terrain/ for the three that lie flat on the sand), whole and with their
outline, and structures.py and terrain.py copy them. The same run always gives the same bytes. No packs,
standard library only.

Usage: python -I tools/art/trastos.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, ellipse, key_at, line, noise, over, polygon, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"

# Ramps, dark to light: seam, shade, body, light, edge.
PINE = "pbB6t"
OLD = "bB65T"


# The three colours a line is drawn in.
LINES = "npq"


# --- shared pieces --------------------------------------------------------------------------------

def outline(image, key):
    """A closed 1 px line grown round what is drawn; a pixel that is a line already gets no second one."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if source.alpha(x, y):
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < image.width and 0 <= ny < image.height and source.alpha(nx, ny) and key_at(source, nx, ny) not in LINES:
                    dot(image, x, y, key)
                    break
    return image


def edged(image):
    """What reaches the frame's edge has no room for a line round it: its last pixels are the line, in the
    nearest of its three colours."""
    line_colours = [RGBA[key][:3] for key in LINES]
    for y in range(image.height):
        for x in range(image.width):
            if (x in (0, image.width - 1) or y in (0, image.height - 1)) and image.alpha(x, y):
                image.set(x, y, palette.nearest(image.get(x, y), line_colours) + (255,))
    return image


def sheet(frames):
    """The frames side by side, each in a cell of the first one's size."""
    width, height = frames[0].width, frames[0].height
    out = canvas(width * len(frames), height)
    for index, frame in enumerate(frames):
        over(out, edged(frame), index * width, 0)
    return out


def grain(image, x, y, width, height, ramp, salt, plank=4, across=True):
    """Boards seen flat on, `plank` px each: a lit upper edge, a dark seam, streaks and a joint or two."""
    seam, shade, body, light, edge = ramp
    long, deep = (width, height) if across else (height, width)
    for row in range(deep):
        at, board = row % plank, row // plank
        joint = int(noise(board, salt + 4) * long)
        for col in range(long):
            key = body
            if at == plank - 1 and row < deep - 1:
                key = seam if noise(col // 3, board, salt) < 0.6 else shade
            elif at == 0:
                key = edge if noise(col // 4, board, salt + 2) < 0.35 else light
            elif noise(col // 4, row, salt + 1) < 0.2:
                key = shade
            elif noise(col // 3, row, salt + 5) < 0.2:
                key = light
            if at != plank - 1 and col == joint and 3 < joint < long - 3:
                key = seam
            dot(image, *((x + col, y + row) if across else (x + row, y + col)), key)


def post(image, x, y, width, height, ramp, salt):
    """A round or squared upright: lit on its left, dark on its right, a few cracks down it."""
    seam, shade, body, light, edge = ramp
    for col in range(width):
        base = light if col == 0 else (shade if col >= width - 1 else body)
        if width >= 4 and col == 0:
            base = light
        if width >= 5 and col == width - 2:
            base = shade if noise(col, salt) < 0.3 else body
        for row in range(height):
            key = base
            if base == body and noise(col, row // 4, salt + 1) < 0.18:
                key = shade
            elif base == light and noise(row // 3, salt + 2) < 0.25:
                key = edge
            dot(image, x + col, y + row, key)


def lay(image, rows, x, y, key):
    """A small thing laid on something: its rows, with a line of `key` round them so it stands off."""
    piece = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(piece, rows, 1, 1)
    over(image, outline(piece, key), x - 1, y - 1)


def thin(image, x0, y0, x1, y1, key="p"):
    """A string or a wire one pixel thick: drawn after the outline, in an outline colour, only where nothing
    is drawn yet."""
    strand = canvas(image.width, image.height)
    line(strand, x0, y0, x1, y1, key)
    for y in range(image.height):
        for x in range(image.width):
            if strand.alpha(x, y) and not image.alpha(x, y):
                dot(image, x, y, key)


# --- the camp -------------------------------------------------------------------------------------

HAMMER = (
    ".aCC........",
    "wCCsa5555556",
    "sadaBBBBBBBB",
    ".dDd........",
)
SAW = (
    "...........66.",
    "wwwwwCCCCC5..6",
    "CCCCCCCCss6..B",
    ".s.s.s.s.s.BB.",
)
VISE = (
    "wCCCs.",
    "saaad.",
    ".sCs..",
    "asCsad",
    ".aadD.",
    ".aadD.",
    "saaddD",
)
TIN_CAN = (
    "s..s..",
    "ss.ss.",
    ".sasa.",
    "wCCssa",
    "RRRrrp",
    "4414r5",
    "RRRrrp",
    "CCssaa",
)


def workbench():
    """A carpenter's bench of ship's boards: a thick top, a vise on its end, a saw, a hammer and a can of
    nails on it, and a shelf of driftwood between its legs."""
    image = canvas(40, 30)
    for x in (7, 30):
        rect(image, x, 18, 3, 8, "p")
    rect(image, 6, 24, 28, 3, "b")
    rect(image, 6, 24, 28, 1, "B")
    lay(image, ("..45554.......", "66666666B.4554", "BBBBBBBBbBBBBB"), 11, 22, "p")
    grain(image, 2, 8, 36, 9, OLD, 41, 3)
    line(image, 2, 8, 37, 8, "T")
    rect(image, 2, 17, 36, 1, "t")
    rect(image, 2, 18, 36, 2, "B")
    line(image, 2, 19, 37, 19, "b")
    for x in (2, 33):
        post(image, x, 20, 5, 9, PINE, x)
        line(image, x, 20, x + 4, 20, "p")
    lay(image, VISE, 3, 4, "p")
    lay(image, SAW, 15, 11, "b")
    lay(image, HAMMER, 12, 6, "b")
    lay(image, TIN_CAN, 29, 3, "p")
    return outline(image, "p")


def _strap(image, x, rows):
    """An iron strap: a lit, a middle and a dark column down `rows` (y, light) pairs."""
    for y, light in rows:
        for step, key in enumerate("Csa" if light == 2 else ("sad" if light == 1 else "adD")):
            dot(image, x + step, y, key)


def _chest_front(image, x, y, width, height):
    for row in range(height):
        for col in range(width):
            key = "B"
            if row == 0:
                key = "6"
            elif row in (3, height - 1):
                key = "b"
            elif row == 4:
                key = "6" if noise(col // 3, 7) < 0.55 else "B"
            elif noise(col // 3, row, 8) < 0.16:
                key = "b"
            if col >= width - 3:
                key = {"6": "B", "B": "b", "b": "p"}[key]
            dot(image, x + col, y + row, key)


def chest(open_up):
    """A sea chest with a round lid and iron straps, knee high; open, its lid stands up behind it and
    shows a red lining, a chart, a bottle and a glint."""
    image = canvas(24, 24)
    if not open_up:
        for row, key in enumerate("5T556B"):
            inset = (2, 1, 0, 0, 0, 0)[row]
            for col in range(inset, 20 - inset):
                tone = "6" if key == "5" and noise(col // 4, row, 3) < 0.2 else key
                if col >= 17:
                    tone = {"T": "5", "5": "6", "6": "B", "B": "b"}[tone]
                dot(image, 2 + col, 10 + row, tone)
        rect(image, 2, 16, 20, 1, "p")
        _chest_front(image, 2, 17, 20, 6)
        for x in (4, 17):
            _strap(image, x, [(10, 2), (11, 2), (12, 2), (13, 1), (14, 1), (15, 0), (16, 0)] + [(y, 1 if y == 17 else 0) for y in range(17, 23)])
        lay(image, ("tyyt", "yttB", "yppB", "tpoB", ".tB."), 10, 14, "p")
        return outline(image, "p")
    # the lid thrown back shows its lining
    for row in range(8):
        inset = (2, 1, 0, 0, 0, 0, 0, 0)[row]
        for col in range(inset, 20 - inset):
            key = "5" if row == 0 or col <= inset + 1 else ("b" if col >= 18 - inset else ("p" if row == 1 else "r"))
            if key == "r" and row in (2, 3) and col < 9:
                key = "R"
            dot(image, 2 + col, 3 + row, key)
    rect(image, 4, 11, 16, 1, "p")
    # the mouth, and what is in it
    rect(image, 2, 12, 20, 5, "p")
    rect(image, 3, 12, 18, 5, "n")
    rect(image, 2, 12, 1, 5, "6")
    stamp(image, (".....4T...e......", "...4WT4..ce.t....", "..4WT45.eGe.ty..5", ".UUWT5U.eeeoytt5T", "UllUUUUieeeroorT5"), 3, 12)
    _chest_front(image, 2, 17, 20, 6)
    rect(image, 2, 17, 20, 1, "5")
    for x in (4, 17):
        _strap(image, x, [(y, 1 if y == 17 else 0) for y in range(17, 23)])
    lay(image, ("tppB", "tppB", ".tB."), 10, 18, "p")
    return outline(image, "p")


def rain_catcher(water):
    """A tarp slung by its corners from four sticks over a drum, sagging to a mouth in its middle; with a
    cup or more in the drum, water shines in the sag."""
    image = canvas(32, 32)
    for row in range(15):
        for col in range(16):
            if row in (0, 14) and col in (0, 15):
                continue
            key = "z" if col == 1 else ("9" if col < 4 else ("8" if col < 11 else ("7" if col < 14 else "i")))
            if row in (4, 9):
                key = {"9": "z", "8": "9", "7": "8", "i": "7", "z": "w"}[key]
            if row in (5, 10):
                key = {"9": "7", "8": "7", "7": "i", "i": "n", "z": "8"}[key]
            dot(image, 8 + col, 16 + row, key)
    stamp(image, ("..o3..", ".o33o.", "..3b..", "..3..."), 16, 23)
    # behind the drum the two far sticks only show at the top
    polygon(image, [(1, 6), (8, 2), (24, 2), (31, 6), (28, 14), (22, 15), (18, 18), (14, 18), (10, 15), (4, 14)], "U")
    polygon(image, [(2, 6), (8, 2), (24, 2), (30, 6), (22, 6), (16, 5), (10, 6)], "l")
    polygon(image, [(25, 6), (30, 6), (28, 14), (22, 15), (18, 18), (17, 18), (20, 12)], "i")
    polygon(image, [(9, 7), (23, 7), (21, 12), (16, 14), (11, 12)], "i")
    ellipse(image, 16, 9.5, 6, 2.6, "c" if water else "n")
    if water:
        line(image, 12, 8, 15, 8, "w")
        stamp(image, ("zz",), 18, 9)
        line(image, 13, 11, 18, 11, "9")
    line(image, 4, 7, 9, 12, "l")
    line(image, 7, 13, 9, 14, "l")
    line(image, 13, 14, 14, 16, "l")
    line(image, 27, 8, 23, 12, "n")
    line(image, 19, 14, 18, 16, "n")
    for x, top in ((7, 1), (23, 1)):
        rect(image, x, top, 2, 3, "6")
        rect(image, x + 1, top, 1, 3, "B")
    for x in (2, 28):
        rect(image, x, 5, 1, 25, "5")
        rect(image, x + 1, 5, 1, 25, "B")
        stamp(image, ("44", "T5"), x, 8)
    return outline(image, "n")


def destilador(cups, drip):
    """The solar still: clear sheeting pitched over a stick frame, sweating on the inside, that runs down a
    split cane to a big clear jug. The jug shows the cups in it."""
    image = canvas(30, 22)
    # the sheet over wet weed and sand
    polygon(image, [(1, 19), (7, 4), (13, 4), (18, 19)], "C")
    polygon(image, [(3, 19), (7, 8), (10, 8), (12, 19)], "z")
    polygon(image, [(13, 4), (15, 4), (19, 19), (15, 19)], "s")
    stamp(image, ("..99.9..", ".9ee999.", "9e9ve9e9", "eveeve9e", "vevvevev"), 5, 13)
    line(image, 7, 5, 3, 16, "w")
    line(image, 9, 5, 11, 12, "w")
    for x, y in ((6, 11), (9, 11), (8, 9), (13, 12), (12, 9), (14, 16)):
        dot(image, x, y, "9" if x < 12 else "w")
    line(image, 6, 2, 7, 5, "5")
    line(image, 15, 2, 14, 5, "B")
    rect(image, 5, 3, 12, 1, "5")
    rect(image, 5, 4, 12, 1, "B")
    stamp(image, (".CEa.", "EFFad", "aaddD"), 0, 18)
    stamp(image, (".Ea.", "Fadd", "aadD"), 14, 18)
    # the cane from the sheet to the jug
    line(image, 15, 11, 21, 8, "G")
    line(image, 15, 12, 21, 9, "e")
    # the jug: a neck with its blue ring, square shoulders, a handle on its side, and its water
    level = {0: 11, 1: 7, 2: 3}[cups]
    for row in range(11):
        for col in range(9):
            if (row == 0 and not 1 <= col <= 7) or (row == 10 and not 1 <= col <= 7):
                continue
            wet = row >= level
            key = "L" if wet else "C"
            if col <= 1:
                key = "z" if wet else "w"
            elif col >= 7:
                key = "J" if wet else "a"
            elif col >= 5:
                key = "K" if wet else "s"
            dot(image, 19 + col, 10 + row, key)
    stamp(image, ("CsaaC", "UUUii", ".Csa."), 20, 7)
    stamp(image, ("aa.", "..d", "..d", "..d", "dd."), 27, 11)
    if cups:
        line(image, 20, 10 + level, 26, 10 + level, "z")
    if drip:
        stamp(image, ("c", "L"), 22, 12 if cups == 0 else 11)
    return outline(image, "n")


def caldero(level):
    """A round cast pot black with soot, two ears and a lip, its broth climbing with what is in it."""
    image = canvas(18, 14)
    for row, (inset, tone) in enumerate(((0, "d"), (0, "d"), (0, "d"), (0, "D"), (1, "D"), (2, "q"), (4, "q"))):
        for col in range(inset, 14 - inset):
            key = tone
            if col < inset + 2:
                key = {"d": "a", "D": "d", "q": "D"}[tone]
            elif col > 10:
                key = {"d": "D", "D": "q", "q": "n"}[tone]
            dot(image, 2 + col, 6 + row, key)
    line(image, 4, 8, 4, 9, "s")
    ellipse(image, 9, 4.5, 7, 2.6, "s")
    line(image, 5, 2, 11, 2, "C")
    line(image, 12, 6, 14, 5, "a")
    ellipse(image, 9, 4.6, 6, 1.8, "n")
    if level:
        rect(image, *((6, 5, 6, 1), (4, 4, 10, 2), (4, 3, 10, 3))[level - 1], "o")
        line(image, 6, 5, 8, 5, "t")
        dot(image, 10, 5, "4")
        if level > 1:
            stamp(image, ("4..G.R",), 5, 4)
        if level > 2:
            stamp(image, ("t45.Gt.4",), 5, 3)
            dot(image, 12, 5, "R")
    stamp(image, ("as", "a.", "dD"), 0, 5)
    stamp(image, ("aD", ".D", "Dq"), 16, 5)
    return outline(image, "n")


# --- what is hidden, and what holds things ----------------------------------------------------------

def _sticks(image, x, y, size):
    """Two sticks laid across each other and tied, seen from above."""
    drop = size * 2 // 3
    for (x0, y0, x1, y1), (light, dark) in (((x + size, y, x, y + drop), "5B"), ((x, y, x + size, y + drop), "TB")):
        piece = canvas(image.width, image.height)
        line(piece, x0, y0, x1, y1, light)
        line(piece, x0, y0 + 1, x1, y1 + 1, dark)
        over(image, outline(piece, "p"))


def _heap(image, cx, cy, rx, ry, salt):
    """Turned sand in a low uneven back with clods, lit on its west side."""
    for x in range(int(cx - rx), int(cx + rx) + 1):
        reach = 1 - ((x + 0.5 - cx) / rx) ** 2
        if reach <= 0:
            continue
        top = max(1, round(cy - ry * reach ** 0.6 - 1.4 * noise(x // 3, salt)))
        for y in range(top, round(cy + ry * 0.55 * reach ** 0.5) + 1):
            share = (y - top) / (2.0 * ry) + (x - cx) / (5.0 * rx)
            key = "S" if share < 0.1 else ("5" if share < 0.38 else ("t" if share < 0.68 else "6"))
            if noise(x // 2, y // 2, salt + 1) < 0.12:
                key = {"S": "5", "5": "t", "t": "6", "6": "B"}[key]
            dot(image, x, y, key)


def _spoil(image, x0, base, heights):
    """The sand thrown out behind a hole: a ragged bank, one height a column, its slopes to the west lit and
    its slopes to the east in shade."""
    for i, high in enumerate(heights):
        rise = heights[min(i + 2, len(heights) - 1)] - heights[max(i - 2, 0)]
        ramp = "S55t" if rise > 0 else ("S5t6" if rise > -2 else "5t66")
        for row in range(high):
            dot(image, x0 + i, base - high + 1 + row, ramp[min(3, row)] if row < 5 else ramp[3])


def buried_cache(dug):
    """Turned sand, darker than the beach, with two sticks tied in a cross on it; dug, the hole with the
    sand thrown up behind it."""
    image = canvas(28, 18)
    if not dug:
        _heap(image, 14, 12.5, 12, 6, 3)
        for x, y in ((1, 13), (24, 13), (5, 15), (20, 15), (12, 16)):
            stamp(image, ("5t", "66"), x, y)
        _sticks(image, 5, 2, 17)
        lay(image, ("RRR", "rRR", ".r."), 13, 6, "p")
        return outline(image, "p")
    _spoil(image, 5, 9, (3, 4, 4, 5, 5, 4, 5, 6, 6, 7, 8, 8, 8, 7, 7, 6, 5, 5, 4, 3))
    _pit(image, 14, 11.8, 12, 5.2)
    return outline(image, "p")


def _pit(image, cx, cy, rx, ry):
    """A hole from above: a bright broken lip, its far wall going dark in layers of sand, and the near edge
    cutting straight into the black."""
    for y in range(int(cy - ry) - 1, int(cy + ry) + 2):
        for x in range(int(cx - rx) - 1, int(cx + rx) + 2):
            nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            if nx * nx + ny * ny > 1:
                continue
            wall = (ny + max(0.0, 1 - nx * nx) ** 0.5) * ry
            deep = ry / 5.2
            key = "S" if wall < 1.1 else ("6" if wall < 2.2 * deep else ("B" if wall < 3.4 * deep else ("b" if wall < 4.6 * deep else ("p" if wall < 5.8 * deep else "n"))))
            if key in "6B" and noise(x // 2, y, 5) < 0.3:
                key = {"6": "t", "B": "6"}[key]
            if ny > 0.2 and nx * nx + ny * ny > 0.84:
                key = "t" if nx < 0.5 else "6"
            dot(image, x, y, key)


def cave_cache(opened):
    """A crack in the chamber's wet rock with a slab over half of it: a tin corner and a glint inside;
    searched, the slab is pushed off and the crack is empty."""
    image = canvas(24, 16)
    ellipse(image, 12, 8.5, 11, 6.5, "a")
    ellipse(image, 11.4, 7.6, 10, 5.4, "F")
    stamp(image, ("...EEEEE", ".EEE....", "EE......", "E......."), 3, 3)
    polygon(image, [(3, 9), (8, 5), (16, 5), (21, 8), (17, 12), (8, 13)], "D")
    polygon(image, [(4, 9), (8, 6), (16, 6), (20, 8), (17, 11), (8, 12)], "n")
    line(image, 8, 6, 15, 6, "d")
    stamp(image, ("ee.", ".Ge"), 2, 11)
    stamp(image, ("e", "e", "G"), 21, 9)
    if opened:
        lay(image, ("..EEEE..", ".EFFFFa.", "FFaFFaad", ".aaaddD."), 14, 10, "n")
        return outline(image, "n")
    lay(image, (".ttyy", "66tty", "B6B6t"), 9, 8, "p")
    stamp(image, ("..w..", "..y..", "wyyyw", "..y..", "..w.."), 10, 5)
    lay(image, ("...EEEE.", ".EEFFFFa", "EFFaFFad", "FFFFaadD", ".aaddDD."), 14, 4, "n")
    return outline(image, "n")




def cofre_capitan(out):
    """A sailor's chest of three drawers painted sea blue, brass on its corners, a lock on each drawer and a
    rope handle at each end; `out` is the drawer standing open and empty (0 to 2), or None."""
    image = canvas(30, 27)
    for row in range(4):
        inset = 2 - (row + 1) // 2
        rect(image, 2 + inset, 1 + row, 26 - 2 * inset, 1, "z" if row == 0 else "9")
    stamp(image, ("8z....9......8", "...98....9...."), 7, 2)
    rect(image, 2, 5, 26, 1, "z")
    rect(image, 2, 6, 26, 17, "7")
    rect(image, 26, 6, 2, 17, "i")
    for index in range(3):
        top = 7 + index * 5
        if out == index:
            continue
        rect(image, 4, top, 21, 4, "8")
        rect(image, 4, top, 21, 1, "9")
        rect(image, 4, top + 3, 21, 1, "7")
        stamp(image, ("9..9......8.7..9.8.7.",), 4, top + 2)
        for x in (7, 20):
            stamp(image, ("yt", "tB"), x, top + 1)
        stamp(image, ("yyt", "tpB"), 13, top + 1)
    if out is not None:
        top = 7 + out * 5
        rect(image, 3, top, 23, 4, "p")
        rect(image, 4, top + 2, 21, 2, "B")
        stamp(image, ("6B6B66B6B6BB6B6BB6BBb",), 4, top + 3)
        front = canvas(30, 27)
        rect(front, 2, top + 4, 25, 5, "9")
        rect(front, 2, top + 4, 25, 1, "z")
        rect(front, 2, top + 8, 25, 1, "7")
        rect(front, 25, top + 5, 2, 4, "7")
        for x in (6, 20):
            stamp(front, ("yt", "tB"), x, top + 6)
        stamp(front, ("yyt", "ypB", "ttB"), 13, top + 5)
        over(image, outline(front, "n"))
    for x, y in ((2, 5), (25, 5), (2, 20), (25, 20)):
        if out == 2 and y == 20:
            continue
        stamp(image, ("yyt", "ytB", "tBB") if x == 2 else ("ytB", "tBB", "BBb"), x, y)
    for x in (1, 28):
        stamp(image, ("5", "4", "5", "6") if x == 1 else ("6", "5", "6", "B"), x, 10)
    if out != 2:
        rect(image, 3, 23, 4, 2, "7")
        rect(image, 23, 23, 4, 2, "i")
    whole = canvas(30, 28)
    over(whole, outline(image, "n"), 0, 1)
    return whole


def nevera(load):
    """The tourists' cooler standing open: a white box with a blue band, its lid swung up behind it, and
    ice in it. The other frame is one wrapped fish, drawn up to four times in the box."""
    image = canvas(28, 24)
    if load:
        stamp(image, (".5TT..", "5T4455", "555T56", ".6556."), 4, 9)
        dot(image, 5, 10, "R")
        dot(image, 8, 11, "R")
        return outline(image, "p")
    for row in range(8):
        inset = 1 if row in (0, 7) else 0
        for col in range(inset, 22 - inset):
            key = "l" if row in (0, 1) or col <= 1 else ("i" if col >= 20 else ("U" if row == 7 else ("w" if row < 4 and col < 14 else "C")))
            dot(image, 3 + col, 1 + row, key)
    rect(image, 2, 9, 24, 5, "s")
    rect(image, 3, 9, 22, 1, "d")
    rect(image, 3, 10, 22, 4, "a")
    stamp(image, ("zw....zz....w....zw...", "wCz..wCCz.zwCz..zCCz..", "zCCzzCCzwzCCCzwzCzCCzz"), 3, 11)
    rect(image, 2, 14, 24, 9, "C")
    rect(image, 2, 14, 24, 1, "w")
    rect(image, 2, 15, 3, 8, "w")
    rect(image, 22, 14, 4, 9, "s")
    rect(image, 2, 17, 24, 3, "U")
    rect(image, 2, 17, 5, 3, "l")
    rect(image, 22, 17, 4, 3, "i")
    rect(image, 2, 22, 24, 1, "a")
    rect(image, 11, 16, 6, 3, "n")
    rect(image, 12, 16, 4, 2, "s")
    return outline(image, "n")


def jaba(load):
    """The bundle's cloth spread open: a checked tablecloth, its corners loose, its rope beside it; the
    other frame is one tied parcel, drawn up to four times on it."""
    image = canvas(28, 20)
    if load:
        stamp(image, ("..55.", ".5B5.", "5T4T5", "TTT55", "65556", ".666."), 5, 4)
        return outline(image, "p")
    left = (3, 2, 2, 3, 3, 3, 2, 2, 2, 1, 1, 1, 0, 1, 3, 6)
    right = (22, 24, 25, 25, 24, 24, 24, 25, 25, 25, 26, 26, 26, 25, 24, 21)
    for row in range(16):
        for col in range(left[row], right[row] + 1):
            slant = col + (row - 8) // 5
            a, b = (slant // 3) % 2, (row // 3) % 2
            key = "R" if a and b else ("1" if not a and not b else "2")
            if row > 13 or col > right[row] - 2:
                key = {"R": "r", "1": "5", "2": "3"}[key]
            dot(image, 1 + col, 2 + row, key)
    for x, y in ((8, 14), (9, 15), (18, 15), (19, 14), (24, 7), (4, 8)):
        dot(image, x, y, "3")
    lay(image, ("..tttt..", ".tB..Bt.", ".t....tt", "..tttt.B"), 18, 14, "p")
    return outline(image, "p")


def hueco(stash):
    """The pit the shovel-oar digs, seen from above, wide enough to lie low in: the sand in layers down its
    far wall and the dark below, the dug sand heaped behind it; holding something, a tied cloth shows."""
    image = canvas(28, 24)
    _spoil(image, 4, 12, (4, 5, 6, 6, 7, 7, 6, 7, 8, 9, 9, 10, 11, 11, 11, 10, 10, 9, 8, 8, 6, 5))
    _pit(image, 14, 15.4, 12.6, 7)
    if stash:
        lay(image, ("..4.5...", "...5....", ".WTTT5..", "WT4TT55.", "TTT5556.", ".556666."), 10, 14, "p")
    return outline(image, "p")


def nasa(state):
    """The fish trap: a long round-backed pot of laths on three hoops, rope netting and a small round mouth in
    its near end, a float tied on. Baited, a chunk hangs inside; full, a snapper or two; robbed, laths are broken."""
    image = canvas(34, 24)

    def arch(x):
        """The top of the near hoop over column x."""
        reach = 1 - ((x + 0.5 - 8.5) / 7.5) ** 2
        return 21 - round(15 * max(0.0, reach) ** 0.5)

    for x in range(1, 16):
        for step in range(17):
            for y in range(arch(x), 22):
                dot(image, x + step, y, "n")
    # what is inside, in the gaps of the laths
    if state == "baited":
        line(image, 21, 11, 21, 12, "4")
        stamp(image, ("mm.", "RmR", "RRr", "RR."), 20, 13)
    if state in ("full", "full_2"):
        stamp(image, ("..RRRR...R", "wRRmmmRRRR", "nRRmRRRrRR", ".rRRRrr..r"), 18, 16)
    if state == "full_2":
        stamp(image, ("..llll..l", "wlzzzllll", "nUllllUUU", "..UUU...U"), 19, 11)
    # laths along the back
    for x, y, light, dark in ((8, 6, "T", "6"), (13, 9, "5", "B"), (15, 15, "6", ""), (15, 20, "6", "B")):
        if y == 15 and state in ("full_2", "robbed"):
            continue
        rect(image, x, y, 31 - x + (1 if x > 10 else -4), 1, light)
        if dark:
            rect(image, x, y + 1, 31 - x + (1 if x > 10 else -4), 1, dark)
    if state == "robbed":
        rect(image, 19, 9, 6, 2, "n")
        for x, y, rows in ((18, 9, ("5.", "B5", ".B")), (24, 8, (".5", "5B", "B.")), (15, 15, ("665", "...")), (27, 14, (".566", "5...")), (20, 17, ("5..", ".6.", "..B"))):
            stamp(image, rows, x, y)
    # the near end: netting, the hoop, the mouth
    for x0, y0 in ((4, 10), (8, 7), (12, 9), (15, 14), (2, 15), (3, 20), (14, 20)):
        line(image, x0, y0, 8, 14, "B")
    for x0, y0, x1, y1 in ((4, 11, 7, 9), (7, 9, 11, 10), (3, 17, 4, 19), (13, 12, 13, 17)):
        line(image, x0, y0, x1, y1, "B")
    ellipse(image, 8.5, 14.5, 3.5, 3.5, "4")
    ellipse(image, 8.7, 14.7, 2.6, 2.6, "6")
    ellipse(image, 8.8, 14.8, 2, 2, "n")
    for shift, keys in ((16, "Bb"), (8, "6B"), (0, "T5")):
        for x in range(1 if shift == 0 else 9, 16):
            top = arch(x)
            low = 21 if x in (1, 15) else (arch(x - 1) if x < 9 else arch(x + 1) if x < 15 else 21)
            for y in range(top, max(top + 1, low)):
                dot(image, x + shift, y, keys[0] if x < 12 else keys[1])
    rect(image, 1, 21, 15, 1, "6")
    for x, y in ((1, 20), (15, 20), (23, 20), (31, 20)):
        stamp(image, ("4", "T"), x, y)
    # the float and its line
    line(image, 17, 6, 22, 4, "4")
    lay(image, (".RR.", "RRrp", "WWWT", "RRrp", ".rr."), 22, 1, "p")
    return outline(image, "p")


# --- marks and signs ------------------------------------------------------------------------------

def bottle_wreck():
    """What the sea left of the bottle's boat: a keel and its ribs standing out of the sand, a plank fallen
    from it, and a pole with a red rag that somebody planted there."""
    image = canvas(44, 40)
    # the keel's end and the far ribs
    for x, top, lean in ((10, 21, -2), (17, 19, -1), (31, 19, 1), (37, 22, 2)):
        line(image, x, 32, x + lean, top + 1, "b")
        line(image, x + 1, 32, x + 1 + lean, top, "B")
    _heap(image, 22, 35, 21, 4.5, 61)
    rect(image, 4, 31, 36, 2, "B")
    rect(image, 4, 31, 36, 1, "6")
    stamp(image, ("..p......p......p......p......p.....",), 4, 32)
    # the near ribs, bent like fingers
    for x, height, bend in ((6, 13, -3), (13, 15, -3), (27, 16, 3), (34, 13, 3)):
        piece = canvas(44, 40)
        for step in range(height):
            t = step / (height - 1)
            at = x + round(bend * t * t * 1.4)
            stamp(piece, ("5B" if step < height - 2 else "TB",), at, 34 - step)
            if noise(step, x) < 0.25:
                dot(piece, at, 34 - step, "6")
        over(image, outline(piece, "p"))
    for x in (4, 12, 25, 33):
        stamp(image, ("..SS..", "S55tt6"), x, 34)
    lay(image, ("55554......", "..666655545", "......BBB66"), 28, 35, "p")
    # the pole and its rag
    post(image, 20, 2, 3, 34, PINE, 4)
    stamp(image, (".S5t.", "S55t6"), 19, 35)
    lay(image, ("RRR.......", "RRRRRR..RR", "RrRRRRRRRr", "rrRRrRRRr.", "..rRRrrRr.", "....rr.r.."), 23, 3, "p")
    stamp(image, ("4T5", "565"), 20, 5)
    return outline(image, "p")


def stake():
    """The mark of a thing to be built: a plot of sand pegged out with string, and a rag on its tallest peg."""
    image = canvas(28, 22)
    for x, top, foot in ((6, 1, 12), (20, 7, 12), (24, 13, 20), (2, 13, 20)):
        piece = canvas(28, 22)
        rect(piece, x, top, 2, foot - top, "5")
        rect(piece, x + 1, top, 1, foot - top, "B")
        rect(piece, x, top, 2, 1, "T")
        over(image, outline(piece, "p"))
    lay(image, ("RRRR.RR", "RrRRRRr", "rrRRrRr", ".r..r.."), 9, 1, "p")
    for x0, y0, x1, y1 in ((7, 9, 20, 9), (3, 16, 24, 16), (6, 9, 2, 15), (21, 9, 25, 15)):
        thin(image, x0, y0, x1, y1)
    return image


def sign_post():
    """The notice board: two boards nailed on a post, words cut and inked across them."""
    image = canvas(26, 28)
    post(image, 11, 12, 4, 15, PINE, 6)
    for row, (left, right) in enumerate(((3, 22), (2, 23), (2, 24), (2, 23), (3, 23), (2, 22), (1, 23), (2, 23), (2, 24), (2, 23), (2, 22), (3, 22))):
        for col in range(left, right + 1):
            key = "T" if row in (0, 6) else ("p" if row == 5 else ("B" if row in (4, 11) else ("6" if col > 20 or noise(col // 4, row, 12) < 0.18 else "5")))
            dot(image, col, 2 + row, key)
    stamp(image, ("pp.ppp.pp.ppp", ".............", "ppp.p.ppp...."), 6, 4)
    stamp(image, ("pppp.pp.ppp", "...........", "pp.ppp....."), 6, 9)
    for x, y in ((4, 5), (21, 5), (4, 11), (21, 11)):
        dot(image, x, y, "d")
    line(image, 11, 14, 14, 14, "p")
    stamp(image, (".S55t.", "S55tt6"), 10, 26)
    return outline(image, "p")


def sign_sticks():
    """Two sticks tied in a cross and planted in the sand."""
    image = canvas(22, 27)
    _heap(image, 11, 23.5, 9, 3, 71)
    piece = canvas(22, 27)
    for y in range(2, 24):
        stamp(piece, ("TB" if noise(y // 3, 5) < 0.3 else "5B",), 10 if y < 13 else 11, y)
    over(image, outline(piece, "p"))
    piece = canvas(22, 27)
    for x in range(3, 20):
        stamp(piece, ("T" if noise(x // 3, 9) < 0.4 else "5", "B"), x, 9 - (x > 7) - (x > 14))
    over(image, outline(piece, "p"))
    lay(image, ("4.T4", ".44.", "T4T5", "4.54"), 9, 7, "p")
    line(image, 13, 12, 14, 15, "T")
    stamp(image, (".S5t.", "S55tt"), 9, 23)
    return outline(image, "p")


PATRIA = (
    "www.www.www.www..w.www",
    "w.w.w.w..w..w..w.w.w.w",
    "www.www..w..www..w.www",
    "w...w.w..w..w.w..w.w.w",
    "w...w.w..w..w..w.w.w..",
)


def sign_slogan():
    """A piece of a wall that shouted, as high as a person's waist: grey block with the paint of a slogan on a
    red band, its last letter broken off with the wall, iron sticking out, and something added in charcoal."""
    image = canvas(32, 22)
    top = (10, 8, 7, 6, 4, 4, 3, 3, 2, 3, 3, 2, 2, 1, 2, 2, 1, 2, 2, 3, 3, 4, 4, 5, 7, 9, 11, 13)
    for col, high in enumerate(top):
        for y in range(high, 20):
            key = "E" if y == high else ("F" if y < high + 2 else "E")
            if 6 <= y <= 13:
                key = "R" if y == 6 else "r"
            elif y > 17 and noise(col // 2, y, 3) < 0.4:
                key = "F"
            elif noise(col // 3, y // 2, 8) < 0.16:
                key = "F"
            if col > 23:
                key = {"E": "F", "F": "a", "r": "p", "R": "r"}[key]
            dot(image, 2 + col, y, key)
    stamp(image, PATRIA, 4, 8)
    for x, y in ((8, 9), (17, 12), (22, 8)):
        dot(image, x, y, "2")
    stamp(image, ("n.n.nn..n.nn.n.nn", ".n..n.nn..n.nn..n"), 6, 16)
    for x, y, d in ((9, 2, -2), (28, 6, 2)):
        line(image, x, y + 2, x + d // 2, y - 1, "3")
    stamp(image, (".Fa.", "FEFa"), 1, 18)
    stamp(image, ("aFd", "FFa"), 27, 18)
    return outline(image, "q")


OJO = (
    ".RRR...RRR..RRR..RR",
    "RR.RR...RR.RR.RR.RR",
    "R...R...R..R...R.RR",
    "R...R...R..R...R.R.",
    "RR.RR.R.RR.RR.RR...",
    ".RRR..RRR...RRR..R.",
)


def sign_pintada():
    """A plate of whitewashed tin propped on the deck, a warning daubed on it in red paint that ran."""
    image = canvas(26, 21)
    for row in range(16):
        for col in range(23):
            if (row, col) in ((0, 0), (15, 22), (0, 22), (1, 22)):
                continue
            key = "w" if row == 0 or col == 0 else ("s" if row == 15 or col == 22 else "C")
            if noise(col // 3, row // 2, 9) < 0.08:
                key = "s"
            dot(image, 1 + col, 2 + row, key)
    for x, y in ((2, 15), (21, 14)):
        stamp(image, ("o3", "3b"), x, y)
    stamp(image, OJO, 3, 4)
    for x, y, long in ((11, 10, 2), (20, 10, 1)):
        line(image, x, y, x, y + long, "r")
    stamp(image, ("rr.rrr.rrrr.rr", "..............", ".rrrr.rr.rrr.."), 6, 13)
    for x in (4, 19):
        rect(image, x, 18, 3, 2, "B")
        rect(image, x, 18, 1, 2, "6")
    return outline(image, "n")


def sign_radio():
    """A dead Russian radio on a crate: wood sides, a cloth front, a dial and a bent aerial."""
    image = canvas(26, 28)
    line(image, 18, 4, 21, 0, "C")
    line(image, 19, 4, 22, 0, "a")
    # the crate
    rect(image, 2, 17, 22, 10, "b")
    for y in (17, 21, 24):
        rect(image, 2, y, 22, 2 + (y == 21), "6")
        rect(image, 2, y, 22, 1, "5")
        rect(image, 2, y + 1 + (y == 21), 22, 1, "B")
    for x in (2, 21):
        rect(image, x, 17, 3, 10, "B")
        rect(image, x, 17, 1, 10, "6")
        dot(image, x + 1, 18, "d")
        dot(image, x + 1, 25, "d")
    stamp(image, ("pp.p.pp.ppp",), 7, 22)
    rect(image, 4, 15, 18, 2, "5")
    # the set: a grey case, a chrome grille, a dial with its needle, two knobs and a handle
    for row in range(11):
        for col in range(18):
            if (row, col) in ((0, 0), (0, 17)):
                continue
            key = "s" if row == 0 or col == 0 else ("D" if row == 10 or col > 15 else "d")
            dot(image, 4 + col, 5 + row, key)
    rect(image, 6, 7, 9, 7, "n")
    for y in (7, 9, 11, 13):
        rect(image, 6, y, 9, 1, "C" if y == 7 else "s")
    rect(image, 16, 7, 5, 3, "4")
    rect(image, 16, 7, 5, 1, "W")
    line(image, 19, 7, 19, 9, "R")
    stamp(image, ("sa.sa", "aD.aD"), 16, 11)
    rect(image, 5, 4, 16, 1, "C")
    rect(image, 5, 5, 16, 1, "s")
    return outline(image, "p")


def sign_boya():
    """The weather buoy's mast: yellow with an orange shaded side, its dark lamp in a cage on top, the board
    with the fishermen's channel, and rungs down to a steel foot."""
    image = canvas(26, 40)
    for y in range(9, 36):
        stamp(image, ("yyto" if y % 9 else "ttoB",), 11, y)
    stamp(image, ("33", "3b", "3.", "o."), 12, 27)
    dot(image, 11, 32, "3")
    # the lamp
    line(image, 13, 0, 13, 2, "s")
    stamp(image, ("..ssss..", ".CsaadD.", ".iUiiin.", ".iliiin.", ".iliiin.", ".iiiiin.", "CssaadDD", ".sadDD.."), 9, 2)
    # the board
    rect(image, 2, 12, 22, 13, "C")
    rect(image, 2, 12, 22, 1, "w")
    rect(image, 2, 12, 1, 13, "w")
    rect(image, 23, 13, 1, 12, "s")
    rect(image, 2, 24, 22, 1, "s")
    stamp(image, (
        "RRRR..RRRR",
        "RR....R..R",
        "RRRR..RRRR",
        "RRRR..RRRR",
        "R..R..R..R",
        "R..R..R..R",
        "RRRR..RRRR"), 8, 14)
    line(image, 6, 22, 19, 22, "a")
    for x, y in ((3, 13), (22, 13), (3, 23), (22, 23)):
        dot(image, x, y, "3")
    stamp(image, ("...ssss...", ".sCsaadDd.", "sssaaaddDD"), 8, 35)
    return outline(image, "n")


def sign_pilote():
    """A concrete piling of a bridge that is gone: its broken head with two rods, the Office of Shore
    Affairs' board bolted to it, streaks of rust, and weed at the waterline."""
    image = canvas(26, 40)
    line(image, 9, 0, 10, 5, "3")
    line(image, 15, 1, 14, 5, "3")
    line(image, 16, 1, 18, 1, "3")
    head = (4, 3, 3, 3, 4, 3, 3, 4, 5, 6, 6, 7)
    for col, high in enumerate(head):
        for y in range(high, 39):
            key = "E" if col < 3 else ("F" if col < 7 else ("a" if col < 10 else "d"))
            if y == high:
                key = "W" if col < 7 else "E"
            elif noise(col // 2, y // 3, 6) < 0.14:
                key = {"E": "F", "F": "a", "a": "d", "d": "D"}[key]
            if y > 33:
                key = {"E": "a", "F": "d", "a": "d", "d": "D", "W": "a"}[key]
            dot(image, 7 + col, y, key)
    stamp(image, ("e.v.e..v.e..", "eevveeevveev", "vevvvevvvvvq", ".v..v.vv.v.q"), 7, 32)
    # the board
    rect(image, 2, 10, 22, 14, "C")
    rect(image, 2, 10, 22, 1, "w")
    rect(image, 2, 10, 22, 4, "r")
    rect(image, 2, 10, 22, 1, "R")
    stamp(image, ("w.ww.www.w.ww.w",), 5, 12)
    stamp(image, ("dddd.ddd.dddd.dd", "................", "ddd.ddddd.ddd...", "................", "dddd.dd.dddd.ddd"), 5, 16)
    rect(image, 23, 11, 1, 13, "s")
    rect(image, 2, 23, 22, 1, "s")
    for x in (3, 22):
        dot(image, x, 11, "C")
        dot(image, x, 22, "3")
    for x, y, long in ((3, 23, 1), (22, 23, 1), (9, 24, 5), (15, 24, 3)):
        line(image, x, y, x, y + long, "3")
    return outline(image, "n")


def mojon():
    """The cairn: flat stones stacked by hand on a boulder, no two alike, a red rag knotted round its waist
    and a long stone on top that points."""
    image = canvas(30, 38)
    stones = ((15, 33.5, 13, 3.6, "daFE"), (14, 28, 10, 3, "DdaF"), (16, 23.6, 8.6, 2.6, "daFE"), (14, 19.4, 7, 2.5, "aFEW"), (15.6, 15.6, 6, 2.3, "DdaF"),
              (14, 12, 5, 2.1, "daFE"), (15.4, 8.6, 3.8, 2, "aFEW"), (16.5, 5, 7.5, 1.9, "daFE"))
    for index, (cx, cy, rx, ry, ramp) in enumerate(stones):
        piece = canvas(30, 38)
        for y in range(38):
            for x in range(30):
                nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
                if abs(nx) ** 3 + abs(ny) ** 3 > 1:
                    continue
                key = ramp[3] if ny < -0.35 and nx < 0.6 else (ramp[2] if ny < 0.25 and nx < 0.7 else (ramp[1] if ny < 0.7 else ramp[0]))
                if noise(x // 3, y, index) < 0.12:
                    key = ramp[max(0, ramp.index(key) - 1)]
                dot(piece, x, y, key)
        over(image, outline(piece, "D"))
    stamp(image, ("e.", "ve", "vv"), 4, 32)
    stamp(image, ("v.e", "vev"), 20, 33)
    lay(image, ("rRRRRRRRRRRRr", ".rrRrRRRrrrrr"), 8, 18, "n")
    lay(image, (".RR", "RRR", "RRr", "Rr.", "RR.", ".r."), 20, 19, "n")
    return outline(image, "n")


def decor_post():
    """The mooring post the raft was tied to: a thick grey stake with a split head, turns of rope round it
    and the cut end hanging."""
    image = canvas(22, 28)
    for col, key in enumerate("EEFFad"):
        for y in range(3 if col in (1, 2) else (2 if col > 3 else 4), 27):
            tone = key
            if noise(col, y // 5, 3) < 0.22:
                tone = {"E": "F", "F": "a", "a": "d", "d": "D"}[key]
            if y > 22:
                tone = {"E": "a", "F": "d", "a": "D"}.get(tone, "D")
            dot(image, 7 + col, y, tone)
    stamp(image, ("W..W4F", "WW.EFa"), 7, 2)
    line(image, 10, 3, 10, 8, "D")
    rope = canvas(22, 28)
    for turn, y in enumerate((10, 12, 14)):
        for col in range(8):
            dot(rope, 6 + col, y, "tS"[(col + turn) % 3 == 0] if col < 6 else "6")
            dot(rope, 6 + col, y + 1, "b" if col % 3 else "B")
    for step, (x, y) in enumerate(((13, 15), (14, 16), (15, 17), (15, 18), (15, 19), (15, 20), (14, 21), (14, 22))):
        stamp(rope, ("tB" if step % 2 else "S6",), x, y)
    stamp(rope, ("t.S", "S.t"), 13, 23)
    over(image, outline(rope, "p"))
    stamp(image, ("e.v", "vev"), 8, 24)
    return outline(image, "n")


def tide_mark():
    """The tide staff: a painted board in red and white steps bolted to a stake among the rocks, a notch at
    the turn of the tide. The game draws the water on its face (TideKeeper)."""
    image = canvas(20, 32)
    post(image, 12, 2, 3, 27, PINE, 8)
    rect(image, 6, 3, 6, 25, "C")
    rect(image, 6, 3, 1, 25, "w")
    rect(image, 11, 3, 1, 25, "s")
    for y in (6, 12, 18, 24):
        rect(image, 6, y, 6, 3, "R")
        rect(image, 11, y, 1, 3, "r")
    rect(image, 5, 15, 11, 1, "n")
    for y in (4, 26):
        dot(image, 8, y, "3")
    stamp(image, ("...FEE......aFa.", ".FEEFFa.eveFEFad", "FEFFaaddvvFFFadd", "aaadddDDDvaadddD"), 2, 27)
    stamp(image, ("e.", "ve", "v."), 6, 25)
    return outline(image, "n")


def rumbo_post(right):
    """The heading post at a fork: a plank cut to an arrow and nailed on a stake, scratched with chalk, a red
    rag knotted under it. It points left for the first way on, right for the second."""
    image = canvas(30, 32)
    post(image, 13, 4, 4, 27, PINE, 2)
    board = canvas(30, 32)
    rows = []
    for row in range(11):
        reach = min(row, 10 - row)
        tip = 1 + max(0, 5 - reach)
        rows.append((tip, 26 if 2 <= row <= 8 else -1))
    for row, (tip, tail) in enumerate(rows):
        for col in range(tip, 28):
            head = col < 9
            if not head and tail < 0:
                continue
            if col > 25 and (row + col) % 3 == 0:
                continue
            top = row <= 2 and (not head or row == 0 or col <= tip + 1)
            key = "T" if row == (2 if not head else 0) or (head and row < 5 and col <= tip) else ("B" if row == 8 and not head or (head and row > 5 and col <= tip + 1) or row >= 9 else "5")
            if key == "5" and noise(col // 5, row, 6) < 0.25:
                key = "6"
            at = 28 - col if right else col
            dot(board, at, 5 + row, key)
    chalk = ("w.w.w..w", ".w...w.w", "w.ww..w.")
    stamp(board, chalk, 13, 9)
    for x in (13, 16):
        dot(board, x, 8, "d")
        dot(board, x, 12, "d")
    over(image, outline(board, "n"))
    lay(image, ("rRRRr", ".rRr.", "RR.RR", "Rr..R", "R...r"), 12, 18, "n")
    stamp(image, (".S55t.", "S55ttt"), 12, 30)
    return outline(image, "n")


def manual_stand(pages, done=False):
    """The soaked manual on a flat rock: its open covers with the pages found so far laid in them, held down
    by a stone; put together, it is shut and tied with cord."""
    image = canvas(30, 22)
    ellipse(image, 15, 14.5, 14, 6.5, "d")
    ellipse(image, 15, 12.6, 14, 6.4, "a")
    ellipse(image, 14.5, 12, 13, 5.6, "F")
    stamp(image, ("....EEEEE", "..EEE....", "EEE......", "E........"), 3, 8)
    stamp(image, ("dD.", ".dD"), 19, 18)
    stamp(image, ("e.v", "vev"), 3, 17)
    if done:
        lay(image, ("..mPPPPPPPPPPPP..", ".mPPPPPPPPPPPPPi.", "mPPPPPPPPPPPPPPi.", "iiiiiiiiiiiiiiii.", "CwwCwwwCwwCwwwCsi", "sCCCCCsCCCCCCssi.", "iiiiiiiiiiiiiii.."), 7, 5, "n")
        for step, row in enumerate(range(5, 12)):
            stamp(image, ("4T",), 15 - (step // 2 if step < 3 else 1), row)
        lay(image, ("4.4", ".T.", "4.4"), 14, 4, "p")
        return outline(image, "n")
    # the covers, open flat
    lay(image, ("..PPPPPPPnPPPPPPPP.", ".mPPPPPPPnPPPPPPPP.", ".PPPPPPPPnPPPPPPPi.", "mPPPPPPPPnPPPPPPPPi", "PPPPPPPPPnPPPPPPPPi", "iiiiiiiiiniiiiiiiii"), 6, 7, "n")
    if pages >= 1:
        lay(image, (".wwwwwww", ".waaawaC", "wwwwwwwC", "waaaaaCs"), 7, 7, "i")
    if pages >= 2:
        lay(image, ("wwwwwwC.", "waawaaC.", "wwwwwwwC", "CaaaawCs"), 16, 7, "i")
    if pages >= 3:
        lay(image, ("4WWWWWW4", "WWrWWWWT", "WrrrWddT", "TUUUUTT5"), 12, 9, "i")
    lay(image, (".EEF.", "EEFFa", "FFaad"), 21, 5, "n")
    return outline(image, "n")


def manual_page():
    """One loose sheet of the manual, wet and curling: lines of print and a drawing of a raft whose ink ran."""
    image = canvas(18, 16)
    stamp(image, (
        "...wwwwwwwwCC.",
        "..wwwwwwwwwwCs",
        "..waaawaaaawC.",
        ".wwwwwwwwwwwC.",
        ".waaaawaaawCC.",
        ".wwwwwUwwwwC..",
        "wwwwwUUUwwwC..",
        "wwwiiiiiiiwC..",
        "wCwCUiUiUwCs..",
        "CCwwwUwwwCCs..",
        ".sCCCCCwwCs...",
        "...sssCCCs...."), 2, 2)
    return outline(image, "n")


def _board(state):
    """One rider's board on the crossing, nose north: a long pine board with a stringer down it, a stick of a
    mast on its rail and a tarp sail beside the rider; worn, the sail is patched and torn; breaking, the board
    is split and the mast snapped."""
    image = canvas(32, 48)
    for y in range(1, 47):
        t = (y - 1) / 45
        half = 5.6 * (max(0.0, 1 - (1 - t * 2.6) ** 2) ** 0.5 if t < 0.38 else (1 - 0.35 * ((t - 0.38) / 0.62) ** 3))
        if t > 0.95:
            half *= 0.7
        left, right = round(12 - half), round(12 + half)
        for x in range(left, right):
            key = "T" if x < left + 2 else ("6" if x >= right - 2 else "5")
            if x in (11, 12):
                key = "B" if x == 11 else "6"
            elif noise(x // 2, y // 6, 4) < 0.12:
                key = "t"
            dot(image, x, y, key)
    for y in (6, 7, 38, 39):
        for x in range(32):
            if key_at(image, x, y) in "T56t":
                dot(image, x, y, "R" if y in (6, 38) else "r")
    if state != "whole":
        stamp(image, ("n...", ".nn.", "..n."), 7, 14)
        stamp(image, ("tt.", ".6t"), 13, 34)
    if state == "breaking":
        for x, y in ((7, 33), (8, 34), (9, 33), (10, 32), (11, 33), (12, 34), (13, 35), (14, 34), (15, 33), (16, 34)):
            dot(image, x, y, "n")
            dot(image, x, y + 1, "b" if x % 2 else "n")
    else:
        sail = canvas(32, 48)
        for y in range(4, 31):
            wide = round((y - 3) * 0.5) if y < 27 else round(12 - (y - 26) * 2.2)
            for x in range(17, 17 + wide):
                dot(sail, x, y, "l" if x < 17 + max(1, wide * 0.35) else ("i" if x > 17 + wide - 2 else "U"))
        line(sail, 18, 14, 25, 24, "l")
        line(sail, 18, 23, 27, 26, "i")
        if state == "worn":
            stamp(sail, ("4T54", "TT5T", "5555"), 20, 19)
            for x, y in ((28, 24), (28, 25), (27, 25), (27, 26), (28, 26), (26, 26), (27, 27), (25, 27), (26, 27), (28, 23), (27, 24)):
                sail.set(x, y, (0, 0, 0, 0))
            line(sail, 19, 11, 20, 13, "n")
        over(image, outline(sail, "q"))
    piece = canvas(32, 48)
    top = 23 if state == "breaking" else 2
    rect(piece, 15, top, 1, 33 - top, "5")
    rect(piece, 16, top, 1, 33 - top, "b")
    if state == "breaking":
        stamp(piece, ("5.",), 15, 22)
    over(image, outline(piece, "q"))
    stamp(image, ("4T45", "T556"), 14, 31)
    if state == "breaking":
        lay(image, ("Ul.", "UUl", ".Ui", "..U"), 17, 27, "q")
    return outline(image, "q")


DOMINO = ("wwwwwwCCCCC", "wnwnwDCnCnC", "wwnwwDCCCCC", "wnwnwDCnCnC", "CCCCCDsssss")


def board(state):
    """The board with its hull in the middle of the frame, where its rider sits; the sail goes out to the east."""
    image = canvas(40, 48)
    over(image, _board(state), 8, 0)
    return image


def domino_box(opened):
    """A strongbox whose lock is a domino, five and four; open, the lid is up and the tiles show in it."""
    image = canvas(26, 24)
    if opened:
        rect(image, 2, 2, 22, 7, "b")
        rect(image, 2, 2, 22, 1, "6")
        rect(image, 4, 4, 18, 4, "e")
        rect(image, 4, 4, 18, 1, "q")
        rect(image, 2, 9, 22, 5, "n")
        stamp(image, ("..ww.......ww.....", "..wnC.wwwC.wC..wC.", "ww.CC.nwnC.nC.wnC.", "nwCwwwwwnwCwCwCwCC"), 4, 10)
    else:
        for row, key in enumerate("T5565"):
            inset = 1 if row == 0 else 0
            for col in range(inset, 22 - inset):
                tone = "6" if key == "5" and noise(col // 5, row, 4) < 0.25 else key
                dot(image, 2 + col, 8 + row, "B" if col > 18 and tone in "56" else tone)
        rect(image, 2, 13, 22, 1, "p")
    rect(image, 2, 14, 22, 9, "B")
    rect(image, 2, 14, 22, 1, "6")
    rect(image, 2, 18, 22, 1, "b")
    rect(image, 2, 22, 22, 1, "b")
    rect(image, 21, 14, 3, 9, "b")
    for x, y in ((2, 14), (21, 14), (2, 20), (21, 20)) if opened else ((2, 8), (21, 8), (2, 20), (21, 20)):
        stamp(image, ("ssa", "sad", "add"), x, y)
    if opened:
        lay(image, ("ss", "sd"), 12, 14, "p")
    else:
        lay(image, DOMINO, 7, 13, "n")
    return outline(image, "p")


def tendedero(what):
    """The drying rack: two forked sticks planted in the sand and a line sagging between them. The other two
    frames are one split fish on its hook, raw and dried, drawn up to four times along the line."""
    image = canvas(44, 30)
    if what == "rack":
        for x in (4, 38):
            piece = canvas(44, 30)
            stamp(piece, ("5....5", "B5..6B", ".B56B."), x - 2, 1)
            for y in range(4, 28):
                stamp(piece, ("TB" if noise(y // 3, x) < 0.35 else "5B",), x, y)
            dot(piece, x + 1, 12, "b")
            dot(piece, x, 19, "6")
            stamp(piece, (".S5t.", "S55tt"), x - 2, 27)
            over(image, outline(piece, "p"))
            stamp(image, ("44", "TT"), x, 6)
        for x0, y0, x1, y1 in ((5, 6, 13, 8), (13, 8, 31, 8), (31, 8, 39, 6)):
            thin(image, x0, y0, x1, y1)
        return image
    raw = what == "raw"
    rows = (".4.", ".4.", "sCa", "CnCa", "wCsa", "RmRa", "RmRa", "wmRa", "wCsa", ".Ca.", ".a..", "s.a.", "ss.a") if raw else (
        ".4.", ".4.", "6tB", "tn6B", "5t6B", "3536", "B5b3", "353B", "5t6B", ".6B.", ".B..", "6.B.", "66.B")
    lay(image, rows, 8, 7, "n" if raw else "p")
    return outline(image, "n" if raw else "p")


def promise_candle(lit):
    """Where a promise is made: a saint's candle in red glass and two stubs melted on a dish, with coins
    round it; lit, all three burn."""
    image = canvas(24, 22)
    ellipse(image, 12, 17.6, 11, 3.8, "a")
    ellipse(image, 12, 16.6, 11, 3.6, "C")
    ellipse(image, 11.5, 16.3, 9, 2.6, "s")
    stamp(image, ("WWW.", "4WWT", "W4WTT"), 3, 15)
    lay(image, ("wW", "WT", "WT", "WT"), 4, 12, "p")
    lay(image, ("wWT", "WWT", "WWT", "W4T", "WWT", "4WT"), 16, 10, "p")
    lay(image, ("4WWWT", "RmRRr", "mWWRr", "RWWRr", "mRRRr", "RRRRr", "RRRrp", "RRrrp", "rrrpp"), 9, 8, "p")
    for x, y in ((2, 17), (14, 18), (19, 17)):
        stamp(image, ("yt", "tB"), x, y)
    for x, y in ((4, 10), (11, 6), (17, 8)):
        dot(image, x, y + 1, "p")
        if lit:
            lay(image, (".y", "yw", "ow") if x != 11 else (".y.", "ywy", "owo"), x - (1 if x != 11 else 1), y - 2, "p")
    return outline(image, "n")


def rite_flowers(laid):
    """The shore's wild flowers, a tuft of them in bloom; and one long-stemmed flower laid down beside it."""
    image = canvas(28, 21)
    if laid:
        line(image, 13, 18, 20, 16, "G")
        line(image, 13, 19, 20, 17, "e")
        stamp(image, ("g.", "GG"), 15, 15)
        lay(image, (".mRR.", "mRRRr", "RRyRr", "rRRrr", ".rrr."), 20, 13, "p")
        return outline(image, "n")
    for x0, y0, x1, y1, key in ((9, 18, 3, 10, "e"), (9, 18, 9, 5, "G"), (10, 18, 16, 8, "G"), (9, 18, 1, 15, "G"), (10, 18, 18, 14, "e")):
        line(image, x0, y0, x1, y1, key)
        line(image, x0 + 1, y0, x1 + 1, y1, "e")
    stamp(image, ("..g......", ".gG..g.G.", "GGe.gGGe.", ".GeGGGeeG", "..eGGeee.", "...veev.."), 5, 13)
    for x, y, light, dark, heart in ((1, 6, "R", "r", "y"), (7, 1, "w", "C", "y"), (14, 4, "m", "P", "y")):
        lay(image, ("." + light + light + ".", light + heart + heart + light, light + heart + heart + dark, "." + dark + dark + "."), x, y, "p")
    for x, y, light, dark in ((17, 12, "y", "o"), (1, 13, "w", "C")):
        lay(image, (light + light, light + dark), x, y, "p")
    return outline(image, "n")


def cama(slept):
    """The family's bed, long enough to lie in: a low wooden cot, a striped mattress, a pillow and a folded
    sheet, the mosquito net knotted up on its string; slept in, the net comes down over the sleeper."""
    image = canvas(42, 40)
    for x in (4, 36):
        rect(image, x, 32, 3, 6, "b")
        rect(image, x, 32, 1, 6, "B")
    # head and foot boards, mattress, side rail
    rect(image, 2, 18, 3, 16, "B")
    rect(image, 2, 18, 1, 16, "6")
    rect(image, 37, 22, 3, 12, "b")
    rect(image, 37, 22, 1, 12, "B")
    for row in range(9):
        for col in range(32):
            key = "w" if (col // 2) % 3 else "l"
            if row == 0:
                key = "w"
            elif row > 6:
                key = {"w": "C", "l": "U"}[key]
            dot(image, 5 + col, 21 + row, key)
    rect(image, 3, 30, 36, 3, "6")
    rect(image, 3, 30, 36, 1, "5")
    rect(image, 3, 32, 36, 1, "B")
    lay(image, (".wwwww.", "wwwwwwC", "wwwwwCC", "wwwwCCs", ".CCCss."), 6, 20, "a")
    if slept:
        for row in range(8):
            for col in range(24):
                swell = 20 + (1 if col < 4 or col > 19 else 0) + (1 if 8 < col < 12 else 0)
                if 22 + row - 1 >= swell + 0:
                    dot(image, 13 + col, 21 + row, "Y" if row == 0 or col < 2 else ("x" if row < 3 else ("Y" if row < 6 else "e")))
        for col in range(6, 20):
            dot(image, 13 + col, 20, "x")
        stamp(image, (".bbb.", "bpbb3", "pbb22", ".b222"), 8, 19)
    else:
        rect(image, 26, 21, 10, 8, "Y")
        rect(image, 26, 21, 10, 2, "x")
        rect(image, 26, 27, 10, 2, "e")
        line(image, 30, 21, 30, 28, "x")
    # the string and the net
    if not slept:
        lay(image, (".wC.", "wwCs", "RRRr", "wwCs", "wCws", "wCCs", ".wCs", ".wC.", "..C."), 19, 4, "n")
        outline(image, "n")
        thin(image, 20, 0, 20, 4, "n")
        return image
    foot = 33
    for x in range(1, 42):
        reach = (x - 21) / 20.0
        top = 3 + round(abs(reach) ** 1.5 * 17)
        for y in range(top, foot + (1 if x % 4 else 2)):
            t = (y - 3) / 30.0
            strand = round((x - 21) / max(0.12, t ** 0.6)) if t > 0 else 0
            if y <= top + 1 or x in (1, 2, 40, 41) or y == foot:
                dot(image, x, y, "w" if x < 26 else "C")
            elif strand % 5 == 0:
                dot(image, x, y, "C" if x < 26 else "s")
            elif not image.alpha(x, y):
                dot(image, x, y, "s" if x < 30 else "a")
    stamp(image, (".wwC.", "wwCCs", "RRRRr"), 19, 3)
    outline(image, "n")
    thin(image, 21, 0, 21, 3, "n")
    return image


def _crown(image, clumps, salt):
    """A head of leaves as clumps laid from the back forward: each one lit on its upper left, dark underneath
    where it hangs over the next, with a scalloped edge."""
    for index, (cx, cy, rx, ry, shade) in enumerate(clumps):
        for y in range(cy - ry - 1, cy + ry + 2):
            for x in range(cx - rx - 1, cx + rx + 2):
                nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
                turn = math.atan2(ny, nx)
                edge = 1.0 + 0.09 * math.sin(turn * 7 + index * 2 + salt)
                far = math.hypot(nx, ny)
                if far > edge:
                    continue
                grain = noise(noise(x // 2, y // 2) * 9999, salt + index)
                here = -0.55 * nx - ny - 0.25 * shade + (grain - 0.5) * 0.4
                key = "g" if here > 0.8 - 0.1 * shade else ("G" if here > 0.05 else ("e" if here > -0.4 else "v"))
                if far > edge - 1.4 / ry and ny > 0.2:
                    key = "v" if here > -0.9 and grain < 0.4 else "q"
                dot(image, x, y, key)


def hamaca_dura():
    """The camp in the hardwood: two old mahoganies with round heads, and a rotten net hammock slung between
    them, holes in it and its threads hanging, over dry leaves."""
    image = canvas(88, 72)
    for x, lean in ((18, 1), (64, -1)):
        for y in range(30, 70):
            wide = 6 if y < 61 else 6 + (y - 60) // 2
            left = x + (lean if y < 45 else 0) - (wide - 6) // 2
            for col in range(wide):
                key = "6" if col == 0 else ("B" if col < 3 else ("b" if col < wide - 1 else "p"))
                if key == "B" and noise(col, y // 4, x) < 0.35:
                    key = "b"
                elif key == "b" and noise(col, y // 3, x + 1) < 0.2:
                    key = "p"
                dot(image, left + col, y, key)
        stamp(image, ("6B", ".b"), x - 3, 68)
    for x0, y0, x1, y1 in ((21, 36, 13, 26), (22, 36, 29, 25), (67, 36, 60, 25), (68, 36, 76, 27)):
        line(image, x0, y0, x1, y1, "b")
        line(image, x0 + 1, y0, x1 + 1, y1, "B")
    crowns = canvas(88, 72)
    _crown(crowns, ((67, 10, 11, 8, 0), (56, 14, 9, 7, 0), (77, 15, 9, 7, 1), (64, 19, 10, 7, 0), (75, 24, 9, 7, 1),
                    (56, 25, 9, 6, 1), (66, 28, 8, 5, 2)), 3)
    _crown(crowns, ((20, 9, 11, 7, 0), (32, 14, 9, 7, 1), (10, 16, 8, 7, 0), (22, 19, 10, 7, 0), (34, 24, 8, 7, 2),
                    (12, 26, 9, 6, 0), (24, 28, 9, 5, 1)), 8)
    over(image, outline(crowns, "q"))
    for x in range(24, 65):
        t = (x - 24) / 40.0
        top = 42 + round(52 * t * (1 - t))
        deep = 2 + round(6 * (4 * t * (1 - t)) ** 0.8)
        for row in range(deep):
            if (44 <= x <= 49 and row > 2) or (56 <= x <= 58 and row > 3):
                continue
            net = (x + row * 2) % 4 == 0 or (x - row * 2) % 4 == 0
            key = "4" if row == 0 else ("5" if row == deep - 1 else ("T" if net else "B"))
            dot(image, x, top + row, key)
    for x in (18, 64):
        lay(image, ("4T4T4T4", "T5T5T5B"), x - (0 if x == 18 else 1), 41, "p")
    outline(image, "q")
    for x, y, long in ((45, 58, 4), (47, 58, 6), (57, 55, 6), (49, 59, 3)):
        thin(image, x, y, x, y + long, "p")
    for x, y, key in ((32, 68, "t"), (37, 69, "o"), (42, 67, "6"), (48, 69, "t"), (53, 68, "o"), (28, 69, "6")):
        lay(image, (key + key,), x, y, "p")
    return image


def refri():
    """The refrigerator that crossed floating: taller than a person's shoulder, a round-shouldered old one with
    its door hanging open, a note under a pineapple magnet, tins left on a shelf, rust and weed at its foot."""
    image = canvas(34, 39)
    for y in range(1, 37):
        inset = 2 if y == 1 else (1 if y == 2 else 0)
        for x in range(inset, 22 - inset):
            key = "w" if x < 2 or y < 3 else ("s" if x > 17 else "C")
            if x > 19:
                key = "a"
            dot(image, 11 + x, y, key)
    # the freezer door, with its handle, the magnet and the note
    rect(image, 11, 11, 22, 1, "d")
    rect(image, 11, 12, 22, 1, "s")
    stamp(image, ("sa", "ad", "ad", "ad", "dD"), 13, 5)
    stamp(image, ("WWWW4", "WddWT", "WWWW4", "WdddT", "44TT5"), 20, 6)
    lay(image, ("G.G", ".G.", "yty", "tyt"), 22, 2, "a")
    # the inside
    rect(image, 13, 13, 17, 20, "p")
    rect(image, 13, 13, 17, 1, "n")
    rect(image, 13, 13, 2, 20, "n")
    for y in (20, 26):
        rect(image, 13, y, 17, 1, "C")
        rect(image, 13, y + 1, 17, 1, "a")
    stamp(image, (".RR.", "CRRr", "sWWa", "sRRr", "CRRr"), 17, 15)
    stamp(image, (".aa..", ".CC..", "zCCs.", "zCCsa", "zLLKa"), 23, 15)
    stamp(image, ("oo.tt", "ortt6", "rr666"), 18, 23)
    stamp(image, ("sssssssssssss", "sCzCCzCCCzCCs", "sCCCzCCzCCCCa", "aaaaaaaaaaaaa"), 16, 28)
    # the door thrown open on its west side
    door = canvas(34, 39)
    polygon(door, [(1, 16), (10, 11), (11, 11), (11, 35), (1, 38)], "C")
    polygon(door, [(3, 17), (10, 14), (10, 33), (3, 36)], "s")
    line(door, 1, 16, 1, 37, "w")
    line(door, 1, 16, 10, 11, "w")
    for y in (22, 28, 34):
        line(door, 3, y + 1, 10, y - 2, "a")
        line(door, 3, y, 10, y - 3, "w")
    stamp(door, ("ee", "eG", "ee"), 5, 18)
    stamp(door, ("Rr", "WR", "Rr"), 7, 23)
    over(image, outline(door, "n"))
    # rust and weed
    rect(image, 11, 34, 22, 2, "s")
    for x, y, rows in ((29, 30, ("3o.", ".3o", "o33", "333")), (12, 33, ("o3.", "33o")), (29, 2, (".3", "o3")), (30, 17, ("3", "3", "o"))):
        stamp(image, rows, x, y)
    stamp(image, ("...e.....G....e...", ".e.eG..e.Ge..Ge.e.", "eGeveeveGeveeveGev"), 13, 35)
    return outline(image, "n")


# --- flat on the sand -----------------------------------------------------------------------------

STONES = (("EE.", "FFa", ".ad"), ("sC.", "asa", ".dD"), ("E.", "Fa"), ("sa", "dD"), ("EFa", "add"))


def pebbles():
    """Loose stones for the sand beside a straight edge of rock: west, east, north and south of a cell, each
    inside the four pixels the edge leaves."""
    image = canvas(64, 16)
    for kind, x, y in ((0, 0, 2), (3, 2, 6), (4, 0, 9), (2, 1, 13)):
        stamp(image, STONES[kind], x, y)
    for kind, x, y in ((1, 29, 1), (2, 28, 6), (0, 29, 9), (3, 28, 13)):
        stamp(image, STONES[kind], x, y)
    for kind, x, y in ((4, 33, 1), (2, 38, 0), (0, 41, 1), (3, 46, 1)):
        stamp(image, STONES[kind], x, y)
    for kind, x, y in ((0, 49, 13), (3, 53, 14), (1, 57, 12), (2, 62, 13)):
        stamp(image, STONES[kind], x, y)
    return image


def decor_rope():
    """The cut mooring line afloat: a loop of twisted rope and its frayed end, a ripple round it."""
    image = canvas(24, 16)
    path = [(1, 6), (3, 5), (5, 4), (8, 4), (10, 5), (11, 7), (10, 9), (8, 10), (6, 9), (6, 7), (8, 6), (11, 7), (14, 9), (17, 9), (19, 8)]
    for (x0, y0), (x1, y1) in zip(path, path[1:]):
        steps = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(steps):
            x, y = round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps)
            stamp(image, ("4" if (x + y) % 3 else "6", "6" if (x + y) % 3 else "B"), x, y)
    stamp(image, ("4.4.", "54..", ".4T4", "4..."), 19, 6)
    for x0, y0, x1, y1, key in ((2, 2, 8, 1, "z"), (9, 1, 12, 2, "w"), (13, 6, 16, 7, "z"), (4, 13, 10, 13, "z"), (11, 13, 15, 12, "w"), (17, 13, 21, 12, "z")):
        line(image, x0, y0, x1, y1, key)
    return image


def decor_drag():
    """The trough the raft left as it was dragged to the water: a groove across two cells, one row up for two
    along, its north side in shade and its south lip thrown up and lit, with crumbs of sand beside it. It is
    taller than its cell so that a run of pairs joins with no notch."""
    image = canvas(32, 24)
    for x in range(32):
        y = 17 - x // 2
        ragged = noise(x // 3, 2) < 0.4
        for row, key in enumerate("Z6tttS" + ("S" if ragged else "W")):
            if row == 0 and not ragged:
                continue
            if key == "t" and noise(x // 2, row, 4) < 0.3:
                key = "Z"
            dot(image, x, y + row, key)
        if noise(x // 2, 8) < 0.2:
            dot(image, x, y - 2, "Z")
    return image


PICTURES = {
    "workbench": lambda: sheet([workbench()]),
    "chest": lambda: sheet([chest(False), chest(True)]),
    "rain_catcher": lambda: sheet([rain_catcher(False), rain_catcher(True)]),
    "destilador": lambda: sheet([destilador(0, False), destilador(0, True), destilador(1, False), destilador(1, True), destilador(2, False)]),
    "caldero": lambda: sheet([caldero(level) for level in range(4)]),
    "buried_cache": lambda: sheet([buried_cache(False), buried_cache(True)]),
    "cave_cache": lambda: sheet([cave_cache(False), cave_cache(True)]),
    "cofre_capitan": lambda: sheet([cofre_capitan(out) for out in (None, 0, 1, 2)]),
    "nevera_abierta": lambda: sheet([nevera(False), nevera(True)]),
    "jaba_abierta": lambda: sheet([jaba(False), jaba(True)]),
    "hueco": lambda: sheet([hueco(False), hueco(True)]),
    "bottle_wreck": lambda: sheet([bottle_wreck()]),
    "stake": lambda: sheet([stake()]),
    "sign_post": lambda: sheet([sign_post()]),
    "sign_sticks": lambda: sheet([sign_sticks()]),
    "sign_slogan": lambda: sheet([sign_slogan()]),
    "sign_pintada": lambda: sheet([sign_pintada()]),
    "sign_radio": lambda: sheet([sign_radio()]),
    "sign_boya": lambda: sheet([sign_boya()]),
    "sign_pilote": lambda: sheet([sign_pilote()]),
    "mojon": lambda: sheet([mojon()]),
    "decor_post": lambda: sheet([decor_post()]),
    "tide_mark": lambda: sheet([tide_mark()]),
    "rumbo_post": lambda: sheet([rumbo_post(False), rumbo_post(True)]),
    "manual_stand": lambda: sheet([manual_stand(0), manual_stand(1), manual_stand(2), manual_stand(3), manual_stand(3, True)]),
    "manual_page": lambda: sheet([manual_page()]),
    "board": lambda: sheet([board(state) for state in ("whole", "worn", "breaking")]),
    "domino_box": lambda: sheet([domino_box(False), domino_box(True)]),
    "tendedero": lambda: sheet([tendedero(what) for what in ("rack", "raw", "dried")]),
    "promise_candle": lambda: sheet([promise_candle(False), promise_candle(True)]),
    "rite_flowers": lambda: sheet([rite_flowers(False), rite_flowers(True)]),
    "cama_familia": lambda: sheet([cama(False), cama(True)]),
    "hamaca_dura": lambda: sheet([hamaca_dura()]),
    "refri": lambda: sheet([refri()]),
    "pebbles": pebbles,
    "decor_rope": decor_rope,
    "decor_drag": decor_drag,
    "nasa": lambda: sheet([nasa(state) for state in ("empty", "baited", "full", "full_2", "robbed")]),
}
FLAT = ("pebbles", "decor_rope", "decor_drag")


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*", choices=[[], *PICTURES], default=[])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    for name in args.names or PICTURES:
        folder = "terrain" if name in FLAT else "structures"
        png.write_png(pathlib.Path(args.out) / folder / (name + ".png"), PICTURES[name]())
        print(f"trastos.py: {name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
