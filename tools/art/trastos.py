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

import paint  # noqa: E402
import png  # noqa: E402
from paint import dot, ellipse, key_at, line, noise, polygon, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"

# Ramps, dark to light: seam, shade, body, light, edge.
PINE = "pbB6t"

# The three colours a line is drawn in.
LINES = "npq"


class Picture(png.Image):
    """A picture that knows which of its pixels are a line drawn round something (`lines`), so that a dark
    part that reaches its edge is not taken for one, and the colour of its own line (`key`)."""

    __slots__ = ("lines", "key")

    def __init__(self, width, height):
        super().__init__(width, height)
        self.lines = set()
        self.key = "n"


def canvas(width, height):
    return Picture(width, height)


def over(image, top, x=0, y=0):
    """`top` laid on `image` at x, y, with what it knows of its lines."""
    paint.over(image, top, x, y)
    for yy in range(top.height):
        for xx in range(top.width):
            if top.alpha(xx, yy):
                (image.lines.add if (xx, yy) in top.lines else image.lines.discard)((x + xx, y + yy))
    return image


# --- shared pieces --------------------------------------------------------------------------------

def outline(image, key):
    """A closed 1 px line grown round what is drawn; a line that was there already gets no second one."""
    source = image.copy()
    image.key = key
    for y in range(image.height):
        for x in range(image.width):
            if source.alpha(x, y):
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if not (0 <= nx < image.width and 0 <= ny < image.height and source.alpha(nx, ny)):
                    continue
                if (nx, ny) not in image.lines or key_at(source, nx, ny) not in LINES:
                    dot(image, x, y, key)
                    break
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y) and not source.alpha(x, y):
                image.lines.add((x, y))
    return image


def edged(image):
    """What reaches the frame's edge has no room for a line round it: its last pixels are the line itself."""
    for y in range(image.height):
        for x in range(image.width):
            if (x in (0, image.width - 1) or y in (0, image.height - 1)) and image.alpha(x, y) and key_at(image, x, y) not in LINES:
                dot(image, x, y, image.key)
    return image


