"""Paints every boat, ship and dock the player meets (barcos-de-verdad, docs/ART_RULES.md), each at the
size of the people who would ride it: a fishing boat is six metres long and has room for a crew of three.

A vessel is seen from its side and a little from above, its bow to the right: the near side of the hull,
the deck behind it with the far bulwark's inside, and what stands on the deck. The light comes from the
top left. A picture that floats is drawn a few rows down past its water line; the game cuts it there
(waterline.gdshader) and lays the ripple on the line, so the sea is never part of the picture.

`Hull` holds the shape (where the near and the far gunwale run, the stem, the transom), the functions
under it paint planks, cabins, motors and gear, and one function a picture puts them together. Colours are
the letters of paint.KEYS. The pictures go in fixes/creatures/ and fixes/structures/, whole; creatures.py
and structures.py copy them. The same run always gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/boats.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import ball, canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"

# Ramps, dark to light: seam, shade, body, light, edge.
WHITE = "asCww"
STEEL = "Ddasw"
WOOD = "pbB6t"
PALE = "bB65T"
BLUE = "nJKLl"
RED = "ppbrr"
GREEN = "qqeeY"
# One tone down for whatever a shadow falls on.
DOWN = {"t": "6", "6": "B", "B": "b", "b": "p", "5": "6", "T": "5", "1": "T", "2": "3", "3": "B", "w": "C", "C": "s", "s": "a", "a": "d", "d": "D",
        "E": "F", "F": "a", "Y": "e", "x": "Y", "z": "9", "9": "8", "8": "7", "7": "n", "e": "q", "D": "q", "4": "5", "W": "S", "S": "Z", "Z": "6",
        "o": "B", "r": "p", "g": "G", "G": "e", "R": "r", "m": "R", "l": "K", "L": "K", "K": "J", "J": "n", "U": "i", "i": "n", "q": "n", "y": "o"}


def clamp(value, low=0.0, high=1.0):
    return max(low, min(high, value))


class Hull:
    """A hull's lines. `stern` and `bow` are the columns of its ends at the gunwale, `water` the first row
    under the water, `middle` the row of the deck's centre line amidships and `half` half the deck's
    breadth as it is seen; `tilt` puts the stern that many rows lower than the bow."""

    def __init__(self, stern, bow, water, middle, half, rise=8, stern_rise=1, rake=14, stern_rake=2, close=0.5, power=2.2, stern_half=0.85, under=6, tilt=0):
        self.stern, self.bow, self.water, self.middle, self.half = stern, bow, water, middle, half
        self.rise, self.stern_rise, self.rake, self.stern_rake = rise, stern_rise, rake, stern_rake
        self.close, self.power, self.stern_half, self.under, self.tilt = close, power, stern_half, under, tilt

    def share(self, x):
        return clamp((x - self.stern) / (self.bow - self.stern))

    def centre(self, x):
        t = self.share(x)
        return self.middle + self.tilt * (0.5 - t) - self.rise * clamp((t - 0.3) / 0.7) ** 2 - self.stern_rise * clamp((0.25 - t) / 0.25) ** 2

    def breadth(self, x):
        t = self.share(x)
        wide = 1.0 - clamp((t - self.close) / (1 - self.close)) ** self.power
        return self.half * wide * (self.stern_half + (1 - self.stern_half) * clamp(t / 0.2))

    def near(self, x):
        return round(self.centre(x) + self.breadth(x))

    def far(self, x):
        return round(self.centre(x) - self.breadth(x))

    def foot(self, x):
        """The last row of the hull at column x: its keel, or the stem and the transom where they rise."""
        low = self.water + self.under
        if x > self.bow - self.rake:
            up = clamp((self.bow - x) / self.rake) ** 0.62
            low = min(low, round(self.near(self.bow) + (self.water + self.under - self.near(self.bow)) * up))
        if self.stern_rake and x < self.stern + self.stern_rake:
            up = clamp((x - self.stern + 1) / (self.stern_rake + 1))
            low = min(low, round(self.near(x) + (self.water + self.under - self.near(x)) * up))
        return low

    def columns(self):
        return range(self.stern, self.bow + 1)


def side(image, hull, ramp, boot, boot_rows=6, strakes=3, salt=1, stripe=None, stripe_at=0.0, worn=0.0, wood="6B", dirt=0.0):
    """The near side of the hull, under its gunwale: planks that follow the sheer, lit towards the stern and
    the rail, in shade as the bow turns away; the `boot` (dark, body, light) from a little over the water."""
    seam, shade, body, light, edge = ramp
    for x in hull.columns():
        top, low = hull.near(x), hull.foot(x)
        t = hull.share(x)
        deep = max(hull.water - top, 1)
        for y in range(top, low + 1):
            v = (y - top) / deep
            turned = t > 0.86 - 0.12 * v
            key = body
            if v < 0.5 * (1 - t / 0.7) + 0.06 and t < 0.6:
                key = light
            if v > 0.72 or turned:
                key = shade
            plank = v * (strakes + 1)
            board = int(plank)
            if strakes and 0 < board <= strakes and int((v - 1.0 / deep) * (strakes + 1)) != board and noise(x // 6, board, salt) < 0.8:
                key = shade if key != shade else seam
            if stripe and stripe_at <= y - top < stripe_at + len(stripe):
                key = stripe[int(y - top - stripe_at)]
                if turned:
                    key = DOWN.get(key, key)
            if worn and y - top > 1 and noise((x + board * 9) // 5, board, salt + 1) < worn and noise(x, y, salt + 2) < 0.86:
                key = wood[0] if (x + y) % 4 else wood[1]
            if dirt and v > 0.45 and noise(x // 2, salt + 5) < dirt and noise(x // 2, y // 3, salt + 6) < 0.6:
                key = DOWN.get(key, key)
            if y >= hull.water - boot_rows:
                dark, red, lit = boot
                key = lit if (y == hull.water - boot_rows and not turned) else (red if y < hull.water - 1 and not turned else dark)
            dot(image, x, y, key)


def deck(image, hull, planks=WOOD, wall="sC", rail="sw", high=4, board=3, salt=3):
    """The deck between the gunwales, and the inside of the far bulwark, `high` rows of it."""
    seam, shade, body, light, _edge = planks
    for x in hull.columns():
        far, near = hull.far(x), hull.near(x)
        for y in range(far, near + 1):
            down = y - far
            if down < high:
                key = wall[1] if down < high - 1 else wall[0]
                if x % 9 == 4:
                    key = wall[0]
            else:
                row = (y - hull.middle + 60) % board
                plank = (y - hull.middle + 60) // board
                key = seam if row == board - 1 else (light if row == 0 and noise(x // 7, plank, salt) < 0.6 else body)
                if row != board - 1 and noise(plank, salt + 1) * 90 // 1 == x:
                    key = seam
                if down == high:
                    key = shade
            dot(image, x, y, key)


def gunwale(image, hull, cap="wCs", far=True):
    """The rail's top all round: the far side first, the near side over the hull."""
    for x in hull.columns():
        if far:
            dot(image, x, hull.far(x), cap[1])
            dot(image, x, hull.far(x) - 1, cap[0])
        dot(image, x, hull.near(x), cap[0] if hull.share(x) < 0.8 else cap[1])
        dot(image, x, hull.near(x) + 1, cap[2])
    for y in range(hull.far(hull.stern), hull.near(hull.stern) + 1):
        dot(image, hull.stern, y, cap[0])
        dot(image, hull.stern + 1, y, cap[1])


def shaded(image, x, y, width, height, table=None):
    """Whatever is drawn in the box, one tone down."""
    table = table or DOWN
    for yy in range(y, y + height):
        for xx in range(x, x + width):
            key = key_at(image, xx, yy)
            if key in table:
                dot(image, xx, yy, table[key])


def finish(image, key="k"):
    """The frame's own rim cleared, so that the line can close along it too, and the line drawn round the rest."""
    for x in range(image.width):
        for y in (0, image.height - 1):
            image.set(x, y, (0, 0, 0, 0))
    for y in range(image.height):
        for x in (0, image.width - 1):
            image.set(x, y, (0, 0, 0, 0))
    return outline(image, key)


def cabin(image, x, foot, width, height, wall=WHITE, roof=BLUE, deep=6, over_by=2, crown=1):
    """A deckhouse: its near wall on row `foot`, its roof seen from above with the front edge hanging over."""
    seam, shade, body, light, edge = wall
    top = foot - height
    rect(image, x, top, width, height, body)
    rect(image, x, top, 2, height, light)
    rect(image, x + width - 3, top, 3, height, shade)
    for col in range(width):
        dot(image, x + col, foot - 1, shade)
    rect(image, x, top, width, 2, shade)
    r_seam, r_shade, r_body, r_light, r_edge = roof
    left, right = x - over_by, x + width + over_by
    for row in range(deep):
        inset = crown if row == 0 else 0
        for xx in range(left + inset, right - inset):
            key = r_light if row < deep - 3 else r_body
            if row == 0:
                key = r_edge
            if xx >= right - 3 or row == deep - 2:
                key = r_body
            dot(image, xx, top - deep + row, key)
    rect(image, left, top - 1, right - left, 2, r_shade)
    rect(image, left, top - 1, right - left, 1, r_body)
    return top


def pane(image, x, y, width, height, frame="s", glass="i", shine="U"):
    rect(image, x - 1, y - 1, width + 2, height + 2, frame)
    rect(image, x, y, width, height, glass)
    for i in range(min(width - 1, height - 1, 3)):
        dot(image, x + i, y + min(width - 1, height - 1, 3) - 1 - i, shine)


def bob(frame, by=1):
    """The same frame `by` rows lower: the vessel dips while the water stays."""
    out = png.blank(frame.width, frame.height)
    for y in range(frame.height - by):
        for x in range(frame.width):
            out.set(x, y + by, frame.get(x, y))
    # what dips out of the frame leaves its line on the last row
    for x in range(frame.width):
        if out.alpha(x, frame.height - 1):
            dot(out, x, frame.height - 1, "k")
    return out


