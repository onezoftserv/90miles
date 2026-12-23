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

from paint import canvas, dot, key_at, line, noise, outline, over, recoloured, rect, stamp  # noqa: E402
from rafts import BROWN, DRIFT, PINE, close, crack, image_clear, lying_plank, painter, rope, rope_coil  # noqa: E402


# --- hulls ----------------------------------------------------------------------------------------


class Hull:
    """The lines of a boat in a 96x80 frame, seen from above and astern: how wide it is at each row, its rail
    and its inside. The sheer lines run in to a point at the bow (a gothic arch, not a round one)."""

    def __init__(self, bow=7, shoulder=43, stern=57, beam=37.0, tail=32.0, full=1.85, side=11, middle=48):
        self.bow, self.shoulder, self.stern = bow, shoulder, stern
        self.beam, self.tail, self.full, self.side, self.middle = beam, tail, full, side, middle

    def half(self, y, trim=0):
        """Half the width at row `y`, `trim` px in from the rail."""
        bow, stern, beam, tail = self.bow + trim * 1.5, self.stern - trim, self.beam - trim, self.tail - trim
        if y < bow or y > stern:
            return 0.0
        if y < self.shoulder:
            return beam * (1 - ((self.shoulder - y) / (self.shoulder - bow)) ** self.full) + (2.0 if trim == 0 else 0.0) * (self.shoulder - y) / (self.shoulder - bow)
        t = (y - self.shoulder) / (stern - self.shoulder)
        return beam + (tail - beam) * t * t

    def inside(self, x, y, trim=0):
        return abs(x + 0.5 - self.middle) < self.half(y, trim)


