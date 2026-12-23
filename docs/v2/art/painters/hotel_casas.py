"""Paints what has a roof at the hotel of v2 (docs/v2/art/hotel-casas.md): the main building and its lobby, the four
bungalows, the ranchon with the buffet, the tool shed and the guard's booth.

Usage: python3 -I docs/v2/art/painters/hotel_casas.py [a board | sheets | screens ...]     (with none, all of it)
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import houses  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, outline, over, rect, stamp  # noqa: E402

T = 16
# The hotel's paint, dark to light: its white in the shade and in the sun, its one turquoise, its coral that has faded.
WHITE = "asCw"
TURQUOISE = "78NXY"
CORAL = "32"
# One tone down for whatever a shadow falls on: houses.py's, and the hotel's turquoise.
DOWN = dict(houses.DOWN, N="8", X="N", Y="X", Q="8", i="n")
_made = {}


def once(make):
    """Every drawing is painted once a run: `hotel.world` asks for them again for each board."""
    def given(*args):
        if (make.__name__, args) not in _made:
            _made[make.__name__, args] = make(*args)
        return _made[make.__name__, args]
    given.__name__ = make.__name__
    return given


# ---- the main building ---------------------------------------------------------------------------
# Two pictures, one behind whoever stands in the lobby and one before them. The island's pixel of the front's top left
# is (480, 218): it is 256 wide, 150 tall and stands on the porch's front edge, y 368. The bays go by cells, so a
# pillar stands between two cells and never over anybody: 32, 64, the tower's 64, 64 and 32.

FRONT = (256, 150)
FRONT_AT = (480, 218)
BACK = (256, 38)
BACK_AT = (480, 286)
TOWER = (96, 160)
# The middles of the pillars, on the edges of cells; the first and the last stand inside the corners.
PILLARS = (4, 32, 96, 160, 224, 251)
ROOMS = (0, 32, 64, 160, 192, 224)
FLOORS = (16, 40)
FLOOR = 24
BEAM = 64
OPENING = 73
# One of the twenty-six palms of the frieze, painted and with its paint gone.
PALM = ("X.X.X", ".XNX.", "X.h.X", "..h..", "..h..")
GHOST = ("C.C.C", ".CsC.", "C.C.C", "..C..", "..C..")
PALMS = 26
# Five palms are left in the ground, and as many still have their paint.
PAINTED = (3, 8, 12, 17, 23)
# What hangs on the balconies' rails, by floor and room: half of them have a towel. No three bands of one flag.
TOWELS = {
    (0, 0): "RR1RRR1RR", (0, 2): "4t4t4t4t4", (0, 4): "99C999C99",
    (1, 1): "mmmmmmmmm", (1, 3): "oo4o4o4oo", (1, 5): "OOO4O4OOO",
}
SWAN_ROOM = (1, 2)
STOLEN_DOOR = (1, 4)
SWAN = (".ww....", "ow.....", ".w..w..", ".w.www.", ".wwwwwC", "..wwwC.")
EMBLEM = (
    "....NN...NN....",
    "..NNNNN.NNNNN..",
    ".NNNNNNNNNNNNN.",
    "NNN.NNNNNNN.NNN",
    "N..NNN.N.NNN..N",
    "..NN...N...NN..",
    "..N....8....N..",
    ".......8.......",
    "......88.......",
    "......8........",
    "......8........",
    ".....88........",
    ".....8.........",
    "....888........",
)
ROOF_TANK = (
    "....8NNNNN8.....",
    "..CCCCCCCCCCss..",
    ".wwwwCCCCCCCCss.",
    ".wwCCCCCCCCsssa.",
    ".wwCCCCCCCCsssa.",
    ".XYXXXXXXXXNNN8.",
    ".XYXXXXXXXXNNN8.",
    ".wwCCCCCCCCsssa.",
    ".wwCCCCCCCCsssa.",
    "..CCCCCCCCsssa..",
)


def room(image, x, y, floor, number):
    """One room of 32: the loggia in its own shade, a louvred door, a window and the rail over the slab."""
    wide, tall = 29, FLOOR - 3
    rect(image, x + 3, y, wide, tall, "C")
    rect(image, x + 3, y, wide, 3, "s")
    rect(image, x + 3, y, 2, tall, "s")
    # the wall between two rooms, lit on its left
    rect(image, x, y, 2, tall, "w")
    rect(image, x + 2, y, 1, tall, "C")
    # the door
    dx, dy = x + 7, y + 4
    if (floor, number) == STOLEN_DOOR:
        # its frame, three hinges with nothing on them and the room: a made bed and a picture over it
        rect(image, dx - 1, dy - 1, 12, tall - 3, "w")
        rect(image, dx, dy, 10, tall - 4, "p")
        rect(image, dx, dy, 10, 1, "n")
        rect(image, dx + 4, dy + 5, 6, 2, "w")
        rect(image, dx + 7, dy + 4, 3, 1, "C")
        rect(image, dx + 3, dy + 7, 7, 2, "X")
        for at in (dy + 1, dy + 5):
            rect(image, dx, at, 1, 2, "t")
    else:
        rect(image, dx - 1, dy - 1, 12, tall - 3, "N")
        rect(image, dx, dy, 10, tall - 4, "8")
        for row in range(dy + 1, dy + tall - 4, 2):
            rect(image, dx + 1, row, 3, 1, "N")
            rect(image, dx + 6, row, 3, 1, "N")
        rect(image, dx + 4, dy, 2, tall - 4, "7")
    # the window, its curtain drawn or half drawn
    wx = x + 20
    rect(image, wx, y + 4, 10, 9, "w")
    rect(image, wx + 1, y + 5, 8, 7, "i")
    drawn = 0 if (floor, number) == SWAN_ROOM else (8, 3, 5, 8, 2)[(number + floor * 2) % 5]
    rect(image, wx + 1, y + 5, drawn, 7, "E")
    for col in range(0, drawn, 2):
        rect(image, wx + 1 + col, y + 5, 1, 7, "F")
    # the rail: white panels between turquoise posts
    top = y + 12
    rect(image, x + 3, top, wide, 1, "X")
    rect(image, x + 3, top + 1, wide, 7, "w")
    rect(image, x + 3, top + 1, wide, 1, "C")
    rect(image, x + 3, top + 7, wide, 2, "C")
    for col in range(x + 3, x + 3 + wide, 7):
        rect(image, col, top + 1, 1, 8, "N")
    cloth = TOWELS.get((floor, number))
    if cloth:
        left = x + 7 + (number * 5 + floor * 3) % 11
        for col, tone in enumerate(cloth):
            rect(image, left + col, top - 1, 1, 9, tone)
            dot(image, left + col, top - 1, "w" if tone != "w" else "C")
            rect(image, left + col, top + 7, 1, 1, DOWN.get(tone, tone))
        rect(image, left + 9, top, 1, 7, "s")
        rect(image, left + 1, top + 8, 9, 1, "s")
    if (floor, number) == SWAN_ROOM:
        stamp(image, SWAN, x + 21, top - 5)


def slab(image, x, y, wide):
    rect(image, x, y, wide, 1, "w")
    rect(image, x, y + 1, wide, 1, "C")
    rect(image, x, y + 2, wide, 1, "s")


def pillar(image, middle, top, foot):
    x = middle - 2
    for col, tone in enumerate("wwCCs"):
        rect(image, x + col, top, 1, foot - top, tone)
    rect(image, x, top, 5, 1, "s")
    rect(image, x, foot - 8, 5, 8, "N")
    rect(image, x, foot - 8, 1, 8, "X")
    rect(image, x + 4, foot - 8, 1, 8, "8")
    rect(image, x, foot - 9, 5, 1, "2")


def pierced(image, x, y, columns, rows):
    """A screen of pierced blocks, each a round hole with a cross of light in it."""
    block = ("XXXXXXX", "XN88NNX", "X8NYN8X", "X8YYY8X", "XNNYNNX", "XNN8NNX")
    for row in range(rows):
        for col in range(columns):
            stamp(image, [r[:6] for r in block], x + col * 6, y + row * 6)
    rect(image, x - 1, y - 1, columns * 6 + 2, 1, "s")
    rect(image, x - 1, y, 1, rows * 6, "s")
    rect(image, x + columns * 6, y, 1, rows * 6 + 1, "w")
    rect(image, x, y + rows * 6, columns * 6, 1, "w")


@once
def main_front():
    image = canvas(*FRONT)
    # the wings: the roof behind its parapet, two floors of rooms
    for left, right in ((1, TOWER[0]), (TOWER[1], FRONT[0] - 1)):
        rect(image, left, 7, right - left, 1, "w")
        rect(image, left, 8, right - left, 3, "F")
        rect(image, left, 8, right - left, 1, "a")
        rect(image, left, 11, right - left, 1, "w")
        rect(image, left, 12, right - left, 3, "C")
        rect(image, left, 14, right - left, 1, "2")
        rect(image, left, 15, right - left, 1, "s")
    stamp(image, ROOF_TANK, 202, 1)
    for floor, y in enumerate(FLOORS):
        for number, x in enumerate(ROOMS):
            room(image, x, y, floor, number)
            slab(image, x, y + FLOOR - 3, 32)
    # the tower of the stairs, a step before the wings: its shade falls on the right one
    left, right = TOWER
    rect(image, right, 11, 3, BEAM - 11, "s")
    rect(image, left, 2, right - left, 1, "w")
    rect(image, left, 3, right - left, 2, "F")
    rect(image, left, 5, right - left, BEAM - 5, "w")
    rect(image, left, 6, right - left, 1, "C")
    rect(image, left, 7, right - left, 1, "2")
    rect(image, right - 6, 5, 6, BEAM - 5, "C")
    rect(image, right - 1, 5, 1, BEAM - 5, "s")
    ellipse(image, 128, 24, 14, 14, "N")
    ellipse(image, 128, 24, 13, 13, "4")
    ellipse(image, 134, 30, 5, 5, "2")
    for y in range(31, 38):
        for x in range(114, 142):
            if key_at(image, x, y) in "42":
                dot(image, x, y, "X" if y > 31 else "Y")
    stamp(image, EMBLEM, 120, 17)
    pierced(image, 104, 42, 8, 3)
    # the beam over the lobby with its frieze
    rect(image, 1, BEAM, FRONT[0] - 2, OPENING - BEAM, "w")
    rect(image, 1, BEAM, FRONT[0] - 2, 1, "C")
    rect(image, 1, OPENING - 2, FRONT[0] - 2, 1, "2")
    rect(image, 1, OPENING - 1, FRONT[0] - 2, 1, "s")
    for index in range(PALMS):
        stamp(image, PALM if index in PAINTED else GHOST, 13 + index * 9, BEAM + 2)
    for middle in PILLARS:
        pillar(image, middle, OPENING, FRONT[1] - 1)
    # nothing touches the picture's sides: the line goes there
    for y in range(FRONT[1]):
        dot(image, 0, y, ".")
        dot(image, FRONT[0] - 1, y, ".")
    # the right edge of all of it is in shade
    for y in range(7, OPENING):
        dot(image, FRONT[0] - 2, y, DOWN.get(key_at(image, FRONT[0] - 2, y), "s"))
    outline(image, "n")
    stamp(image, houses.AERIAL, 230, 0)
    for lamp, (x, y) in zip((LAMP, LAMP, LAMP_BARE), LAMP_AT):
        stamp(image, lamp, x - 4, y)
    return image


# What the lobby has against its wall. The wall's foot is row 34 of the picture (the island's y 320).
CLOCK = (".444.", "4wnw4", "4wnn4", "4www4", ".444.")
BELL = ("..k..", ".wCs.", "wCCsa", "aaaaa")
BOOK = ("wwwwEwwwC", "waawEwaaC", "hhhhhhhhh")
SOFA = (
    "...tttttttttttttttttttttttttt...",
    "..t6t6t6t6t6t6t6t6t6t6t6t6t6tB..",
    ".tt6t6t6t6t6t6t6t6t6t6t6t6t6tBB.",
    "ttBXXXXXXXXXXBXXXXXXXX2224222BtB",
    "t6BXXXXXXXXXNBXXXXXXXX222422NB6B",
    "t6BXXXXXXXXNNBXXXXXXXX2224223B6B",
    "t6BYYYYYYYYYYBYYYYYYYY2224222B6B",
    "t6BNNNNNNNNNNBNNNNNNNN2224223B6B",
    "ttttttttttttttttttttttt22422tttB",
    "6B6B6B6B6B6B6B6B6B6B6B6B6B6B6B6b",
    "6b............................6b",
    "6b............................6b",
)
FERN = (
    "..G...G..",
    "G..Ge.G.G",
    ".GeGGeGe.",
    "GeGeGGeGe",
    ".eGeeGev.",
    "e.eeve..v",
    "..wwwwC..",
    "..NNNN8..",
    "..wwwCs..",
    "...wCs...",
)


@once
def main_back():
    image = canvas(*BACK)
    rect(image, 0, 0, 256, 35, "s")
    rect(image, 0, 0, 256, 9, "a")
    rect(image, 0, 24, 256, 10, "8")
    rect(image, 0, 24, 256, 1, "2")
    rect(image, 0, 34, 256, 3, "7")
    # a door of the house's own, with its round window
    rect(image, 72, 9, 16, 26, "C")
    rect(image, 73, 10, 14, 25, "N")
    rect(image, 73, 10, 1, 25, "X")
    rect(image, 86, 10, 1, 25, "8")
    ellipse(image, 80, 17, 3, 3, "C")
    ellipse(image, 80, 17, 2, 2, "i")
    rect(image, 84, 23, 1, 2, "y")
    # a photo of this same beach
    rect(image, 39, 10, 17, 12, "t")
    rect(image, 40, 11, 15, 10, "Y")
    rect(image, 40, 17, 15, 4, "S")
    stamp(image, ("e.e.e", ".eee.", "e.h.e", "..h..", "..h.."), 45, 13)
    # the three clocks of a great hotel, which all say the same
    for x in (166, 174, 182):
        stamp(image, CLOCK, x, 11)
    stamp(image, SOFA, 175, 24)
    for x in (14, 238):
        stamp(image, FERN, x - 4, 25)
    # the pigeonholes, one for each palm there was
    rect(image, 100, 5, 56, 19, "B")
    rect(image, 100, 5, 56, 2, "6")
    for row in range(2):
        for col in range(13):
            x, y = 102 + col * 4, 7 + row * 8
            rect(image, x, y, 3, 7, "p")
            if (row * 13 + col) not in (4, 15, 22):
                rect(image, x + 1, y + 1, 1, 2, "t")
                rect(image, x + 1, y + 3, 1, 2, "N")
            rect(image, x, y + 7, 3, 1, "6")
    # the desk
    rect(image, 101, 25, 54, 12, "B")
    rect(image, 101, 24, 54, 2, "T")
    rect(image, 101, 26, 54, 1, "b")
    for x in range(105, 152, 8):
        rect(image, x, 28, 6, 7, "6")
        rect(image, x, 28, 6, 1, "b")
        rect(image, x + 5, 28, 1, 7, "t")
    rect(image, 101, 36, 54, 1, "b")
    rect(image, 100, 24, 1, 13, "n")
    rect(image, 155, 24, 1, 13, "n")
    stamp(image, BELL, 113, 21)
    stamp(image, BOOK, 128, 22)
    rect(image, 0, 37, 256, 1, "n")
    for x in (0, 1, 254, 255):
        rect(image, x, 0, 1, BACK[1], ".")
    rect(image, 2, 0, 252, 1, "n")
    rect(image, 2, 0, 1, BACK[1], "n")
    rect(image, 253, 0, 1, BACK[1], "n")
    return image


# The three lamps of the lobby hang in the front picture. The first one works, over the rack of the caps; the second is
# whole and out; the third has lost its globe. A globe is one flat colour, because that is what the game lights
# (`WindowLights`: the pixels of the pane that are exactly its glass).
GLASS = "C"
LAMP_AT = ((64, 73), (128, 73), (192, 73))
LAMP = (
    "....n....",
    "....n....",
    "...nnn...",
    ".nnCCCnn.",
    "nwwCCCCCn",
    "nwCCCCCCn",
    "nCCCCCCCn",
    ".nCCCCCn.",
    "..nnnnn..",
)
LAMP_BARE = (
    "....n....",
    "....n....",
    "....n....",
    "...n.....",
    "..n......",
    "..nn.....",
    ".nssn....",
    ".naan....",
    "..nn.....",
)
LAMP_PANE = (60, 76, 9, 5)
# In the middle of what the lobby's program leaves free of the door: there is floor all round it.
RUG_AT = (600, 353)
PANE_LIT, PANE_BRIGHT = (217, 160, 102, 255), (239, 213, 71, 255)


def glowing(image, pane, glass):
    """What `WindowLights` draws over a picture whose dark glass is `glass` in `pane` (x, y, width, height)."""
    out, (x, y, wide, tall) = canvas(image.width, image.height), pane
    for yy in range(y, y + tall):
        for xx in range(x, x + wide):
            if key_at(image, xx, yy) == glass:
                out.set(xx, yy, PANE_BRIGHT if y + tall - yy <= max(tall // 2, 1) else PANE_LIT)
    return out


@once
def front_lit():
    return glowing(main_front(), LAMP_PANE, GLASS)


@once
def rug():
    """The rug at the door: 30x14, worn pale where everybody has come in."""
    image = canvas(32, 14)
    rect(image, 1, 0, 30, 14, "N")
    rect(image, 3, 2, 26, 10, "X")
    rect(image, 4, 3, 24, 8, "2")
    ellipse(image, 16, 7, 7, 3.5, "T")
    for y in range(0, 14, 2):
        dot(image, 0, y, "4")
        dot(image, 31, y, "4")
    return image


# ---- the bungalows -------------------------------------------------------------------------------
# One house, painted once, and four of them: 48 wide and 66 tall, its foot on the back edge of its porch (the island's
# y 320, 320, 464 and 576). The door stands over the porch's first cell, the window over the second, where the curtain
# cord is, and the third has the wall for a thing of its own. The house alone is what is seen once the cord is gone.

HOUSE = (48, 66)
BUNGALOWS = ((48, 20), (53, 20), (61, 29), (61, 36))
DOOR = (4, 38, 14, 26)
PANE = (22, 42, 9, 11)
DIGITS = ((".N.", "NN.", ".N.", ".N.", "NNN"), ("NN.", "..N", ".N.", "N..", "NNN"),
          ("NN.", "..N", "NN.", "..N", "NN."), ("N.N", "N.N", "NNN", "..N", "..N"))
ROCKER = (
    "tt..........",
    "t66.........",
    ".t66........",
    ".tB6........",
    "..t66.......",
    "..tB6.......",
    "...t6ttttt..",
    "...tB6...6..",
    "...t66...6..",
    "...242424B..",
    "...2323233..",
    "...6.....6..",
    "B..6.....6.B",
    "6B.6.....6B6",
    ".6666666666.",
)
HAT = (
    "...tTTt....",
    "..tTTT6t...",
    "..RRRRRr...",
    ".tTTTt666..",
    "tTTttt6666.",
    ".t66666BB..",
)
FLIPFLOPS = ("RR.RR", "R4.4R", "RR.RR", "rr.rr")
MOON = (".ii.", "iyyi", "iy.i", "iyyi", ".ii.")
COOLER = (
    "EEEEEEEEEF",
    "EaaaaaaEFF",
    "ECCCCCCENF",
    "EaaaaaaEFF",
    "ECCCCCCEFF",
    "FFFFFFFFFa",
)
BUCKET = ("s.ss.a", "RzzzzR", "RRRRRr", "R2RRrr", ".RRrr.", ".RRrr.")
BED_SWAN = ("...ww.....", "..ow.w....", "....ww....", "...ww..ww.", "...wwwwwC.", "....wwwCC.")


def standing(image, rows, x, y, key="n"):
    """A thing before a wall, with its own closed line; what it closes in (under a chair) stays as it is."""
    thing = canvas(len(rows[0]) + 4, len(rows) + 4)
    stamp(thing, rows, 2, 2)
    outside, edge = {(0, 0)}, [(0, 0)]
    while edge:
        px, py = edge.pop()
        for at in ((px + 1, py), (px - 1, py), (px, py + 1), (px, py - 1)):
            if at not in outside and 0 <= at[0] < thing.width and 0 <= at[1] < thing.height and not thing.alpha(*at):
                outside.add(at)
                edge.append(at)
    lined = outline(thing.copy(), key)
    for px, py in ((a, b) for b in range(thing.height) for a in range(thing.width)):
        if thing.alpha(px, py) or (px, py) in outside and lined.alpha(px, py):
            pixel = lined.get(px, py)
            if 0 <= x + px - 2 < image.width and 0 <= y + py - 2 < image.height:
                image.set(x + px - 2, y + py - 2, pixel)


def tiles(image, rows):
    """The hotel's roof: rows of round turquoise tiles, a ridge of white ones, one tile that is not where it was."""
    rows = list(rows)
    top = rows[0][0]
    for y, left, right in rows:
        course, at = (y - top) // 5, (y - top) % 5
        for x in range(left, right):
            col = (x + (course % 2) * 2) % 4
            key = "N" if at == 4 or col == 3 else "Y" if at == 0 and col < 3 else "X"
            if at == 4 and col == 3:
                key = "8"
            if x >= right - 4 and key in "XY":
                key = "N"
            dot(image, x, y, key)
    y, left, right = rows[0]
    for x in range(left - 1, right + 1):
        dot(image, x, y - 2, "w")
        dot(image, x, y - 1, "C" if (x - left) % 5 else "s")