def sheet(frames):
    out = png.blank(sum(f.width for f in frames), frames[0].height)
    x = 0
    for frame in frames:
        over(out, frame, x, 0)
        x += frame.width
    return out


# --- gear -----------------------------------------------------------------------------------------

TIRE = (".DDDD.", "DadddD", "DdnndD", "DdnndD", "DDddDD", ".DDDD.")
CRATE = ("tttttttttt", "6bbbbbbbb6", "6BtBttBtB6", "6bbbbbbbb6", "6BBtBBtBB6", "bbbbbbbbbb")
FISH_CRATE = (".Cs.s.Cs.s", "sCCsCCsaCs", "tttttttttt", "6B6B66B6Bb", "6bbbbbbbbb", "6B66B6B66b", "bbbbbbbbbb")
RING = (".wooow.", "wwooowC", "ooa.aoo", "ow...oo", "ooa.aoB", "wwooBCs", ".woBBs.")
COIL = ("..TTTTTT..", ".TB5555BT.", "T5BnnnnB5T", "T55BBBB55T", "BTT5555TTB", "5BBTTTTBB5", ".55BBBB55T", "..665566.5")
LAMP_LIT = (".kkk.", "ksssk", "koyok", "kywyk", "koyok", "ksDsk", ".kkk.")
LAMP_DIM = (".kkk.", "ksssk", "kBoBk", "koyok", "kBoBk", "ksDsk", ".kkk.")
LAMP_OUT = (".kkk.", "ksssk", "kiUik", "kUzik", "kiiik", "ksDsk", ".kkk.")
DRUM = (".zMMMMK.", "MKKKKKKJ", "zMMMKKKJ", "MMMKKKJJ", "nJJJJJJn", "zMMMKKKJ", "MMMKKKJJ", "nJJJJJJn", "zMMMKKKJ", "MMKKKKJJ", ".JJJJJJ.")
JERRY = ("..rr..", "r....r", "rRrrrp", "rRRrrp", "rrRRrp", "rrrrpp", "pppppp")


def prop(image, rows, x, y, edge="n"):
    """Rows of keys with a line round them, so a thing on deck stands clear of the planks behind it."""
    wide = max(len(row) for row in rows)
    piece = canvas(wide + 2, len(rows) + 2)
    stamp(piece, rows, 1, 1)
    outline(piece, edge)
    over(image, piece, x - 1, y - 1)


def mast(image, x, foot, top, arm=None, key="b6B"):
    for y in range(top, foot + 1):
        dot(image, x, y, key[1])
        dot(image, x + 1, y, key[2])
        dot(image, x + 2, y, key[0])
    if arm:
        y, left, right = arm
        rect(image, left, y, right - left, 1, key[1])
        rect(image, left, y + 1, right - left, 1, key[0])


def net_heap(image, x, foot, width, height, salt=5):
    """A heap of net: a mound of mesh with its cork floats."""
    for col in range(width):
        t = (col + 0.5) / width
        tall = round(height * math.sin(math.pi * clamp(t * 0.92 + 0.04)) ** 0.6)
        for row in range(tall):
            mesh = (col + row) % 4 == 0 or (col - row) % 4 == 0
            key = "e" if mesh else "q"
            if row > tall - 3 and t < 0.6:
                key = "Y" if mesh else "e"
            dot(image, x + col, foot - row, key)
    for i in range(4):
        fx = x + 2 + int(noise(i, salt) * (width - 5))
        fy = foot - 1 - int(noise(i, salt + 1) * (height - 3))
        rect(image, fx, fy, 2, 2, "o")
        dot(image, fx, fy, "t")


def rope(image, points, key="k"):
    """A line drawn in the outline's own colour, after the outline: one pixel of rigging, not three."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        line(image, x0, y0, x1, y1, key)


def sagging(x0, y0, x1, y1, sag, steps=8):
    return [(round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps + sag * math.sin(math.pi * i / steps))) for i in range(steps + 1)]


def stem_post(image, hull, up=3, key="6Bb"):
    """The stem's head standing over the rail at the bow."""
    y = hull.near(hull.bow)
    for i in range(up + 2):
        dot(image, hull.bow - 1, y - up + i, key[0])
        dot(image, hull.bow, y - up + i, key[1])
        dot(image, hull.bow + 1, y - up + i, key[2])


def side_patch(image, x, y, width, height, key="t", edge="B", nail="D"):
    """New planks nailed over a hole: pale wood, a dark joint, a nail in each end."""
    rect(image, x, y, width, height, key)
    for row in range(height):
        if row % 3 == 2 and row < height - 1:
            rect(image, x, y + row, width, 1, edge)
        dot(image, x + width - 1, y + row, "6")
    rect(image, x, y + height - 1, width, 1, "6")
    for ny in range(y + 1, y + height, 3):
        dot(image, x + 1, ny, nail)
        dot(image, x + width - 2, ny, nail)


def hole(image, x, y, rows, edge="B"):
    """Planks stove in: dark inside, broken ends of wood round it."""
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key == "#":
                dot(image, x + dx, y + dy, "n")
            elif key == "+":
                dot(image, x + dx, y + dy, edge)
            elif key == "'":
                dot(image, x + dx, y + dy, "5")


def rust(image, x, y, tall):
    """A streak of rust down from a bolt."""
    dot(image, x, y, "b")
    for i in range(1, tall):
        dot(image, x, y + i, "3" if i < tall - 1 else "2")


def bench(image, hull, x, width=5, key="B6tb"):
    """A thwart across the boat, from gunwale to gunwale."""
    top, low = hull.far(x) + 2, hull.near(x)
    rect(image, x, top, width, low - top, key[1])
    rect(image, x, top, 1, low - top, key[2])
    rect(image, x + width - 1, top, 1, low - top, key[0])
    rect(image, x + width, top + 1, 1, low - top - 1, key[3])


def outboard(image, x, y, foot, cowl="Ddas", band="r", tilted=False):
    """An outboard motor on the transom: its cowling's top left at x, y, its leg down to row `foot`."""
    dark, body, light, edge = cowl
    rows = (".ELLLL..", "ELLLBBD.", "LLBBBBBD", "LBBBBBDD", "RRRRRRRD", "BBBBBDDD", ".DDDDDD.")
    table = {"E": edge, "L": light, "B": body, "D": dark, "R": band}
    stamp(image, tuple("".join(table.get(k, k) for k in row) for row in rows), x, y)
    rect(image, x + 2, y + 7, 4, foot - y - 7, dark)
    rect(image, x + 2, y + 7, 1, foot - y - 7, body)
    rect(image, x + 7, y + 7, 4, 2, dark)


