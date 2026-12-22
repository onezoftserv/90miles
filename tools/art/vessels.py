"""Paints the boats the balseros cross in, the turtle that carries them, and what lies on the water or the
sand beside them (la-balsa-de-verdad, docs/ART_RULES.md).

A boat sails north, away from the viewer: its bow is at the top, blunt because it is seen along its length,
and its flat stern faces us, with the motor on it. The deck the rules know, 64x32 px, lies in the middle of
every deck frame (rafts.py says why). Colours are the letters of paint.KEYS; no packs, standard library
only, the same bytes every run.

Usage: python -I tools/art/vessels.py [names] [--out tools/art/fixes]
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

from paint import canvas, dot, key_at, line, noise, outline, over, rect, stamp  # noqa: E402
from rafts import BROWN, COIL, DRIFT, GREY, PINE, crack, image_clear, lying_plank, painter, rope  # noqa: E402

BLUE = "7u89M"
GREEN = "qqee Y".replace(" ", "")

# --- hulls ----------------------------------------------------------------------------------------


class Hull:
    """The lines of a boat in a 96x80 frame: how wide it is at each row, its rail and its inside."""

    def __init__(self, bow=13, shoulder=33, stern=57, beam=37.0, tail=32.0, full=2.3, side=11, middle=48):
        self.bow, self.shoulder, self.stern = bow, shoulder, stern
        self.beam, self.tail, self.full, self.side, self.middle = beam, tail, full, side, middle

    def half(self, y, trim=0):
        """Half the width at row `y`, `trim` px in from the rail."""
        bow, stern, beam, tail = self.bow + trim, self.stern - trim, self.beam - trim, self.tail - trim
        if y < bow or y > stern:
            return 0.0
        if y < self.shoulder:
            t = (self.shoulder - y) / (self.shoulder - bow)
            return beam * (1 - t ** self.full) ** (1 / 1.55) + 0.6
        t = (y - self.shoulder) / (stern - self.shoulder)
        return beam + (tail - beam) * t * t

    def inside(self, x, y, trim=0):
        return abs(x + 0.5 - self.middle) < self.half(y, trim)

    def depth(self, x, y):
        """How many px below the rail the hull's outside is at (x, y), or None."""
        for down in range(1, self.side + 1):
            narrow = 1 - 0.13 * (down / self.side) ** 2
            if abs(x + 0.5 - self.middle) < self.half(y - down) * narrow:
                return down
        return None