@once
def shell():
    """The house with nothing in its window."""
    image = canvas(*HOUSE)
    rect(image, 2, 28, 44, 37, "w")
    rect(image, 41, 28, 5, 37, "C")
    # its foot, turquoise, with the thin line that was coral
    rect(image, 2, 59, 44, 6, "N")
    rect(image, 41, 59, 5, 6, "8")
    rect(image, 2, 58, 44, 1, "2")
    tiles(image, houses.slope(9, 39, 1, 47, 5, 25))
    rect(image, 1, 30, 46, 1, "w")
    rect(image, 1, 31, 46, 1, "s")
    rect(image, 2, 32, 44, 2, "s")
    for x in range(2, 46):
        if key_at(image, x, 34) == "w":
            dot(image, x, 34, "C")
    # the window
    x, y, wide, tall = PANE
    rect(image, x - 1, y - 1, wide + 2, tall + 2, "2")
    rect(image, x, y, wide, tall, "i")
    rect(image, x - 2, y + tall + 1, wide + 4, 1, "w")
    rect(image, x - 2, y + tall + 2, wide + 4, 1, "s")
    return image


@once
def house():
    """The house with its cord gone: half the curtain has come down with its rod."""
    image = shell().copy()
    x, y, wide, _tall = PANE
    # the rod has come off its left hook: the curtain has run down it, over the sill and out
    for step in range(wide + 2):
        dot(image, x - 1 + step, y + 7 - round(step * 0.75), "t")
    for col, (start, long) in enumerate(((7, 8), (6, 11), (6, 12), (5, 11), (4, 9), (4, 6), (3, 3), (2, 2))):
        rect(image, x + col, y + start, 1, long, "4" if col % 2 else "5")
        dot(image, x + col, y + start + long - 1, "6")
    return image