def flooded(image, hull, level, salt=7):
    """Water standing in the boat from row `level` down to the near gunwale: only the benches show."""
    for x in hull.columns():
        for y in range(max(level, hull.far(x) + 2), hull.near(x)):
            key = "K"
            if noise(x // 5, y, salt) < 0.22:
                key = "M"
            elif noise(x // 4, y, salt + 1) < 0.2:
                key = "J"
            dot(image, x, y, key)
        y = max(level, hull.far(x) + 2)
        if y < hull.near(x):
            dot(image, x, y, "x" if noise(x // 3, salt + 2) < 0.6 else "M")


# --- the fishing boats ------------------------------------------------------------------------------

BLUE_RAIL = "MLKJ"


def fishing_hull(drop=0):
    return Hull(stern=4, bow=90, water=61, middle=41 + drop, half=8, rise=9, rake=15, under=6)


def wheelhouse(image, x, foot, wall=WHITE, roof=BLUE, broken=False, glass="i"):
    """A fisherman's caseta: an open doorway, a window, boards, a flue."""
    top = cabin(image, x, foot, 31, 30, wall, roof, deep=7)
    seam, shade, body, light, _edge = wall
    for row in range(top + 5, foot - 1, 5):
        for xx in range(x + 1, x + 30):
            if noise(xx // 5, row, 8) < 0.75:
                dot(image, xx, row, shade)
    shaded(image, x, top + 2, 31, 2)
    # the doorway: a dark room, its floor, the wheel's rim in the light
    door = x + 3
    rect(image, door - 1, top + 4, 14, foot - top - 4, roof[1])
    rect(image, door, top + 5, 12, foot - top - 5, "n")
    rect(image, door, foot - 6, 12, 6, "p")
    stamp(image, ("..BBB..", ".B.6.B.", "B..6..B", "B6666.B", ".B.6.B.", "..BbB.."), door + 3, foot - 15)
    rect(image, door, top + 5, 2, foot - top - 5, roof[2])
    pane(image, x + 19, top + 7, 8, 8, frame=roof[1], glass=glass)
    if broken:
        line(image, x + 20, top + 13, x + 26, top + 8, "s")
        line(image, x + 23, top + 10, x + 25, top + 14, "s")
    else:
        rect(image, x + 22, top + 7, 1, 8, roof[1])
    rect(image, x + 18, top + 16, 10, 1, light)
    return top


def fishing_boat_frame(lamp, wall=WHITE, boot="pro", rail=BLUE_RAIL, roof=BLUE):
    image = canvas(96, 72)
    hull = fishing_hull()
    deck(image, hull)
    gunwale(image, hull)
    mast(image, 48, 43, 7)
    net_heap(image, 69, 41, 14, 11)
    prop(image, COIL, 55, 39)
    # the derrick that lifts the net, its foot on the mast
    for i in range(20):
        y = 33 - round(i * 0.85)
        stamp(image, ("6", "B", "b"), 51 + i, y)
    top = wheelhouse(image, 9, 45, wall, roof)
    rect(image, 14, top - 11, 3, 6, "D")
    rect(image, 14, top - 11, 1, 6, "a")
    rect(image, 13, top - 12, 5, 2, "d")
    side(image, hull, wall, boot, stripe=rail, stripe_at=2)
    gunwale(image, hull, far=False)
    stem_post(image, hull)
    for x in (24, 46):
        line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "t")
        stamp(image, TIRE, x, hull.near(x) + 4)
    for x, y, tall in ((13, 51, 4), (61, 49, 5), (37, 51, 3)):
        rust(image, x, y, tall)
    finish(image)
    stamp(image, lamp, 47, 0)
    rope(image, [(51, 8), (69, 15), (88, 27)])
    rope(image, [(71, 18), (72, 24), (73, 30)])
    return image


def fishing_boat():
    """Two frames: riding high with the masthead lamp bright, a pixel down with it dim."""
    return sheet([fishing_boat_frame(LAMP_LIT), bob(fishing_boat_frame(LAMP_DIM))])


def bote_del_68():
    """The Miami fisherman's boat: the same yard's hull, no light on, a green boot top and rail."""
    frame = fishing_boat_frame(LAMP_OUT, boot="qeY", rail="Yeeq", roof=GREEN)
    return sheet([frame, bob(frame)])


def lancha_varada():
    """The launch run aground, in three stages of two frames: sunk to the rail, bailed with its side stove
    in, and mended with new planks, tar in the seams and a fuel drum on deck."""
    frames = []
    for stage in range(3):
        image = canvas(96, 72)
        drop = 9 if stage == 0 else 0
        hull = fishing_hull(drop)
        old = "Daass" if stage < 2 else WHITE
        old = ("DaFEw", "DaFEw", "DaFEw")[stage]
        deck(image, hull, planks="nbB6t" if stage else "npbB6", wall="aE", salt=9)
        gunwale(image, hull, cap="EFa")
        if stage == 0:
            flooded(image, hull, hull.middle - 1)
        # the mast: a broken stump, until it is mended
        mast(image, 48, 43 + drop, 26 + drop if stage < 2 else 13)
        if stage < 2:
            stamp(image, ("6.t", "66B"), 48, 24 + drop)
        if stage == 2:
            prop(image, DRUM, 57, 34)
            prop(image, COIL, 69, 36)
        elif stage == 1:
            rect(image, 60, 40, 6, 2, "n")
            rect(image, 72, 36, 4, 2, "n")
            line(image, 55, 38, 68, 36, "t")
            line(image, 55, 39, 68, 37, "B")
        wheelhouse(image, 9, 45 + drop, old, "nJ78s", broken=stage < 2, glass="i" if stage == 2 else "n")
        # its paint is going: bare tin and rust on the roof
        for i in range(9):
            rx, ry = 9 + int(noise(i, 31) * 28), 9 + drop + int(noise(i, 32) * 4)
            rect(image, rx, ry, 2 + int(noise(i, 33) * 3), 1, "3" if i % 3 else "b")
        side(image, hull, old, "pbB" if stage < 2 else "pro", stripe="87in"[:3], stripe_at=2, worn=0.2 if stage < 2 else 0.12, dirt=0.3)
        gunwale(image, hull, cap="EFa", far=False)
        stem_post(image, hull, up=2, key="Bbp")
        if stage == 1:
            hole(image, 20, 49, ("+++'+++.", "+######+", "'####+##", "+##+####", ".+++++'+"))
            hole(image, 43, 50, ("..++'+..", ".+####+.", "+#####++", ".++#+'..", "...+...."))
            hole(image, 64, 46, (".++++'.", "+####++", "+######", "'###+++", ".+++..."))
        elif stage == 2:
            side_patch(image, 19, 48, 13, 7)
            side_patch(image, 42, 49, 12, 7)
            side_patch(image, 62, 45, 11, 7)
            line(image, 34, 55, 41, 55, "n")
        else:
            hole(image, 43, 57, (".++'++.", "+#####+", ".+###+."))
            for x in range(8, 78, 7):
                stamp(image, ("e.e", "vev"), x, 59)
        for x, y, tall in ((13, 51 + drop, 5), (37, 50 + drop, 5), (58, 48 + drop, 6), (79, 42 + drop, 6)):
            rust(image, x, y, tall)
        finish(image)
        if stage == 2:
            rope(image, [(51, 14), (88, 28)])
        else:
            rope(image, sagging(49, 27 + drop, 60, 44 + drop, 2, 4))
        frames += [image, bob(image)]
    return sheet(frames)


# --- the open boats ---------------------------------------------------------------------------------

def skiff_hull(drop=0):
    return Hull(stern=6, bow=59, water=35, middle=17 + drop, half=6, rise=6, rake=10, stern_rake=2, close=0.45, under=4)


def capsized(image, stern, bow, water, tall, bottom, sides, salt=11):
    """A boat keel up in the water: its bottom planks from end to end, the keel along the top."""
    for x in range(stern, bow + 1):
        t = (x - stern) / (bow - stern)
        rise = clamp(1 - (abs(t - 0.42) / (0.58 if t > 0.42 else 0.46)) ** 2.8) ** 0.6
        top = water - round(tall * rise)
        for y in range(top, water + 6):
            v = (y - top) / max(water - top, 1)
            seam, shade, body, light, edge = bottom
            key = light if v < 0.3 and t < 0.62 else (body if v < 0.62 else shade)
            if t > 0.8:
                key = shade
            plank = int(v * 4.0)
            if y > top and plank != int((y - 1 - top) / max(water - top, 1) * 4.0) and noise(x // 8, plank, salt) < 0.85:
                key = seam
            if y == top:
                key = edge if t < 0.75 else body
            if y >= water - 3:
                key = sides[1] if y > water - 3 else sides[2]
                if t > 0.8:
                    key = sides[0]
            if y >= water:
                key = sides[0]
            dot(image, x, y, key)
        if 0.08 < t < 0.8:
            dot(image, x, top - 2, bottom[4])
            dot(image, x, top - 1, bottom[2])
            dot(image, x, top, bottom[0])


def esquife():
    """The mangrove skiff: keel up with its bottom stove in, turned and full of holes, mended with a motor."""
    frames = []
    image = canvas(64, 40)
    capsized(image, 4, 59, 35, 19, "pbB6t", "qeY")
    hole(image, 23, 18, (".+++'++..", "+######++", "'###+####", "+########", ".++##+#++", "...+'++.."))
    for x, y in ((14, 26), (17, 25), (41, 27), (44, 25), (50, 28), (12, 22)):
        stamp(image, ("CE", "aa"), x, y)
    for x in (9, 30, 47):
        stamp(image, ("v.v", "eve"), x, 31)
    finish(image)
    frames += [image, bob(image)]
    for stage in (1, 2):
        image = canvas(64, 40)
        hull = skiff_hull()
        deck(image, hull, planks="pbB6t", wall="qe", high=3, salt=21)
        gunwale(image, hull, cap="wEF")
        for x in (15, 30, 43):
            bench(image, hull, x)
        if stage == 1:
            rect(image, 22, 18, 5, 2, "n")
            line(image, 36, 13, 41, 18, "p")
        side(image, hull, GREEN, "pro", boot_rows=4, strakes=2, stripe="w", stripe_at=2, worn=0.3 if stage == 1 else 0.14, wood="6B", salt=23)
        gunwale(image, hull, cap="wEF", far=False)
        stem_post(image, hull, up=2)
        if stage == 1:
            hole(image, 13, 26, (".+++'++.", "+######+", "'###+###", "+##++##+", ".+++'+.."))
            hole(image, 35, 25, ("..++'+..", ".+####+.", "+##++##'", ".+###+..", "..+++..."))
        else:
            side_patch(image, 13, 26, 10, 6)
            side_patch(image, 34, 25, 11, 6)
            prop(image, JERRY, 22, 13)
            outboard(image, 1, 6, 38)
        finish(image)
        frames += [image, bob(image)]
    return sheet(frames)


def sweep(image, x0, y0, x1, y1):
    """An oar in its rowlock at x0, y0, pulled: its loom inboard, its blade going in at x1, y1."""
    dx, dy = x1 - x0, y1 - y0
    for shift, key in ((0, "t"), (1, "b")):
        line(image, x0 - round(dx * 0.55), y0 - round(dy * 0.55) + shift, x1, y1 + shift, key)
    for i in range(7):
        x, y = x1 - round(dx / max(abs(dx), abs(dy)) * i), y1 - round(dy / max(abs(dx), abs(dy)) * i)
        rect(image, x - 1, y, 4, 1, "T" if i < 5 else "t")
        dot(image, x + 2, y, "6")


def oar(image, x0, y0, x1, y1, blade="tt6"):
    """An oar from its grip at x0, y0 to its blade at x1, y1."""
    line(image, x0, y0, x1, y1, "t")
    line(image, x0, y0 + 1, x1, y1 + 1, "B")
    step = 1 if x1 > x0 else -1
    for i in range(8):
        dot(image, x1 + step * i, y1 + round((y1 - y0) / max(abs(x1 - x0), 1) * i) - 1, blade[0])
        dot(image, x1 + step * i, y1 + round((y1 - y0) / max(abs(x1 - x0), 1) * i), blade[1])
        dot(image, x1 + step * i, y1 + round((y1 - y0) / max(abs(x1 - x0), 1) * i) + 1, blade[2])


def bote_remos():
    """The lighthouse keeper's rowboat: rainwater up to the benches, bailed, and with its two oars."""
    frames = []
    for stage in range(3):
        image = canvas(64, 40)
        drop = 5 if stage == 0 else 0
        hull = skiff_hull(drop)
        deck(image, hull, planks=PALE if False else "pbB6t", wall="8C", high=3, salt=31)
        gunwale(image, hull, cap="tBb")
        if stage == 0:
            flooded(image, hull, hull.middle - 2, salt=33)
        for x in (15, 30, 43):
            bench(image, hull, x, key="B5Tb")
        if stage == 1:
            stamp(image, ("aaaa", "sddD", "sadD", ".dD."), 23, 17)
        side(image, hull, WHITE, "pro", boot_rows=4, strakes=2, stripe="87", stripe_at=2, worn=0.1, salt=35)
        gunwale(image, hull, cap="tBb", far=False)
        stem_post(image, hull, up=2)
        for x in (24, 38):
            rect(image, x, hull.near(x) - 2, 2, 2, "a")
        if stage == 2:
            oar(image, 42, 9, 12, 21)
            oar(image, 52, 12, 20, 26)
        finish(image)
        rope(image, sagging(60, 11 + drop, 63, 35, -3, 4))
        frames += [image, bob(image)]
    return sheet(frames)


def bote_familia():
    """The family's fishing boat, built from wreck planks of every colour, with its little motor: riding on
    one slack line, then lashed for the hurricane with a tarp over it and lines fore and aft."""
    frames = []
    for stage in range(3):
        image = canvas(88, 56)
        hull = Hull(stern=11, bow=78, water=48, middle=27, half=8, rise=8, rake=13, under=5)
        deck(image, hull, planks="pbB6t", wall="B6", high=4, salt=41)
        gunwale(image, hull, cap="tBb")
        for x in (22, 40, 56):
            bench(image, hull, x, 6)
        if stage < 2:
            net_heap(image, 62, 27, 12, 8, salt=44)
            prop(image, FISH_CRATE, 29, 24)
            prop(image, RING, 47, 25)
        outboard(image, 4, 13, 52, cowl="Ddas", band="r")
        if stage == 2:
            tarp(image, hull, 18, 72, 5)
        # each plank came off another wreck, and brought its paint
        planks = ("23B6b", "7899z", "pbB6t", "3rR2T", "pb364", "qeeYx")
        side(image, hull, "pbB6t", "pbb", boot_rows=5, strakes=0, salt=45)
        for x in hull.columns():
            top = hull.near(x)
            for y in range(top + 2, hull.water - 5):
                if y > hull.foot(x):
                    continue
                board = (y - top - 2) // 4
                at = (y - top - 2) % 4
                piece = int((x + board * 13) // 21)
                seam, shade, body, light, _edge = planks[int(noise(piece, board, 46) * len(planks))]
                key = light if at == 0 else (seam if at == 3 else body)
                if (x + board * 13) % 21 == 0:
                    key = "p"
                if (x + board * 13) % 21 in (2, 18) and at == 1:
                    key = "n"
                if noise(x // 3, y, 47) < 0.14 and at != 3:
                    key = "B"
                if hull.share(x) > 0.82:
                    key = DOWN.get(key, key)
                dot(image, x, y, key)
        gunwale(image, hull, cap="tBb", far=False)
        stem_post(image, hull)
        for x in ((26, 52) if stage < 2 else (18, 36, 54)):
            line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "t")
            stamp(image, TIRE, x, hull.near(x) + 4)
        finish(image)
        if stage < 2:
            rope(image, sagging(79, 18, 86, 50, -5, 6))
        else:
            rope(image, [(79, 18), (87, 34)])
            rope(image, [(12, 30), (1, 44)])
        frames += [image, bob(image)]
    return sheet(frames)


def tarp(image, hull, left, right, tall):
    """A blue tarp lashed over an open boat: a low tent with its ridge, its folds and the rope that ties it."""
    for x in range(left, right):
        t = (x - left) / (right - left)
        up = round(tall * clamp(math.sin(math.pi * clamp(t))) ** 0.4)
        top, low = hull.far(x) - up, hull.near(x) + 4 + (1 if x % 13 in (5, 6, 7) else 0)
        ridge = top + round((low - top) * 0.34)
        fold = (x + 60) % 13
        for y in range(top, low):
            key = "l" if y < ridge else "U"
            if y == ridge:
                key = "C" if t < 0.6 else "l"
            elif y > ridge:
                bent = fold - (y - ridge) // 4
                if bent in (0, 1):
                    key = "i"
                elif bent == 2 and t < 0.8:
                    key = "l"
            elif fold == 6:
                key = "U"
            if t > 0.84 and key != "i":
                key = {"C": "l", "l": "U", "U": "i"}[key]
            if y == low - 1:
                key = "i"
            dot(image, x, y, key)
        if fold == 9:
            for y in range(top, hull.near(x) + 7):
                dot(image, x, y, "T" if y < low else "t")


# --- the coast guard ----------------------------------------------------------------------------------

LAUNCH_GREY = "Ddasw"
CUTTER_GREY = "DdasC"
DECK_GREY = "nDdas"


def foam(image, hull, phase, bow_tall=9, stern_tall=6, skirt=2):
    """The water a moving hull throws: a bow wave falling away along its side, the wash at its stern, both
    standing on the water line; `phase` moves the lumps a little."""
    water = hull.water
    stem = hull.bow - round(hull.rake * 0.7)
    for x in range(max(hull.stern - 7, 0), min(stem + 10, image.width - 1)):
        if x > stem - 24:
            t = (x - (stem - 24)) / 34
            tall = bow_tall * math.sin(math.pi * clamp(t * 0.86 + 0.02)) ** 1.1
        elif x < hull.stern + 14:
            t = (x - (hull.stern - 7)) / 21
            tall = stern_tall * math.sin(math.pi * clamp(t * 0.9 + 0.08)) ** 0.9
        else:
            tall = skirt
        lump = 1.4 * math.sin((x + phase * 5) * 0.85) + (1 if (x + phase * 3) % 7 < 3 else 0)
        top = water - round(tall + (lump if tall > skirt else lump * 0.5))
        for y in range(top, water + 2):
            up = (y - top) / max(water - top, 1)
            key = "w" if up < 0.45 else ("C" if up < 0.8 else "z")
            if noise(x // 2, y // 2, 61 + phase) < 0.16 and y > top:
                key = "z"
            dot(image, x, y, key)
        if tall > 4 and (x + phase * 2) % 6 == 0:
            dot(image, x, top - 3, "w")


def rail(image, points, tall=7, key="s", every=6):
    """A guard rail of thin posts: along `points`, each a deck column and row, `tall` above them."""
    for i, (x, y) in enumerate(points):
        dot(image, x, y - tall, key)
        dot(image, x, y - tall // 2, "d")
        if i % every == 0:
            for up in range(tall):
                dot(image, x, y - up, "a")


def glass_row(image, x, y, width, height, count, frame="d", glass="i", shine="U", gap=2):
    """A wheelhouse's windows: `count` panes between x and x + width in one dark frame."""
    rect(image, x - 1, y - 1, width + 2, height + 2, frame)
    each = (width - gap * (count - 1)) / count
    for i in range(count):
        px = round(x + i * (each + gap))
        wide = round(x + i * (each + gap) + each) - px
        rect(image, px, y, wide, height, glass)
        for j in range(min(height, 4)):
            if px + 3 - j >= px and px + 3 - j < px + wide:
                dot(image, px + 3 - j, y + j, shine)
        if i < 2 and wide > 4:
            dot(image, px, y, "z")


def ship_door(image, x, y, width, height, leaf="d", dark="D", light="a"):
    """A steel door with its rounded frame, a round light and a wheel."""
    rect(image, x - 1, y - 1, width + 2, height + 1, light)
    rect(image, x, y, width, height, leaf)
    rect(image, x + width - 1, y, 1, height, dark)
    stamp(image, (".ii.", "iUii", "iiii", ".ii."), x + width // 2 - 2, y + 4)
    dot(image, x + 2, y + height // 2 + 2, "C")
    dot(image, x + 2, y + height // 2 + 3, "s")


SEARCHLIGHT = ("..CCCCCs.", ".CwwwCCsk", "CwwwwCsky", "CwwCCCsyw", "CwCCCCsyw", "CCCCCCsyw", "sCCCCssky", ".ssssssak", "..sDDDa..", ".DD..DD..", "..DDDD...", "...DD....", "...DD....", "..DDDD...")


def patrol_boat_frame(moving, phase):
    """The coast guard's launch: a steel hull with its plain blue stripe, a wheelhouse the crew stands up
    in, a loudhailer, and the searchlight on a post amidships, where the boat's position is."""
    image = canvas(112, 76)
    hull = Hull(stern=7, bow=106, water=68, middle=44, half=8, rise=8, rake=20, stern_rake=2, close=0.45, under=6)
    if moving and phase:
        hull = Hull(stern=7, bow=106, water=68, middle=44, half=8, rise=9, rake=20, stern_rake=2, close=0.45, under=6)
    deck(image, hull, planks=DECK_GREY, wall="dsa"[:2], high=3, board=4, salt=71)
    gunwale(image, hull, cap="was")
    far = [(x, hull.far(x)) for x in range(66, 104)]
    rail(image, far, 7)
    # the wheelhouse
    top = cabin(image, 15, 48, 37, 30, WHITE, "ddasw", deep=7)
    for row in range(top + 14, 47, 8):
        rect(image, 16, row, 35, 1, "s")
    ship_door(image, 18, top + 6, 13, 24, leaf="8", dark="7", light="s")
    glass_row(image, 35, top + 6, 14, 9, 2)
    rect(image, 15, top + 19, 37, 3, "J")
    rect(image, 18, top + 6, 13, 24, "8")
    ship_door(image, 18, top + 6, 13, 24, leaf="8", dark="7", light="s")
    # what the roof carries: the radar bar on its mast, the loudhailer, a lamp of its own
    rect(image, 24, 3, 2, 9, "a")
    rect(image, 25, 3, 1, 9, "d")
    rect(image, 17 + (2 if phase else 0), 1, 16 - (4 if phase else 0), 2, "s")
    rect(image, 17 + (2 if phase else 0), 2, 16 - (4 if phase else 0), 1, "a")
    stamp(image, ("...ww", "awwCs", "aCCss", "...ss"), 43, 7)
    stamp(image, (".rR.", "rRRr", "rrrp"), 34, 8)
    # the deck: the searchlight's post, a locker, the anchor winch
    prop(image, SEARCHLIGHT, 55, 35)
    stamp(image, ("ssssssssss", "saaaaaaaad", "sddddddddD", "saaaaaaaad", "sddddddddD"), 66, 42)
    prop(image, COIL, 81, 38)
    side(image, hull, LAUNCH_GREY, "nDd", boot_rows=5, strakes=0, stripe="aJJJ", stripe_at=3, dirt=0.12, salt=73)
    for x in range(20, 84, 16):
        dot(image, x, hull.near(x) + 9, "D")
        dot(image, x + 1, hull.near(x) + 9, "D")
    gunwale(image, hull, cap="was", far=False)
    for x in (16, 37, 58):
        line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "D")
        stamp(image, TIRE, x, hull.near(x) + 4)
    if moving:
        foam(image, hull, phase)
    finish(image)
    dot(image, *LAUNCH_LAMP, "y")
    return image


# The searchlight's lens in a launch frame: GuardacostasArt.hull_lamp_px.
LAUNCH_LAMP = (62, 39)


def patrol_boat():
    idle = patrol_boat_frame(False, 0)
    two = patrol_boat_frame(False, 0)
    return sheet([patrol_boat_frame(True, 0), patrol_boat_frame(True, 1), idle, two])


def dinghy():
    """The squad's dinghy: grey paint over old wood. Two strokes of the oars, then drawn up on the sand
    with the oars laid in."""
    frames = []
    for stage in range(3):
        image = canvas(56, 40)
        hull = Hull(stern=4, bow=51, water=34, middle=18, half=6, rise=5, rake=9, stern_rake=2, close=0.45, under=4 if stage < 2 else 0)
        deck(image, hull, planks="pbB6t", wall="da", high=3, salt=81)
        gunwale(image, hull, cap="Csa")
        for x in (12, 25, 37):
            bench(image, hull, x)
        side(image, hull, "Ddasw", "nDd" if stage < 2 else "Dda", boot_rows=4, strakes=2, stripe="JJ", stripe_at=2, worn=0.08, salt=83)
        gunwale(image, hull, cap="Csa", far=False)
        stem_post(image, hull, up=2, key="aDn")
        rect(image, 22, hull.near(22) - 2, 2, 3, "D")
        if stage == 0:
            sweep(image, 23, hull.near(23) - 1, 9, 33)
        elif stage == 1:
            sweep(image, 23, hull.near(23) - 1, 39, 33)
        else:
            for x0, y0 in ((8, 12), (12, 16)):
                line(image, x0 + 7, y0 + 1, x0 + 33, y0 - 2, "t")
                line(image, x0 + 7, y0 + 2, x0 + 33, y0 - 1, "b")
                stamp(image, (".ttttt..", "tTttttt6", ".666666."), x0, y0)
        finish(image)
        frames.append(image)
    return sheet(frames)


RIDER = (
    "....OOOOO.......", "..OOOOOOOOO.....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....",
    ".vvvvvvqqqqqq...", ".qqqqqqqqqqqqqq.", ".qqqqqqqqTTq....", "...qqqqqTTT.....", "....qqnnnnnnn...", "....2qTTnUTnU...", ".....TT2TT2T....",
    ".....kvO22k.....",
)
# The two boys from the shoulders down: the one at the bars, and the one holding on behind him.
DRIVER = ("...qvvOvv.......", "...qvvvOvvv.....", "..kqvvvvvvvvTT..", "..kqvvvqqvvvvTT.", "..kVvvvv.kkkk...", "..kVVVvvvVVV....", "...kVVVVVVVVVq..", "....qqqkkkVVVq..", "..........VVVn..", "..........nnnn..")
PASSENGER = ("...qvvOvv.......", "...qvvvOvvv.....", "..kqvvvvvvvvv...", "..kqvvvqqvvvTT..", "..kVvvvv.kkkT...", "..kVVVvvvVVV....", "...kVVVVVVVVq...", "....qqqkkVVVq...", ".........VVVn...", ".........nnnn...")


def jet_ski_frame(moving, phase):
    """Two boys doing their service on a water scooter, dark glasses and all."""
    image = canvas(52, 48)
    water = 42
    tilt = 2 if moving else 0

    def rows(y):
        return y
    # the hull: a wedge with a long nose, a red flash along it
    for x in range(3, 49):
        t = (x - 3) / 45
        nose = clamp((t - 0.72) / 0.28)
        top = round(33 - 2 * clamp(1 - t / 0.3) + 0 * t + 2.2 * nose ** 2 - tilt * nose)
        low = water + 3 - round((water + 3 - top - 1) * nose ** 1.7)
        for y in range(top, max(low, top + 1) + 1):
            v = (y - top) / max(water - top, 1)
            key = "w" if v < 0.24 else ("C" if v < 0.55 else "s")
            if 0.24 <= v < 0.5 and 0.06 < t < 0.86:
                key = "r" if t > 0.12 else "p"
                if v < 0.36 and t < 0.6:
                    key = "R"
            if v >= 0.72:
                key = "d" if y < water else "D"
            if t > 0.88 and key in ("w", "C"):
                key = "s"
            dot(image, x, y, key)
    # the seat, the cowl in front of it and the bars
    rect(image, 6, 28, 25, 6, "n")
    rect(image, 6, 28, 24, 1, "D")
    rect(image, 7, 27, 8, 1, "D")
    stamp(image, ("......ww....", "....wwwCs...", "..wwwwCCss..", ".wwwCCCCsss.", "wwCCrRRCsss.", "CCCCrrRRssss", "CCCCCCCCssss"), 32, 26 - tilt)
    stamp(image, (".kk..", "..kd.", "...dd", "...Dd"), 33, 22 - tilt)
    bump = 1 if phase else 0
    for x, torso in ((4, PASSENGER), (18, DRIVER)):
        stamp(image, RIDER, x, 6 + bump)
        stamp(image, torso, x, 20 + bump)
    if moving:
        # the jet that throws her: a plume off the stern, and the water her nose shoves aside, each with a
        # blue edge, or it would be lost on so white a hull
        plume = (11, 15, 17, 16, 13, 10, 8, 7, 6, 5, 4, 4, 3, 2)
        wave = (2, 3, 4, 5, 7, 8, 8, 7, 8, 7, 5, 4, 2)
        for left, heights in ((1, plume), (37, wave)):
            for x, tall in enumerate(heights):
                tall += (x + phase * 2) % 4 < 2
                for y in range(water - tall, water + 2):
                    row = y - water + tall
                    dot(image, left + x, y, "M" if row == 0 else ("w" if row < tall * 0.55 else "z"))
    return finish(image)


def jet_ski():
    return sheet([jet_ski_frame(False, 0), bob(jet_ski_frame(False, 0)), jet_ski_frame(True, 0), jet_ski_frame(True, 1)])


# --- the smugglers --------------------------------------------------------------------------------------

# An outboard tilted up out of the water: its cowling, its leg, its propeller in the air.
TILTED = (
    ".......LLLLL..", ".....LLLLBBBB.", "....LLLBBBBBBD", "....LLBBBBBBBD", "....RRRRRRRRRD", "....kkkkkkkkk.", ".....adDDDDk..", "....adDDDk....",
    "...adDDk......", "..adDDk.......", ".adDDk........", "kDDkDD........", ".kD..D........", "..s.s.........", "..s...........",
)


def lancha_lancheros():
    """The smugglers' go-fast, run up on the sand: a long dark blade of a hull, two motors tilted up out
    of the surf, a console with its screen, the fuel drums and something under a tarp that will not lie
    still in the wind."""
    frames = []
    for phase in range(2):
        image = canvas(96, 48)
        hull = Hull(stern=17, bow=93, water=45, middle=25, half=7, rise=7, rake=30, stern_rake=3, close=0.35, power=1.9, under=1)
        deck(image, hull, planks="Ddasw", wall="nd", high=3, board=4, salt=91)
        gunwale(image, hull, cap="sdD")
        for x, y in ((24, 13), (34, 13), (29, 18)):
            prop(image, DRUM, x, y)
        # the console: a raked screen, the wheel, the seat behind it
        rect(image, 52, 16, 9, 12, "d")
        rect(image, 52, 16, 9, 1, "s")
        rect(image, 52, 17, 2, 11, "a")
        rect(image, 59, 17, 2, 11, "D")
        rect(image, 55, 19, 3, 3, "c")
        for i in range(8):
            rect(image, 54 + i // 2, 15 - i, 8, 1, "9" if i < 7 else "s")
            dot(image, 55 + i // 2 + (i % 3), 15 - i, "x")
            dot(image, 53 + i // 2, 15 - i, "s")
            dot(image, 62 + i // 2, 15 - i, "a")
        line(image, 50, 14, 52, 18, "D")
        rect(image, 43, 15, 3, 13, "r")
        rect(image, 43, 15, 1, 13, "R")
        rect(image, 45, 21, 6, 2, "R")
        rect(image, 45, 23, 6, 5, "p")
        # the load, under its tarp
        for x in range(66, 82):
            tall = round(9 * math.sin(math.pi * clamp((x - 65) / 18)) ** 0.5) + (1 if phase and x < 71 else 0)
            for y in range(26 - tall, 26):
                key = "O" if y < 29 - tall and x < 77 else "h"
                if (x + (y - 16) // 2) % 6 == 0:
                    key = "V"
                dot(image, x, y, key)
        for x in (71, 77):
            line(image, x, 17 + (1 if x > 72 else 0), x, 25, "t")
        side(image, hull, "nni78", "nin", boot_rows=1, strakes=0, stripe="nQXQn", stripe_at=4, salt=93)
        gunwale(image, hull, cap="sdD", far=False)
        # the motors, one behind the other
        for x, y, table in ((11, 3, "sadp"), (3, 14, "Csar")):
            keys = dict(zip("LBDR", table))
            prop(image, tuple("".join(keys.get(k, k) for k in row) for row in TILTED), x, y)
        if phase:
            stamp(image, ("O", "h"), 65, 24)
        finish(image)
        frames.append(image)
    return sheet(frames)


# --- the cutters --------------------------------------------------------------------------------------------

# The searchlight's lens in a cutter frame: GuardacostasArt.cutter_lamp_px.
CUTTER_LAMP = (112, 13)


def cutter_frame(hull_ramp, boot, stripe, band, lit, siren, moving):
    """The coast guard's cutter: two storeys of white house on a steel hull, the bridge's long window, the
    searchlight on its roof, a mast with the radar, a funnel and an orange boat on its davit aft."""
    image = canvas(160, 96)
    hull = Hull(stern=6, bow=153, water=86, middle=59, half=8, rise=10, rake=24, stern_rake=2, close=0.55, under=6)
    deck(image, hull, planks=DECK_GREY, wall="sC", high=3, board=4, salt=101)
    gunwale(image, hull, cap="wCs")
    rail(image, [(x, hull.far(x)) for x in range(110, 150)], 8, "w", 7)
    rail(image, [(x, hull.far(x)) for x in range(8, 34)], 8, "w", 6)
    # the first storey: doors a person walks through
    top = cabin(image, 35, 62, 78, 27, WHITE, "asCww", deep=8, over_by=2)
    ship_door(image, 41, top + 5, 13, 22, leaf="s", dark="a", light="C")
    ship_door(image, 95, top + 5, 13, 22, leaf="s", dark="a", light="C")
    for x in range(60, 92, 9):
        stamp(image, (".dddd.", "diUiid", "dUiiid", "diiiid", "diiiid", ".dddd."), x, top + 8)
    rect(image, 58, top + 19, 34, 1, "s")
    prop(image, RING, 84, top + 19)
    # the funnel
    for x in range(46, 58):
        t = (x - 46) / 12
        for y in range(top - 17, top - 3):
            key = "w" if t < 0.3 else ("C" if t < 0.7 else "s")
            if y < top - 13:
                key = "D" if t < 0.6 else "n"
            elif y in (top - 11, top - 10, top - 9):
                key = band if t < 0.7 else DOWN.get(band, band)
            dot(image, x, y, key)
    rect(image, 46, top - 18, 12, 1, "d")
    # the bridge, its windows all along, a wing over the side
    high = cabin(image, 68, top - 3, 42, 18, WHITE, "asCww", deep=6, over_by=3)
    glass_row(image, 71, high + 5, 36, 7, 5, frame="d", gap=2)
    rect(image, 68, high + 14, 42, 1, "s")
    # the mast: a radar bar, the siren, aerials
    foot = high - 6
    rect(image, 82, 1, 3, foot, "s")
    rect(image, 84, 1, 1, foot, "a")
    rect(image, 74, 5, 19, 1, "s")
    rect(image, 74, 6, 19, 1, "a")
    rect(image, 78, 0, 11, 2, "d")
    stamp(image, (".yy.", "yRRy", "yrRy") if siren else (".pp.", "prrp", "pbrp"), 90, 2)
    # the searchlight on the bridge's roof, over its front edge
    lens = "y" if lit else "D"
    x, y = CUTTER_LAMP
    stamp(image, ("..ddddd.", ".dsssaaL", "dssssaaL", "dssaaaaL", "daaaaddL", ".ddddDDL", "...DD...", "..dDDD.."), x - 7, y - 3)
    for i in range(5):
        dot(image, x, y - 2 + i, lens)
    if lit:
        dot(image, x, y, "w")
        dot(image, x, y + 1, "y")
    # aft: the orange boat hanging from its davit
    for i in range(10):
        dot(image, 9, 62 - i * 2, "s")
        dot(image, 9, 61 - i * 2, "s")
        dot(image, 10, 62 - i * 2, "a")
        dot(image, 10, 61 - i * 2, "a")
    rect(image, 9, 41, 16, 2, "s")
    rect(image, 9, 42, 16, 1, "a")
    stamp(image, ("tttttttttttttttt....", "oootoooooooooooott..", "oooooooooooooooooooo", "BooooooooooooooooBB.", ".BBoooooooooooBBB...", "..bbbbbbbbbbbbb....."), 13, 50)
    rect(image, 16, 43, 1, 7, "d")
    rect(image, 28, 43, 1, 7, "d")
    rect(image, 24, 41, 6, 2, "a")
    # forward: the winch and the hatch
    stamp(image, ("ssssssssssss", "saaaaaaaaaad", "sddddddddddD", "saaaaaaaaaad"), 118, 55)
    stamp(image, (".dddd.", "dDaaDd", "dDssDd", ".dddd."), 135, 48)
    side(image, hull, hull_ramp, boot, boot_rows=6, strakes=0, stripe=stripe, stripe_at=3, dirt=0.1, salt=103)
    for x in range(20, 130, 13):
        y = hull.near(x) + 9
        stamp(image, ("DDD", "DnD", "DDD"), x, y)
    if band == "o" and hull_ramp == WHITE:
        # the slanted band of the other shore's cutter: no mark, no letters
        for x in range(108, 134):
            for y in range(hull.near(x) + 2, min(hull.foot(x), hull.water - 6)):
                slant = x + (y - 60) // 2
                if 116 <= slant < 126:
                    dot(image, x, y, "o" if slant < 124 else "3")
    gunwale(image, hull, cap="wCs", far=False)
    if moving:
        foam(image, hull, 1 if siren else 0, bow_tall=12, stern_tall=8, skirt=2)
    return finish(image)


def cutter_sheet(*looks):
    return sheet([cutter_frame(*looks, False, False, False), cutter_frame(*looks, True, False, False), cutter_frame(*looks, True, False, True), cutter_frame(*looks, True, True, True)])


def cutter():
    return cutter_sheet(CUTTER_GREY, "nDd", "aJJJ", "J")


def cutter_us():
    return cutter_sheet(WHITE, "nni", None, "o")


# --- things that never sail again: outlined in the structures' dark blue -----------------------------------

def mud_bank(image, left, right, foot, tall, ramp="VhO", salt=121):
    """A low bank of mud and roots a dead boat has settled in, highest in its middle."""
    for x in range(left, right):
        t = (x - left) / (right - left)
        up = round(tall * math.sin(math.pi * clamp(t)) ** 0.45 + 1.2 * noise(x // 3, salt) - 0.6)
        for y in range(foot - max(up, 1), foot):
            row = y - (foot - max(up, 1))
            key = ramp[2] if row == 0 and noise(x // 2, salt + 1) < 0.6 else (ramp[1] if row < 3 or noise(x // 4, y, salt + 2) < 0.2 else ramp[0])
            dot(image, x, y, key)


def shoots(image, spots):
    """The mangrove's breathing roots and a seedling or two, grown up round the hull."""
    for x, foot, tall in spots:
        for i in range(tall):
            dot(image, x, foot - i, "b" if i < tall - 1 else "B")
        if tall > 6:
            stamp(image, (".Gg.", "GgGe", ".ve."), x - 2, foot - tall - 1)


def weeds(image, hull, left, right, salt):
    """Green slime where the water stands against the hull."""
    for x in range(left, right):
        low = min(hull.water, hull.foot(x))
        for i in range(int(2 + 4 * noise(x // 3, salt))):
            if key_at(image, x, low - i) != ".":
                dot(image, x, low - i, "v" if i else "V")


MENU = ("tttttttttttttt", "tnnnnnnnnnnnnb", "tr.r......r.rb", "trr........rrb", "t.rr..rr..rr.b", "t..rrrRRrrr..b", "t....rRRr....b", "t..r.rRRr.r..b", "t....rRRr....b", "t..r.rRRr.r..b",
        "t.....rr.....b", "t....rRRr....b", "t...rr..rr...b", "tnnnnnnnnnnnnb", "tnCC.CCC.CCnnb", "tnnnnnnnnnnnnb", "bbbbbbbbbbbbbb", ".b..........b.", ".b..........b.", "bb..........bb")


def lancha_turistica():
    """The tour boat, sunk to its rail by the stern among the mangroves, in two parts: the hull with its
    benches, for whatever lies and whoever stands on its deck, and over them the striped awning hanging by
    one corner and the menu board with its lobster still up at the bow."""
    image, upper = canvas(112, 80), canvas(112, 80)
    hull = Hull(stern=6, bow=103, water=70, middle=50, half=9, rise=9, rake=17, stern_rake=2, close=0.5, under=3, tilt=9)
    deck(image, hull, planks="pbB65", wall="sC", high=4, salt=131)
    gunwale(image, hull, cap="wCs")
    # the awning's far posts and the benches
    for x in (18, 40, 62):
        rect(image, x, hull.far(x) - 26, 2, 27, "a")
    for x in (22, 34, 46, 58):
        y = round(hull.centre(x))
        prop(image, ("oooooo", "tooooB", "oooooB", "BBBBBB", "ttttt6", "b...b.", "b...b."), x, y - 6)
    for x in range(74, 80):
        rect(image, x, round(hull.centre(x)) - 2, 1, 6, "K" if x % 3 else "M")
    for x in range(8, 50):
        for y in range(round(hull.centre(x)) + 1, hull.near(x)):
            if y > 57:
                dot(image, x, y, "8" if noise(x // 4, y, 133) < 0.75 else "9")
    side(image, hull, WHITE, "qev", boot_rows=3, strakes=0, stripe="QLK", stripe_at=3, worn=0.06, wood="sa", dirt=0.45, salt=135)
    weeds(image, hull, 8, 92, 137)
    gunwale(image, hull, cap="wCs", far=False)
    prop(image, RING, 28, hull.near(30) + 3)
    mud_bank(image, 2, 100, 78, 8)
    shoots(image, ((5, 77, 9), (12, 77, 4), (24, 77, 5), (57, 77, 4), (71, 77, 5), (88, 77, 12), (95, 77, 5)))
    stamp(upper, tuple(row.replace(".", "n") if 1 < i < 16 else row for i, row in enumerate(MENU)), 78, 21)
    for x in (20, 44, 66):
        y = hull.near(x)
        rect(upper, x, y - 33, 2, 34, "s")
        rect(upper, x + 1, y - 33, 1, 34, "a")
    # the awning, a stripe a bench, sagging where the last post went
    for x in range(10, 74):
        t = (x - 10) / 64
        drop = round(12 * clamp((0.24 - t) / 0.24) ** 1.6 + 2 * math.sin(t * 9) ** 2)
        top = hull.far(x) - 32 + drop
        low = top + 9
        stripe = (x // 6) % 2
        for y in range(top, low):
            key = ("l", "C")[stripe] if y < top + 2 else (("U", "w")[stripe] if y < low - 2 else ("i", "s")[stripe])
            if x > 68 and key in ("w", "C", "l"):
                key = {"w": "s", "C": "s", "l": "U"}[key]
            dot(upper, x, y, key)
        for y in range(low, low + 3 + (1 if x % 6 in (2, 3) else 0)):
            dot(upper, x, y, ("U", "C")[stripe])
    return sheet([finish(image, "n"), finish(upper, "n")])


def lancha_de_pasaje():
    """The old bay launch that crossed for a peso, its stern run up on the mud and its nose down in the
    brown water, in two parts: the hull and its deck, and over it the long white cabin with its windows open
    on the benches and the life vests still on their hooks."""
    image, upper = canvas(112, 80), canvas(112, 80)
    hull = Hull(stern=4, bow=106, water=71, middle=50, half=8, rise=5, rake=12, stern_rake=2, close=0.62, under=4, tilt=-6)
    deck(image, hull, planks="nbB65", wall="8C", high=3, salt=141)
    gunwale(image, hull, cap="wCs")
    rail(image, [(x, hull.far(x)) for x in range(86, 104)], 9, "s", 6)
    # the cabin leans with the hull: drawn a column at a time
    for x in range(12, 84):
        foot = round(hull.centre(x)) + 4
        top = foot - 33
        at = (x - 14) % 13
        for y in range(top, foot):
            row = y - top
            key = "C" if x > 14 else "w"
            if x > 80:
                key = "s"
            if row < 3:
                key = "s"
            elif 23 <= row < 26:
                key = "l" if row == 23 else "K"
            elif 5 <= row < 18 and 14 <= x < 79 and at < 10:
                key = "n"
                if at in (0, 9) or row in (5, 17):
                    key = "8" if at == 0 or row == 5 else "a"
                elif row > 12 and at < 9:
                    key = "B" if row == 13 else "b"
                elif row < 9 and at in (3, 4, 5) and ((x - 14) // 13) in (0, 2, 3):
                    key = "o"
                elif row < 11 and at in (3, 5) and ((x - 14) // 13) in (0, 2, 3):
                    key = "o"
            elif row >= 29:
                key = "s" if noise(x // 3, 142) < 0.5 else key
            dot(upper, x, y, key)
        # the roof, with its rail of rust
        for y in range(top - 8, top + 1):
            row = y - top + 8
            key = "l" if row == 0 else ("L" if row < 5 else ("K" if row < 7 else "J"))
            if noise(x // 5, row // 2, 143) < 0.16 and row < 7:
                key = "3" if noise(x // 2, row, 144) < 0.7 else "b"
            if x > 80 and key in ("l", "L"):
                key = "K"
            dot(upper, x, y, key)
    for x in (9, 10, 11, 84, 85, 86):
        foot = round(hull.centre(x)) + 4
        for row, key in enumerate("LKKJ"):
            dot(upper, x, foot - 37 + row, key)
    prop(upper, RING, 68, round(hull.centre(70)) - 4 - 4)
    # what the roof carries: a stack of floats, the horn, the lamp
    y = round(hull.centre(30)) - 37
    prop(upper, ("oooooooooooo", "tBtBtBtBtBtB", "oooooooooooo", "tBtBtBtBtBtB"), 24, y - 4)
    y = round(hull.centre(74)) - 37
    prop(upper, (".ss.", "syys", "saas", ".dd."), 73, y - 4)
    side(image, hull, WHITE, "nJK", boot_rows=5, strakes=2, stripe="rR", stripe_at=3, worn=0.1, wood="3b", dirt=0.5, salt=145)
    weeds(image, hull, 40, 98, 147)
    gunwale(image, hull, cap="wCs", far=False)
    for x in (22, 46, 68):
        line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "t")
        stamp(image, TIRE, x, hull.near(x) + 5)
    mud_bank(image, 1, 62, 78, 13, "bB6", salt=148)
    mud_bank(image, 48, 110, 78, 5, "VhO", salt=149)
    shoots(image, ((6, 77, 5), (17, 74, 4), (98, 77, 6), (106, 77, 4)))
    return sheet([finish(image, "n"), finish(upper, "n")])


def timber(image, points, wide, tip, key):
    """A bent timber through `points`, foot first, `wide` at its foot and `tip` at its head: lit on its left."""
    light, body, dark = key
    steps = 160
    for i in range(steps + 1):
        t = i / steps
        (x0, y0), (x1, y1), (x2, y2) = points
        x = (1 - t) ** 2 * x0 + 2 * t * (1 - t) * x1 + t * t * x2
        y = (1 - t) ** 2 * y0 + 2 * t * (1 - t) * y1 + t * t * y2
        across = max(round(wide + (tip - wide) * t), 1)
        for dx in range(across):
            dot(image, round(x) + dx, round(y), light if dx == 0 and across > 1 else (dark if dx == across - 1 else body))


def campo_de_restos():
    """What the hurricanes left in the windward sand, in two parts: a boat's keel with her far ribs and her
    stem bent up at the sky, a buoy and a net; and before them the near ribs with some planks still on. It
    brings no sand of its own: it lies half in the wash and half in the bushes as often as on the beach."""
    image, upper = canvas(96, 60), canvas(96, 60)
    # the far ribs, bowed out and closing at the top
    for x, tall in ((17, 21), (29, 27), (41, 30), (53, 27), (64, 20)):
        timber(image, [(x, 40), (x + 7, 40 - tall * 0.55), (x + 2, 40 - tall)], 4, 2, "Bbp")
    # the stem, still whole, and the keel it grows from
    timber(image, [(66, 47), (86, 42), (84, 8)], 7, 3, "6Bb")
    for x, y in ((73, 44), (79, 36), (83, 24)):
        dot(image, x, y, "n")
    rect(image, 10, 43, 62, 2, "B")
    rect(image, 10, 45, 62, 3, "b")
    # what else came in
    net_heap(image, 64, 55, 16, 9, salt=155)
    prop(image, ("...DD...", "..oooo..", ".ooooooB", "ooooooBB", "wwwwwwss", "wwwwwwss", "ooooooBB", ".oooooB.", "..oBBB.."), 79, 44)
    prop(image, ("ttttttttttt6", "6BBBBBBBBBBb"), 26, 53)
    prop(image, ("5555555556", "bBBBBBBBBb"), 43, 55)
    # the planks that are left on the far side of the near ribs
    for y, left, right, keys in ((44, 9, 70, "9878"), (39, 22, 46, "6BBb"), (34, 24, 36, "9878"), (39, 57, 71, "6BBb")):
        for x in range(left, right):
            bend = round(2.5 * ((x - 40) / 40) ** 2)
            ragged = (0, 1)[x in (left, right - 1)] + (0, 1)[x in (left, left + 1) and y != 44]
            for row in range(ragged, 5 - ragged):
                key = keys[min(row, 3)]
                if row < 4 and noise(x // 4, y, 151) < 0.25:
                    key = "B" if row else "6"
                dot(upper, x, y - bend + row, key)
    # the near ribs over them, one broken off short
    for x, tall in ((12, 22), (25, 31), (38, 13), (50, 33), (62, 25)):
        whole = tall > 15
        timber(upper, [(x, 50), (x - 8 if whole else x - 3, 52 - tall * 0.5), (x - 1 if whole else x - 3, 52 - tall)], 5, 2 if whole else 4, "t6b")
        dot(upper, x - (3 if whole else 1), 45, "n")
    return sheet([finish(image, "n"), finish(upper, "n")])


# --- the docks -----------------------------------------------------------------------------------------------

BOARDS = ("bB65T", "bB6tT", "DaFE4", "pbB6t", "DdFEE")


def pile(image, x, head, foot, wide=5):
    """A pile driven in the bottom, its top sawn flat, dark where the tide reaches."""
    for y in range(head, foot):
        wet = y > foot - 6
        for dx in range(wide):
            key = "6" if dx == 0 else ("b" if dx == wide - 1 else "B")
            if wet:
                key = {"6": "b", "B": "b", "b": "p"}[key]
            if y == foot - 6 and dx % 2:
                key = "v"
            dot(image, x + dx, y, key)
    rect(image, x, head, wide, 2, "t")
    dot(image, x + wide - 1, head + 1, "6")
    dot(image, x + 1, head + 1, "6")


def pier(image, left, right, top, deep, foot, salt, missing=(), first=6, step=25):
    """A dock on piles running west to east: boards laid across it from the far edge to the near one, wide
    enough to walk on, the odd one gone."""
    for x in range(first, right - 6, step):
        pile(image, x, top - 5, top + 8)
    # the beams the boards lie on
    for y, keys in ((top + 3, "bp"), (top + deep - 6, "bp")):
        rect(image, left, y, right - left, 2, keys[0])
        rect(image, left, y + 2, right - left, 1, keys[1])
    for board, x in enumerate(range(left, right, 6)):
        if board in missing:
            continue
        seam, shade, body, light, edge = BOARDS[int(noise(board, salt) * len(BOARDS))]
        a, b = int(noise(board, salt + 1) * 3) - 1, int(noise(board, salt + 2) * 3) - 1
        for y in range(top + a, top + deep + b):
            for dx in range(6):
                if x + dx >= right:
                    continue
                key = light if dx == 0 else (seam if dx == 5 else body)
                if key == body and noise(board, dx, y // 5, salt + 3) < 0.2:
                    key = shade
                if y == top + a:
                    key = edge if dx < 5 else seam
                dot(image, x + dx, y, key)
        for y in (top + 4, top + deep - 5):
            dot(image, x + 2, y, "n")
        for dx in range(5):
            dot(image, x + dx, top + deep + b, shade)
            dot(image, x + dx, top + deep + b + 1, seam)
    for x in range(first, right - 6, step):
        pile(image, x + 3, top + deep - 7, foot)


def muelle_pescadores():
    """The village dock: a run of odd boards on piles out over the bay, with the tires the boats lean on."""
    image = canvas(128, 54)
    pier(image, 3, 123, 9, 27, 52, 161, missing=(4, 12), first=5, step=29)
    for x in (22, 80):
        line(image, x + 2, 37, x + 2, 40, "t")
        prop(image, TIRE, x, 40)
    prop(image, COIL, 100, 16)
    prop(image, CRATE, 44, 13)
    return finish(image, "n")


def muelle_faro():
    """The lighthouse's little dock, out over the water to the east."""
    image = canvas(64, 48)
    pier(image, 2, 62, 9, 25, 46, 171, missing=(7,), first=29, step=25)
    line(image, 46, 36, 46, 38, "t")
    prop(image, TIRE, 44, 38)
    prop(image, COIL, 10, 15)
    return finish(image, "n")


def muelle_faro_sur():
    """The same dock where the water lies north or south of it: boards laid across, the end pile by pile."""
    image = canvas(40, 68)
    left, right, top, low = 7, 33, 6, 55
    for y in (5, 28):
        pile(image, 4, y, y + 11, 4)
        pile(image, 32, y, y + 11, 4)
    for board, y in enumerate(range(top, low, 6)):
        seam, shade, body, light, edge = BOARDS[int(noise(board, 173) * len(BOARDS))]
        a, b = int(noise(board, 174) * 3) - 1, int(noise(board, 175) * 3) - 1
        for x in range(left + a, right + b):
            for dy in range(6):
                key = light if dy == 0 else (seam if dy == 5 else body)
                if key == body and noise(board, dy, x // 6, 176) < 0.2:
                    key = shade
                if x == left + a and dy < 5:
                    key = edge
                dot(image, x, y + dy, key)
        for x in (left + 4, right - 5):
            dot(image, x, y + 2, "n")
    rect(image, left, low + 5, right - left, 2, "b")
    rect(image, left, low + 7, right - left, 1, "p")
    pile(image, 6, 52, 67)
    pile(image, 29, 52, 67)
    prop(image, COIL, 20, 12)
    return finish(image, "n")


# --- in the air -------------------------------------------------------------------------------------------------

def avioneta_frame(phase):
    """The patrol plane from the side and a little above: a white high-winged twin with one orange band."""
    image = canvas(96, 48)
    # the far wing and its motor
    polygon(image, [(47, 17), (63, 17), (70, 5), (58, 5)], "s")
    polygon(image, [(47, 17), (50, 17), (61, 5), (58, 5)], "C")
    rect(image, 58, 9, 13, 5, "a")
    rect(image, 58, 9, 13, 1, "C")
    # the tail: the fin, and the far half of the tailplane
    polygon(image, [(3, 5), (12, 5), (25, 20), (10, 22)], "C")
    polygon(image, [(3, 5), (7, 5), (17, 21), (10, 22)], "w")
    polygon(image, [(3, 5), (12, 5), (16, 10), (5, 10)], "o")
    rect(image, 4, 5, 9, 1, "t")
    # the body: round, lit along its back
    for x in range(8, 91):
        t = (x - 8) / 82
        up = 7.5 * clamp(t / 0.34) ** 0.7 if t < 0.5 else 7.5 * math.sqrt(clamp(1 - ((t - 0.5) / 0.5) ** 3))
        down = 7.0 * clamp(t / 0.42) ** 1.1 if t < 0.5 else 7.0 * math.sqrt(clamp(1 - ((t - 0.5) / 0.5) ** 2.6))
        top, low = 22 - round(up), 22 + round(down)
        for y in range(top, low + 1):
            v = (y - top) / max(low - top, 1)
            key = "w" if v < 0.42 else ("C" if v < 0.7 else "s")
            if 0.24 < t < 0.33:
                key = "t" if v < 0.18 else ("o" if v < 0.72 else "B")
            if v > 0.92 and t > 0.2:
                key = "a"
            dot(image, x, y, key)
    # its windows and the glass in front
    for x in (38, 45, 52, 59):
        rect(image, x, 20, 4, 4, "i")
        dot(image, x, 20, "U")
    polygon(image, [(68, 16), (78, 16), (85, 22), (69, 22)], "i")
    line(image, 69, 17, 73, 17, "U")
    line(image, 74, 16, 77, 21, "s")
    polygon(image, [(4, 24), (17, 23), (12, 30), (0, 31)], "C")
    polygon(image, [(4, 24), (17, 23), (16, 25), (3, 26)], "w")
    # the near wing, broad, and its motor
    polygon(image, [(42, 18), (62, 18), (52, 42), (36, 42)], "C")
    polygon(image, [(55, 18), (62, 18), (52, 42), (47, 42)], "w")
    polygon(image, [(42, 18), (46, 18), (40, 42), (36, 42)], "s")
    polygon(image, [(38, 36), (54, 36), (52, 42), (36, 42)], "o")
    polygon(image, [(50, 36), (54, 36), (52, 42), (48, 42)], "t")
    rect(image, 44, 28, 19, 7, "C")
    rect(image, 44, 28, 19, 2, "w")
    rect(image, 44, 33, 19, 2, "a")
    rect(image, 60, 28, 3, 7, "d")
    # the propellers: a blade, then a blur
    for x, y in ((64, 31), (72, 11)):
        tall = 8 if y == 31 else 6
        if phase:
            for i in range(-tall, tall + 1):
                dot(image, x, y + i, "s" if i % 3 else "C")
            rect(image, x + 1, y - 2, 1, 5, "C")
        else:
            rect(image, x, y - tall // 2, 1, tall + 1, "D")
            rect(image, x + 1, y - 1, 2, 3, "d")
    return finish(image, "n")


def avioneta():
    return sheet([avioneta_frame(0), avioneta_frame(1)])


def paquete_avioneta():
    """The box the plane drops, under its parachute."""
    image = canvas(40, 56)
    for x in range(2, 38):
        t = (x - 1.5) / 36
        up = 17 * math.sqrt(clamp(1 - (2 * t - 1) ** 2))
        gore = int(t * 6)
        hem = 20 + round(2.2 * abs(math.sin(math.pi * t * 6)))
        for y in range(20 - round(up), hem + 1):
            v = (y - 3) / 18
            white = gore % 2 == 0
            key = ("w" if t < 0.6 else "C") if white else ("o" if t < 0.75 else "3")
            if v < 0.3 and t < 0.5:
                key = "w" if white else "t"
            if v > 0.86 or t > 0.9:
                key = "s" if white else "B"
            if abs(t * 6 - round(t * 6)) < 0.1 and 0.5 < t * 6 < 5.5:
                key = "s" if white else "B"
            dot(image, x, y, key)
    prop(image, ("ttRttttttttRtt", "66r66666666r66", "66r66666666r6B", "bbpbbbbbbbbpbb", "ttRttttttttRt6", "66r66666666r6B", "bbpbbbbbbbbpbb", "ttRttttttttRt6", "66r66666666r6B", "BBpBBBBBBBBpBB", "bbbbbbbbbbbbbb"), 13, 42)
    finish(image, "n")
    for x0, x1 in ((3, 14), (13, 17), (26, 22), (36, 25)):
        rope(image, [(x0, 23), (x1, 41)], "n")
    return image


DRONE = (
    ".........CCCCCC.........", "........CCwwwwCs........", "....sCCCCwwwwwwCssss....", "..ss..aCwwiiiiwCsa..ss..", ".......CwiiUzUiiCs......", ".......CwiiUUUiisa......",
    "....ssaCCwiiiiCCsaass...", "..ss....sCCCCCCsa...ss..", "..........DnnD..........", "..........nUzn..........", "..........DnnD..........",
)


def dron_frame(phase):
    image = canvas(24, 16)
    stamp(image, DRONE, 0, 4)
    for x, y in ((3, 6), (20, 6), (2, 11), (21, 11)):
        rect(image, x, y - 2, 1, 3, "D")
    for x, y in ((3, 3), (20, 3), (2, 8), (21, 8)):
        left, right = (max(x - 4, 1), min(x + 4, 22)) if phase else (max(x - 2, 1), min(x + 2, 22))
        rect(image, left, y, right - left + 1, 1, "s" if phase else "a")
        dot(image, x, y, "w" if phase else "C")
    # the red lamp on its back, the one that says it is looking
    stamp(image, ("Rr", "r."), 13, 4)
    return finish(image, "n")


def dron():
    return sheet([dron_frame(0), dron_frame(1)])


PICTURES = {
    "creatures/fishing_boat": fishing_boat, "creatures/bote_del_68": bote_del_68, "creatures/wreck": lancha_varada, "creatures/esquife": esquife,
    "creatures/bote_remos": bote_remos, "creatures/bote_familia": bote_familia,
    "creatures/patrol_boat": patrol_boat, "creatures/dinghy": dinghy, "creatures/jet_ski": jet_ski, "creatures/lancha_lancheros": lancha_lancheros,
    "creatures/cutter": cutter, "creatures/cutter_us": cutter_us,
    "structures/lancha_turistica": lancha_turistica, "structures/lancha_de_pasaje": lancha_de_pasaje, "structures/campo_de_restos": campo_de_restos,
    "structures/muelle_pescadores": muelle_pescadores, "structures/muelle_faro": muelle_faro, "structures/muelle_faro_sur": muelle_faro_sur,
    "structures/avioneta": avioneta, "structures/paquete_avioneta": paquete_avioneta, "structures/dron": dron,
}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*", help="pictures by name (fishing_boat ...); all when none is given")
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    unknown = [name for name in args.names if name not in {path.split("/")[1] for path in PICTURES}]
    if unknown:
        parser.error("no picture named " + ", ".join(unknown))
    for path, painter in PICTURES.items():
        if args.names and path.split("/")[1] not in args.names:
            continue
        target = pathlib.Path(args.out) / (path + ".png")
        target.parent.mkdir(parents=True, exist_ok=True)
        image = painter()
        png.write_png(target, image)
        print(f"boats.py: {path} ({image.width}x{image.height})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