def hull(image, lines, skin, rail, floor=(DRIFT, PINE, DRIFT, BROWN), board=6, wall=7, salt=0):
    """The whole boat, empty: `skin` is the colour ramp of its outside by depth below the rail."""
    seam, shade, body, light, edge = rail
    for y in range(image.height):
        for x in range(image.width):
            west = x + 0.5 < lines.middle
            if lines.inside(x, y, 3):
                if not lines.inside(x, y - wall, 3):
                    # The bow's inside faces us: ribs and planking, in shade.
                    rib = (x - lines.middle) % 9 in (0, 1)
                    deep = not lines.inside(x, y - wall + 1, 3)
                    top = not lines.inside(x, y - 1, 3)
                    key = "p" if deep is False else "b" if rib else "p" if top else "B" if (y + abs(x - lines.middle) // 7) % 3 else "b"
                    dot(image, x, y, "6" if rib and not top and key == "b" and (x - lines.middle) % 9 == 0 else key)
                    continue
                at = x - lines.middle + 60
                f_seam, f_shade, f_body, f_light, f_edge = floor[(at // board) % len(floor)]
                col = at % board
                key = f_seam if col == board - 1 else f_light if col == 0 else f_body
                if col not in (0, board - 1) and noise(x, y // 5, salt) < 0.2:
                    key = f_shade
                if not lines.inside(x - 3, y, 3):
                    key = f_seam if not lines.inside(x - 1, y, 3) else f_shade
                dot(image, x, y, key)
            elif lines.inside(x, y):
                outer = not (lines.inside(x - 1, y) and lines.inside(x + 1, y) and lines.inside(x, y - 1) and y < lines.stern)
                inner = lines.inside(x - 1, y, 3) or lines.inside(x + 1, y, 3) or lines.inside(x, y + 1, 3) or lines.inside(x, y - 1, 3)
                if y >= lines.stern - 2:
                    key = (edge, light, body)[min(2, y - lines.stern + 2)]
                elif west or y < lines.bow + 6:
                    key = edge if outer else shade if inner else light
                else:
                    key = shade if outer else light if inner else body
                dot(image, x, y, key)
            else:
                down = lines.depth(x, y)
                if down is not None:
                    key = skin[min(down, len(skin)) - 1]
                    if abs(x + 0.5 - lines.middle) > lines.tail * 0.93 and y > lines.stern:
                        key = DARKER.get(key, key)
                    dot(image, x, y, key)


DARKER = {"w": "C", "C": "s", "s": "a", "1": "4", "8": "7", "9": "8", "u": "7", "r": "b", "R": "r", "e": "q", "a": "d", "Y": "e", "E": "F", "F": "a"}


def thwart(image, lines, y, ramp, salt, tall=6):
    """A bench from side to side, its shadow on the floor."""
    seam, shade, body, light, edge = ramp
    for x in range(image.width):
        if not (lines.inside(x, y, 3) and lines.inside(x, y + tall, 3)):
            continue
        for row in range(tall):
            key = edge if row == 0 else light if noise(x // 6, row, salt) > 0.72 else shade if noise(x // 7, row, salt + 1) < 0.18 else body
            dot(image, x, y + row, key)
        dot(image, x, y + tall, shade)
        dot(image, x, y + tall + 1, seam)
        dot(image, x, y + tall + 2, "p" if key_at(image, x, y + tall + 2) != "." else ".")


def stem(image, lines, ramp):
    """The post at the bow, with the ring its rope ties to."""
    x = lines.middle
    stamp(image, (ramp[4] + ramp[3] + ramp[2] + ramp[1],) * 5, x - 2, lines.bow - 1)
    stamp(image, ("sa", "ad"), x - 1, lines.bow + 1)


def outboard(image, x, y, cowl="arRRo"):
    """An outboard motor clamped on the stern: its cowl, its bracket and the leg going down."""
    dark, low, body, light, edge = cowl
    rect(image, x + 4, y + 13, 5, 9, "d")
    line(image, x + 4, y + 13, x + 4, y + 21, "s")
    line(image, x + 8, y + 13, x + 8, y + 21, "D")
    rect(image, x, y, 13, 13, body)
    rect(image, x, y + 9, 13, 4, low)
    line(image, x + 1, y, x + 11, y, edge)
    line(image, x, y + 1, x, y + 9, light)
    line(image, x + 12, y + 1, x + 12, y + 12, dark)
    rect(image, x + 2, y + 5, 8, 2, "w")
    line(image, x + 2, y + 6, x + 9, y + 6, "C")
    line(image, x + 3, y + 11, x + 9, y + 11, dark)


def oar(image, points, blade=True):
    (x0, y0), (x1, y1) = points
    count = max(abs(x1 - x0), abs(y1 - y0))
    for i in range(count + 1):
        x, y = round(x0 + (x1 - x0) * i / count), round(y0 + (y1 - y0) * i / count)
        dot(image, x, y, "T")
        dot(image, x + 1, y, "6")
        dot(image, x + 2, y, "b")
        if blade and i > count - 11:
            rect(image, x - 1, y, 5, 1, "T")
            dot(image, x - 1, y, "W")
            dot(image, x + 3, y, "6")


def puddle(image, lines, y, tall, salt, width=60):
    """Sea water lying in the bottom, its edge uneven, a glint on it."""
    for row in range(tall):
        for x in range(lines.middle - width // 2, lines.middle + width // 2):
            if not lines.inside(x, y + row, 4) or not lines.inside(x, y + row - 8, 3):
                continue
            share = min(row, tall - 1 - row) + 3 * noise(x // 5, salt)
            if share < 1.2 or abs(x - lines.middle) > width // 2 - 7 * noise(row // 3, x > lines.middle, salt + 1):
                continue
            key = "x" if noise(x // 4, row, salt + 2) > 0.93 else "9" if share < 2.4 else "M" if noise(x // 6, row // 2, salt + 3) > 0.72 else "L"
            dot(image, x, y + row, key)


def flaked(image, x, y, width, height, salt, share, table):
    for row in range(height):
        for col in range(width):
            if noise((x + col) // 4, (y + row) // 2, salt) < share and noise(x + col, y + row, salt + 1) < 0.8:
                key = key_at(image, x + col, y + row)
                if key in table:
                    dot(image, x + col, y + row, table[key])


FLAKED_WHITE = {"w": "5", "C": "6", "1": "T", "s": "3", "8": "6", "9": "6", "u": "b", "M": "T"}
FLAKED_GREEN = {"e": "6", "Y": "T", "w": "5", "C": "6"}


def bite(image, x, y, wide, deep, salt, through=False):
    """A piece broken out of a side: a ragged hole, splinters of raw wood round it. `through`: out of the
    rail, so the sea shows there."""
    for col in range(wide):
        away = min(col, wide - 1 - col)
        reach = min(deep, 2 + away * 3) - round(3 * noise(col // 2, salt))
        for row in range(max(0, reach)):
            if through:
                image_clear(image, x + col, y + row)
            else:
                dot(image, x + col, y + row, "n" if row else "p")
        if reach > 0 and key_at(image, x + col, y + reach) != ".":
            dot(image, x + col, y + reach, "4" if col % 3 else "T")
            if noise(col, salt + 1) < 0.35 and not through:
                dot(image, x + col, y + reach - 1, "t")


FISHING = Hull()


def boat(state):
    """A fishing boat of the coast: white, blue rail and band, the motor under its box."""
    image = canvas(96, 80)
    lines = FISHING
    hull(image, lines, "Mw1wwCuuCrrr"[:1] + "wwwwC8uCrr", BLUE, salt=3)
    thwart(image, lines, 24, PINE, 4)
    stem(image, lines, "7898M")
    if state == 0:
        net(image, 21, 32)
    crate(image, 63, 34)
    if state > 0:
        flaked(image, 12, 12, 72, 60, 5, 0.12 * state, FLAKED_WHITE)
        puddle(image, lines, 38, 8 if state == 1 else 15, 6, 34 if state == 1 else 62)
    if state == 2:
        bite(image, 60, 12, 16, 9, 3, True)
        bite(image, 23, 58, 14, 8, 5)
    engine_box(image, 40, 46, state)
    return outline(image, "n")


def engine_box(image, x, y, state=0):
    """The motor's box of boards: its lid, its near side, the hot pipe."""
    rect(image, x, y, 16, 7, "t")
    line(image, x, y, x + 15, y, "T")
    line(image, x, y, x, y + 6, "T")
    line(image, x + 8, y + 1, x + 8, y + 6, "6")
    rect(image, x, y + 7, 16, 4, "B")
    line(image, x, y + 7, x + 15, y + 7, "6")
    line(image, x, y + 10, x + 15, y + 10, "p")
    line(image, x + 15, y, x + 15, y + 9, "b")
    stamp(image, ("sd", "dD", "sd", "dD"), x + 12, y - 3)
    if state:
        stamp(image, ("n.n", ".n."), x + 3, y + 2)


def net(image, x, y):
    """A net in a heap with its corks."""
    for row in range(9):
        for col in range(16):
            share = ((col - 7.5) / 8) ** 2 + ((row - 5) / 5) ** 2
            if share < 1:
                key = "e" if (col + row) % 4 == 0 or (col - row) % 4 == 0 else "q"
                dot(image, x + col, y + row, "Y" if key == "e" and row < 3 and col < 9 else key)
    for col, row in ((3, 2), (8, 0), (12, 4), (5, 6)):
        stamp(image, ("Ro", "or"), x + col, y + row)


def crate(image, x, y):
    """A fish crate with somebody's lunch in it."""
    rect(image, x, y, 12, 5, "p")
    stamp(image, (".Cs.CC.Cs.", "CsaCsCCsaC", "sasasasasa"), x + 1, y + 1)
    for row, key in enumerate("t6Bt6b"):
        rect(image, x, y + 4 + row, 12, 1, key)
    line(image, x, y, x + 11, y, "t")
    line(image, x, y, x, y + 9, "t")
    line(image, x + 11, y, x + 11, y + 9, "b")


LAUNCH = Hull(bow=14, beam=38.0, tail=35.0, full=2.7)


def launch(state):
    """The wrecked launch, mended by hand: planks, tin and tar over grey paint, a truck's motor at the stern."""
    image = canvas(96, 80)
    lines = LAUNCH
    hull(image, lines, "aEEEEFrrppp"[:11], "DaFEw", (GREY, DRIFT, GREY, GREY), salt=8)
    thwart(image, lines, 24, DRIFT, 9)
    stem(image, lines, "DaEw1")
    # A new board let into the floor, tin on the rail, plywood and tin on the stern.
    rect(image, 26, 34, 9, 18, "t")
    line(image, 26, 34, 34, 34, "4")
    line(image, 26, 34, 26, 51, "T")
    line(image, 34, 35, 34, 51, "b")
    for row in (36, 49):
        dot(image, 28, row, "D")
        dot(image, 32, row, "D")
    tin(image, 57, 58, 15, 7)
    lying_plank(image, 18, 58, 17, PINE, 12)
    dot(image, 20, 60, "D")
    dot(image, 32, 60, "D")
    tin(image, 74, 32, 9, 9)
    motor(image, 38, 43)
    stamp(image, ("rrr", "rRr", "rrr", "rrr"), 66, 41)
    jerrycan(image, 65, 38)
    if state > 0:
        flaked(image, 10, 12, 76, 58, 15, 0.13 * state, {"E": "3", "w": "o", "F": "b", "1": "o", "r": "b"})
        puddle(image, lines, 35, 7 if state == 1 else 13, 16, 30 if state == 1 else 60)
    if state == 2:
        bite(image, 21, 12, 16, 10, 13, True)
        bite(image, 56, 58, 16, 8, 15)
        stamp(image, ("ssd", "sdD", ".ds", "..d"), 73, 63)
        motor(image, 38, 43, True)
    return outline(image, "n")


def tin(image, x, y, width, height):
    """A sheet of tin nailed on as a patch, rust at one corner."""
    rect(image, x, y, width, height, "s")
    line(image, x, y, x + width - 1, y, "C")
    line(image, x, y, x, y + height - 1, "C")
    line(image, x, y + height - 1, x + width - 1, y + height - 1, "d")
    line(image, x + width - 1, y, x + width - 1, y + height - 1, "d")
    for col, row in ((1, 1), (width - 2, 1), (1, height - 2), (width - 2, height - 2)):
        dot(image, x + col, y + row, "D")
    stamp(image, ("3o", ".3"), x + width - 5, y + height - 3)


def motor(image, x, y, smoking=False):
    """The motor out of a truck, open to the air: block, fan belt, a hose and its pipe."""
    rect(image, x, y + 3, 20, 9, "d")
    rect(image, x, y + 3, 20, 3, "s")
    line(image, x, y + 3, x + 19, y + 3, "C")
    for col in range(2, 18, 4):
        rect(image, x + col, y, 2, 4, "D")
        dot(image, x + col, y, "R")
    rect(image, x + 1, y + 7, 18, 4, "D")
    stamp(image, (".aaa.", "aqqqa", "aqsqa", "aqqqa", ".aaa."), x + 7, y + 7)
    line(image, x, y + 12, x + 19, y + 12, "q")
    stamp(image, ("o3", "o3", "3b", "3b"), x + 17, y + 6)
    if smoking:
        stamp(image, ("n.nn", "nnn.", ".n.n"), x + 2, y + 5)


def jerrycan(image, x, y):
    stamp(image, (".rR.r", "rRRrr", "RRrrp", "RrRrp", "RRrrp", "rrrpp"), x, y)


SKIFF = Hull(bow=15, shoulder=34, beam=34.0, tail=29.0, full=2.0)


def skiff(state):
    """An aluminium-light skiff of planks, painted green, with a red outboard on the stern."""
    image = canvas(96, 80)
    lines = SKIFF
    hull(image, lines, "YeeeeewwCrr", GREEN, (DRIFT, DRIFT, PINE), 7, salt=21)
    thwart(image, lines, 25, PINE, 22)
    if state < 2:
        thwart(image, lines, 45, PINE, 23, 5)
    stem(image, lines, "qeYeq")
    jerrycan(image, 24, 36)
    stamp(image, COIL, 62, 34)
    if state > 0:
        flaked(image, 12, 12, 72, 60, 25, 0.14 * state, FLAKED_GREEN)
        puddle(image, lines, 35, 8 if state == 1 else 18, 26, 30 if state == 1 else 54)
    if state == 2:
        bite(image, 58, 14, 14, 10, 23, True)
        bite(image, 22, 58, 14, 7, 27)
        lying_plank(image, 27, 43, 19, PINE, 24)
    outboard(image, 42, 50)
    if state == 2:
        stamp(image, ("n..n", "nn.n", ".nn."), 45, 57)
    return outline(image, "n")


ROWBOAT = Hull(bow=14, shoulder=34, beam=32.0, tail=25.0, full=1.9)


def rowboat(state):
    """A rowing boat: white over red, three benches, its two oars out in their locks."""
    image = canvas(96, 80)
    lines = ROWBOAT
    hull(image, lines, "wwwwCrrrrpp", "p" + "rrRo", (PINE, DRIFT), 6, salt=31)
    thwart(image, lines, 24, "bB6tT", 32, 5)
    if state < 2:
        thwart(image, lines, 47, "bB6tT", 33, 5)
    stem(image, lines, "prRop")
    if state > 0:
        flaked(image, 12, 12, 72, 60, 35, 0.14 * state, {"w": "5", "C": "6", "R": "5", "r": "3", "o": "T"})
        puddle(image, lines, 36, 7 if state == 1 else 17, 36, 28 if state == 1 else 50)
    if state == 2:
        bite(image, 24, 14, 15, 11, 33, True)
        bite(image, 51, 58, 14, 7, 37)
        lying_plank(image, 38, 42, 17, PINE, 34)
    for side in (0, 1):
        if state == 2 and side == 1:
            stamp(image, ("sd", "dD"), 78, 37)
            oar(image, ((79, 38), (84, 46)), False)
            continue
        x = 15 if side == 0 else 79
        out = -1 if side == 0 else 1
        oar(image, ((x - out * 3, 36), (x + out * 6, 62)))
        stamp(image, ("sd", "dD"), x, 38)
    return outline(image, "n")


# --- the turtle -----------------------------------------------------------------------------------

SHELL = "pbB36t"
SKIN = "b36tT"


def scute(u, v):
    """Which plate of a loggerhead's shell a point is on: a ring of small ones, a row down the back, and
    four a side."""
    r = math.hypot(u, v)
    if r > 0.84:
        return ("rim", int((math.atan2(v, u) + math.pi) * 24 / (2 * math.pi)))
    row = v * 2.6 + 0.5
    zig = abs((row % 1) - 0.5) * 2
    if abs(u) < 0.31 - 0.08 * zig:
        return ("back", math.floor(row))
    lean = v * 2.6 - abs(u) * 0.35 + 0.05
    return ("side", u > 0, math.floor(lean))


def shell(image, cx, cy, rx, ry, dull=False):
    """The shell from above and a little behind: a dome, its plates bevelled to the light."""
    seam, dark, low, body, light, edge = SHELL

    def at(x, y):
        u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
        # Wider at the shoulders than at the tail.
        u /= 1.0 - 0.10 * max(0.0, v)
        return u, v
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 5):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            u, v = at(x, y)
            if math.hypot(u, v) >= 1:
                for down in (1, 2, 3, 4):
                    if math.hypot(*at(x, y - down)) < 1:
                        dot(image, x, y, dark if down < 3 else seam)
                        break
                continue
            here = scute(u, v)
            if scute(*at(x + 1, y)) != here or scute(*at(x, y + 1)) != here:
                dot(image, x, y, seam if here[0] != "rim" else dark)
                continue
            r = math.hypot(u, v)
            lit = 0.62 * math.sqrt(1 - min(1, r * r) * 0.9) - 0.34 * u - 0.42 * v
            bevel = scute(*at(x - 1, y)) != here or scute(*at(x, y - 1)) != here
            ring = scute(*at(x - 3, y)) != here or scute(*at(x, y - 3)) != here or scute(*at(x + 3, y)) != here or scute(*at(x, y + 3)) != here
            lit += (0.24 if bevel else 0) - (0.10 if ring else 0) - (0.14 if dull else 0)
            if here[0] == "rim":
                lit += 0.10
            dot(image, x, y, dark if lit < 0.10 else low if lit < 0.40 else body if lit < 0.66 else light if lit < 0.92 else edge)


def flipper(image, points, widths):
    """A flipper as a run of discs from the shoulder to the tip, big plates on its skin."""
    dark, low, body, light, edge = SKIN
    run = []
    for ((x0, y0), (x1, y1)), (w0, w1) in zip(zip(points, points[1:]), zip(widths, widths[1:])):
        for i in range(13):
            share = i / 12
            run.append((x0 + (x1 - x0) * share, y0 + (y1 - y0) * share, w0 + (w1 - w0) * share))
    for y in range(image.height):
        for x in range(image.width):
            best = min(((math.hypot(x + 0.5 - a, y + 0.5 - b) / w, a, b, w) for a, b, w in run), default=None)
            if best is None or best[0] >= 1:
                continue
            share, a, b, w = best
            lit = (-(x + 0.5 - a) * 0.6 - (y + 0.5 - b) * 0.8) / w
            plate = (x // 3 + y // 3) % 2 == 0 and share < 0.72
            dot(image, x, y, edge if lit > 0.62 else low if lit < -0.55 else body if plate else light)


def turtle(state):
    """The old turtle that carries them: rested, tired and low in the water, or all but under it."""
    image = canvas(128, 112)
    cx = 64
    drop = (0, 1, 2)[state]
    for side in (-1, 1):
        reach = ((33, 41), (45, 47), (46, 60), (42, 66)) if state == 0 else ((33, 44), (42, 54), (42, 68), (37, 74))
        flipper(image, [(cx + side * x, y) for x, y in reach], (6.5, 6.0, 4.0, 2.0))
        flipper(image, [(cx + side * 24, 76), (cx + side * 31, 83), (cx + side * 34, 88 - drop)], (5.5, 4.5, 2.5))
    flipper(image, [(cx, 80), (cx, 88 - drop)], (3.5, 1.5))
    # The head, seen from behind: two eyes only where it turns to look.
    head = canvas(128, 112)
    top = 30 + drop * 2
    for y in range(top, top + 17):
        for x in range(cx - 9, cx + 9):
            u, v = (x + 0.5 - cx) / (8.6 if y < top + 9 else 6.6), (y + 0.5 - top - 8) / 8.2
            if u * u + v * v < 1 or (y > top + 9 and abs(x + 0.5 - cx) < 5.6):
                lit = -u * 0.6 - v * 0.55
                plate = (abs(x - cx + 0.5) // 3 + (y - top) // 3) % 2 == 0
                dot(head, x, y, "T" if lit > 0.55 else "3" if lit < -0.5 else "6" if plate else "t")
    if state < 2:
        for x in (cx - 8, cx + 6):
            stamp(head, ("nw", "nn") if x < cx else ("wn", "nn"), x, top + 6)
    else:
        for x in (cx - 8, cx + 6):
            stamp(head, ("bb",), x, top + 7)
    over(image, outline(head, "n"))
    body = canvas(128, 112)
    shell(body, cx, 60, 37.5, 22.5, state == 2)
    # Barnacles and a tuft of weed: it is older than the Revolution.
    for x, y in ((43, 53), (46, 50), (80, 73), (90, 55)):
        stamp(body, ("Cs", "sd"), x, y)
    for x, y in ((37, 66), (74, 78)):
        stamp(body, ("G.G", "eGe", ".e."), x, y)
    if state == 2:
        crack(body, ((52, 44), (55, 49), (53, 54), (57, 58)), "n")
        crack(body, ((78, 60), (75, 65), (79, 69)), "n")
    over(image, outline(body, "n"))
    image = outline(image, "n")
    if state:
        lap(image, cx, 60, 37.5, 26.5, (0, 0.09, 0.24)[state], 41 + state)
    return image


# What a colour turns into a hand's depth under water.
SUNK = {"p": "u", "b": "7", "B": "u", "3": "8", "6": "8", "t": "9", "T": "9", "C": "M", "s": "9", "d": "8", "G": "9", "e": "8"}


def lap(image, cx, cy, rx, ry, deep, salt):
    """The sea over the shell's edge and the flippers: what is under it shows blue, a line of foam where the
    water stops. `deep`: the share of the shell under."""
    for y in range(image.height):
        for x in range(image.width):
            u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            r = math.hypot(u, v)
            angle = math.atan2(v, u)
            edge = 1 - deep * (1.0 + 0.55 * v) - 0.035 * math.sin(angle * 5 + salt) - 0.025 * math.sin(angle * 9 + salt * 2)
            key = key_at(image, x, y)
            if key in ".n" or y < cy - ry * 0.80 + deep * 14 or (deep < 0.1 and r > 1.05 and y < cy + 8):
                continue
            if r > edge + 0.045:
                dot(image, x, y, SUNK.get(key, "8"))
            elif r > edge:
                dot(image, x, y, "w" if noise(x // 3, y // 2, salt) > 0.3 else "z")


# --- beside a hull on the sand --------------------------------------------------------------------

def skiff_stake():
    """What is left by the skiff somebody hid up a creek: a stake with its rope, an oar, the bailing tin and
    the branches that covered it."""
    image = canvas(56, 32)
    leaf = ("..G.....", ".GgG.GG.", "GgGeGgGe", ".eGGgGe.", "eGgGeGGe", ".ee.eGe.", "....e.e.")
    for x, y in ((1, 17), (8, 22), (43, 20)):
        stamp(image, leaf, x, y)
    for x0, y0, x1, y1 in ((3, 22, 18, 26), (44, 24, 54, 28)):
        line(image, x0, y0, x1, y1, "B")
        line(image, x0, y0 + 1, x1, y1 + 1, "b")
    lying_plank(image, 20, 24, 26, GREEN, 91)
    broken_east(image, 41, 24)
    # The oar, on its side.
    for col in range(40):
        y = 21 - col // 5
        dot(image, 12 + col, y, "T")
        dot(image, 12 + col, y + 1, "6")
    for col in range(9):
        stamp(image, ("W", "T", "T", "6", "6"), 45 + col, 21 - (33 + col) // 5 - 2)
    for row in range(22):
        stamp(image, ("5t6Bb" if row > 1 else "4TT6B",), 13, 4 + row)
    for row in (9, 12, 15):
        stamp(image, ("WTWT66", "T66T6b"), 12, row)
    rope(image, ((18, 14), (22, 19), (28, 19), (32, 23)))
    stamp(image, ("CCCCCCC", "sDDDDDa", "CsCsasa", "CsCsaod", "sasa3od", ".aaadd."), 32, 9)
    return outline(image, "n")


def broken_east(image, x, y):
    for row, keep in enumerate((4, 1, 3, 0, 2)):
        for col in range(6):
            if col >= keep:
                image_clear(image, x + col, y + row)
        dot(image, x + keep, y + row, "4")


def haul_out():
    """Where the fishermen brought the launches up: three rollers, a coil of rope and a tin of old tar."""
    image = canvas(72, 40)
    for at, (x, y) in enumerate(((2, 5), (7, 16), (1, 27))):
        log = canvas(72, 40)
        roller(log, x, y, 42, 95 + at)
        over(image, log)
    big = canvas(72, 40)
    for down in (4, 3, 2, 1, 0):
        for rx, ry in ((10.8, 7.8), (7.4, 5.2), (4.2, 2.8)):
            for y in range(-8, 9):
                for x in range(-11, 12):
                    r = math.hypot((x + 0.5) / rx, (y + 0.5) / ry)
                    if r >= 1 or down and rx < 10:
                        continue
                    # Turns of rope one inside the other, each with a seam round it, two high.
                    turn = math.floor((math.atan2(y, x) + math.pi) * rx * 0.36)
                    lit = -(x / rx) * 0.6 - (y / ry) * 0.8
                    key = "W" if lit > 0.45 else "T" if lit > -0.45 else "5"
                    if math.hypot((x + 0.5) / (rx - 1.1), (y + 0.5) / (ry - 1.1)) < 1 and rx < 5:
                        key = "p"
                    elif rx < 10 and math.hypot((x + 0.5) / (rx - 1.0), (y + 0.5) / (ry - 1.0)) >= 1:
                        key = "b"
                    elif turn % 3 == 0:
                        key = "6"
                    if down:
                        key = "b" if down in (2, 4) else "6" if x % 3 else "T"
                    dot(big, 57 + x, 13 + y + down, key)
    rope(big, ((66, 17), (69, 23), (65, 28), (69, 34)))
    over(image, outline(big, "n"))
    can = canvas(72, 40)
    for row in range(12):
        stamp(can, ("sCsssaadD" if row not in (3, 8) else "CwCssaaad",), 50, 25 + row)
    stamp(can, (".qqqqqqq.", "qnnnnnnnq", ".sssssdd."), 50, 23)
    stamp(can, ("n", "n", "n", "n", "n"), 53, 25)
    for row in range(9):
        stamp(can, ("t6b",), 57 + row // 3, 15 + row)
    stamp(can, ("nnnnnn..", ".nnnnnnn", "..nn.nn."), 57, 34)
    over(image, outline(can, "n"))
    return outline(image, "n")


def roller(image, x, y, width, salt):
    """A log worn round by keels: bark gone, its cut end showing its rings."""
    for col in range(width):
        for row, key in enumerate("t t66BBbb".replace(" ", "")):
            tone = noise((x + col) // 6, row, salt)
            if tone < 0.18:
                key = {"t": "6", "6": "B", "B": "b"}.get(key, key)
            elif tone > 0.86:
                key = {"6": "t", "B": "6"}.get(key, key)
            dot(image, x + col, y + row, key)
    stamp(image, (".5TT.", "5T4T5", "T464T", "T4b4T", "T464T", "5T4T6", ".566."), x + width - 2, y)


# --- in the water ---------------------------------------------------------------------------------

def drifting_plank():
    """A length of board adrift, its end split, a nail and a strand of weed on it."""
    image = canvas(16, 9)
    for col in range(14):
        top = 1 + col // 5
        for row, key in enumerate("Tt66b"):
            if noise(col // 3, row, 97) < 0.22 and row in (1, 2):
                key = "6" if row == 1 else "B"
            dot(image, 1 + col, top + row, key)
    for x, y in ((14, 3), (13, 5), (14, 7)):
        image_clear(image, x, y)
    stamp(image, ("4", "T", "5"), 1, 2)
    dot(image, 4, 3, "n")
    dot(image, 11, 4, "n")
    stamp(image, ("G.", "eG", ".e"), 7, 4)
    return outline(image, "k")


def drifting_debris():
    """Half a wreck in one tile: a rusted drum on end, snapped boards, tin and a net float."""
    image = canvas(16, 19)
    for row in range(13):
        stamp(image, (("3otoob", "33oo3b")[row % 4 == 3],), 1, 5 + row)
    stamp(image, (".3333.", "3bppb3", ".oo33."), 1, 3)
    for row in range(16):
        stamp(image, ("T6b",), 7 + row // 5, 2 + row)
    stamp(image, ("4..", "T4."), 7, 1)
    for row in range(10):
        stamp(image, ("Csd" if row else ".Cs",), 12, 8 + row)
    stamp(image, ("5TTTTTTT66", "66666BBBbb", "bbbbbbpppp"), 3, 12)
    stamp(image, (".RR.", "RwRr", "RRrr", ".rr."), 10, 14)
    return outline(image, "k")


# The rock's lumps, back to front: centre, half width, half height.
LUMPS = ((22, 14, 7, 7), (12, 11, 9, 9), (26, 20, 5, 7), (17, 18, 9, 8), (6, 21, 6, 8), (13, 24, 8, 6), (22, 25, 8, 5))


def sea_rock():
    """A head of reef rock out of the sea: lumps the waves have worn, pale and dry on top, black with weed at
    the waterline, white where the birds sit."""
    image = canvas(32, 28)
    for at, (cx, cy, rx, ry) in enumerate(LUMPS):
        lump = canvas(32, 28)
        for y in range(28):
            for x in range(1, 31):
                u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
                # Worn, not round: flat faces and a corner here and there.
                r = max(math.hypot(u, v), 0.80 * (abs(u) + abs(v))) + 0.10 * (noise((x + 2 * y) // 4, at, 98) - 0.5)
                if r > 1 and not (abs(u) < 0.9 and v > 0):
                    continue
                lit = 0.60 - 0.42 * u - 0.55 * v + 0.16 * (noise(x // 3, y // 2, at + 99) - 0.5) - max(0, y - 15) * 0.035
                key = "E" if lit > 0.98 else "F" if lit > 0.66 else "a" if lit > 0.42 else "d" if lit > 0.20 else "D" if lit > 0.02 else "q"
                if y > 26:
                    continue
                if y > 23:
                    key = "q" if noise(x // 2, y, 101) < 0.7 else "v"
                elif y > 20 and noise(x // 2, y, 102) < 0.45:
                    key = "V" if key in "Dq" else "v"
                dot(lump, x, y, key)
        # A dark line where one lump stands before the next.
        for y in range(28):
            for x in range(32):
                if key_at(lump, x, y) != "." and key_at(lump, x, y - 1) == "." and key_at(image, x, y - 1) != ".":
                    dot(image, x, y - 1, "q")
        over(image, lump)
    for x, y in ((9, 7), (16, 14), (11, 15), (22, 12), (4, 19), (20, 20)):
        stamp(image, ("DD", ".q"), x, y)
    stamp(image, (".ww.", "wwCw", ".C.w", "...C"), 11, 2)
    stamp(image, ("wC", ".w"), 21, 7)
    return outline(image, "k")


SHEETS = {
    "structures/boat_deck": tuple(lambda s=s: boat(s) for s in range(3)),
    "structures/launch_deck": tuple(lambda s=s: launch(s) for s in range(3)),
    "structures/esquife_deck": tuple(lambda s=s: skiff(s) for s in range(3)),
    "structures/bote_remos_deck": tuple(lambda s=s: rowboat(s) for s in range(3)),
    "structures/turtle_back": tuple(lambda s=s: turtle(s) for s in range(3)),
    "structures/esquife_varado": (skiff_stake,),
    "structures/varadero": (haul_out,),
    "mood/plank": (drifting_plank,),
    "mood/debris": (drifting_debris,),
    "mood/rock": (sea_rock,),
}

if __name__ == "__main__":
    sys.exit(painter(SHEETS, "vessels.py", __doc__))