def door(image, which):
    x, y, wide, tall = DOOR
    rect(image, x - 1, y - 1, wide + 2, tall + 1, "2")
    if which == 2:
        # nobody has seen it since: the room, a made bed and a swan that waits on it
        rect(image, x, y, wide, tall, "p")
        rect(image, x, y, wide, 3, "n")
        rect(image, x, y + 20, wide, 6, "b")
        rect(image, x + 2, y + 13, 12, 3, "w")
        rect(image, x + 2, y + 16, 12, 2, "X")
        rect(image, x + 2, y + 18, 12, 2, "N")
        stamp(image, BED_SWAN, x + 3, y + 7)
        for at in (y + 3, y + 12, y + 21):
            rect(image, x, at, 1, 3, "t")
        return
    rect(image, x, y, wide, tall, "N")
    rect(image, x, y, wide, 1, "X")
    rect(image, x, y, 1, tall, "X")
    rect(image, x + wide - 1, y, 1, tall, "8")
    for left in (x + 2, x + 8):
        for row in range(y + 11, y + 23, 2):
            rect(image, left, row, 4, 1, "8")
            rect(image, left, row + 1, 4, 1, "X")
    rect(image, x + 4, y + 2, 6, 7, "w")
    rect(image, x + 4, y + 8, 6, 1, "s")
    stamp(image, DIGITS[which], x + 6 - which % 2, y + 3)
    rect(image, x + wide - 3, y + 13, 1, 2, "y")


