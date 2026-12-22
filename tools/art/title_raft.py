"""Paints the raft of the title screen (la-balsa-de-verdad): four balseros on a balsa of tubes, drums and a
door, broadside against the last sun, which is behind them and shines through the patched sail.

Everything is painted in the dark tones it has with the light behind it, then `backlit` runs the sun along
each top edge. Two frames of 176x108 side by side: in the second the raft rides a pixel higher and the
pennant has turned over. Colours are the letters of paint.KEYS. Goes to fixes/ui/, where ui.py reads it.

Usage: python -I tools/art/title_raft.py [--out tools/art/fixes]
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

from paint import canvas, dot, key_at, line, noise, outline, over, rect, stamp  # noqa: E402
from rafts import painter  # noqa: E402

WIDTH, HEIGHT = 176, 108
DECK = 84
MAST = 86
# What a colour turns into along an edge the sun is behind.
RIM = {"n": "o", "p": "o", "b": "t", "i": "o", "u": "t", "r": "T", "q": "o", "V": "t", "B": "T", "7": "t", "3": "T", "D": "t", "h": "T", "P": "T", "6": "T"}

HELMSMAN = (
    ".....rrrrrr.....",
    "....rrrrrrrr....",
    "...rrrrrrrrrr...",
    "...rrrrrrrrrrrr.",
    "...nnbbbbbb.....",
    "...nbbbbbbbb....",
    "...nbbbbbbb.....",
    "....bbbbbb......",
    ".....bbbb.......",
    "...uuuuuuuu.....",
    "..uuuuuuuuuu....",
    ".uuuuuuuuuuu....",
    ".uu7uuuuuu7uu...",
    "uu7.uuuuuu7uu...",
    "uu..uuuuuu.7bb..",
    "bb..7uuuuu..bb..",
    "bbb.7uuuu7......",
    ".bb.77uu77......",
    "....VVVVVV......",
    "....VVVVVV......",
    "....VVV.VVV.....",
    "....VVV.VVV.....",
    "....VV...VV.....",
    "....VV...VV.....",
    "....bb...bb.....",
    "....bb...bb.....",
    "....nnn..nnn....",
)
WOMAN = (
    "......nnnnn.......",
    "....nnnnnnnn......",
    "...nnnnnnnnnn.....",
    "...nnnnnnnnnn.....",
    "...nnnnbbbbbn.....",
    "...nnnbbbbbbb.....",
    "...nnnbbbbbb......",
    "...nnnnbbbb.......",
    "..nnnn.bbb........",
    "..nnnrrrrrr.......",
    "..nnrrrrrrrr......",
    "..n.rrrrrrrrr.....",
    "....rrrrrrbbbb....",
    "....prrrrr..bbb...",
    "....prrrrrrppp....",
    "....PPPPPPPPPPPP..",
    "...PPPPPPPPPPPPP..",
    "...PPPPPPPPPPPPP..",
    "............bbb...",
    "............bb....",
    "............bb....",
    "............nnn...",
)
LOOKOUT = (
    ".....nnnnn......",
    "....nnnnnnn.....",
    "...nnnnnnnnn....",
    "...nnnnnnnbbbbb.",
    "...nnnbbbbbbbb..",
    "...nnbbbbbb.ii..",
    "...nnbbbbb.iii..",
    "....bbbbb.iii...",
    ".....bbb.iii....",
    "...iiiiiiii.....",
    "..iiiiiiiii.....",
    ".iiiiiiiii......",
    ".iiiiiiiii......",
    ".ii.iiiiii......",
    ".ii.iiiiii......",
    ".bb.iiiiii......",
    ".bb.iiiiii......",
    "....pppppp......",
    "....BBBBBB......",
    "....BBBBBBB.....",
    "....BBB.BBB.....",
    "....bbb.bbb.....",
    "....bb...bb.....",
    "....bb...bb.....",
    "....bb...bb.....",
    "....bb...bb.....",
    "....bbb..bbb....",
)
FISHER = (
    "......3333.......",
    ".....333333......",
    ".....bbbbbb......",
    "..33333333333333.",
    "....DbbbbbD......",
    "....bbbbbbb......",
    "....DDbbbbD......",
    ".....DDDDD.......",
    "......DDD........",
    "...DDDDDDDD......",
    "..DDDDDDDDDbbb...",
    "..DDDDDDDDbbbbb..",
    "..qDDDDDDDD......",
    "..qDDDDDDD.......",
    "..qqDDDDDq.......",
    "..77777777777777.",
    ".777777777777777.",
    ".777777777777777.",
    "............777..",
    "............bbb..",
    "............bb...",
    "............bb...",
)


def backlit(image, west=False):
    """The sun behind: every top edge lights, and the edge toward the middle of the picture a little.
    `west`: the west edge too, on somebody who would sink into the dark of the deck."""
    lit = []
    for y in range(image.height):
        for x in range(image.width):
            key = key_at(image, x, y)
            if key not in RIM:
                continue
            if key_at(image, x, y - 1) == ".":
                lit.append((x, y, RIM[key]))
            elif key_at(image, x + (1 if x < MAST else -1), y) == "." and y < 60:
                lit.append((x, y, {"T": "3", "t": "3", "o": "b"}[RIM[key]]))
            elif west and key_at(image, x - 1, y) == ".":
                lit.append((x, y, RIM[key]))
    for x, y, key in lit:
        dot(image, x, y, key)
    return image


def side_tube(image, cx, cy, rx, ry):
    """An inner tube seen from the side."""
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            share = ((x + 0.5 - cx) / rx) ** 4 + ((y + 0.5 - cy) / ry) ** 2
            if share < 1:
                dot(image, x, y, "D" if y < cy - ry * 0.45 else "q" if y < cy + 1 else "n")
    for x in (round(cx - rx * 0.45), round(cx + rx * 0.45)):
        for y in range(math.floor(cy - ry) + 1, math.ceil(cy + ry)):
            dot(image, x, y, "B" if y < cy else "b")


def side_drum(image, x, y, width, height, ramp):
    dark, body, light = ramp
    for row in range(height):
        for col in range(width):
            if row in (0, height - 1) and col in (0, width - 1):
                continue
            key = light if row < 3 else body if row < height - 4 else dark
            if col in (width // 3, 2 * width // 3):
                key = dark
            dot(image, x + col, y + row, key)


def sail(image):
    """Three old cloths sewn into one, the sun coming through: one round glow behind the middle one, its
    edges bent by the belly of the cloth and broken only where a seam is, the patches dark."""
    top, foot = 13, 62
    for y in range(top, foot + 1):
        share = (y - top) / (foot - top)
        belly = math.sin(share * math.pi) * 5
        left = round(52 - 2 * share + belly * 0.7)
        right = round(122 + 1 * share + belly)
        for x in range(left, right):
            across = (x - left) / (right - left)
            if y > foot - 1 - round(math.sin(across * math.pi) * 5):
                continue
            # How far from the sun behind it: each cloth hangs a little its own way, so the rings step there.
            bent = share - 0.07 * math.sin(across * math.pi)
            far = math.hypot((across - 0.5) / 0.40, (bent - 0.20 - (0.05, 0.0, 0.07)[min(2, int(across * 3))]) / 0.46)
            key = "t" if far < 0.52 else "o" if far < 0.98 else "3" if far < 1.42 else "B" if far < 1.80 else "b"
            seam = across * 3 % 1
            if seam < 0.035 and 0.1 < across < 0.95:
                key = "b" if y % 3 else "p"
            if x == left or x == right - 1:
                key = "b"
            dot(image, x, y, key)
    # Patches: a flowered sheet, a flour sack and a square of tarp. What is doubled lets less sun through.
    for x, y, width, height, key, low in ((60, 24, 15, 12, "3", "b"), (98, 34, 17, 13, "r", "p"), (69, 43, 10, 9, "B", "b"), (104, 17, 10, 8, "B", "b")):
        rect(image, x, y, width, height, key)
        for col in range(0, width):
            dot(image, x + col, y, low if col % 2 else "T" if y < 30 else "t")
            dot(image, x + col, y + height - 1, low)
        for row in range(0, height, 2):
            dot(image, x, y + row, low)
            dot(image, x + width - 1, y + row, low)
    for x, y in ((64, 28), (70, 31), (66, 33)):
        stamp(image, (".r.", "rTr", ".r."), x - 1, y - 1)


def pennant(image, turn):
    rows = (("rr......", "rrrrr...", "rrrrrrrr", "..rrrrr.", "....r..."), ("....r...", "..rrrrr.", "rrrrrrrr", "rrrrr...", "rr......"))[turn]
    stamp(image, rows, MAST + 2, 1)


def raft(turn):
    image = canvas(WIDTH, HEIGHT)
    # The steering oar, over the stern into the water.
    for i in range(46):
        x, y = 38 - round(i * 0.72), 58 + i
        rect(image, x, y, 2, 1, "b" if i % 9 else "B")
        if i > 33:
            rect(image, x - 2, y, 6, 1, "B")
    # Floats: tubes and drums, the raft's whole length.
    for x, width, ramp in ((52, 25, "nib"), (99, 25, "npb")):
        side_drum(image, x, 88, width, 11, ("n", ramp[1], {"i": "u", "p": "b"}[ramp[1]]))
    for cx in (38, 88, 138):
        side_tube(image, cx, 93, 14.5, 7)
    # The deck's edge, a board of every length and one end of the blue door.
    for x, width, key, low in ((22, 19, "B", "b"), (40, 24, "b", "p"), (63, 28, "7", "n"), (90, 17, "B", "b"), (106, 26, "b", "p"), (131, 24, "B", "b")):
        rect(image, x, DECK, width, 3, key)
        rect(image, x, DECK + 3, width, 1, low)
        dot(image, x, DECK + 1, "n")
    for x in (28, 47, 74, 102, 128, 147):
        stamp(image, ("tt", "63", "3b", "3b", "bb", "bp"), x, DECK - 1)
    # The mast, its yard and the lines that hold it.
    for y in range(3, DECK):
        stamp(image, ("3Bbp",), MAST, y)
    for x0, y0, x1, y1 in ((MAST + 1, 8, 26, DECK), (MAST + 2, 8, 152, DECK)):
        line(image, x0, y0, x1, y1, "b")
    cloth = canvas(WIDTH, HEIGHT)
    sail(cloth)
    for x in range(48, 128):
        stamp(cloth, ("t", "3", "b"), x, 11)
    for x in (52, 62, 74, 98, 110, 121):
        stamp(cloth, ("TT", "t6", "63", "3b", "b."), x, 10)
    for x0, x1 in ((51, 46), (127, 132)):
        line(cloth, x0, 60, x1, DECK, "6")
    over(image, outline(cloth, "n"))
    for y in range(3, DECK):
        if y < 12 or y > 57:
            stamp(image, ("3Bbp",), MAST, y)
    pennant(image, turn)
    crew = canvas(WIDTH, HEIGHT)
    # What they brought: a jug, a sack, a crate to sit on and the box with the little saint in it.
    stamp(crew, ("...bb...", "..pbbp..", ".bbBBbb.", "bBBbbBBb", "bBbbbbBb", "bbbbbbbb", ".bbbbbb."), 96, DECK - 7)
    rect(crew, 51, DECK - 7, 16, 7, "B")
    rect(crew, 51, DECK - 7, 16, 1, "T")
    rect(crew, 51, DECK - 6, 16, 1, "3")
    for col in (55, 61):
        rect(crew, col, DECK - 7, 1, 7, "p")
    rect(crew, 51, DECK - 4, 16, 1, "p")
    rect(crew, 51, DECK - 3, 16, 1, "3")
    stamp(crew, (".7777.", "7uu777", "7uu777", "777777", "777777", "77777n"), 74, DECK - 6)
    for rows, x, foot in ((HELMSMAN, 29, DECK), (WOMAN, 49, DECK), (LOOKOUT, 108, DECK), (FISHER, 130, DECK + 4)):
        figure = canvas(WIDTH, HEIGHT)
        stamp(figure, rows, x, foot - len(rows))
        over(crew, outline(backlit(figure, rows is WOMAN), "n"))
    # The butt of the old man's rod; the rest of it has no weight to outline (tackle).
    for i in range(11):
        dot(crew, *rod(i), "B")
    over(image, crew)
    # The lamp on the mast, lit already.
    stamp(image, (".bbb.", "bToTb", "bywyb", "bTyTb", ".bbb."), MAST - 1, 64)
    return image


def rod(i):
    """The i-th pixel of the fishing rod, bending down toward its tip under the weight of nothing."""
    return 143 + i, 74 - round(i * 0.92 - i * i * 0.013)


def tackle(image, up):
    """The thin half of the rod, the line hanging in a slack curve and the float that does not go under."""
    for i in range(11, 27):
        x, y = rod(i)
        dot(image, x, y - up, "t")
    x0, y0 = rod(26)
    y0 -= up
    for y in range(y0 + 1, 97):
        share = (y - y0) / (97 - y0)
        dot(image, x0 - round(3.2 * math.sin(share * math.pi * 0.85) - 0.4), y, "s" if y % 5 else "a")
    x = x0 - round(3.2 * math.sin(math.pi * 0.85) - 0.4)
    stamp(image, ("RR", "ww"), x - 1, 97)
    stamp(image, ("CC..CC", ".CCCC."), x - 3, 99)


def reflection(image):
    """On the water under it: the hull's dark, broken by the swell, and the sail's colour in it."""
    for row in range(9):
        y = 99 + row
        for x in range(18, 160):
            far = abs(x - MAST) / 74
            if noise((x + row * 3) // 6, row, 111) < 0.78 - row * 0.075 - far * 0.25 and row % 2 == 0:
                key = "n"
                if abs(x - 90) < 26 and noise((x + row * 5) // 5, row, 112) < 0.42:
                    key = "o" if row < 6 else "b"
                dot(image, x, y, key)


def title_raft(turn):
    image = canvas(WIDTH, HEIGHT)
    reflection(image)
    over(image, outline(raft(turn), "n"), 0, -turn)
    tackle(image, turn)
    return image


SHEETS = {"ui/title_raft": (lambda: title_raft(0), lambda: title_raft(1))}

if __name__ == "__main__":
    sys.exit(painter(SHEETS, "title_raft.py", __doc__))