def sheet(frames, flat=False):
    """The frames side by side, each in a cell of the first one's size; what lies `flat` on the ground has no line."""
    width, height = frames[0].width, frames[0].height
    out = canvas(width * len(frames), height)
    for index, frame in enumerate(frames):
        over(out, frame if flat else edged(frame), index * width, 0)
    return out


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
    "...Cs.....",
    "..CCsa....",
    ".CCsa4....",
    "CCsad44...",
    "dsad.T44..",
    ".dD...T44.",
    ".......T44",
    "........T6",
)
SAW = (
    ".........bbb.",
    "wwwwwwwCbB.Bb",
    "CCCCCCCsbB.Bb",
    "sCCCCCCs.bbb.",
    "BsBsBsBsB....",
)
VISE = (
    "TTTTTTTTTTT",
    "55555555556",
    "55555555556",
    "55555555556",
    "55555555556",
    "55555555556",
    "66666666BBB",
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
    """A carpenter's bench of ship's boards: two long boards for a top with a hammer, a saw and a can of
    nails on it, a wooden vise on its front edge, and a shelf with two offcuts between its legs."""
    image = canvas(40, 30)
    # the shade under it, the shelf and its offcuts
    rect(image, 5, 18, 30, 8, "b")
    rect(image, 5, 26, 30, 2, "B")
    rect(image, 5, 26, 30, 1, "6")
    lay(image, ("TTTTTTTT", "55555556"), 23, 22, "p")
    lay(image, ("TTTTTTTTTTT", "55555555556"), 21, 24, "p")
    # the top: two boards and a front edge
    rect(image, 2, 7, 36, 10, "5")
    rect(image, 2, 7, 36, 1, "T")
    rect(image, 2, 12, 36, 1, "6")
    rect(image, 37, 8, 1, 9, "6")
    rect(image, 2, 17, 36, 3, "6")
    rect(image, 2, 17, 36, 1, "t")
    rect(image, 2, 19, 36, 1, "B")
    for x in (2, 33):
        rect(image, x, 20, 5, 9, "B")
        rect(image, x, 20, 1, 9, "6")
        rect(image, x + 4, 20, 1, 9, "b")
        rect(image, x, 20, 5, 1, "b")
    stamp(image, SAW, 20, 11)
    stamp(image, [row.replace(".", " ").translate({ord(key): "B" for key in "Csad4T6D"}) for row in HAMMER], 7, 8)
    stamp(image, HAMMER, 7, 7)
    lay(image, VISE, 9, 16, "p")
    for x, key in ((7, "C"), (8, "s"), (20, "s"), (21, "a")):
        lay(image, (key,), x, 20, "n")
    rect(image, 9, 20, 11, 1, "s")
    rect(image, 9, 21, 11, 1, "p")
    lay(image, ("wCs", "Csa", "sad"), 13, 19, "n")
    lay(image, TIN_CAN, 30, 3, "p")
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
    # the mouth, and what is in it: a chart, a green bottle, the glint of brass
    rect(image, 2, 12, 20, 5, "p")
    rect(image, 3, 12, 18, 5, "n")
    rect(image, 2, 12, 1, 5, "6")
    stamp(image, (
        "....WW............",
        "..WW4T..Ge....yy..",
        ".W4445..Ge..tyyot.",
        "W4WW45.eGee.tyott5",
        "4WW455.eGeeettoo55"), 3, 12)
    _chest_front(image, 2, 17, 20, 6)
    rect(image, 2, 17, 20, 1, "5")
    for x in (4, 17):
        _strap(image, x, [(y, 1 if y == 17 else 0) for y in range(17, 23)])
    lay(image, ("tppB", "tppB", ".tB."), 10, 18, "p")
    return outline(image, "p")


def rain_catcher(water):
    """A tarp slung by its corners from four sticks over a rusty drum, sagging to a hole in its middle; with
    `water` cups in the drum, water shines in the sag: a small pool, a wide one, and at three it is brimful."""
    image = canvas(32, 32)
    # the drum: three swells between two proud rims
    for row in range(15):
        proud = row in (4, 9, 14)
        for col in range(-1 if proud else 0, 16 if proud else 15):
            if row == 14 and col in (-1, 15):
                continue
            key = "5" if col == 1 else ("3" if col < 6 else ("B" if col < 11 else "b"))
            if proud:
                key = {"5": "T", "3": "5", "B": "3", "b": "B"}[key]
            elif row in (5, 10):
                key = {"5": "3", "3": "B", "B": "b", "b": "p"}[key]
            dot(image, 9 + col, 16 + row, key)
    stamp(image, ("ooob", ".oob", ".ob.", "..b."), 17, 26)
    # behind the drum the two far sticks only show at the top
    polygon(image, [(1, 6), (8, 2), (24, 2), (31, 6), (28, 14), (22, 15), (18, 18), (14, 18), (10, 15), (4, 14)], "U")
    polygon(image, [(2, 6), (8, 2), (24, 2), (30, 6), (22, 6), (16, 5), (10, 6)], "l")
    polygon(image, [(25, 6), (30, 6), (28, 14), (22, 15), (18, 18), (17, 18), (20, 12)], "i")
    if water:
        polygon(image, [(9, 7), (23, 7), (21, 12), (16, 14), (11, 12)], "i")
        if water == 1:
            ellipse(image, 16, 10.5, 4, 1.8, "c")
            line(image, 13, 9, 15, 9, "w")
            line(image, 14, 11, 18, 11, "9")
        elif water == 2:
            ellipse(image, 16, 9.5, 6, 2.6, "c")
            line(image, 12, 8, 15, 8, "w")
            stamp(image, ("zz",), 18, 9)
            line(image, 13, 11, 18, 11, "9")
        else:
            ellipse(image, 16, 9.5, 8.4, 3.6, "c")
            line(image, 10, 7, 14, 7, "w")
            stamp(image, ("zzz",), 18, 8)
            stamp(image, ("z",), 12, 10)
            line(image, 11, 11, 20, 11, "9")
            line(image, 14, 12, 18, 12, "9")
    else:
        # empty, its belly hangs in two folds that meet at the hole
        polygon(image, [(16, 13), (24, 7), (29, 7), (22, 14)], "i")
        line(image, 9, 7, 14, 12, "i")
        line(image, 10, 7, 15, 12, "i")
        line(image, 8, 7, 13, 12, "l")
        line(image, 23, 7, 18, 12, "n")
        stamp(image, (".nnn.", "nnnnn"), 14, 12)
    line(image, 4, 7, 9, 12, "l")
    line(image, 7, 13, 9, 14, "l")
    line(image, 13, 15, 14, 16, "l")
    line(image, 27, 8, 23, 12, "n")
    line(image, 19, 14, 18, 16, "n")
    for x, top in ((7, 1), (23, 1)):
        rect(image, x, top, 2, 3, "6")
        rect(image, x + 1, top, 1, 3, "B")
    for x in (0, 1, 30, 31):
        for y in range(5, 9):
            image.set(x, y, (0, 0, 0, 0))
    for x in (2, 28):
        rect(image, x, 5, 1, 25, "5")
        rect(image, x + 1, 5, 1, 25, "B")
        stamp(image, ("44", "T5"), x, 8)
    return outline(image, "n")


def destilador(cups, drip):
    """The solar still: clear sheeting pitched over a stick frame, sweating on the inside, that runs down a
    split cane to a big clear jug. The jug shows the cups in it."""
    image = canvas(31, 22)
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
    stamp(image, ("sa", "na", "nd", "nd", "dD"), 28, 11)
    if cups:
        line(image, 20, 10 + level, 26, 10 + level, "z")
    if drip:
        stamp(image, ("c", "L"), 22, 12 if cups == 0 else 11)
    # a column of air on the left keeps the sheet where it stood when the picture had no jug handle
    return outline(over(canvas(32, 22), image, 1, 0), "n")


def caldero(level):
    """A round cast pot black with soot, two ears, a lip and short feet, its broth climbing with what is in it."""
    image = canvas(20, 15)
    for x in (5, 13):
        stamp(image, ("dD", "Dq"), x, 12)
    for row, (inset, tone) in enumerate(((0, "d"), (0, "d"), (0, "d"), (0, "D"), (1, "D"), (2, "q"), (4, "q"))):
        for col in range(inset, 14 - inset):
            key = tone
            if col < inset + 2:
                key = {"d": "a", "D": "d", "q": "D"}[tone]
            elif col > 10:
                key = {"d": "D", "D": "q", "q": "n"}[tone]
            dot(image, 3 + col, 6 + row, key)
    line(image, 5, 8, 5, 9, "s")
    ellipse(image, 10, 4.5, 7, 2.6, "s")
    line(image, 6, 2, 12, 2, "C")
    line(image, 13, 6, 15, 5, "a")
    ellipse(image, 10, 4.6, 6, 1.8, "n")
    if level:
        rect(image, *((7, 5, 6, 1), (5, 4, 10, 2), (5, 3, 10, 3))[level - 1], "o")
        line(image, 7, 5, 9, 5, "t")
        dot(image, 11, 5, "4")
        if level > 1:
            stamp(image, ("4..G.R",), 6, 4)
        if level > 2:
            stamp(image, ("t45.Gt.4",), 6, 3)
            dot(image, 13, 5, "R")
    stamp(image, ("as", "a.", "dD"), 1, 5)
    stamp(image, ("aD", ".D", "Dq"), 17, 5)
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


def buried_cache(dug):
    """Turned sand, darker than the beach, with two sticks tied in a cross on it; dug, a small round hole with
    the sticks and their rag thrown down beside it."""
    image = canvas(28, 18)
    if not dug:
        stamp(image, (
            ".........SSSWS............",
            "......WWSS555555S5........",
            "....WWS5555t555555tt......",
            "...WS5555555t555t555tt....",
            "..WS55t5555555555t555tt...",
            ".WS5555555t5555t55555ttt..",
            ".S555t55555555t555t5tt5t6.",
            ".S55555t555t5555555ttttt6.",
            ".5t555555555555t5ttttt666.",
            "..6tt5t55t55tttttt6t6666..",
            "....666tttt6666666666....."), 1, 6)
        stamp(image, ("S5", "t6"), 0, 15)
        stamp(image, ("S", "6"), 25, 7)
        _sticks(image, 5, 2, 17)
        lay(image, ("RRR", "rRR", ".r."), 13, 6, "p")
        return image
    stamp(image, ("...WS5....", ".WS555t...", "WS55tt66.."), 1, 1)
    stamp(image, ("S5", "t6"), 12, 1)
    _pit(image, 8.5, 10.5, 8.5, 6.5, 3.6)
    for (x0, y0, x1, y1), (light, dark) in (((18, 13, 26, 4), "5B"), ((17, 8, 26, 14), "TB")):
        piece = canvas(28, 18)
        line(piece, x0, y0, x1, y1, light)
        line(piece, x0, y0 + 1, x1, y1 + 1, dark)
        over(image, outline(piece, "p"))
    lay(image, (".RRR.", "RRRrR", ".rRr."), 18, 14, "p")
    return image


def _pit(image, cx, cy, rx, ry, wall):
    """A hole from above: the dark is its biggest shape, the far wall a lit crescent over it (`wall` px at
    its middle), and the lip a broken line of light on the west, in shade on the east. It is ground: it
    takes no outline."""
    def inside(x, y):
        return ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1

    for x in range(math.floor(cx - rx), math.ceil(cx + rx)):
        rows = [y for y in range(math.floor(cy - ry), math.ceil(cy + ry)) if inside(x, y)]
        if not rows:
            continue
        nx = (x + 0.5 - cx) / rx
        deep = round(wall * (1 - nx * nx) ** 0.35)
        for y in rows:
            row, key = y - rows[0], "n"
            if 0 < row <= deep:
                share = (row - 0.5) / wall
                key = "6" if share < 0.45 else ("B" if share < 0.85 else "b")
                if nx > 0.55:
                    key = {"6": "B", "B": "b", "b": "p"}[key]
            if not all(inside(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                light = nx + 0.35 * (y + 0.5 - cy) / ry
                key = "W" if light < -0.1 else ("S" if light < 0.35 else ("t" if y < cy else "6"))
                if noise(x // 2, y // 2, 5) < 0.25:
                    key = {"W": "S", "S": "5", "t": "6", "6": "t"}[key]
            dot(image, x, y, key)


def cave_cache(opened):
    """A crack in the chamber's rock, a long slanting slit with a slab leaning over half of it: the corner of a
    tin box and one cold glint inside; searched, the slab lies at its foot and the crack is empty."""
    image = canvas(24, 16)
    polygon(image, [(1, 15), (2, 7), (5, 2), (12, 1), (20, 2), (23, 8), (23, 15)], "F")
    polygon(image, [(2, 7), (5, 2), (12, 1), (20, 2), (17, 4), (10, 4), (5, 6)], "E")
    polygon(image, [(20, 2), (23, 8), (23, 15), (19, 15), (20, 8)], "a")
    rect(image, 2, 13, 21, 1, "a")
    rect(image, 1, 14, 22, 1, "d")
    stamp(image, ("........nnnnnnnnn", "....nnnnnnnnnnnnn", "..nnnnnnnnnnnnnn.", ".nnnnnnnnnnnnnn..", "nnnnnnnnnnnnnn...", "nnnnnnnnnnnn.....", ".nnnnnnnn........"), 3, 4)
    if opened:
        line(image, 5, 11, 11, 11, "E")
        line(image, 12, 10, 14, 10, "E")
        lay(image, ("..EEEE..", ".EFFFFa.", "FFaFFaad", ".aaaddD."), 13, 11, "n")
    else:
        stamp(image, ("CCCCCCC", "sssssss", "DDDDDDD", "ssssaaa", "aaaaaaa"), 8, 5)
        stamp(image, (".C.", "CwC", ".C."), 7, 4)
        lay(image, ("...EEEE.", ".EEFFFFa", "EFFaFFad", "FFFFaadD", ".aaddDD."), 14, 4, "n")
    stamp(image, ("e.", "Ge", "ev"), 2, 11)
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
    """The bundle's cloth spread open: a checked tablecloth, its corners loose, its rope thrown on the sand
    beside it; the other frame is one tied parcel, drawn up to four times on it."""
    image = canvas(34, 20)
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
    rope = canvas(34, 20)
    path = ((20, 17), (24, 16), (29, 17), (32, 15), (32, 13), (30, 12), (28, 11), (27, 9), (28, 7), (31, 6), (33, 7))
    for (x0, y0), (x1, y1) in zip(path, path[1:]):
        steps = max(abs(x1 - x0), abs(y1 - y0))
        for i in range(steps + 1):
            x, y = round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps)
            dot(rope, x, y, "t" if (x + y) % 3 else "W")
    over(image, outline(rope, "p"))
    return outline(image, "p")


def hueco(stash):
    """The pit the shovel-oar digs, seen from above, long enough to lie low in: the oar's cuts down its far
    wall, the dark below, and the dug sand in a low heap off to one side; holding something, a tied cloth shows."""
    image = canvas(28, 24)
    stamp(image, (
        "......WWS....",
        "...WWSSS5t...",
        "..WSS55555t..",
        ".WS555tt55t6.",
        "SS555t5ttt666",
        ".6t66t66666.."), 14, 1)
    stamp(image, ("WS", "t6"), 11, 4)
    stamp(image, (".S5", "Stt", ".66"), 5, 3)
    _pit(image, 14, 15.5, 14, 7.5, 4.4)
    for x in (5, 9, 13, 17, 21):
        for y in range(9, 14):
            if key_at(image, x, y) in "6Bb":
                dot(image, x, y, {"6": "B", "B": "b", "b": "p"}[key_at(image, x, y)])
                if key_at(image, x + 1, y) in "6B":
                    dot(image, x + 1, y, {"6": "t", "B": "6"}[key_at(image, x + 1, y)])
    if stash:
        lay(image, ("..4.5...", "...5....", ".WTTT5..", "WT4TT55.", "TTT5556.", ".556666."), 10, 14, "p")
    return image


def nasa(state):
    """The fish trap: a long round-backed pot of laths on two hoops, rope netting and a small round mouth in
    its near end, and one wide window in its side. Baited, a chunk hangs in the window; full, a silver fish or
    two; robbed, it is torn right through. Its float lies on the sand on its line."""
    image = canvas(36, 24)
    long = 17

    def arch(x):
        """The top of the near hoop over column x."""
        reach = 1 - ((x + 0.5 - 8.5) / 7.5) ** 2
        return 20 - round(16 * max(0.0, reach) ** 0.5)

    for x in range(1, 16):
        for step in range(long + 1):
            for y in range(arch(x), 21):
                dot(image, x + step, y, "n")
    # the far side's net, only just seen
    for x, y in ((18, 13), (18, 17)):
        rect(image, x, y, 14, 1, "p")
    for x in (21, 26, 31):
        rect(image, x, 11, 1, 9, "p")
    # laths from hoop to hoop
    for x, light, dark in ((8, "T", "6"), (13, "5", "B")):
        rect(image, x, arch(x), long + 1, 1, light)
        rect(image, x, arch(x) + 1, long + 1, 1, dark)
    rect(image, 15, 19, long, 1, "6")
    rect(image, 15, 20, long, 1, "B")
    if state == "baited":
        line(image, 23, 9, 23, 12, "4")
        stamp(image, ("..wwR..", ".wwRRRr", "wwRRmRr", "wRRRRrr", ".rRRrr."), 20, 13)
    if state == "full":
        stamp(image, (
            "....Css.....C",
            "..CCCCCCC..CC",
            ".CCaCCCCCCCC.",
            "CnCaCCCCCCsC.",
            "CCCassssss.ss",
            ".ssssssss...s",
            "....ss......."), 17, 12)
    if state == "full_2":
        stamp(image, (
            "..RRRRRR..R",
            "RnRrRmmRRRR",
            "RRRrRRRRRRr",
            ".rrrrrr..rr"), 20, 10)
        stamp(image, (
            "..CCCCCCC..CC",
            "CnCaCCCCCCCC.",
            "CCCaCCCCsssC.",
            ".ssssssss..ss",
            "....ss......."), 17, 14)
    # the near end: netting, the hoop, the mouth
    for x0, y0 in ((4, 9), (8, 6), (12, 8), (15, 13), (2, 14), (3, 19), (14, 19)):
        line(image, x0, y0, 8, 13, "B")
    for x0, y0, x1, y1 in ((4, 11, 7, 9), (7, 9, 11, 10), (3, 16, 4, 18), (13, 11, 13, 16)):
        line(image, x0, y0, x1, y1, "B")
    ellipse(image, 8.5, 13.8, 3.5, 3.5, "4")
    ellipse(image, 8.7, 14, 2.6, 2.6, "6")
    ellipse(image, 8.8, 14.1, 2, 2, "n")
    for shift, keys in ((long, "6B"), (0, "T5")):
        for x in range(1 if shift == 0 else 9, 16):
            top = arch(x)
            low = 20 if x in (1, 15) else (arch(x - 1) if x < 9 else arch(x + 1) if x < 15 else 20)
            for y in range(top, max(top + 1, low)):
                dot(image, x + shift, y, keys[0] if x < 12 else keys[1])
    rect(image, 1, 20, 15, 1, "6")
    for x, y in ((1, 19), (15, 19), (32, 19)):
        stamp(image, ("4", "T"), x, y)
    if state == "robbed":
        # torn through: the sand shows behind it
        for y in range(3, 22):
            left = 18 + (1 if y % 3 == 0 else 0) + (1 if y > 15 else 0)
            right = 28 - (1 if y % 4 == 1 else 0) - (2 if y > 15 else 0)
            for x in range(left, right):
                image.set(x, y, (0, 0, 0, 0))
        outline(image, "p")
        lay(image, ("5....", "655..", ".B66."), 17, 8, "p")
        lay(image, ("..55", "566B"), 25, 12, "p")
        lay(image, ("T5....", ".B655.", "...B66"), 18, 19, "p")
    # the float, on the sand at the end of its line
    line(image, 27, 20, 25, 20, "4")
    lay(image, (".RRWRR.", "RRRWWRr", "RRrWWrr", ".rrWrr."), 26, 19, "p")
    return outline(image, "p")


# --- marks and signs ------------------------------------------------------------------------------

def bottle_wreck():
    """What the sea left of the bottle's boat: a long keel rising to its stem post, its ribs standing up one
    behind the other like a fish's, two planks still nailed at the bow, and a mast with a red rag."""
    image = canvas(48, 40)
    # the far ribs are flat shapes behind, each in the gap of the near ones
    for x, high in ((17, 10), (35, 10), (43, 6)):
        for step in range(high):
            t = step / (high - 1)
            at = round(x - 2.2 * math.sin(t * math.pi) + 1.5 * t)
            rect(image, at, 33 - step, 2, 1, "p")
            image.lines.update(((at, 33 - step), (at + 1, 33 - step)))
    # the mast, a little off straight
    mast = canvas(48, 40)
    for y in range(2, 35):
        stamp(mast, ("56" if y % 9 else "66",), round(25 + (34 - y) * 0.1), y)
    over(image, outline(mast, "p"))
    # keel and stem
    keel = canvas(48, 40)
    for bx, by in _curve(((3, 13), (3, 35), (17, 34))):
        rect(keel, bx, by, 3, 3, "6")
    rect(keel, 14, 34, 32, 3, "6")
    for x in range(48):
        rows = [y for y in range(40) if keel.alpha(x, y)]
        if rows:
            dot(keel, x, rows[0], "5" if x > 3 else "T")
            if x > 6:
                dot(keel, x, rows[-1], "B")
    rect(keel, 3, 13, 1, 13, "5")
    stamp(keel, ("TT5",), 3, 13)
    over(image, outline(keel, "p"))
    # the near ribs, all bent one way, tall in the middle
    for x, high in ((13, 12), (21, 14), (31, 13), (39, 9)):
        rib = canvas(48, 40)
        for step in range(high + 1):
            t = step / high
            stamp(rib, ("T5" if step == high else "56",), round(x - 2.6 * math.sin(t * math.pi) + 1.5 * t), 35 - step)
        over(image, outline(rib, "p"))
        dot(image, x, 35, "d")
    # two planks still nailed to the bow
    for y0, drop, x1 in ((20, 4, 24), (26, 3, 15)):
        plank = canvas(48, 40)
        for x in range(5, x1):
            stamp(plank, ("T", "6"), x, y0 + round(drop * ((x - 5) / (x1 - 5)) ** 0.7))
        over(image, outline(plank, "p"))
    # sand drifted over its ends
    stamp(image, ("......SSS......", "...SSS555SSS...", ".SS5555555tt5t.", "555tt5555tttt66"), 32, 34)
    stamp(image, ("..SSS.....", ".S555SS...", "S5555tt56."), 8, 35)
    lay(image, ("RRR.......", "RRRRRR..RR", "RrRRRRRRRr", "rrRRrRRRr.", "..rRRrrRr.", "....rr.r.."), 30, 3, "p")
    return outline(image, "p")


def stake():
    """The mark of a thing to be built: a cord round four short pegs, knotted past each one, and a red pennant
    planted in the middle of the plot. Inside it is the ground itself, so nobody takes it for a floor or a bed."""
    image = canvas(28, 22)
    # the cord, pulled in a little between the pegs
    for x in range(1, 27):
        slack = 1 if 8 <= x <= 19 else 0
        dot(image, x, 8 + slack, "B")
        dot(image, x, 20 - slack, "B")
    for y in range(7, 22):
        slack = 1 if 12 <= y <= 16 else 0
        dot(image, 3 + slack, y, "B")
        dot(image, 24 - slack, y, "B")
    for x in (3, 24):
        for y in (6, 18):
            piece = canvas(28, 22)
            stamp(piece, ("T", "5", "6"), x, y)
            over(image, outline(piece, "p"))
    # the pennant on its stick, in the sand heaped round its foot
    stamp(image, ("..WWtt..", ".WWZttt.", "..tttt.."), 9, 15)
    piece = canvas(28, 22)
    rect(piece, 12, 2, 1, 14, "5")
    dot(piece, 12, 2, "T")
    over(image, outline(piece, "p"))
    lay(image, ("RRRR....", "RRRRRR..", "RRRRRRRR", "rrrrrr..", "rrrr...."), 14, 2, "p")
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


# The letters a wall shouts in, three wide and five high (N and M wider, I one).
SHOUT = {
    "A": ("www", "w.w", "www", "w.w", "w.w"), "B": ("ww.", "w.w", "ww.", "w.w", "ww."), "C": ("www", "w..", "w..", "w..", "www"),
    "D": ("ww.", "w.w", "w.w", "w.w", "ww."), "E": ("www", "w..", "ww.", "w..", "www"), "G": ("www", "w..", "w.w", "w.w", "www"),
    "I": ("w", "w", "w", "w", "w"), "L": ("w..", "w..", "w..", "w..", "www"), "M": ("w...w", "ww.ww", "w.w.w", "w...w", "w...w"), "N": ("w..w", "ww.w", "w.ww", "w..w", "w..w"),
    "O": ("www", "w.w", "w.w", "w.w", "www"), "P": ("www", "w.w", "www", "w..", "w.."), "R": ("www", "w.w", "ww.", "w.w", "w.w"),
    "S": ("www", "w..", "www", "..w", "www"), "T": ("www", ".w.", ".w.", ".w.", ".w."), "U": ("w.w", "w.w", "w.w", "w.w", "www"),
    "V": ("w.w", "w.w", "w.w", "w.w", ".w."), "Z": ("www", "..w", ".w.", "w..", "www"), "Y": ("w.w", "w.w", ".w.", ".w.", ".w."), " ": (".", ".", ".", ".", "."),
}
def shout(image, word, x, y, ink):
    """`word` painted from x, y in `ink`."""
    for letter in word:
        for row, cells in enumerate(SHOUT[letter]):
            for col, cell in enumerate(cells):
                if cell == "w":
                    dot(image, x + col, y + row, ink)
        x += len(SHOUT[letter][0]) + 1


def shout_width(word):
    return sum(len(SHOUT[letter][0]) + 1 for letter in word) - 1


# The slogans of the handmade cays' walls that somebody answered in charcoal, each word with its paint.
REPLIED = (("VIGILA", "w", "w", "r"), ("AVANZA", "i", "U", "w"), ("CUMPLE", "r", "R", "w"))


def muro(index):
    """A wall like `sign_slogan`'s, as low, with another slogan's word on it and the reply under it."""
    word, band, lit, ink = REPLIED[index]
    image = canvas(32, 22)
    for col in range(28):
        high = round(2 + abs(col - (22, 5, 13)[index]) / 4 + 2 * noise(col // 3, index, 61) + max(0, col - 26) * 2)
        for y in range(high, 20):
            key = "E" if y == high else ("F" if y < high + 2 else "E")
            if 6 <= y <= 13:
                key = lit if y == 6 else band
            elif noise(col // 3, y // 2, index + 62) < 0.16:
                key = "F"
            if col > 23:
                key = {"E": "F", "F": "a", "r": "p", "R": "r", "i": "n", "U": "i", "w": "C"}[key]
            dot(image, 2 + col, y, key)
    shout(image, word, 2 + (25 - shout_width(word)) // 2, 8, ink)
    stamp(image, (("nn.n.nnn.n.nn.n", ".n.nn.n..nn..n."), ("n.nn.n.nn.nnn.n", "nn..n.nn.n.n..."), (".nn.n.nn.n.n.nn", "n.nn..n.nn.nn.."))[index], 5 + index * 2, 16)
    for at, lean in ((8 + index * 3, -2), (25 - index, 2)):
        top = min(y for y in range(22) if image.alpha(at, y))
        line(image, at, top, at + lean // 2, max(1, top - 3), "3")
    stamp(image, (".Fa.", "FEFa"), 1, 18)
    stamp(image, ("aFd", "FFa"), 27, 18)
    return outline(image, "q")


# ConsignaData's ten walls (las-consignas), in the table's order: what is left of the slogan, and the mark
# somebody drew under it in charcoal, by which a found note tells their order.
CONSIGNAS = (
    ("EL CAYO", ("..n......", ".nnn...nn", "n.nn..nnn", "..nnnnnnn", "..nnnnnn.", "...nnnn..", "....n.n..", "...nn.nn.")),
    ("VECINO", ("..nnnn...", ".n....n..", "n..nn..n.", "n.n..n.n.", "n.nn.n..n", ".n...n.nn", "..nnn.nn.", "....nnn..")),
    ("CONSIG", (".nn.nn...", "nnnnnnn..", "n..nn..n.", "..nn.n...", "...n.....", "...nn....", "....n....", "..nnnnn..")),
    ("EL PLAN", ("....nnn..", "....n.n..", "....nnn..", ".....n...", ".....n...", "n....n...", "nn...n...", ".nnnn....")),
    ("REUNIO", (".........", "..nnnn..n", ".n....nnn", "n.n....nn", "n......nn", ".n....nnn", "..nnnn..n", ".........")),
    ("PUEBLO", ("nn.n.n.nn", "nn.n.n.nn", ".n.nnn.n.", "..nnnnn..", ".n.nnn.n.", "..nnnnn..", "...nnn...", "..nn.nn..")),
    ("LA COLA", ("...nnn...", "..n...n..", "..n.n.n..", "..nn.nn..", "..n...n..", "...n.n...", "...n.n...", "...nnn...")),
    ("TODOS", (".......nn", ".....nnnn", "...nnnnn.", "..nnnnn..", "..nnnn...", ".nnn.....", "nn.......", "n........")),
    ("NO SE", ("n...n...n", ".n.....n.", "...nnn...", "..n...n..", "n.n...n.n", "..n...n..", ".n.nnn.n.", "n...n...n")),
    ("VIGILA", (".n.n.n.n.", "..nnnnn..", ".n.....n.", "n..nnn..n", "n..nnn..n", ".n.....n.", "..nnnnn..", ".........")),
)
# The paint of each wall: its band, the band's lit edge, and the letters.
COATS = (("r", "R", "w"), ("i", "U", "w"), ("w", "w", "r"))


def consigna(index):
    """A piece of a wall that shouted, as `sign_slogan`'s, for one slogan of las-consignas: no two broke the
    same way or were painted the same, and under the word is the charcoal mark that says which one it is."""
    word, mark = CONSIGNAS[index]
    image = canvas(36, 32)
    band, lit, ink = COATS[(0, 1, 0, 2, 0, 1, 2, 0, 1, 2)[index]]
    peak = 3 + noise(index, 3) * 26
    for col in range(32):
        high = round(1 + min(5.5, abs(col - peak) / 3.4) + 2.6 * noise(col // 3, index, 5) + noise(col, index, 6) + max(0, col - 29) * 3 + max(0, 2 - col) * 3)
        for y in range(high, 30):
            key = "E" if y == high else ("F" if y < high + 2 else "E")
            if 7 <= y <= 15:
                key = lit if y == 7 else band
                if noise(col // 2, y // 2, index + 20) < 0.05:
                    key = "E"
            elif y in (19, 25) or (col + (4 if y > 19 else 11) + index) % 15 == 0 and y != 16:
                key = "F"
            elif noise(col // 3, y // 2, index + 8) < 0.12:
                key = "F"
            if col > 27:
                key = {"E": "F", "F": "a", "r": "p", "R": "r", "i": "n", "U": "i", "w": "C"}[key]
            dot(image, 2 + col, y, key)
    shout(image, word, 2 + (30 - shout_width(word)) // 2, 9, ink)
    stamp(image, mark, 5 + round(noise(index, 9) * 13), 18)
    for at, lean in ((7 + index % 4, -2), (26 + index % 3, 2)):
        top = min(y for y in range(32) if image.alpha(at, y))
        line(image, at, top, at + lean // 2, max(1, top - 3), "3")
    stamp(image, (".Fa.", "FEFa"), 1, 28)
    stamp(image, ("aFd", "FFa"), 31, 28)
    return outline(image, "q")


OJO = (
    ".rrrr...rrrr..rrrr..rr",
    "rrrrrr..rrrr.rrrrrr.rr",
    "rr..rr....rr.rr..rr.rr",
    "rr..rr....rr.rr..rr.rr",
    "rr..rr.r..rr.rr..rr.rr",
    "rr..rr.rr.rr.rr..rr...",
    "rrrrrr.rrrrr.rrrrrr.rr",
    ".rrrr...rrr...rrrr..rr",
)


def sign_pintada():
    """A plate of whitewashed tin propped on the deck, a warning daubed on it in red paint that ran."""
    image = canvas(28, 22)
    for row in range(17):
        for col in range(26):
            if (row, col) in ((0, 0), (16, 0), (16, 25), (0, 25), (1, 25)):
                continue
            key = "C" if row == 15 or col == 24 else ("s" if row == 16 or col == 25 else "w")
            dot(image, 1 + col, 2 + row, key)
    # a corner rubbed to the tin, a rusty one
    stamp(image, ("ssss", ".sss"), 22, 2)
    stamp(image, ("3..", "o3.", "33o"), 1, 15)
    stamp(image, OJO, 3, 5)
    for x, y, long in ((11, 13, 2), (18, 13, 1)):
        rect(image, x, y, 2 if x == 11 else 1, long, "R")
    stamp(image, ("rr.rrrr.rr", "..........", ".rrr.rr..."), 14, 15)
    for x in (4, 21):
        rect(image, x, 19, 3, 2, "B")
        rect(image, x, 19, 1, 2, "6")
    return outline(image, "n")


def sign_radio():
    """A dead Russian radio on a crate: a grey case with a round speaker, a wide dial that no longer lights, two
    knobs and a long bent aerial."""
    image = canvas(28, 32)
    # the crate
    rect(image, 3, 21, 22, 10, "b")
    for y in (21, 25, 28):
        rect(image, 3, y, 22, 2 + (y == 25), "6")
        rect(image, 3, y, 22, 1, "5")
        rect(image, 3, y + 1 + (y == 25), 22, 1, "B")
    for x in (3, 22):
        rect(image, x, 21, 3, 10, "B")
        rect(image, x, 21, 1, 10, "6")
        dot(image, x + 1, 22, "d")
        dot(image, x + 1, 29, "d")
    stamp(image, ("pp.p.pp.ppp",), 8, 26)
    rect(image, 5, 19, 18, 2, "5")
    # the case
    for row in range(12):
        for col in range(20):
            if (row, col) in ((0, 0), (0, 19)):
                continue
            key = "C" if row == 0 else ("s" if col == 0 or row == 1 else ("D" if row == 11 or col > 17 else "a"))
            dot(image, 4 + col, 8 + row, key)
    # the speaker: a dark round of dots in a chrome ring
    ellipse(image, 10, 14, 4.6, 4.6, "C")
    ellipse(image, 10.4, 14.4, 4.2, 4.2, "d")
    ellipse(image, 10, 14, 3.7, 3.7, "n")
    for y in (11, 13, 15, 17):
        for x in (7, 9, 11, 13):
            if key_at(image, x, y) == "n":
                dot(image, x, y, "s")
    # the dial with its needle, and two knobs
    lay(image, ("WWWWWWW", "4d4dR4d"), 15, 10, "n")
    for x in (15, 19):
        stamp(image, (".Cs.", "CssD", "sssD", ".DD."), x, 14)
    # the handle, and the aerial with its bend
    rect(image, 6, 6, 9, 1, "s")
    rect(image, 6, 7, 1, 1, "a")
    rect(image, 14, 7, 1, 1, "a")
    for x, y in ((19, 7), (19, 6), (20, 5), (20, 4), (21, 3), (21, 2), (22, 1), (23, 2), (24, 2), (25, 3), (26, 3)):
        dot(image, x, y, "C" if x < 23 else "s")
    return outline(image, "n")


def sign_boya():
    """The weather buoy's mast: yellow with an orange shaded side, its dark lamp in a cage on top, the board
    with the fishermen's channel, and rungs down to a steel foot."""
    image = canvas(26, 40)
    for y in range(9, 36):
        stamp(image, ("yyto" if y % 9 else "ttoB",), 11, y)
    stamp(image, ("33", "3b", "3.", "o."), 12, 27)
    dot(image, 11, 32, "3")
    # the lamp
    line(image, 13, 1, 13, 2, "s")
    stamp(image, ("..ssss..", ".CsaadD.", ".iUiiin.", ".iliiin.", ".iliiin.", ".iiiiin.", "CssaadDD", ".sadDD.."), 9, 2)
    # the board
    rect(image, 2, 11, 22, 14, "w")
    rect(image, 23, 12, 1, 13, "s")
    rect(image, 2, 24, 22, 1, "s")
    rect(image, 3, 23, 20, 1, "C")
    rect(image, 22, 12, 1, 12, "C")
    stamp(image, (
        ".rrrrr...rrrrr.",
        "rrrrrrr.rrrrrrr",
        "rr...rr.rr...rr",
        "rr......rr...rr",
        "rrrrrr...rrrrr.",
        "rrrrrrr.rrrrrrr",
        "rr...rr.rr...rr",
        "rr...rr.rr...rr",
        "rrrrrrr.rrrrrrr",
        ".rrrrr...rrrrr."), 5, 13)
    for x, y in ((3, 12), (22, 12), (3, 23), (22, 23)):
        dot(image, x, y, "3")
    stamp(image, ("...ssss...", ".sCsaadDd.", "sssaaaddDD"), 8, 35)
    return outline(image, "n")


def sign_papel():
    """A page of a school notebook under a stone (a-la-vista): the note the last run left on the first beach, and
    the one that says in what order to read the slogans. It lies flat and hides nothing."""
    image = canvas(20, 16)
    for row in range(11):
        # the sheet lies a little askew, its rows sliding west as they come nearer
        x = 5 - row // 4
        for col in range(13):
            key = "w" if row < 2 or col < 2 else "1"
            if row in (3, 5, 7, 9) and 2 <= col <= 11 and noise(row, col // 3, 21) > 0.12:
                key = "i" if noise(row, col, 22) < 0.72 else "1"
            if col == 12:
                key = "s"
            dot(image, x + col, 3 + row, key)
    # the near corner lifts in the wind: its back is in shade
    stamp(image, ("...s", "..sC", ".sCw", "sCw."), 12, 10)
    for x, y in ((15, 13), (14, 13)):
        dot(image, x, y, ".")
    outline(image, "p")
    stone = canvas(20, 16)
    stamp(stone, ("..Css...", ".Cssaad.", "Cssaaadd", "ssaaaddD", ".adddDD."), 1, 1)
    over(image, outline(stone, "p"))
    return image


def sign_tabla():
    """A plank somebody scratched the winning hand on (a-la-vista): the clue to the padlocked box. Three tiles, one
    a dial, rubbed out: their numbers are in what it says, not in the picture. It lies on the ground and hides nothing."""
    image = canvas(30, 16)
    for col in range(26):
        # its west end is split, its east end sawn; it lies a pixel higher to the east
        top = 3 - (col > 15)
        for row in range(11):
            if (col, row) in ((0, 0), (0, 1), (0, 4), (0, 5), (1, 4), (0, 8), (25, 0)):
                continue
            key = "T" if row == 0 else ("B" if row == 9 else ("b" if row == 10 else "5"))
            if key == "5" and noise(col // 6, row, 31) < 0.28:
                key = "6"
            if col > 23 and key in "56":
                key = "B"
            dot(image, 2 + col, top + row, key)
    for x in (4, 11, 18):
        lay(image, ("wwwww", "wwwwC", "wdadC", "wwwwC", "CCCCs"), x, 6 - (x > 17), "n")
    # a line under them, and the nail it hung from
    line(image, 5, 12, 14, 12, "b")
    dot(image, 25, 5, "d")
    return outline(image, "p")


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
    """The cairn: six stones stacked by hand, each to one side of the one under it, warm and cool by turns, a
    wedge in the gap, a red rag knotted round one of them and a small one on top."""
    image = canvas(30, 38)
    # left edge, top row, width, height, ramp (shade, body, light)
    stones = ((2, 29, 26, 8, "dFE"), (7, 22, 18, 7, "Das"), (3, 16, 21, 6, "dFE"), (9, 9, 14, 7, "Das"), (6, 4, 15, 5, "dFE"), (11, 1, 8, 3, "Das"))
    for left, top, wide, high, (shade, body, light) in stones:
        piece = canvas(30, 38)
        for row in range(high):
            v = abs((row + 0.5) / high * 2 - 1)
            inset = round((1 - (1 - v ** 2.4) ** 0.5) * min(5, wide / 4))
            for col in range(inset, wide - inset):
                key = light if row == 0 or (row == 1 and col < wide * 0.55) else (shade if row >= high - 1 or (row >= high - 2 and col > wide * 0.35) or col >= wide - inset - 1 else body)
                if top == 9 and row in (3, 4):
                    key = "R" if row == 3 and col < wide - 2 else "r"
                dot(piece, left + col, top + row, key)
        over(image, outline(piece, "n"))
    # the wedge that holds the third stone, with sand showing beside it
    lay(image, ("FF", "da"), 25, 26, "n")
    lay(image, (".RR", "RRr", "Rr.", "RR.", ".r."), 20, 11, "n")
    stamp(image, ("e..", "ve.", "vev"), 4, 34)
    stamp(image, (".e", "ev"), 23, 35)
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


def _curve(points, steps=60):
    """The pixels of a smooth line through three points."""
    (x0, y0), (x1, y1), (x2, y2) = points
    seen = []
    for i in range(steps + 1):
        t = i / steps
        at = (round((1 - t) ** 2 * x0 + 2 * t * (1 - t) * x1 + t * t * x2), round((1 - t) ** 2 * y0 + 2 * t * (1 - t) * y1 + t * t * y2))
        if at not in seen:
            seen.append(at)
    return seen


def rumbo_post(right):
    """The heading post at a fork: a plank cut to an arrow and nailed on a stake, one wave chalked on it, a red
    rag knotted under it. It points left for the first way on, right for the second."""
    image = canvas(30, 32)
    post(image, 13, 4, 4, 27, PINE, 2)
    board = canvas(30, 32)
    rows = []
    for row in range(11):
        reach = min(row, 10 - row)
        rows.append((1 + max(0, 5 - reach), 26 if 2 <= row <= 8 else -1))
    for row, (tip, tail) in enumerate(rows):
        for col in range(tip, 28):
            head = col < 9
            if not head and tail < 0 or (col > 25 and (row + col) % 3 == 0):
                continue
            key = "T" if row == (2 if not head else 0) or (head and row < 5 and col <= tip) else ("B" if row == 8 and not head or (head and row > 5 and col <= tip + 1) or row >= 9 else "5")
            if key == "5" and noise(col // 5, row, 6) < 0.25:
                key = "6"
            dot(board, 28 - col if right else col, 5 + row, key)
    # one bold wave of chalk, and a nail at each end
    wave = ("..ww......ww..", ".wwww....wwww.", "ww..ww..ww..ww", "w....wwww....w", "......ww......")
    stamp(board, wave, 9 if not right else 7, 8)
    for x in (7, 24) if not right else (5, 22):
        stamp(board, ("d",), x, 10)
    over(image, outline(board, "n"))
    lay(image, ("rRRRr", ".rRr.", "RR.RR", "Rr..R", "R...r"), 12, 18, "n")
    stamp(image, (".S55t.", "S55ttt"), 12, 29)
    return outline(image, "n")


def manual_stand(pages, done=False):
    """The soaked manual on a flat rock: its open covers with the pages found so far laid in them, two of print
    and a colour plate of a raft, held down by a stone; put together, it is shut and tied with cord."""
    image = canvas(30, 22)
    ellipse(image, 15, 14.5, 14, 6.5, "d")
    ellipse(image, 15, 12.6, 14, 6.4, "a")
    ellipse(image, 14.5, 12, 13, 5.6, "F")
    stamp(image, ("....EEEEE", "..EEE....", "EEE......", "E........"), 2, 8)
    stamp(image, ("dD.", ".dD"), 19, 18)
    stamp(image, ("e.v", "vev"), 3, 17)
    if done:
        lay(image, ("..mPPPPPPPPPPPP..", ".mPPPPPPPPPPPPPi.", ".mPPPPPPPPPPPPPi.", "mPPPPPPPPPPPPPPPi", "iiiiiiiiiiiiiiiii", "CwwCwwwCwwCwwwCsi", "sCCCCCsCCCCCCssii", "iiiiiiiiiiiiiiii."), 7, 4, "n")
        for step, row in enumerate(range(4, 12)):
            stamp(image, ("4T",), 15 - (step // 2 if step < 3 else 1), row)
        lay(image, ("4.4", ".T.", "4.4"), 14, 3, "p")
        return outline(image, "n")
    # the covers, open flat
    covers = canvas(30, 22)
    for row in range(10):
        inset = 1 if row < 4 else 0
        for col in range(inset, 23 - inset):
            key = "i" if col in (10, 12) or row == 9 or col == 22 - inset else ("n" if col == 11 else ("m" if row == 0 or col == inset else "P"))
            dot(covers, 3 + col, 4 + row, key)
    over(image, outline(covers, "n"))
    if pages >= 1:
        stamp(image, ("wwwwwwww", "waaawaaw", "wwwwwwww", "waawaaaw", "wwwwwwww", "waaaawww", "wwwwwwwC", "CCCCCCCs"), 5, 4)
    if pages >= 2:
        stamp(image, ("wwwwwwwC", "waawaaaC", "wwwwwwwC", "waaaawaC", "wwwwwwwC", "waawaaCs", "wwwwwwCs", "CCCCCCss"), 16, 4)
    if pages >= 3:
        lay(image, ("4WWWWWW4", "WWrRWWWT", "WrrRRWWT", "rrrRRRWT", "W6666WWT", "LLMLLLLT", "WWWWWWWT", "TTTTTTT5"), 16, 6, "i")
    lay(image, (".EEF.", "EEFFa", "FFaad"), 22, 3, "n")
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
    """A strongbox whose lock is a domino, five and four; open, the lid is up and whole tiles stand in it."""
    image = canvas(26, 24)
    if opened:
        rect(image, 2, 1, 22, 6, "b")
        rect(image, 2, 1, 22, 1, "6")
        rect(image, 2, 1, 1, 6, "B")
        rect(image, 4, 3, 18, 3, "e")
        rect(image, 4, 3, 13, 1, "G")
        rect(image, 4, 3, 1, 3, "G")
        rect(image, 19, 3, 3, 3, "v")
        rect(image, 2, 7, 22, 8, "n")
        # tiles, whole: one upright, one leaning over the lid, one lying across the others
        for rows, x, y in ((("wwwwww", "wnwwws", "wwwwws", "wwwnws", "wwwwws", "aaaaad"), 14, 3),
                           (("wwwwww", "wnwnws", "wwnwws", "wnwnws", "wwwwws", "DDDDDD", "wwwwws", "wnwnws", "wwwwws", "wnwnws"), 4, 4),
                           (("wwwwwDwwwww", "wnwwwDwnwnw", "wwnwwDwwwww", "wwwnwDwnwnw", "sssssDsssss"), 11, 9)):
            lay(image, rows, x, y, "n")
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
        lay(image, ("ss", "sd"), 12, 16, "p")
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


def sea_flowers():
    """Flowers somebody threw on the water: three cut ones lying flat, each turned its own way, two loose
    petals and a leaf drifting off."""
    image = canvas(36, 16)
    for x0, y0, x1, y1 in ((7, 5, 16, 6), (17, 12, 26, 13), (19, 5, 28, 3)):
        piece = canvas(36, 16)
        line(piece, x0, y0, x1, y1, "G")
        line(piece, x0, y0 + 1, x1, y1 + 1, "e")
        over(image, outline(piece, "n"))
    stamp(image, ("g",), 11, 5)
    stamp(image, ("g",), 21, 12)
    lay(image, (".mRR.", "mRRRr", "RRyyr", "rRyrr", ".rrr."), 3, 3, "n")
    lay(image, (".www.", "wwwwC", "wyywC", "CyyCs", ".CCs."), 13, 10, "n")
    lay(image, (".1mm.", "1mmmP", "mmyyP", "mmyPP", ".PPP."), 28, 1, "n")
    lay(image, ("mR", "Rr"), 6, 12, "n")
    lay(image, ("ww", "wC"), 31, 10, "n")
    lay(image, (".gG", "GGe", "Ge."), 14, 1, "n")
    return outline(image, "n")


def _net_tops():
    """The mosquito net let down: its first row at every column."""
    return {x: 4 + round(abs((x - 21.5) / 19.5) ** 1.6 * 15) for x in range(2, 42)}


def _net_border(image, tops):
    """One thread of white inside the net's line."""
    for x in range(2, 42):
        light = "w" if x < 27 else "C"
        low = tops[x - 1] if 2 < x <= 21 else (tops[x + 1] if 22 <= x < 41 else 34)
        for y in range(tops[x], max(tops[x] + 1, low)):
            dot(image, x, y, light)
        dot(image, x, 34, light)
    for y in range(tops[2], 35):
        dot(image, 2, y, "w")
        dot(image, 41, y, "C")


def _blanket(image):
    """One long hump of blanket, from under the chin to the foot board."""
    hump = (25, 22, 20, 19, 18, 18, 18, 18, 19, 19, 20, 20, 21, 21, 21, 21, 20, 20, 20, 21, 22, 24)
    for step, top in enumerate(hump):
        for y in range(top, 30):
            key = "x" if y <= top + 1 and step < 19 else ("e" if y == 29 or step > 19 else "Y")
            dot(image, 16 + step, y, key)
    for x0, y0, x1, y1 in ((19, 27, 24, 23), (30, 26, 34, 24)):
        line(image, x0, y0, x1, y1, "e")


def cama_tapa():
    """What lies over the heads of who sleeps in `cama`: the blanket and the net's border, nothing else."""
    image = canvas(44, 40)
    _blanket(image)
    _net_border(image, _net_tops())
    return image


def cama(slept):
    """The family's bed, long enough to lie in: a low wooden cot, a striped mattress, a pillow and a folded
    sheet, the mosquito net knotted up on its string; slept in, the net comes down round the sleeper, drawn by
    its folds alone so that who lies there is seen. The pillow is left bare: the game lays the sleeper's own head
    on it, under `cama_tapa` (mijo-y-mija)."""
    image = canvas(44, 40)
    for x in (5, 37):
        rect(image, x, 32, 3, 6, "b")
        rect(image, x, 32, 1, 6, "B")
    # head and foot boards, mattress, side rail
    rect(image, 3, 18, 3, 16, "B")
    rect(image, 3, 18, 1, 16, "6")
    rect(image, 38, 22, 3, 12, "b")
    rect(image, 38, 22, 1, 12, "B")
    for row in range(9):
        for col in range(32):
            key = "w" if (col // 2) % 3 else "l"
            if row == 0:
                key = "w"
            elif row > 6:
                key = {"w": "C", "l": "U"}[key]
            dot(image, 6 + col, 21 + row, key)
    rect(image, 4, 30, 36, 3, "6")
    rect(image, 4, 30, 36, 1, "5")
    rect(image, 4, 32, 36, 1, "B")
    if not slept:
        lay(image, (".wwwww.", "wwwwwwC", "wwwwwCC", "wwwwCCs", ".CCCss."), 7, 20, "a")
        rect(image, 27, 21, 10, 8, "Y")
        rect(image, 27, 21, 10, 2, "x")
        rect(image, 27, 27, 10, 2, "e")
        line(image, 31, 21, 31, 28, "x")
        lay(image, (".wC.", "wwCs", "RRRr", "wwCs", "wCws", "wCCs", ".wCs", ".wC.", "..C."), 20, 4, "n")
        outline(image, "n")
        thin(image, 21, 0, 21, 4, "n")
        return image
    # the net behind the sleeper: one flat tone, and its folds from the knot down
    net = canvas(44, 40)
    tops = _net_tops()
    for x in range(2, 42):
        rect(net, x, tops[x], 1, 34 - tops[x], "s")
    for foot in (8, 16, 27, 35):
        for x, y in _curve(((21, 6), (21 + (foot - 21) * 0.8, 13), (foot, 33))):
            dot(net, x, y, "C")
    image = over(net, image)
    # the sleeper: a pillow and one long hump of blanket
    lay(image, (".wwwwwwwww.", "wwwwwwwwwwC", "wwwwwwwwwwC", "wwwwwwwwwCC", "wwwwwwwwCCs", ".CCCCCCCss."), 6, 21, "a")
    _blanket(image)
    _net_border(image, tops)
    lay(image, (".wwC.", "RRRRr"), 19, 3, "n")
    outline(image, "n")
    thin(image, 21, 0, 21, 3, "n")
    return image


def _crown(image, clumps, salt):
    """A head of leaves as round clumps laid from the back forward: each with one light patch on its upper
    left, a dark crescent round its lower right and a scalloped edge."""
    for index, (cx, cy, rx, ry) in enumerate(clumps):
        for y in range(cy - ry - 1, cy + ry + 2):
            for x in range(cx - rx - 1, cx + rx + 2):
                nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
                turn = math.atan2(ny, nx)
                if math.hypot(nx, ny) > 1.0 + 0.08 * math.sin(turn * 7 + index * 2 + salt):
                    continue
                leaf = noise((x + y % 2) // 2, y, salt + index) - 0.5
                lit = math.hypot((nx + 0.22) / 1.25, ny + 0.55) + 0.3 * leaf
                shade = math.hypot(nx + 0.24, ny + 0.42) + 0.2 * leaf
                dot(image, x, y, "g" if lit < 0.42 else ("G" if shade < 0.88 else ("e" if shade < 1.12 else ("v" if shade < 1.27 else "q"))))


def hamaca_dura():
    """The camp in the hardwood: two old mahoganies with round heads, one lower than the other, and a net
    hammock slung between them, torn from its lower edge, with dry leaves blown against the trunks."""
    image = canvas(88, 72)
    for x, lean, top in ((18, 1, 28), (64, -1, 34)):
        for y in range(top, 71):
            wide = 6 if y < 61 else 6 + (y - 60) // 2
            left = x + (lean if y < 45 else 0) - (wide - 6) // 2
            for col in range(wide):
                key = "6" if col == 0 else ("B" if col < wide // 2 + 1 else "b")
                if key == "B" and noise(col, y // 5, x) < 0.22:
                    key = "b"
                dot(image, left + col, y, key)
    for x0, y0, x1, y1 in ((21, 36, 12, 26), (22, 35, 31, 25), (67, 40, 58, 32), (68, 40, 77, 32)):
        line(image, x0, y0, x1, y1, "6")
        line(image, x0 + 1, y0, x1 + 1, y1, "B")
        line(image, x0 + 1, y0 + 1, x1 + 1, y1 + 1, "b")
    crowns = canvas(88, 72)
    _crown(crowns, ((67, 17, 11, 8), (56, 22, 9, 7), (78, 23, 9, 7), (62, 29, 10, 7), (74, 30, 9, 6)), 3)
    _crown(crowns, ((21, 9, 12, 8), (9, 16, 8, 7), (33, 15, 10, 8), (13, 24, 10, 7), (32, 25, 10, 7), (22, 20, 10, 7)), 8)
    over(image, outline(crowns, "q"))
    # the hammock: one tone of old rope, its strands on the slant, a pale rope along its edge
    for x in range(24, 65):
        t = (x - 24) / 40.0
        top = 43 + round(48 * t * (1 - t))
        deep = 2 + round(8 * (4 * t * (1 - t)) ** 0.7)
        rip = max(0, 7 - round(abs(x - 49.5) * (1.5 if x < 50 else 1.0) + 2 * noise(x, 3)))
        for row in range(deep - rip):
            key = "W" if row == 0 else ("6" if row == 1 or (x + row) % 3 == 0 else "5")
            if row == deep - 1:
                key = "6"
            dot(image, x, top + row, key)
    for x in (18, 64):
        lay(image, ("4T4T4T4", "T5T5T5B"), x - (0 if x == 18 else 1), 42, "p")
    # dry leaves blown against the feet
    stamp(image, ("...6.....t...", ".t63t...6t3..", "36t6t3.t6t36t"), 14, 68)
    stamp(image, ("....t....6..", "..6t3..t36t.", ".t36t63t6t36"), 61, 68)
    outline(image, "q")
    # three threads hang from the tear
    for points in (((47, 61), (47, 62), (46, 63), (46, 64), (47, 65)), ((50, 58), (50, 59), (51, 60), (51, 61), (50, 62), (50, 63), (51, 64), (51, 65), (50, 66)),
                   ((54, 61), (54, 62), (55, 63))):
        for x, y in points:
            if not image.alpha(x, y):
                dot(image, x, y, "p")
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


def asador():
    """The spit over a fire: two forked sticks driven in at its sides and a green one across them, its ends
    pointed. What roasts on it is drawn by the game, over the bar."""
    image = canvas(38, 23)
    for x, lean in ((4, 1), (32, -1)):
        for y in range(6, 22):
            stamp(image, ("6B" if y % 5 else "Bb",), x + (lean if y < 13 else 0), y)
        stamp(image, ("6...", "6..B", ".6B."), x + lean - 1, 3)
    for x in range(1, 37):
        dot(image, x, 5, "O" if x % 7 else "h")
        if 2 < x < 35:
            dot(image, x, 6, "h" if x % 7 else "V")
    return outline(image, "n")


def pry_plate(nails):
    """A plate of the freighter's deck held by four nails: the ones still in it stand proud with a light on
    their heads, the others left their hole, and with none it has slid off what it covered."""
    image = canvas(24, 15)
    left, top, wide = (2, 2, 20) if nails else (5, 4, 18)
    if not nails:
        rect(image, 1, 1, 18, 10, "n")
        rect(image, 2, 2, 16, 1, "p")
    rect(image, left, top, wide, 9, "B")
    for x in range(left, left + wide):
        for y in range(top + 1, top + 8):
            if noise(x // 2, y // 2, 31) < 0.2:
                dot(image, x, y, "b")
            elif noise(x // 3, y // 2, 17) > 0.86:
                dot(image, x, y, "o")
    rect(image, left, top, wide, 1, "3")
    rect(image, left, top + 8, wide, 2, "b")
    for index in range(4):
        x = left + 2 + index * (5 if nails else 4)
        stamp(image, ("Cs", "sd", "bb") if index < nails else ("nn", "p3"), x, top + 3)
    return outline(image, "n")


def net_over(wide, high):
    """The thrown net as it falls on something small: a dome of knotted cord open between its threads, a rope
    round its mouth and the leads that hold it down."""
    image = canvas(wide, high)
    half, floor = wide / 2.0, high - 4

    def inside(x, y):
        # it hangs from the back of what it caught and flares out to its leads
        down = (y + 1) / float(floor + 1)
        return 0 < down <= 1.0 and abs(x + 0.5 - half) <= (half - 1.0) * (0.64 * math.sqrt(min(1.0, down * 2.6)) + 0.36 * down * down)
    for y in range(high):
        for x in range(wide):
            if not inside(x, y):
                continue
            a, b = (x + y) % 6, (x - y) % 6
            if not (inside(x - 1, y) and inside(x + 1, y) and inside(x, y - 1)):
                dot(image, x, y, "B" if x < half else "b")
            elif a == 0 and b == 0:
                dot(image, x, y, "B")
            elif a == 0 or b == 0:
                dot(image, x, y, "4" if y < floor * 0.75 else "t")
    for x in range(1, wide - 1):
        y = floor + round(1.2 * math.sin(math.pi * (x - 1) / (wide - 3)))
        dot(image, x, y, "t" if x % 3 else "6")
        dot(image, x, y + 1, "b")
        if x % 6 == 3:
            stamp(image, ("sd", "dn"), x, y + 1)
    return image


PICTURES = {
    "workbench": lambda: sheet([workbench()]),
    "chest": lambda: sheet([chest(False), chest(True)]),
    "rain_catcher": lambda: sheet([rain_catcher(cups) for cups in range(4)]),
    "destilador": lambda: sheet([destilador(0, False), destilador(0, True), destilador(1, False), destilador(1, True), destilador(2, False)]),
    "caldero": lambda: sheet([caldero(level) for level in range(4)]),
    "buried_cache": lambda: sheet([buried_cache(False), buried_cache(True)], True),
    "cave_cache": lambda: sheet([cave_cache(False), cave_cache(True)]),
    "cofre_capitan": lambda: sheet([cofre_capitan(out) for out in (None, 0, 1, 2)]),
    "nevera_abierta": lambda: sheet([nevera(False), nevera(True)]),
    "jaba_abierta": lambda: sheet([jaba(False), jaba(True)]),
    "hueco": lambda: sheet([hueco(False), hueco(True)], True),
    "bottle_wreck": lambda: sheet([bottle_wreck()]),
    "stake": lambda: sheet([stake()], True),
    "sign_post": lambda: sheet([sign_post()]),
    "sign_sticks": lambda: sheet([sign_sticks()]),
    "sign_slogan": lambda: sheet([sign_slogan()]),
    "sign_muros": lambda: sheet([muro(index) for index in range(len(REPLIED))]),
    "consignas": lambda: sheet([consigna(index) for index in range(len(CONSIGNAS))]),
    "sign_pintada": lambda: sheet([sign_pintada()]),
    "sign_radio": lambda: sheet([sign_radio()]),
    "sign_boya": lambda: sheet([sign_boya()]),
    "sign_pilote": lambda: sheet([sign_pilote()]),
    "sign_papel": lambda: sheet([sign_papel()]),
    "sign_tabla": lambda: sheet([sign_tabla()]),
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
    "sea_flowers": lambda: sheet([sea_flowers()]),
    "cama_familia": lambda: sheet([cama(False), cama(True)]),
    "cama_tapa": cama_tapa,
    "hamaca_dura": lambda: sheet([hamaca_dura()]),
    "refri": lambda: sheet([refri()]),
    "pebbles": pebbles,
    "decor_rope": decor_rope,
    "decor_drag": decor_drag,
    "nasa": lambda: sheet([nasa(state) for state in ("empty", "baited", "full", "full_2", "robbed")]),
    "asador": lambda: sheet([asador()]),
    "pry_plate": lambda: sheet([pry_plate(nails) for nails in (4, 3, 2, 1, 0)]),
    "net_over": lambda: net_over(27, 20),
    "net_over_wide": lambda: net_over(41, 26),
}
# Open cord: a line round every mesh would make a black sheet of it. Their cord goes without one.
NETS = ("net_over", "net_over_wide")
CORD = "4t6bBsd"
# Drawn over the heads in the bed, inside its line: a line of its own would cross their faces.
COVER = "xeYwC"
FLAT = ("pebbles", "decor_rope", "decor_drag", "hueco", "buried_cache", "stake")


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