@once
def bungalow(which):
    """One of the four, from the north: with a rocking chair; with a hat and a card on the knob; with no door and a
    mirror's pale place; with a cooler that drips."""
    image = house().copy()
    door(image, which)
    if which == 0:
        standing(image, ROCKER, 34, 49)
    elif which == 1:
        standing(image, HAT, 34, 44)
        stamp(image, MOON, DOOR[0] + 10, DOOR[1] + 15)
    elif which == 2:
        # where the mirror hung the wall has kept its colour
        ellipse(image, 40.5, 50.5, 4.5, 5.5, "4")
        dot(image, 40, 44, "n")
    else:
        standing(image, COOLER, 35, 40)
        dot(image, 38, 49, "9")
        dot(image, 38, 54, "9")
        standing(image, BUCKET, 35, 58)
    outline(image, "n")
    if which == 1:
        standing(image, FLIPFLOPS, 7, 60)
    return image


# The curtain tied back with its cord, and the mirror: what is laid over the house while the thing is there. Both are
# drawn from the middle of their own cell of the porch, and sorted with the house's foot.
CORD = (24, 30)
CORD_AT = (12, 38)
CORD_BAND = ("kRTRTRk", "krRrRrk")
## Three pixels wide, with no line of its own over the curtain: heavier and in black, it is a glove or some chillies.
CORD_TASSEL = (".R.", "414", "RrR", "RrR", "RrR", "R.r", "R..")
MIRROR = (16, 24)
MIRROR_AT = (8, 32)