def hull(image, lines, skin, rail, floor=(DRIFT, PINE, DRIFT, BROWN), board=6, wall=7, salt=0, rub="b", deck=0, foredeck=PINE):
    """The whole boat, empty. `skin`: the colours of its flat stern by depth below the rail. `rail`: its
    gunwale's ramp. `rub`: the wood of the rubbing strake that runs outside it. `deck`: the row its little
    foredeck ends at, `foredeck` its wood."""
    seam, shade, body, light, edge = rail
    for y in range(image.height):
        for x in range(image.width):
            west = x + 0.5 < lines.middle
            if lines.inside(x, y, 3):
                if y < deck:
                    d_seam, d_shade, d_body, d_light, d_edge = foredeck
                    col = abs(x - lines.middle if west else x + 1 - lines.middle)
                    key = d_seam if col % 5 == 4 else d_light if west and col % 5 == 3 else d_body if west else d_shade
                    dot(image, x, y, d_edge if y == deck - 1 else key)
                    continue
                if not lines.inside(x, y - wall, 3) or y < deck + 5:
                    # The bow's inside faces us: planking and ribs, the west side of it turned from the light.
                    top = not lines.inside(x, y - 2, 3) or y == deck
                    low = lines.inside(x, y - wall + 1, 3) and y >= deck + 4
                    rib = (x - lines.middle) % 11 in (0, 1)
                    if top or low:
                        key = "p"
                    elif rib:
                        key = "B" if west else "6"
                    else:
                        key = "b" if west else "B" if (y - x // 5) % 3 else "b"
                    dot(image, x, y, key)
                    continue
                at = x - lines.middle + 60
                f_seam, f_shade, f_body, f_light, f_edge = floor[(at // board) % len(floor)]
                col = at % board
                key = f_seam if col == board - 1 else f_light if col == 0 else f_body
                if col not in (0, board - 1) and noise(x, y // 5, salt) < 0.16:
                    key = f_shade
                # The west side stands between the light and the floor; the east side catches it.
                if not lines.inside(x - 2, y, 3):
                    key = "p"
                elif not lines.inside(x - 4, y, 3):
                    key = "b"
                elif not lines.inside(x + 1, y, 3):
                    key = "T"
                elif not lines.inside(x + 3, y, 3):
                    key = "6"
                dot(image, x, y, key)
            elif lines.inside(x, y):
                if y >= lines.stern - 2:
                    dot(image, x, y, (edge, light, body)[min(2, y - lines.stern + 2)])
                    continue
                far = 0 if not (lines.inside(x - 1, y) and lines.inside(x + 1, y) and lines.inside(x, y - 1)) else 1
                if far and not (lines.inside(x - 2, y) and lines.inside(x + 2, y) and lines.inside(x, y - 2)):
                    far = 2
                key = (edge, body, light)[far] if west else (body, shade, light)[far]
                dot(image, x, y, key)
    # The rubbing strake: one dark line of wood outside the rail, all the way round to the stern.
    solid = image.copy()
    for y in range(lines.stern - 1):
        for x in range(image.width):
            if key_at(solid, x, y) == "." and any(key_at(solid, x + dx, y + dy) != "." for dx, dy in ((1, 0), (-1, 0), (0, 1))):
                dot(image, x, y, rub)
    # The stern stands up out of the water, a little narrower at its foot.
    for down in range(1, lines.side + 1):
        y = lines.stern + down
        wide = lines.tail + 0.6 - 3.4 * (down / lines.side) ** 1.6
        for x in range(image.width):
            far = abs(x + 0.5 - lines.middle)
            if far >= wide:
                continue
            key = skin[min(down, len(skin)) - 1]
            dot(image, x, y, DARKER.get(key, key) if x > lines.middle and far > wide - 4 else key)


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
    """The post at the very bow, standing over the rail, with the ring its rope ties to."""
    x, y = lines.middle, lines.bow - 4
    for row in range(8):
        stamp(image, (ramp[4] + ramp[3] + ramp[2] + ramp[1],), x - 2, y + row)
    rect(image, x - 2, y, 4, 1, ramp[4])
    stamp(image, ("sa", "ad"), x - 1, y + 4)


def outboard(image, x, y, cowl="DdasC"):
    """An outboard motor clamped on the stern: its grey cowl with a red stripe, as it is ashore (boats.py), its
    bracket and the leg going down."""
    dark, low, body, light, edge = cowl
    rect(image, x + 4, y + 13, 5, 9, "d")
    line(image, x + 4, y + 13, x + 4, y + 21, "s")
    line(image, x + 8, y + 13, x + 8, y + 21, "D")
    rect(image, x, y, 13, 13, body)
    rect(image, x, y + 9, 13, 4, low)
    line(image, x + 1, y, x + 11, y, edge)
    line(image, x, y + 1, x, y + 9, light)
    line(image, x + 12, y + 1, x + 12, y + 12, dark)
    rect(image, x + 1, y + 5, 11, 2, "R")
    line(image, x + 1, y + 6, x + 11, y + 6, "r")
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


def flood(image, lines, top, rise, share, salt, board=6):
    """Sea water lying in the bottom, over the boards: it follows the hull round, widest by the stern where she
    is lowest, `share` of her width, its north edge a curve that starts at row `top` and falls `rise` px to the
    sides. The seams show through it, broken by the ripple; a light rim to the north-west where it is thin, wet wood round it."""
    pool = set()
    for y in range(image.height):
        for x in range(image.width):
            across = (x + 0.5 - lines.middle) / (lines.beam * share)
            edge = top + rise * across * across + 1.2 * math.sin(x * 0.42 + salt) + 0.7 * math.sin(x * 0.19 + salt * 2)
            if y > edge and abs(x + 0.5 - lines.middle) < lines.half(min(y + 2, lines.stern - 4), 4) * share and y <= lines.stern - (4 if share == 1.0 else 6):
                pool.add((x, y))
    for x, y in sorted(pool):
        bend = (0, 0, 1, 1, 0, -1, -1, 0)[(y + salt) % 8]
        col = (x + bend - lines.middle + 60) % board
        key = "9" if col == board - 1 and (y + salt) % 8 not in (3, 7) else "Q" if noise((x + y) // 6, y // 3, salt) > 0.72 else "N"
        if (x - 1, y) not in pool or (x, y - 1) not in pool:
            key = "x"
        elif (x + 1, y) not in pool or (x, y + 1) not in pool:
            key = "9"
        dot(image, x, y, key)
    for x, y in pool:
        for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            if (x + dx, y + dy) not in pool and lines.inside(x + dx, y + dy, 3):
                dot(image, x + dx, y + dy, "b")
    # Glints, curved like the swell outside.
    for gx, gy in ((-0.62, 0.35), (0.50, 0.30), (-0.30, 0.72), (0.66, 0.80)):
        x, y = round(lines.middle + gx * lines.beam * share), round(top + rise * gx * gx + gy * (lines.stern - 5 - top))
        for dx, dy, key in ((0, 1, "X"), (1, 1, "x"), (2, 0, "x"), (3, 0, "w"), (4, 0, "x"), (5, 1, "x"), (6, 1, "X")):
            if (x + dx, y + dy) in pool:
                dot(image, x + dx, y + dy, key)
    return pool


def lap_at(image, before, pool):
    """Foam where the water in the boat laps on what stands in it since `before`: a broken light line."""
    wet = [(x, y) for x, y in sorted(pool) if image.get(x, y) == before.get(x, y) and image.get(x, y - 1) != before.get(x, y - 1)]
    for x, y in wet:
        dot(image, x, y, "w" if (x * 3 // 4) % 4 else "x")


def stowed(image, thing, *args):
    """Something that lies in the boat, with a dark line of its own so it stands off the boards."""
    apart = canvas(image.width, image.height)
    thing(apart, *args)
    over(image, outline(apart, "p"))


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


FISHING = Hull(bow=9)
WHITE_RAIL = "asCww"


def boat(state):
    """A fishing boat of the coast: white, one blue stripe on her stern, a red bottom, the motor in its box."""
    image = canvas(96, 80)
    lines = FISHING
    hull(image, lines, "wwwC88uwCrr", WHITE_RAIL, salt=3, deck=20, foredeck="3t5TW")
    if state > 0:
        flaked(image, 8, 8, 80, 64, 5, 0.12 * state, FLAKED_WHITE)
    pool = flood(image, lines, 39, 9, 0.62, 6) if state == 1 else flood(image, lines, 30, 5, 1.0, 7) if state == 2 else set()
    dry = image.copy()
    thwart(image, lines, 25, PINE, 4)
    stem(image, lines, "B6t5T")
    if state == 0:
        stowed(image, net, 21, 33)
    stowed(image, crate, 63, 35)
    stowed(image, engine_box, 40, 45, state)
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 63, 14, 16, 13, 3, True)
        bite(image, 23, 58, 14, 8, 5)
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


LAUNCH = Hull(bow=9, beam=38.0, tail=35.0, full=1.95)
OLD_GREY = "DaFEE"


def launch(state):
    """The wrecked launch, mended by hand: grey boards, one new plank in her floor, one plate of tin on her
    stern, tar below, and the motor of a truck."""
    image = canvas(96, 80)
    lines = LAUNCH
    hull(image, lines, "aEEEEFrrppp", "DFE1w", (OLD_GREY,), salt=8, deck=19, foredeck="DdaFE")
    # The new board let into the floor.
    rect(image, 25, 33, 6, 24, "t")
    line(image, 25, 33, 30, 33, "W")
    line(image, 25, 34, 25, 56, "T")
    line(image, 30, 34, 30, 56, "b")
    for row in (35, 53):
        dot(image, 27, row, "p")
        dot(image, 28, row + 1, "p")
    if state > 0:
        flaked(image, 8, 8, 80, 62, 15, 0.13 * state, {"E": "3", "w": "o", "F": "b", "1": "o", "r": "b"})
    pool = flood(image, lines, 39, 9, 0.62, 16) if state == 1 else flood(image, lines, 30, 5, 1.0, 17) if state == 2 else set()
    dry = image.copy()
    thwart(image, lines, 25, DRIFT, 9)
    stem(image, lines, "DaEw1")
    tin(image, 57, 59, 16, 7)
    stowed(image, motor, 38, 41, state == 2)
    stowed(image, jerrycan, 66, 39)
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 18, 14, 16, 13, 13, True)
        bite(image, 22, 58, 16, 8, 15)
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
    """The motor out of a truck, open to the air: its block, one big flywheel and a rusty pipe."""
    rect(image, x + 4, y + 3, 16, 11, "d")
    rect(image, x + 4, y + 3, 16, 3, "s")
    line(image, x + 4, y + 3, x + 18, y + 3, "C")
    line(image, x + 19, y + 3, x + 19, y + 13, "D")
    rect(image, x + 4, y + 11, 16, 3, "D")
    for row in (7, 9):
        line(image, x + 13, y + row, x + 18, y + row, "D")
    for row in range(-4, 5):
        stamp(image, ("o3b",), x + 15, y + row)
    stamp(image, ("tooo", "nnnb"), x + 14, y - 5)
    cx, cy = x + 6, y + 8
    for yy in range(cy - 6, cy + 7):
        for xx in range(cx - 6, cx + 7):
            r = math.hypot(xx - cx, yy - cy)
            if r > 6.3:
                continue
            lit = (xx - cx) + (yy - cy) < -2
            key = ("C" if lit else "a") if r > 4.6 else "q"
            if r <= 4.6 and (xx == cx or yy == cy):
                key = "s" if lit or r < 1 else "d"
            if r > 5.6:
                key = "s" if lit else "D"
            dot(image, xx, yy, key)
    stamp(image, ("wC", "Cs"), cx, cy)
    if smoking:
        stamp(image, (".aa.", "aCsa", ".aad", "..a."), x + 14, y - 9)
        line(image, cx - 3, cy - 4, cx + 1, cy + 1, "n")


def jerrycan(image, x, y):
    stamp(image, (".pp...", "p..prr", "rRRRrp", "RrrRrp", "RrRrrp", "RrrRrp", "Rrrrrp", "rppppp"), x, y)


SKIFF = Hull(bow=10, beam=34.0, tail=29.0, full=1.8)


def skiff(state):
    """A light skiff of planks, painted green, with an outboard on the stern."""
    image = canvas(96, 80)
    lines = SKIFF
    hull(image, lines, "eeeeeewwCrr", "qqeeW", (DRIFT, DRIFT, PINE), 7, salt=21, rub="V", deck=20, foredeck="qqeeW")
    if state > 0:
        flaked(image, 12, 12, 72, 60, 25, 0.14 * state, FLAKED_GREEN)
    pool = flood(image, lines, 37, 8, 0.66, 26, 7) if state == 1 else flood(image, lines, 31, 4, 1.0, 27, 7) if state == 2 else set()
    dry = image.copy()
    thwart(image, lines, 26, PINE, 22)
    if state < 2:
        thwart(image, lines, 46, PINE, 23, 5)
    stem(image, lines, "bB6tT")
    stowed(image, jerrycan, 23, 36)
    stowed(image, rope_coil, 68, 39, 6.0, 4.6, 2, 2)
    if state == 2:
        stowed(image, lying_plank, 24, 47, 17, PINE, 24)
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 60, 16, 14, 12, 23, True)
        bite(image, 22, 58, 14, 7, 27)
    stowed(image, outboard, 42, 50)
    if state == 2:
        stamp(image, ("n..n", "nn.n", ".nn."), 45, 57)
    return outline(image, "n")


ROWBOAT = Hull(bow=9, shoulder=42, beam=32.0, tail=25.0, full=1.75)


def rowboat(state):
    """A rowing boat: white over red, three benches, its two oars out in their locks."""
    image = canvas(96, 80)
    lines = ROWBOAT
    hull(image, lines, "wwwwCrrrrpp", "bB6tT", (PINE, DRIFT), 6, salt=31, deck=19, foredeck="bB6tT")
    if state > 0:
        flaked(image, 12, 12, 72, 60, 35, 0.14 * state, {"w": "5", "C": "6", "R": "5", "r": "3", "o": "T"})
    pool = flood(image, lines, 38, 8, 0.66, 36) if state == 1 else flood(image, lines, 30, 4, 1.0, 37) if state == 2 else set()
    dry = image.copy()
    thwart(image, lines, 26, "bB6tT", 32, 5)
    if state < 2:
        thwart(image, lines, 48, "bB6tT", 33, 5)
    else:
        stowed(image, lying_plank, 38, 47, 17, PINE, 34)
    stem(image, lines, "bB6tT")
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 24, 16, 14, 12, 33, True)
        bite(image, 51, 58, 14, 7, 37)
    for side in (0, 1):
        if state == 2 and side == 1:
            stamp(image, ("sd", "dD"), 78, 39)
            oar(image, ((79, 40), (84, 48)), False)
            continue
        x = 15 if side == 0 else 79
        out = -1 if side == 0 else 1
        oar(image, ((x - out * 3, 37), (x + out * 6, 63)))
        stamp(image, ("sd", "dD"), x, 39)
    return outline(image, "n")


FAMILY = Hull(bow=9, beam=36.0, tail=33.0, full=1.9)
FAMILY_STERN = (("G", "e", "v"), ("R", "r", "b"), ("9", "8", "7"), ("t", "6", "B"))


def family_boat(state):
    """The storm key family's boat, built out of wrecks: every board of her stern came from another boat. A
    blue tarp is rolled up by the bow; a life ring, a crate and a net lie in her, and her little motor drives her."""
    image = canvas(96, 80)
    lines = FAMILY
    hull(image, lines, "t6B66Bbbbqq", "bB6tT", (BROWN, DRIFT, PINE, BROWN), 7, salt=41, deck=19, foredeck="bB6tT")
    # Her stern: short boards nailed over the frame, each with the paint it had.
    row = lines.stern + 1
    for strip, joints in enumerate(((0, 17, 41, 58), (0, 11, 30, 52))):
        for at, start in enumerate(joints):
            ramp = FAMILY_STERN[(at * 3 + strip * 2) % 4]
            left = 48 - 33 + start
            right = 48 - 33 + (joints[at + 1] if at + 1 < len(joints) else 66) - 1
            for down, key in enumerate(ramp):
                y = row + strip * 3 + down
                for x in range(left, right + 1):
                    if key_at(image, x, y) == ".":
                        continue
                    dot(image, x, y, "b" if x == right else ramp[1] if key == ramp[0] and noise(x // 4, y, 43) < 0.2 else key)
            if key_at(image, left + 1, row + strip * 3 + 1) != ".":
                dot(image, left + 1, row + strip * 3 + 1, "p")
    if state > 0:
        flaked(image, 10, 10, 76, 62, 45, 0.12 * state, {"G": "6", "e": "3", "R": "5", "r": "3", "9": "s", "8": "6", "t": "6"})
    pool = flood(image, lines, 39, 8, 0.64, 46, 7) if state == 1 else flood(image, lines, 31, 4, 1.0, 47, 7) if state == 2 else set()
    dry = image.copy()
    stem(image, lines, "bB6tT")
    tarp_roll(image, lines, 24)
    thwart(image, lines, 28, DRIFT, 42)
    stowed(image, crate, 20, 37)
    stowed(image, life_ring, 60, 34)
    stowed(image, net, 62, 46)
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 17, 17, 14, 12, 43, True)
        bite(image, 18, 58, 15, 7, 47)
    stowed(image, outboard, 42, 50)
    return outline(image, "n")


def tarp_roll(image, lines, y):
    """The blue tarp, rolled up on the foredeck and tied in three places."""
    for x in range(image.width):
        if not lines.inside(x, y - 5, 4):
            continue
        for row, key in enumerate("CllUUi"):
            dot(image, x, y - 5 + row, key if noise(x // 3, row, 44) > 0.12 else "l" if key == "U" else "U")
        if (x - lines.middle) in (-15, 0, 14):
            for row in range(6):
                dot(image, x, y - 5 + row, "T")
                dot(image, x + 1, y - 5 + row, "6")


def life_ring(image, x, y):
    stamp(image, ("..wooow..", ".wwooowC.", "ow.....wo", "oo.....oo", "oo.....o3", "wC.....CC", ".CCooosC.", "..C333s.."), x, y)


DINGHY = Hull(bow=11, shoulder=42, beam=33.0, tail=28.0, full=1.7)


def guard_dinghy(state):
    """The patrol's dinghy, rowed off with: grey paint, one blue stripe, three benches, its own two oars and a cap somebody will have to explain. No
    number, no flag."""
    image = canvas(96, 80)
    lines = DINGHY
    hull(image, lines, "CC989sssaad", "daCww", ("daECw", "daEFE"), 6, salt=51, rub="d", deck=19, foredeck="daEC1")
    if state > 0:
        flaked(image, 12, 12, 72, 60, 55, 0.13 * state, {"w": "s", "C": "a", "s": "3", "9": "s", "8": "a", "E": "a"})
    pool = flood(image, lines, 38, 8, 0.66, 56) if state == 1 else flood(image, lines, 30, 4, 1.0, 57) if state == 2 else set()
    dry = image.copy()
    thwart(image, lines, 26, DRIFT, 52, 5)
    if state < 2:
        thwart(image, lines, 47, DRIFT, 53, 5)
    else:
        stowed(image, lying_plank, 36, 48, 17, DRIFT, 54)
    stem(image, lines, "dasCw")
    stowed(image, bailer, 25, 38)
    stowed(image, cap, *((50, 24) if state == 2 else (60, 42)))
    lap_at(image, dry, pool)
    if state == 2:
        bite(image, 60, 17, 14, 12, 53, True)
        bite(image, 24, 58, 14, 7, 57)
    for side in (0, 1):
        x, out = (14, -1) if side == 0 else (80, 1)
        if state == 2 and side == 0:
            stamp(image, ("sd", "dD"), x, 39)
            oar(image, ((x + 1, 40), (x - 4, 48)), False)
            continue
        oar(image, ((x - out * 3, 37), (x + out * 6, 63)))
        stamp(image, ("sd", "dD"), x, 39)
    return outline(image, "n")


def cap(image, x, y):
    """The cap the guard who rowed it left on the bench."""
    stamp(image, ("..OOOv..", ".OhOOvV.", "OhOOOvvV", "OOOOvvvV", ".VVVVVV.", "..qqqqqq", "...qqqqq"), x, y)


def bailer(image, x, y):
    """The tin they bail with."""
    stamp(image, (".ssss.", "sDqqDa", "CsssaD", "CsRRaD", "CsRRaD", ".sssD."), x, y)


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


def flipper(image, points, widths, scales=()):
    """A flipper as a run of discs from the shoulder to the tip, in three flat tones, with a few plates of
    its hide: each of `scales` is (how far along it, how far off its middle line, width, height)."""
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
            dot(image, x, y, edge if lit > 0.55 else body if lit < -0.45 else light)
    for along, off, wide, tall in scales:
        a, b, w = run[min(len(run) - 1, round(along * (len(run) - 1)))]
        for yy in range(tall):
            for xx in range(wide):
                if (xx, yy) in ((0, 0), (wide - 1, tall - 1)) and wide > 2:
                    continue
                x, y = round(a + off * w) + xx, round(b) + yy
                if key_at(image, x, y) in "tT6" and key_at(image, x - 1, y) != "." and key_at(image, x, y - 1) != ".":
                    dot(image, x, y, low if yy or xx else body)


# The turtle's head from behind and above: beak to the north, a brow plate over each eye, the crease of its
# neck where it goes in under the shell.
HEAD = (
    "......TTTt.......", ".....TTttt6......", "....TTtt6t66.....", "....Tttb6bt6.....", "...TTtt666t66....", "..TTTtt6b6tt66...",
    "..TTb3tt6tt3b66..", ".TTb33t666t33b63.", ".TwnnTt6b6t6nnw3.", ".TnnnTtb6bt6nnn3.", ".TTttttt6tttt663.", ".TTt33ttttt33663.",
    ".Tttt33ttt336663.", ".TTtttttttt66633.", "..Tttttttt66633..", "...bTttttt663b...", "...Tbbbbbbbb3....", "...TTttttt6633...",
    "...TTttttt6633...", "...TTttttt6633...", "...TTttttt6633...")
# What its flippers' hide shows, from the shoulder out.
PLATES = ((0.12, -0.45, 4, 3), (0.26, 0.05, 3, 2), (0.40, -0.35, 4, 3), (0.55, 0.15, 2, 3), (0.66, -0.40, 3, 3), (0.80, -0.10, 2, 2), (0.90, -0.30, 2, 2))


def turtle(state):
    """The old turtle that carries them: rested, tired and low in the water, or all but under it."""
    image = canvas(128, 112)
    cx = 64
    drop = (0, 1, 2)[state]
    for side in (-1, 1):
        # They reach ahead as she swims, and lie back against the shell as she tires: what circles beside her is
        # one tile off the deck, 48 px out at the height of its middle, and must be seen there.
        reach = ((27, 47), (35, 41), (43, 38), (49, 41), (52, 48)) if state == 0 else ((29, 44), (37, 48), (38, 60), (34, 69))
        flipper(image, [(cx + side * x, y) for x, y in reach], (7.0, 6.6, 5.8, 4.2, 1.5) if state == 0 else (6.5, 6.0, 4.5, 2.0), PLATES)
        flipper(image, [(cx + side * 24, 76), (cx + side * 31, 83), (cx + side * 34, 88 - drop)], (5.5, 4.5, 2.5), PLATES[1:6:2])
    flipper(image, [(cx, 80), (cx, 88 - drop)], (3.5, 1.5))
    head = canvas(128, 112)
    stamp(head, HEAD, cx - 8, 21 + drop * 2)
    if state == 2:
        # Too tired to keep them open.
        for x in (cx - 6, cx + 4):
            rect(head, x, 29 + drop * 2, 3, 1, "3")
            rect(head, x, 30 + drop * 2, 3, 1, "n")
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
    close(image)
    if state:
        lap(image, cx, 60, 37.5, 26.5, (0, 0.09, 0.24)[state], 41 + state)
    return image


# A hand's depth under water every colour goes to one of two dark blues, and its line with them.
SUNK_LIGHT = "Tt5C"


def lap(image, cx, cy, rx, ry, deep, salt):
    """The sea over the shell's edge and the flippers: what is under it is one dark shape in the blue, a line
    of foam where the water stops. `deep`: the share of the shell under."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            r = math.hypot(u, v)
            angle = math.atan2(v, u)
            edge = 1 - deep * (1.0 + 0.55 * v) - 0.035 * math.sin(angle * 5 + salt) - 0.025 * math.sin(angle * 9 + salt * 2)
            key = key_at(source, x, y)
            line_y = round((cy + 8 if deep < 0.1 and r > 1.05 else cy - ry * 0.80 + deep * 14) + 1.4 * math.sin(x * 0.55 + salt))
            if key == "." or y < line_y:
                continue
            open_side = any(key_at(source, x + dx, y + dy) == "." for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            if r > 1.05 and y == line_y and not open_side:
                dot(image, x, y, "w" if x % 5 else "z")
            elif r > edge + 0.045:
                dot(image, x, y, "n" if open_side else "u" if key in SUNK_LIGHT and noise(x // 5, y // 2, salt) < 0.8 else "7")
            elif r > edge and key != "n":
                dot(image, x, y, "w" if noise(x // 3, y // 2, salt) > 0.3 else "z")


# --- beside a hull on the sand --------------------------------------------------------------------

def leaves(image, cx, cy, rx, ry, salt, count=26):
    """A heap of cut branches gone dry: leaves laid one over another from the back to the front, each a short
    blade with its lit edge, more of them brown toward the ground."""
    for at in range(count):
        turn = noise(at, salt) * 2 * math.pi
        out = 0.35 + 0.65 * noise(at, salt + 1)
        high = -1 + 2 * at / (count - 1)
        x, y = round(cx + rx * out * math.cos(turn)), round(cy + ry * high * 0.8)
        lean = 1 if math.cos(turn) > 0 else -1
        lit, body, low = (("O", "v", "V"), ("t", "h", "V"), ("O", "v", "V"), ("O", "h", "b"))[int(noise(at, salt + 2) * 4)]
        for i, wide in enumerate((1, 2, 3, 2, 1)):
            for w in range(wide):
                dot(image, x + lean * i, y + i // 2 + w, lit if w == 0 and i < 4 else body if w < 2 else low)


def skiff_stake():
    """Where somebody hid a skiff up a creek: its green bow upturned under cut branches, tied to a stake, the
    oar on the ground before it and the tin they bailed with."""
    image = canvas(56, 32)
    bow = canvas(56, 32)
    tip, tall, long = 13, 16, 30
    for col in range(38):
        back = max(0.0, 1 - col / long)
        height = round(tall * (1 - back ** 2.1) + 3)
        foot = 21 + round(2 * (1 - back ** 2))
        for row in range(height):
            y = foot - row
            share = row / height
            # The rim it lies on, three planks of side one over another, the keel along the top.
            seam = min(abs(row - round(height * at)) for at in (0.40, 0.70)) == 0 and height > 7
            key = "6" if row == 0 else "T" if row == 1 else "q" if seam or share < 0.26 else "e"
            if row == height - 1:
                key = "W" if col < 26 else "T"
            elif row == height - 2 and height > 5:
                key = "t"
            dot(bow, tip + col, y, key)
    # Paint gone where it was dragged.
    for x, y, rows in ((21, 17, ("66.", "3666")), (27, 11, ("666", ".63")), (33, 19, (".66", "663"))):
        stamp(bow, rows, x, y)
    stamp(bow, ("sC", "ds"), 14, 18)
    over(image, outline(bow, "n"))
    for cx, cy, rx, ry, salt, count in ((46, 13, 5, 10, 6, 30), (36, 5, 4, 2, 13, 8)):
        heap = canvas(56, 32)
        leaves(heap, cx, cy, rx, ry, salt, count)
        over(image, outline(heap, "q"))
    stake = canvas(56, 32)
    for row in range(22):
        stamp(stake, ("5t6Bb" if row > 1 else ".TTB.",), 4, 3 + row)
    for row in (9, 11, 13):
        stamp(stake, ("t6t6B", "6B6Bb"), 4, row)
    over(image, outline(stake, "n"))
    for i in range(8):
        dot(image, 8 + i, 13 + round(0.13 * i * i * 0.9), "6" if i % 3 else "t")
        dot(image, 8 + i, 14 + round(0.13 * i * i * 0.9), "b")
    paddle = canvas(56, 32)
    for col in range(30):
        stamp(paddle, ("T", "6"), 14 + col, 27)
    stamp(paddle, ("....WTTTT", "WTTTTTTTT", "TTTtTTTT6", "6tttttt66", ".66666666"), 42, 25)
    over(image, outline(paddle, "n"))
    cup = canvas(56, 32)
    stamp(cup, (".CCCCC.", "CDDDDDs", "CCssasd", "CCs3asd", "Csoo3ad", ".saadd."), 1, 24)
    over(image, outline(cup, "n"))
    return close(image)


def haul_out():
    """Where the fishermen brought the launches up: three rollers, the rope they hauled with and a tin of tar
    with its brush across it."""
    image = canvas(72, 40)
    for at, (x, y) in enumerate(((4, 3), (7, 14), (1, 25))):
        log = canvas(72, 40)
        roller(log, x, y, (36, 34, 33)[at], 95 + at)
        over(image, outline(log, "n"))
    ring = canvas(72, 40)
    rope_coil(ring, 60, 11)
    over(image, outline(ring, "n"))
    tail = canvas(72, 40)
    rope(tail, ((68, 18), (70, 23), (68, 28), (62, 31), (60, 34), (63, 36), (69, 36)))
    over(image, outline(recoloured(tail, {"W": "1", "T": "E", "6": "F", "h": "a"}), "n"))
    stamp(image, ("..pppppp.", "pppppppppp", ".pppppppp."), 40, 37)
    can = canvas(72, 40)
    for row in range(10):
        stamp(can, ("sCssssaad" if row not in (3, 7) else "CwCsssaad",), 47, 28 + row)
    stamp(can, (".sssssss.", "snnnnnnna", "saaaaaadd"), 47, 26)
    # The brush, wet, laid across the rim; one long drip down the side to the ground.
    for row in range(9):
        dot(can, 49 if row > 2 else 48, 29 + row, "p")
    stamp(can, ("pppp", "bppp", "pppp"), 42, 26)
    for i in range(12):
        stamp(can, ("T", "6"), 46 + i, 26 - i // 4)
    over(image, outline(can, "n"))
    return close(image)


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
    """A length of board adrift, awash: its lit face, its dark near edge, one nail, the far end split in two
    splinters and a strand of weed over the side."""
    image = canvas(16, 9)
    for col in range(12):
        top = 2 + (col > 3) + (col > 9)
        for row, key in enumerate(("T" if col < 5 else "t", "t" if noise(col // 3, 97) > 0.3 else "6", "b")):
            dot(image, 1 + col, top + row, key)
    # The split end: a long splinter over a short one, the raw wood in it light.
    stamp(image, ("TT.", "6..", "bT."), 12, 4)
    dot(image, 3, 3, "n")
    stamp(image, ("G", "e", "G"), 8, 4)
    return outline(image, "k")


# The drum of the debris, column by column from its open end: hoops at these, and its colours down a column.
DRUM_HOOPS = (3, 8)


def drifting_debris():
    """What is left of somebody: a rusted drum going down by the far end, and a long board snapped behind
    it."""
    image = canvas(16, 19)
    board = canvas(16, 19)
    for row in range(8):
        stamp(board, ("Tt6b",), 9 - row, 4 + row)
    stamp(board, ("...4", "4.Tt", "Tt6b"), 11, 1)
    over(image, outline(board, "k"))
    barrel = canvas(16, 19)
    for col in range(11):
        top = 7 + round(col * 0.36)
        for row in range(9):
            key = "ttoooo33b"[row]
            if col in DRUM_HOOPS:
                key = "To33bbbbp"[row]
            elif col - 1 in DRUM_HOOPS:
                key = "3" if row < 4 else "b"
            if top + row < 18:
                dot(barrel, 4 + col, top + row, key)
    # The open end, seen from the west: its rim lit, dark inside.
    stamp(barrel, (".TT..", "TT55.", "Tbb3t", "Tpbbt", "5ppbt", "5ppbt", "6ppb3", "6ppp3", ".6p6.", "..66."), 1, 6)
    return over(image, outline(barrel, "k"))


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
    "structures/bote_familia_deck": tuple(lambda s=s: family_boat(s) for s in range(3)),
    "structures/chalupa_deck": tuple(lambda s=s: guard_dinghy(s) for s in range(3)),
    "structures/turtle_back": tuple(lambda s=s: turtle(s) for s in range(3)),
    "structures/esquife_varado": (skiff_stake,),
    "structures/varadero": (haul_out,),
    "mood/plank": (drifting_plank,),
    "mood/debris": (drifting_debris,),
    "mood/rock": (sea_rock,),
}

if __name__ == "__main__":
    sys.exit(painter(SHEETS, "vessels.py", __doc__))