@once
def cord():
    image = canvas(*CORD)
    dx, dy = CORD_AT[0] - 24, CORD_AT[1] - HOUSE[1] - 8
    x, y, wide, tall = PANE[0] + dx, PANE[1] + dy, PANE[2], PANE[3]
    # wherever the fallen curtain and its rod show, the house as it was before they fell
    for hy in range(HOUSE[1]):
        for hx in range(HOUSE[0]):
            if house().get(hx, hy) != shell().get(hx, hy):
                image.set(hx + dx, hy + dy, shell().get(hx, hy))
    rect(image, x - 1, y - 1, wide + 2, tall + 2, "2")
    rect(image, x, y, wide, tall, "i")
    rect(image, x - 2, y - 1, wide + 4, 1, "t")
    rect(image, x - 2, y + tall + 1, wide + 4, 1, "w")
    rect(image, x - 2, y + tall + 2, wide + 4, 1, "s")
    # one curtain, drawn aside to the left, and the glass at its right dark. The cord goes round it at half its height,
    # two turns of it, and its tassel hangs in front, down over the sill
    for row, near in enumerate((9, 8, 7, 6, 5, 4, 4, 5, 6, 6, 7)):
        for col in range(near):
            dot(image, x + col, y + row, "6" if col == near - 1 else "45"[(col + 1) % 2])
    stamp(image, CORD_BAND, x - 2, y + 5)
    stamp(image, CORD_TASSEL, x + 3, y + 7)
    return image


@once
def mirror():
    image = canvas(*MIRROR)
    stamp(image, ("...RRR...", "..R222R..", ".R2zzz2R.", "R2zzwzz2r", "R2zwzzz2r", "R2wzzwz2r", "R2zzwzz2r",
                  "R2zwzzz2r", ".R2zzz2r.", "..R222r..", "...rrr..."), 4, 3)
    outline(image, "k")
    return image


# ---- the ranchon and its buffet ------------------------------------------------------------------
# The roof lies over cells (23..28, 17). It is low on purpose: the clothesline is right behind it, so its ridge is at the
# island's y 235, under the hems, and its fringe at y 253, over the hair of whoever stands in it.

RANCHON = (98, 56)
RANCHON_AT = (367, 233)
RANCHON_FOOT = 286
COUNTER = (44, 31)
COUNTER_AT = (418, 255)
TABLE = (32, 22)
TABLE_AT = (392, 263)
BUFFET_FOOT = 279
# Where the cook stands (hotel_huesped): behind her counter, two pixels north of the middle of its cell.
MIGDALIA_FEET = (440, 277)
BULB_AT = (416, 252)
# The grapefruit lie this far west of the middle of their cells, or the front post cuts the third one in half.
FRUIT_WEST = 6


@once
def ranchon():
    image = canvas(*RANCHON)
    rect(image, 5, 17, 88, 3, "b")
    rect(image, 5, 20, 88, 1, "p")
    for x in (3, 91):
        rect(image, x, 16, 4, 38, "6")
        rect(image, x, 16, 1, 38, "t")
        rect(image, x + 3, 16, 1, 38, "B")
        for y in range(24, 52, 7):
            rect(image, x, y, 4, 1, "B")
        rect(image, x, 40, 4, 3, "N")
        rect(image, x, 40, 1, 3, "X")
        rect(image, x, 26, 4, 2, "1")
        rect(image, x + 3, 26, 1, 2, "S")
    houses.thatch_roof(image, houses.slope(24, 74, 2, 96, 2, 16), 8, green=0.04)
    for x in range(23, 75):
        dot(image, x, 1, "t" if x % 5 else "h")
        if x % 5 == 2:
            dot(image, x, 2, "p")
    outline(image, "p")
    return image


# The two posts behind stand in the shade, behind the cook: a picture of their own.
POSTS = (66, 24)
POSTS_AT = (RANCHON_AT[0] + 16, 251)
POSTS_FOOT = 274


@once
def posts():
    image = canvas(*POSTS)
    for x in (1, 62):
        rect(image, x, 1, 3, 22, "b")
        rect(image, x, 1, 1, 22, "B")
    return outline(image, "p")


CARD = ("wwwww", "wNNNw", "wwwww", "CCCCC")
RICE = ("...ww...", "..wwwC..", ".wwwwwC.", "wwCwwwwC", "wwwwwCCC")
STEAM = ("..C....", ".C...C.", "..C..C.", "..C.C..", ".C..C..")


@once
def counter(closed=False):
    """The buffet: five trays, rice in the middle one and a card in each of the others; closed, its long lid is on."""
    image = canvas(*COUNTER)
    top = 14
    rect(image, 2, top - 1, 40, 6, "s")
    rect(image, 2, top - 1, 40, 1, "C")
    rect(image, 3, top + 5, 38, 11, "w")
    rect(image, 37, top + 5, 4, 11, "C")
    rect(image, 2, top + 5, 40, 1, "s")
    rect(image, 3, top + 11, 38, 3, "X")
    rect(image, 37, top + 11, 4, 3, "N")
    rect(image, 3, top + 15, 38, 1, "2")
    if closed:
        for y in range(12):
            half = (14, 17, 18, 19, 20)[min(y, 4)]
            tone = "C" if y < 1 else "w" if y < 3 else "C" if y < 6 else "s" if y < 10 else "a"
            rect(image, 22 - half, top - 7 + y, 2 * half, 1, tone)
            rect(image, 22 + half - 3, top - 7 + y, 3, 1, "s" if y < 6 else "a")
        rect(image, 18, top + 1, 8, 1, "D")
        rect(image, 18, top + 2, 1, 2, "D")
        rect(image, 25, top + 2, 1, 2, "D")
        outline(image, "n")
        return image
    for index, x in enumerate((3, 10, 18, 27, 34)):
        wide = 7 if index != 2 else 8
        rect(image, x, top, wide, 4, "n")
        rect(image, x, top + 3, wide, 1, "D")
        if index == 2:
            stamp(image, RICE, x, top - 2)
        else:
            stamp(image, CARD, x + 1, top - 3)
    # the lid, folded down over the front
    rect(image, 5, top + 6, 34, 4, "s")
    rect(image, 5, top + 6, 34, 1, "C")
    rect(image, 5, top + 9, 34, 1, "a")
    rect(image, 18, top + 8, 8, 1, "D")
    outline(image, "n")
    stamp(image, STEAM, 19, top - 9)
    return image


PLATE = (".wwwww.", "wwCCCww", "wwwwwww", ".CCCCC.")
PLATES_AT = ((5, 4), (17, 3), (11, 7), (22, 7))


@once
def table(plates=0):
    image = canvas(*TABLE)
    for x in (3, 26):
        rect(image, x, 14, 3, 7, "B")
        rect(image, x, 14, 1, 7, "6")
    for y in range(2, 18):
        for x in range(1, 31):
            tone = ("X", "x")[(x // 3 + y // 3) % 2]
            if y > 11:
                if y == 17 and x % 6 in (0, 5):
                    continue
                tone = {"X": "N", "x": "X"}[tone]
            dot(image, x, y, tone)
    rect(image, 1, 12, 30, 1, "N")
    for index in range(plates):
        x, y = PLATES_AT[index]
        plate = canvas(*TABLE)
        stamp(plate, PLATE, x, y)
        over(image, plate)
        rect(image, x + 1, y + 4, 6, 1, "8")
    outline(image, "n")
    return image


BULB = ("...n...", "...n...", "..nnn..", ".nwCCn.", ".nCCCn.", ".nCCCn.", "..nnn..")
BULB_PANE = (2, 3, 3, 3)


@once
def bulb():
    image = canvas(8, 8)
    stamp(image, BULB, 0, 0)
    return image


@once
def bulb_lit():
    return glowing(bulb(), BULB_PANE, GLASS)


# ---- the tool shed -------------------------------------------------------------------------------
# Its hut stands over the first of its three cells and a low roof runs from it over the other two, no higher than the
# feet of the umbrella and the lounge chair of the row behind.

SHED = (80, 50)
SHED_AT = (208, 563)
SHED_FOOT = 610


def tin(image, x, y, wide, tall):
    """A roof of bare corrugated sheets with the hotel's turquoise on its front edge alone: a rib every four pixels, the
    far end dull, a line where one sheet lies over the next."""
    for col in range(wide):
        tone = "Csas"[col % 4]
        rect(image, x + col, y, 1, tall, tone if tone != "C" or col < wide - 4 else "s")
    rect(image, x, y, wide, 1, "C")
    if tall > 6:
        for col in range(wide):
            dot(image, x + col, y + tall // 2, {"C": "s", "s": "a", "a": "d"}[key_at(image, x + col, y + tall // 2)])
    rect(image, x, y + tall, wide, 1, "X")
    rect(image, x, y + tall + 1, wide, 1, "N")


@once
def shed():
    image = canvas(*SHED)
    # the hut
    rect(image, 27, 12, 20, 37, "w")
    rect(image, 43, 12, 4, 37, "C")
    for y in range(17, 48, 5):
        rect(image, 27, y, 20, 1, "C")
        rect(image, 43, y, 4, 1, "s")
    # its corner in the shade of the brooms and of the chair behind it, or a white towel runs into a white wall
    rect(image, 27, 12, 1, 37, "s")
    tin(image, 25, 3, 24, 7)
    rect(image, 27, 12, 20, 2, "s")
    rect(image, 29, 20, 16, 29, "2")
    rect(image, 30, 21, 14, 28, "N")
    rect(image, 30, 21, 1, 28, "X")
    rect(image, 43, 21, 1, 28, "8")
    for x in range(33, 43, 3):
        rect(image, x, 22, 1, 27, "8")
    line(image, 31, 46, 42, 25, "X")
    rect(image, 31, 24, 12, 1, "X")
    rect(image, 31, 45, 12, 1, "X")
    rect(image, 41, 35, 1, 2, "y")
    # what keeps the place clean, in order of size
    broom, rake = ("..T..", ".222.", "t6t6B", "t6t6B", "t6t6B"), ("..T..", "YXXXN", "X.X.N", "X.X.N")
    for index, (tall, head) in enumerate(((27, broom), (24, rake), (21, broom), (18, broom))):
        x = 20 - index * 6
        rect(image, x + 2, 49 - tall, 1, tall - 4, "T")
        rect(image, x + 2, 49 - tall, 1, 2, "2")
        stamp(image, head, x, 49 - len(head))
    # the low roof over its shelf of paint
    rect(image, 48, 33, 29, 16, "p")
    rect(image, 75, 31, 3, 18, "w")
    rect(image, 77, 31, 1, 18, "s")
    rect(image, 48, 41, 27, 1, "6")
    for x, tone, dark_ in ((50, "X", "N"), (57, "w", "s"), (66, "2", "3")):
        rect(image, x, 36, 5, 5, "s")
        rect(image, x, 37, 5, 3, tone)
        rect(image, x + 4, 37, 1, 3, dark_)
        rect(image, x, 36, 5, 1, "C")
    stamp(image, ("..eee..", ".e...e.", "e.eee.e", "e.e.e.e", ".eeeee."), 51, 43)
    stamp(image, ("4444444", "t44444t", "6tttt66", "4444444", "tttttt6"), 63, 43)
    tin(image, 47, 27, 32, 3)
    outline(image, "n")
    return image


# ---- the guard's booth ---------------------------------------------------------------------------

BOOTH = (24, 52)
BOOTH_AT = (1036, 700)
BOOTH_FOOT = 744


@once
def booth():
    image = canvas(*BOOTH)
    rect(image, 3, 11, 18, 39, "w")
    rect(image, 17, 11, 4, 39, "C")
    rect(image, 1, 3, 22, 8, "X")
    rect(image, 1, 3, 22, 1, "Y")
    rect(image, 1, 10, 22, 1, "N")
    rect(image, 3, 11, 18, 2, "s")
    rect(image, 5, 15, 13, 12, "N")
    rect(image, 6, 16, 11, 10, "i")
    rect(image, 4, 27, 16, 1, "w")
    rect(image, 4, 28, 16, 1, "s")
    rect(image, 3, 44, 18, 6, "N")
    rect(image, 3, 43, 18, 1, "2")
    for x in range(1, 23, 4):
        rect(image, x, 9, 2, 3, "w")
        rect(image, x + 2, 9, 2 if x < 21 else 0, 3, "X")
    rect(image, 1, 11, 22, 1, "s")
    # his thermos on the sill; before the wall his stool, and on it the newspaper, folded
    standing(image, ("CCC", "sss", "RR2", "RR2", "rRR", "rRR", "sss"), 13, 20)
    standing(image, ("wwwwwwwC", "waawaaaC", "CCCCCCCs", "BttttttB", ".6....B.", ".6....B.", ".6666BB.", ".6....B.",
                     ".6....B."), 3, 40)
    outline(image, "n")
    return image


BOOTH_PANE = (6, 16, 11, 10)


@once
def booth_lit():
    return glowing(booth(), BOOTH_PANE, "i")


@once
def grapefruit():
    return png.read_png(kit.ART / "items" / "toronja.png")


@once
def bench():
    return png.read_png(kit.ART / "structures" / "workbench.png")


# ---- on the island -------------------------------------------------------------------------------


def things(state):
    """Everything of this page in its place. `state`: "hour", "taken" (cells whose thing is gone), "plates" (0 to 4),
    "buffet_open" (by day, unless told otherwise), "buffet_lit" (True unless somebody turned it off)."""
    from hotel import Thing, cells, feet
    taken = set(state.get("taken", ()))
    dark = state.get("hour", "day") != "day"
    # what is under 40 px never opens: the scene asks it of the tall ones alone
    found = [Thing(main_back(), *BACK_AT, foot=320, opens=False),
             Thing(main_front(), *FRONT_AT, foot=368, lit=front_lit() if dark else None),
             Thing(rug(), *RUG_AT, flat=True)]
    for which, (x, y) in enumerate(BUNGALOWS):
        found.append(Thing(bungalow(which), x * T, y * T - HOUSE[1], foot=y * T))
    for glyph, picture, (ax, ay) in (("r", cord(), CORD_AT), ("m", mirror(), MIRROR_AT)):
        for cell in cells(glyph):
            if cell not in taken:
                x, y = feet(*cell)
                found.append(Thing(picture, x - ax, y - ay, foot=y - 7, find=True))
    found.append(Thing(canvas(1, 1), 416, 281, flat=True, shade=(416, 281, 46, 9)))
    found.append(Thing(posts(), *POSTS_AT, foot=POSTS_FOOT, opens=False))
    found.append(Thing(ranchon(), *RANCHON_AT, foot=RANCHON_FOOT))
    serving = state.get("buffet_open", not dark)
    found.append(Thing(counter(not serving), *COUNTER_AT, foot=BUFFET_FOOT, opens=False))
    found.append(Thing(table(state.get("plates", 0)), *TABLE_AT, foot=BUFFET_FOOT))
    lit = bulb_lit() if dark and state.get("buffet_lit", True) else None
    found.append(Thing(bulb(), *BULB_AT, foot=RANCHON_FOOT, lit=lit))
    for cell in cells("f"):
        if cell not in taken:
            x, y = feet(*cell)
            x -= FRUIT_WEST
            found.append(Thing(grapefruit(), x - 8, y - 11, foot=y, shade=("8x4", x, y + 4), find=True))
    found.append(Thing(shed(), *SHED_AT, foot=SHED_FOOT))
    x, y = feet(*cells("W")[0])
    found.append(Thing(bench(), x - bench().width // 2, y + 8 - bench().height, foot=y, shade=(x, y + 6, 14, 3), opens=False))
    found.append(Thing(booth(), *BOOTH_AT, foot=BOOTH_FOOT, lit=booth_lit() if dark else None))
    return found


def lights(state):
    from hotel import Light
    found = [Light(544, 328, 32, dusk=True), Light(1048, 728, 24, dusk=True)]
    if state.get("buffet_lit", True):
        found.append(Light(420, 268, 32, dusk=True))
    return found


# ---- the sheets ----------------------------------------------------------------------------------


def side(*pictures):
    """The states of one drawing in a row, each in a cell of its own size."""
    wide = pictures[0].width
    sheet = canvas(wide * len(pictures), pictures[0].height)
    for index, picture in enumerate(pictures):
        over(sheet, picture, wide * index, 0)
    return sheet


def sheets():
    """Every sheet by its name: (picture, colours its edge may have, colours an edge is left open with)."""
    lines = ("n", "p", "q")
    return {
        "hotel_frente": (main_front(), lines, ()),
        "hotel_fondo": (main_back(), lines, ()),
        "hotel_alfombra": (rug(), (), ()),
        "hotel_bungalos": (side(*(bungalow(which) for which in range(4))), lines, ()),
        "hotel_cordon": (cord(), ("k",) + lines, tuple("2twsN56iC4")),
        "hotel_espejo": (mirror(), ("k",), ()),
        "hotel_rancho": (ranchon(), lines, ()),
        "hotel_rancho_postes": (posts(), lines, ()),
        "hotel_bufe": (side(counter(), counter(True)), lines, ("C",)),
        "hotel_mesa": (side(*(table(plates) for plates in range(5))), lines, ()),
        "hotel_bombillo": (bulb(), lines, ()),
        "hotel_caseta": (shed(), lines, ()),
        "hotel_garita": (booth(), lines, ()),
    }


# ---- the boards ----------------------------------------------------------------------------------


def who(color, pose="down"):
    bodies = {"blue": ("body_man", 1, "hair_1"), "red": ("body_woman", 0, "hair_2"),
              "green": ("body_woman", 2, "hair_5"), "yellow": ("body_man", 2, "hair_0")}
    body, skin, hair = bodies[color]
    return kit.pose(kit.person(body, skin, "outfit_tee_shorts", hair, cloth=kit.PLAYERS[color]), pose)


def window(corner, size, hour="day", player=None, people=(), only=("hotel_casas",), **state):
    """A piece of the island at `hour`, with the paving and the things of the painters `only`. `people` are (color, x,
    y) or (color, x, y, pose); fog lies over the day."""
    import hotel
    everybody, hotel.PAINTERS = hotel.PAINTERS, only or hotel.PAINTERS
    try:
        extra = [hotel.person(who(one[0], *one[3:]), one[1], one[2]) for one in people]
        view = hotel.screen(corner, dict(state, hour="day" if hour == "fog" else hour), player, extra, False, size)
    finally:
        hotel.PAINTERS = everybody
    return kit.at_hour(view, "fog") if hour == "fog" else view


def board_things():
    """Every drawing beside a person, on the ground it stands on, at 5x."""
    import amarillo
    rows = []
    first = kit.ground("dune", 310, 164)
    over(first, main_front(), 6, 8)
    amarillo.stand(first, who("blue"), 284, 156)
    rows.append(first)
    second = kit.ground("dune", 310, 48)
    over(second, main_back(), 6, 4)
    over(second, rug(), 270, 28)
    rows.append(second)
    third = kit.ground("dune", 310, 84)
    for which in range(4):
        x = 6 + which * 56
        over(third, bungalow(which), x, 8)
        if which == 1:
            amarillo.stand(third, who("red"), x + 26, 78)
    for picture, x in ((cord(), 240), (mirror(), 276)):
        over(third, picture, x, 44)
    rows.append(third)
    fourth = kit.ground("dune", 310, 110)
    over(fourth, posts(), 22, 26)
    over(fourth, ranchon(), 6, 8)
    amarillo.stand(fourth, who("green"), 54, 60)
    for closed, x in ((False, 116), (True, 170)):
        over(fourth, counter(closed), x, 32)
    over(fourth, bulb(), 230, 40)
    lit = bulb().copy()
    over(lit, bulb_lit())
    over(fourth, lit, 246, 40)
    for plates in range(5):
        over(fourth, table(plates), 116 + plates * 38, 78)
    rows.append(fourth)
    fifth = kit.ground("dune", 310, 66)
    over(fifth, shed(), 6, 8)
    amarillo.stand(fifth, who("yellow"), 104, 56)
    over(fifth, booth(), 126, 6)
    lit = booth().copy()
    over(lit, booth_lit())
    over(fifth, lit, 162, 6)
    amarillo.stand(fifth, who("blue"), 206, 56)
    rows.append(fifth)
    return kit.scaled(kit.stacked(rows, 2), 5)


# One on each row of the porch, one behind the building and the guard below on the walk.
LOBBY, LOBBY_SIZE = (470, 204), (276, 204)
INSIDE = (("red", 664, 328, "side"), ("blue", 616, 344), ("green", 552, 360, "up"), ("yellow", 552, 264))


def lobby(hour, player=None):
    return window(LOBBY, LOBBY_SIZE, hour, player, INSIDE if hour == "day" else INSIDE[:3], None, guard=(696, 392))


def board_lobby():
    """The lobby with somebody on each of its rows, one behind it and the guard on the walk: day, dusk and night."""
    below = kit.side_by_side([lobby("dusk"), lobby("night", (616, 344))], 2)
    day = kit.scaled(lobby("day"), 4)
    sheet = canvas(below.width * 2, day.height + 4 + below.height * 2, "n")
    over(sheet, day, (sheet.width - day.width) // 2, 0)
    return over(sheet, kit.scaled(below, 2), 0, day.height + 4)


def board_bungalows():
    """The four: with their cords and the mirror and somebody on the porch; without them; at dusk; at night; in fog."""
    rows = []
    gone = ((49, 20), (54, 20), (62, 29), (62, 36), (63, 29))
    for hour, taken in (("day", ()), ("day", gone), ("dusk", ()), ("night", ()), ("fog", ())):
        row = []
        for (x, y), color in zip(BUNGALOWS, ("blue", "red", "green", "yellow")):
            at = (x * T + 11, y * T + 8)
            people = [(color, *at)] if not taken else []
            row.append(window((x * T - 9, y * T - 74), (66, 96), hour, at, people, taken=taken))
        rows.append(kit.side_by_side(row, 2))
    return kit.scaled(kit.stacked(rows, 2), 4)


def board_buffet():
    """The ranchon among its neighbours, by day with none to four plates on its table, one before it and one under it;
    closed at dusk; at night with its bulb lit and turned off."""
    corner, size = (354, 188), (130, 122)
    stand = {2: ("blue", 392, 296), 3: ("green", 392, 280)}
    views = [window(corner, size, "day", None, [stand[plates]] if plates in stand else (), None, plates=plates,
                    taken=((24, 17),) if plates == 3 else ()) for plates in range(5)]
    views.append(window(corner, size, "dusk", None, (), None))
    at = (398, 296)
    for lit, here in ((True, True), (True, False), (False, True)):
        views.append(window(corner, size, "night", at if here else None, [("red", *at)] if here else (),
                            None, buffet_lit=lit))
    return kit.scaled(kit.stacked([kit.side_by_side(views[at:at + 3], 2) for at in (0, 3, 6)], 2), 4)


def board_small():
    """The tool shed among its neighbours, and the booth with the guard beside it: by day, at dusk and at night."""
    shed_, booth_ = [], []
    for hour in ("day", "dusk", "night"):
        shed_.append(window((186, 548), (124, 84), hour, (264, 616), [("green", 264, 616)], None))
        booth_.append(window((966, 652), (124, 116), hour, None, (), None, guard=(1016, 744)))
    return kit.scaled(kit.stacked([kit.side_by_side(shed_, 2), kit.side_by_side(booth_, 2)], 2), 4)


def screens():
    """The lobby by day with the guard passing below, and the bungalows by night with one caught at the third."""
    import hotel
    import hotel_gente
    corner = (300, 140)
    people = [hotel.person(who(one[0], *one[3:]), one[1], one[2]) for one in INSIDE]
    day = hotel.screen(corner, {"hour": "day", "guard": (696, 392)}, None, people)
    corner, at = (496, 236), (1000, 472)
    state = {"hour": "night", "guard": (952, 456), "guard_facing": "side"}
    caught = who("blue", "up")
    night = hotel.screen(corner, state, at, [hotel.person(caught, *at)])
    hotel_gente.marked(night, caught, at[0] - corner[0], at[1] - corner[1], 0)
    hotel.call(night, "Permiso. ¿El número de su habitación? Uno de los que existen, si puede.", 952 - corner[0],
               456 - 27 - corner[1])
    hotel.press(night, "[E] Recoger Cordón de cortina (soga)", at[0] - corner[0], at[1] + 6 - corner[1])
    return {"hotel_casas_pantalla_dia": day, "hotel_casas_pantalla_noche": night}


BOARDS = {"hotel_casas_cosas": board_things, "hotel_casas_lobby": board_lobby, "hotel_casas_bungalos": board_bungalows,
          "hotel_casas_rancho": board_buffet, "hotel_casas_caseta": board_small}


def main(names):
    """No argument paints all; the name of a board paints it alone, "sheets" the sheets, "screens" the whole screens."""
    broken = []
    for name, (image, lines, loose) in sheets().items():
        broken += kit.problems(image, lines, name, loose)
        if not names or "sheets" in names:
            kit.write(image, name)
    for name, paint_it in BOARDS.items():
        if not names or name in names:
            kit.write(paint_it(), name, kit.BOARDS)
    if not names or "screens" in names:
        for name, image in screens().items():
            kit.write(kit.scaled(image, 2), name, kit.BOARDS)
    for problem in broken[:40]:
        print(problem)
    print(len(broken), "problems")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
