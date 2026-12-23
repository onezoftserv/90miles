"""Paints every boat, ship and dock the player meets (barcos-de-verdad, docs/ART_RULES.md), each at the
size of the people who would ride it: a fishing boat is six metres long and has room for a crew of three.

A vessel is seen from its side and a little from above, its bow to the right: the near side of the hull,
the deck behind it with the far bulwark's inside, and what stands on the deck. The light comes from the
top left. A picture that floats is drawn a few rows down past its water line; the game cuts it there
(boat_afloat.gdshader) and lays the ripple on the line. Foam, mud and thin steel rails are laid after the
outline and have none; LOOSE says where they are, for the recipes and the checks.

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
WOOD = "pbB6t"
BLUE = "nJKLl"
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
            # paint gone from a stretch of one plank: bare wood, its lower edge in shade
            if worn and board < strakes + 1 and y - top > 1 and t < 0.72 and noise((x + board * 5) // 7, board, salt + 1) < worn:
                key = wood[1] if int((v + 1.0 / deep) * (strakes + 1)) != board else wood[0]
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
# A coil of rope lying on the deck: three turns seen from above and in front, the deck showing in its middle.
COIL = ("...tttttt....", ".ttBBBBBBtt..", "tBBttttttBBt.", "tBtB....BtBt.", "tBBttttttBBt.", ".ttBBBBBBttB.", "..BttttttBttt", "....BBBBBB..B")
# The same coil in new line, for boards of its own colour, and in the coast guard's grey.
COIL_PALE = tuple(row.replace("t", "4") for row in COIL)
COIL_GREY = tuple(row.replace("t", "s").replace("B", "D") for row in COIL)
BUCKET = ("..aaaaa..", ".a.....a.", "sCCCCCCCs", "sKMMKKKKd", ".sssaaad.", ".sCsaaad.", ".ssaaadD.", "..saadD..")
COOLER = (".wwwwwwwwC.", "wCCCCCCCCCs", "sssssssssss", "LKKKKKKKKJJ", "LKwwwKKKKJJ", "LKKKKKKKKJJ", "KJJJJJJJJJJ")
LAMP_LIT = (".kkk.", "ksssk", "koyok", "kywyk", "koyok", "ksDsk", ".kkk.")
LAMP_DIM = (".kkk.", "ksssk", "kBoBk", "koyok", "kBoBk", "ksDsk", ".kkk.")
LAMP_OUT = (".kkk.", "ksssk", "kiUik", "kUzik", "kiiik", "ksDsk", ".kkk.")
DRUM = (".zMMMMK.", "MKKKKKKJ", "zMMMKKKJ", "MMMKKKJJ", "nJJJJJJn", "zMMMKKKJ", "MMMKKKJJ", "nJJJJJJn", "zMMMKKKJ", "MMKKKKJJ", ".JJJJJJ.")
JERRY = ("..rr..", "r....r", "rRrrrp", "rRRrrp", "rrRRrp", "rrrrpp", "pppppp")


def prop(image, rows, x, y, edge="n"):
    """Rows of keys with a line round them where there is something behind, so a thing on deck stands clear of
    the planks; where there is nothing behind it, the picture's own outline closes it."""
    wide = max(len(row) for row in rows)
    piece = canvas(wide + 2, len(rows) + 2)
    stamp(piece, rows, 1, 1)
    bare = piece.copy()
    outline(piece, edge)
    for yy in range(piece.height):
        for xx in range(piece.width):
            if piece.alpha(xx, yy) and not bare.alpha(xx, yy) and key_at(image, x - 1 + xx, y - 1 + yy) == ".":
                piece.set(xx, yy, (0, 0, 0, 0))
    over(image, piece, x - 1, y - 1)


def laid(image, rows, x, y, shade="n"):
    """A flat thing lying on the deck: no line round it, only a shadow under its lower edge."""
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key != "." and (dy + 1 == len(rows) or rows[dy + 1][dx] == ".") and dy >= len(rows) // 2:
                dot(image, x + dx, y + dy + 1, shade)
    stamp(image, rows, x, y)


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
    """A heap of net: one green mound, lit on its left, the mesh lying over it in a few long folds, with two
    cork floats on it."""
    for col in range(width):
        t = (col + 0.5) / width
        tall = round(height * math.sin(math.pi * clamp(t * 0.9 + 0.05)) ** 0.7)
        for row in range(tall):
            up = row / height
            key = "e"
            if col + (height - row) // 3 >= width * 0.84 or row == 0:
                key = "q"
            fold = col - round(3 * (1 - up) ** 2) * (1 if t > 0.5 else -1)
            if fold % 4 == 1 and row < tall - 1:
                key = "q" if key == "e" else "V"
            if row >= tall - 1 and t < 0.6 or (col <= 1 and key == "e"):
                key = "Y"
            dot(image, x + col, foot - row, key)
    for fx, fy in ((x + width // 4, foot - height // 3), (x + width * 5 // 8, foot - height * 2 // 3)):
        rect(image, fx, fy, 3, 2, "o")
        dot(image, fx, fy, "t")
        dot(image, fx + 2, fy + 1, "B")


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


# The colours a wake is made of, which take no outline (docs/ART_RULES.md: none on foam).
FOAM = "wCz"


def lay_foam(image, x, top, low, phase, salt):
    """One column of thrown water: broken white at its top, blue where it falls back. Over a white hull its
    top keeps a blue edge, or it would be lost there."""
    for y in range(top, low + 1):
        up = (y - top) / max(low - top, 1)
        key = "w" if up < 0.5 else ("C" if up < 0.8 else "z")
        if y > top + 1 and noise((x - phase * 3) // 3, y // 2, salt) < 0.2:
            key = "z" if key == "w" else "w"
        if y == top and key_at(image, x, y - 1) in "wC":
            key = "z"
        dot(image, x, y, key)


def wake(image, stern, stem, water, phase, bow=8, aft=6, fan=12, salt=61):
    """The water a moving hull throws, laid over the finished picture and never outlined: a bow wave that
    starts as one pixel ahead of the stem and thins out again along the side, a broken line at the water,
    and a low fan falling away behind the transom."""
    lumps = (0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0, 1, 1)
    long = bow * 4
    for x in range(stem - long, stem + 5):
        t = (stem + 4 - x) / (long + 4)
        tall = bow * min(t / 0.22, 1.0) ** 0.8 if t < 0.22 else bow * (1 - (t - 0.22) / 0.78) ** 1.3
        tall = max(round(tall - (lumps[(x + phase * 5) % len(lumps)] if tall > 2.5 else 0)), 1)
        lay_foam(image, x, water - tall, water, phase, salt)
    for x in range(stern + 4, stem - long):
        if noise((x + phase * 4) // 5, salt + 2) < 0.62:
            lay_foam(image, x, water - 1, water, phase, salt)
    for x in range(stern - fan, stern + 6):
        t = (x - (stern - fan)) / fan
        tall = 1 + (aft - 1) * clamp(t) ** 1.5 if x < stern else aft - (x - stern)
        tall = max(round(tall - (lumps[(x + phase * 5) % len(lumps)] if tall > 2.5 else 0)), 1)
        lay_foam(image, x, water - tall, water, phase, salt + 5)
    # a few drops in the air, over the bow wave and the fan
    for x, y in ((stem - 3, bow + 2), (stem + 3, bow - 1), (stem - 10, bow + 1), (stern - 4, aft + 1), (stern - 9, aft - 2)):
        rect(image, x + phase, water - y - phase, 1 + (x % 2), 1, "w")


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


def outboard(image, x, y, foot, table="CsadDrp", tiller=True):
    """An outboard motor clamped on a transom, seen from its side: its cowling, longer than it is high and
    tipped forward, with its top left at x, y; the clamp and the tiller to the right of it, into the boat;
    and its leg, thinning down to row `foot`, where it stands in the water. `table` is edge, light, body,
    shade, dark and the band's two."""
    keys = dict(zip("ELBSDRQ", table))
    rows = ("...LLLL...", ".LEELLBBB.", "LEELLBBBBS", "LELLBBBBSS", "RRRRRRRQQQ", "BBBBBSSSSD", ".SSSSDDDD.")
    stamp(image, tuple("".join(keys.get(k, k) for k in row) for row in rows), x, y)
    # the clamp over the transom, and the tiller
    rect(image, x + 6, y + 7, 3, 3, keys["D"])
    rect(image, x + 6, y + 7, 1, 3, keys["S"])
    if tiller:
        rect(image, x + 10, y + 3, 5, 2, "k")
        dot(image, x + 14, y + 3, keys["D"])
    # the leg: thick under the cowling, thin where it goes in
    tall = foot - y - 7
    for i in range(tall):
        wide = 4 if i < tall * 0.4 else (3 if i < tall * 0.75 else 2)
        for dx in range(wide):
            dot(image, x + 2 + dx, y + 7 + i, keys["B"] if dx == 0 else (keys["D"] if dx == wide - 1 else keys["S"]))


def leg_ripple(image, x, foot):
    """The ring the motor's leg stands in, further from us than the near side's water line; laid after the
    outline and without one, like any foam."""
    rect(image, x, foot, 7, 1, "z")
    rect(image, x + 1, foot + 1, 4, 1, "C")


def inside(image, hull, wall=WOOD, floor=WOOD, high=4, salt=3, ribs=6):
    """An open boat's inside: the far side's planks with her ribs standing on them, the floor boards running
    fore and aft, and the shade that her own transom and her near side throw in."""
    w_seam, w_shade, w_body, w_light, _edge = wall
    seam, shade, body, light, _edge = floor
    for x in hull.columns():
        far, near = hull.far(x), hull.near(x)
        for y in range(far, near + 1):
            down = y - far
            if down <= high:
                key = (w_shade if down < 3 else w_body) if down < high else w_seam
                if (x - hull.stern) % ribs == ribs // 2 and 1 < down < high:
                    key = w_light
            else:
                row = near - y
                key = light if row % 3 == 2 else (seam if row % 3 == 0 else body)
                if noise(row // 3, salt + 1) * 70 // 1 + hull.stern == x and row % 3:
                    key = seam
                if row <= 2 or x < hull.stern + 5 or hull.share(x) > 0.84:
                    key = DOWN.get(key, key)
            dot(image, x, y, key)


def thwart(image, hull, x, width=7, key="Tt6Bbp", short=3):
    """A bench across an open boat: two boards from under the far rail to `short` rows off the near one, its
    front end under it, and the shadow it throws on the floor to its right. `key`: lit edge, boards, the seam
    between them, their end, the far end's shade, shadow."""
    edge, board, seam, front, shade, shadow = key
    top, low = hull.far(x + width // 2) + 2, hull.near(x + width // 2) - short
    for y in range(top + 3, low + 2):
        for dx in range(width, width + 2):
            if y < hull.near(x + dx):
                dot(image, x + dx, y, shadow)
    rect(image, x, top, width, low - top - 1, board)
    rect(image, x, top, 1, low - top - 1, edge)
    rect(image, x + width // 2, top, 1, low - top - 1, seam)
    rect(image, x, top, width, 1, shade)
    rect(image, x, top + 1, width, 1, seam)
    rect(image, x, low - 1, width, 2, front)
    rect(image, x, low, width, 1, shade)


def standing_water(image, hull, level, salt=7):
    """Rain and sea standing in a boat: darker and greener than the sea outside, a few boards showing through
    it, a light line where it meets the far side and the planks wet over it."""
    for x in range(hull.stern + 2, hull.bow - 1):
        top, near = max(level, hull.far(x) + 2), hull.near(x)
        if top >= near:
            continue
        for y in range(top, near):
            row = near - y
            key = "e" if noise((x + y * 3) // 7, y // 2, salt) < 0.2 else "u"
            if row % 4 == 0 and noise(x // 9, row, salt + 1) < 0.55:
                key = "7"
            if row <= 2:
                key = "7"
            dot(image, x, y, key)
        dot(image, x, top - 1, "p")
        dot(image, x, top, "z" if noise(x // 4, salt + 2) < 0.45 else "9")


# --- the fishing boats ------------------------------------------------------------------------------

BLUE_RAIL = "MLKJ"


def fishing_hull(drop=0):
    return Hull(stern=4, bow=90, water=61, middle=41 + drop, half=8, rise=9, rake=15, under=6)


def wheelhouse(image, x, foot, wall=WHITE, roof=BLUE, broken=False, glass="i"):
    """A fisherman's caseta: a doorway a person walks through, a window, boards, a flue."""
    top = cabin(image, x, foot, 31, 30, wall, roof, deep=7)
    seam, shade, body, light, _edge = wall
    for row in range(top + 5, foot - 1, 5):
        for xx in range(x + 1, x + 30):
            if noise(xx // 5, row, 8) < 0.75:
                dot(image, xx, row, shade)
    shaded(image, x, top + 2, 31, 2)
    # the doorway: a dark room, its floor, the wheel's rim in the light
    door = x + 3
    rect(image, door - 1, top + 3, 16, foot - top - 3, roof[1])
    rect(image, door, top + 4, 14, foot - top - 4, "n")
    rect(image, door, foot - 6, 14, 6, "p")
    stamp(image, ("..BBB..", ".B.6.B.", "B..6..B", "B6666.B", ".B.6.B.", "..BbB.."), door + 4, foot - 15)
    rect(image, door, top + 4, 2, foot - top - 4, roof[2])
    pane(image, x + 21, top + 7, 7, 8, frame=roof[1], glass=glass)
    if broken:
        line(image, x + 22, top + 13, x + 27, top + 8, "s")
        line(image, x + 24, top + 10, x + 26, top + 14, "s")
    else:
        rect(image, x + 24, top + 7, 1, 8, roof[1])
    rect(image, x + 20, top + 16, 9, 1, light)
    return top


def fishing_boat_frame(lamp, wall=WHITE, boot="pro", rail=BLUE_RAIL, roof=BLUE, on_deck=COIL, at=(54, 40)):
    image = canvas(96, 72)
    hull = fishing_hull()
    deck(image, hull)
    gunwale(image, hull)
    mast(image, 48, 43, 7)
    net_heap(image, 66, 40, 17, 11)
    (laid if on_deck == COIL else prop)(image, on_deck, *at)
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
    """The Miami fisherman's boat: the same yard's hull, no light on, a green boot top and rail, and an ice
    box on deck, because he comes from where there is ice."""
    frame = fishing_boat_frame(LAMP_OUT, boot="qeY", rail="Yeeq", roof=GREEN, on_deck=COOLER, at=(54, 38))
    return sheet([frame, bob(frame)])


def lancha_varada():
    """The launch run aground, in three stages of two frames: sunk to the rail, bailed with its side stove
    in, and mended with new planks, tar in the seams and a fuel drum on deck."""
    frames = []
    for stage in range(3):
        image = canvas(96, 72)
        drop = 9 if stage == 0 else 0
        hull = fishing_hull(drop)
        old = "DaFEw"
        deck(image, hull, planks="nbB6t" if stage else "npbB6", wall="aE", salt=9)
        gunwale(image, hull, cap="EFa")
        if stage == 0:
            standing_water(image, hull, hull.middle - 2)
        # the mast: a broken stump, until it is mended
        mast(image, 48, 43 + drop, 26 + drop if stage < 2 else 13)
        if stage < 2:
            stamp(image, ("6.t", "66B"), 48, 24 + drop)
        if stage == 2:
            prop(image, DRUM, 57, 34)
            prop(image, BUCKET, 69, 34)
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
            # weed in three clumps, as it grows: not one a hand apart
            for x, y, rows in ((13, 56, ("eve", ".ve", ".e.")), (30, 57, ("veevevv", "eve.ve.", ".e...v.")), (64, 54, ("vevv", "ev.e", "e..e", "e...", "v..."))):
                stamp(image, rows, x, y)
        for x, y, tall in ((13, 51 + drop, 5), (37, 50 + drop, 5), (58, 48 + drop, 6), (79, 42 + drop, 6)):
            rust(image, x, y, tall)
        finish(image)
        if stage == 2:
            rope(image, [(51, 14), (88, 28)])
        else:
            rope(image, sagging(49, 27 + drop, 60, 44 + drop, 2, 4))
        frames += [image, bob(image)]
    return sheet(frames)


def cutwater(hull):
    """The column where a hull's stem meets the water."""
    return max(x for x in hull.columns() if hull.foot(x) >= hull.water)


# --- the open boats ---------------------------------------------------------------------------------

def skiff_hull(drop=0):
    return Hull(stern=8, bow=60, water=35, middle=17 + drop, half=7, rise=6, rake=10, stern_rake=2, close=0.45, under=4)


def capsized(image, stern, bow, water, tall, bottom, sides, salt=11):
    """A boat keel up in the water: her own bottom paint on top, the keel along it from the square stern to
    the stem, which runs down to its point at the water, and her side a band under it, rail down."""
    turn = stern + (bow - stern) * 0.62
    seam, shade, body, light, edge = bottom
    for x in range(stern, bow + 1):
        t = (x - stern) / (bow - stern)
        high = tall - 4 * clamp((0.5 - t) / 0.5) ** 2
        if x > turn:
            high = 2 + (high - 2) * (1 - ((x - turn) / (bow - turn)) ** 2.3)
        top = water - round(high)
        band = 4 if x < turn else max(round(4 * (1 - (x - turn) / (bow - turn)) ** 0.5), 1)
        for y in range(top, water + 5):
            v = (y - top) / max(water - band - top, 1)
            plank = int(v * 4.0)
            key = light if v < 0.4 and t < 0.66 else (body if v < 0.75 and t < 0.8 else shade)
            if y > top + 1 and int((v - 1 / max(water - band - top, 1)) * 4.0) != plank and noise(x // 7, plank, salt) < 0.9:
                key = seam
            elif noise((x + plank * 5) // 6, plank, salt + 1) < 0.24:
                key = "B" if key == light else "b"
            if y >= water - band:
                key = sides[0] if t > 0.8 or y > water - 3 else sides[1]
                if y == water - 1:
                    key = "E" if t < 0.8 else "F"
            if y >= water:
                key = "q"
            if x < stern + 3 and y < water - 1:
                key = light if x == stern else (body if y < water - band else sides[1])
            dot(image, x, y, key)
        # the keel
        if x > stern + 1:
            dot(image, x, top - 2, edge if t < 0.8 else body)
            dot(image, x, top - 1, shade)
    rect(image, stern + 3, water - tall + 6, 1, tall - 7, seam)


def esquife():
    """The mangrove skiff: keel up with her red bottom stove in, turned and full of holes, mended with a motor."""
    frames = []
    image = canvas(64, 40)
    capsized(image, 4, 61, 35, 16, "pbrrt", "qeY")
    hole(image, 21, 21, ("..'++'..", ".+####+'", "+######+", "'+###+##", "..++'++."))
    for x, y in ((13, 23), (16, 22), (38, 24), (41, 23), (14, 27)):
        stamp(image, ("CE", "aa"), x, y)
    for x, rows in ((8, ("v.", "ev", ".e")), (33, ("v.vv", "evve", ".e.e"))):
        stamp(image, rows, x, 31)
    finish(image)
    frames += [image, bob(image)]
    for stage in (1, 2):
        image = canvas(64, 40)
        hull = skiff_hull()
        inside(image, hull, wall="qeeYY", high=4, salt=21)
        gunwale(image, hull, cap="wEF")
        for x in (17, 31, 44):
            thwart(image, hull, x)
        if stage == 1:
            hole(image, 24, 17, (".++'", "+###", ".++."))
        else:
            prop(image, JERRY, 23, 13)
        side(image, hull, GREEN, "pro", boot_rows=4, strakes=2, stripe="w", stripe_at=2, worn=0.3 if stage == 1 else 0.14, wood="6B", salt=23)
        gunwale(image, hull, cap="wEF", far=False)
        stem_post(image, hull, up=2)
        if stage == 1:
            hole(image, 14, 27, (".+++'++.", "+######+", "'###+###", "+##++##+", ".+++'+.."))
            hole(image, 36, 26, ("..++'+..", ".+####+.", "+##++##'", ".+###+..", "..+++..."))
        else:
            side_patch(image, 14, 27, 10, 6)
            side_patch(image, 35, 26, 11, 6)
            outboard(image, 1, 16, 30)
        finish(image)
        if stage == 2:
            leg_ripple(image, 1, 30)
        frames += [image, bob(image)]
    return sheet(frames)


def stowed_oar(image, x, y, long, drop=2):
    """An oar laid in along the boat, its blade out over the transom: a lit shaft over its own shade."""
    for i in range(long):
        row = y - round(drop * i / long)
        dot(image, x + 8 + i, row, "w" if i < long - 6 else "T")
        dot(image, x + 8 + i, row + 1, "a" if i < long - 6 else "b")
    stamp(image, (".wwwwwrr.", "wwwwwwrrt", ".CCCCCpp."), x, y - 1)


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
    """The lighthouse keeper's rowboat: rainwater up to the benches, bailed, and with her two oars."""
    frames = []
    for stage in range(3):
        image = canvas(64, 40)
        drop = 4 if stage == 0 else 0
        hull = skiff_hull(drop)
        inside(image, hull, wall="8sCwC", high=4, salt=31)
        gunwale(image, hull, cap="tBb")
        if stage == 0:
            standing_water(image, hull, hull.middle - 2, salt=33)
        for x in (17, 31, 44):
            thwart(image, hull, x, short=6 if stage == 0 else 3, key="Tt6Bb7" if stage == 0 else "Tt6Bbp")
        if stage == 1:
            prop(image, BUCKET, 23, 13)
        elif stage == 2:
            stowed_oar(image, 3, 16, 38)
            stowed_oar(image, 5, 21, 40)
        side(image, hull, WHITE, "pro", boot_rows=4, strakes=2, stripe="87", stripe_at=2, worn=0.1, salt=35)
        gunwale(image, hull, cap="tBb", far=False)
        stem_post(image, hull, up=2)
        for x in (26, 40):
            rect(image, x, hull.near(x) - 2, 2, 2, "a")
        finish(image)
        frames += [image, bob(image)]
    return sheet(frames)


def hawser(image, points):
    """A mooring line as thick as it is by a boat this size; drawn before the outline, which closes it."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        line(image, x0, y0, x1, y1, "t")


def strakes(image, hull, tones, first=2, tall=3, salt=45):
    """The near side in broad planks that follow the sheer, `tall` rows each: a colour a plank, a darker seam
    under it, a butt joint here and there, and the bow a tone down as it turns from the light."""
    for x in hull.columns():
        top = hull.near(x) + first
        for y in range(top, min(hull.water - 5, hull.foot(x) + 1)):
            board, at = divmod(y - top, tall)
            light, body, seam = tones[min(board, len(tones) - 1)]
            key = light if at == 0 else (seam if at == tall - 1 else body)
            if (x + 11 * board) % 27 == 0:
                key = seam
            if hull.share(x) > 0.7:
                key = DOWN.get(key, key)
            dot(image, x, y, key)


def wreck_plank(image, hull, x, board, width, keys, first=2, tall=3, rows=1):
    """A plank off another wreck let into the side, with the paint it came with: lit along its top, two nails."""
    light, body, seam = keys
    for dx in range(width):
        top = hull.near(x + dx) + first + board * tall
        for i in range(rows * tall):
            key = light if i == 0 else (seam if i == rows * tall - 1 else body)
            if dx in (0, width - 1):
                key = seam
            if hull.share(x + dx) > 0.7:
                key = DOWN.get(key, key)
            dot(image, x + dx, top + i, key)
        if dx in (2, width - 3):
            dot(image, x + dx, top + 1, "n")


def bote_familia():
    """The family's fishing boat, built from the planks of other wrecks, with her little motor: riding on one
    slack line, then lashed for the hurricane with a tarp over her and lines fore and aft."""
    frames = []
    for stage in range(3):
        image = canvas(88, 56)
        hull = Hull(stern=13, bow=78, water=48, middle=25, half=8, rise=8, rake=13, under=5)
        inside(image, hull, wall="pbB6t", high=5, salt=41, ribs=7)
        gunwale(image, hull, cap="tBb")
        for x in ((24, 42, 57) if stage == 2 else (24, 42)):
            thwart(image, hull, x, 8)
        if stage < 2:
            prop(image, FISH_CRATE, 31, 21)
            net_heap(image, 54, 28, 14, 9, salt=44)
        if stage < 2:
            hawser(image, sagging(79, 16, 84, 50, 2, 6))
        else:
            hawser(image, [(79, 16), (86, 40)])
            hawser(image, [(14, 19), (2, 9)])
        if stage == 2:
            tarp(image, hull, 20, 72, 5)
        side(image, hull, "pbB6t", "nnp", boot_rows=5, strakes=0, salt=45)
        strakes(image, hull, ("t6b", "6Bb", "6Bb", "Bbp"))
        wreck_plank(image, hull, 17, 0, 15, "Yeq", rows=1)
        wreck_plank(image, hull, 37, 1, 14, "Rrp", rows=1)
        wreck_plank(image, hull, 54, 0, 13, "LKJ", rows=2)
        gunwale(image, hull, cap="tBb", far=False)
        stem_post(image, hull)
        for x in ((31, 49) if stage < 2 else (22, 40, 58)):
            line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "t")
            stamp(image, TIRE, x, hull.near(x) + 4)
        outboard(image, 2, 25, 42)
        finish(image)
        leg_ripple(image, 2, 42)
        frames += [image, bob(image)]
    return sheet(frames)


def tarp(image, hull, left, right, tall):
    """A blue tarp lashed over an open boat: a low tent with its ridge, its folds and the rope that ties it."""
    for x in range(left, right):
        t = (x - left) / (right - left)
        up = tall * clamp(math.sin(math.pi * clamp(t))) ** 0.4
        top, low = round(hull.centre(x) - hull.breadth(x) - up), hull.near(x) + 4 + (1 if x % 13 in (5, 6, 7) else 0)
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


def rail(image, points, tall=8, every=7, bars="Ca", top="k"):
    """A guard rail laid over the finished picture: thin steel, too thin for a line on each side, so it has
    one dark line over its top bar and the sea between its posts. It ends on a post at both ends."""
    last = len(points) - 1
    for i, (x, y) in enumerate(points):
        if (i % every == 0 and last - i >= every // 2) or i == last:
            for up in range(tall):
                if key_at(image, x, y - up) in ("." + top if up == 0 else "."):
                    dot(image, x, y - up, bars[1])
    for i, (x, y) in enumerate(points):
        for up, key in ((tall + 1, top), (tall, bars[0]), (tall // 2, bars[1])):
            if key_at(image, x, y - up) in "." + bars[1]:
                dot(image, x, y - up, key)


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
    deck(image, hull, planks=DECK_GREY, wall="ds", high=3, board=4, salt=71)
    gunwale(image, hull, cap="was")
    # the wheelhouse
    top = cabin(image, 15, 48, 37, 30, WHITE, "ddasw", deep=7)
    for row in range(top + 14, 47, 8):
        rect(image, 16, row, 35, 1, "s")
    glass_row(image, 36, top + 7, 13, 9, 2)
    rect(image, 15, top + 20, 37, 3, "J")
    ship_door(image, 18, top + 4, 14, 26, leaf="8", dark="7", light="s")
    # what the roof carries: the radar bar on its mast, the loudhailer, a lamp of its own
    rect(image, 24, 3, 2, 9, "a")
    rect(image, 25, 3, 1, 9, "d")
    rect(image, 17 + (2 if phase else 0), 1, 16 - (4 if phase else 0), 2, "s")
    rect(image, 17 + (2 if phase else 0), 2, 16 - (4 if phase else 0), 1, "a")
    stamp(image, ("...ww", "awwCs", "aCCss", "...ss"), 43, 7)
    stamp(image, (".rR.", "rRRr", "rrrp"), 34, 8)
    # the deck: the searchlight's post, a locker, the grey line in its coil
    prop(image, SEARCHLIGHT, 55, 35)
    stamp(image, ("ssssssssss", "saaaaaaaad", "sddddddddD", "saaaaaaaad", "sddddddddD"), 66, 42)
    laid(image, COIL_GREY, 79, 39)
    side(image, hull, LAUNCH_GREY, "nDd", boot_rows=5, strakes=0, stripe="aJJJ", stripe_at=3, dirt=0.12, salt=73)
    for x in range(20, 84, 16):
        dot(image, x, hull.near(x) + 9, "D")
        dot(image, x + 1, hull.near(x) + 9, "D")
    gunwale(image, hull, cap="was", far=False)
    for x in (16, 37, 58):
        line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "D")
        stamp(image, TIRE, x, hull.near(x) + 4)
    finish(image)
    rail(image, [(x, hull.far(x) - 1) for x in range(68, 107)], 8)
    if moving:
        wake(image, 7, cutwater(hull), hull.water, phase, bow=9, aft=6, fan=6)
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
        hull = Hull(stern=4, bow=51, water=34, middle=17, half=7, rise=6, rake=9, stern_rake=2, close=0.45, under=4 if stage < 2 else 0)
        inside(image, hull, wall="DdasC", high=4, salt=81)
        gunwale(image, hull, cap="Csa")
        for x in (12, 25, 37):
            thwart(image, hull, x)
        if stage == 2:
            stowed_oar(image, 2, 15, 34)
            stowed_oar(image, 3, 20, 36)
        side(image, hull, "Ddasw", "nDd" if stage < 2 else "Dda", boot_rows=4, strakes=2, stripe="JJ", stripe_at=2, worn=0.08, salt=83)
        gunwale(image, hull, cap="Csa", far=False)
        stem_post(image, hull, up=2, key="aDn")
        rect(image, 22, hull.near(22) - 2, 2, 3, "D")
        if stage == 0:
            sweep(image, 23, hull.near(23) - 1, 9, 33)
        elif stage == 1:
            sweep(image, 23, hull.near(23) - 1, 39, 33)
        finish(image)
        frames.append(image)
    return sheet(frames)


RIDER = (
    "....OOOOO.......", "..OOOOOOOOO.....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....", ".vvvvvvvvvvv....",
    ".vvvvvvqqqqqq...", ".qqqqqqqqqqqqqq.", ".qqqqqqqqTTq....", "...qqqqqTTT.....", "....qqnnnnnnn...", "....2qTTnUTnU...", ".....TT2TT2T....",
    ".....kvO22k.....",
)


# The passenger's own head, turned to whoever he is looking at.
BAREHEAD = (
    "....bbbbbb......", "..bbBBBBbbbb....", "..bBBBbbbbbb....", ".bbBBbbbbbbbb...", ".bnUUnnnUUnnb...", ".bbbbbbbbbbbb...", ".bbTbTTbTTbbb...", ".b2TTTTTTTT2b...",
    "..2TkTTTkTT2....", "..2wkTTTkwT2....", "...TTTTTTT2.....", "....2TBBT2......", ".....2222.......",
)
# The two boys from the shoulders down: the one at the bars, and the one behind him.
DRIVER = ("...qvvOvv.......", "...qvvvOvvv.....", "..kqvvvvvvvvTT..", "..kqvvvqqvvvvTT.", "..kVvvvv.kkkk...", "..kVVVvvvVVV....", "...kVVVVVVVVVq..", "....qqqkkkVVVq..", "..........VVVn..", "..........nnnn..")
PASSENGER = ("...qvOOOv.......", "..qvvvvvvv......", "..qvvvvvvvv.....", "..qvvvvvvvv.....", "..kVvvvvvv......", "..kVVVvvvVVV....", "...kVVVVVVVVq...", "....qqqkkVVVq...", ".........VVVn...", ".........nnnn...")


def jet_ski_frame(moving, phase):
    """Two boys doing their service on a water scooter: the one at the bars in his cap and dark glasses, the
    other bareheaded, holding on to him and looking at you, his own glasses pushed up into his hair."""
    image = canvas(64, 48)
    water = 42
    up = 2 if moving else 0
    # the hull under its bumper, then the deck over it, one white piece from the stern to the nose
    polygon(image, [(14, 37), (61, 36 - up), (52, 46), (16, 46)], "s")
    polygon(image, [(14, 41), (58, 40 - up), (52, 46), (16, 46)], "a")
    rect(image, 14, 43, 42, 4, "d")
    polygon(image, [(14, 32), (43, 31), (46, 25 - up), (51, 24 - up), (62, 34 - up), (61, 37 - up), (14, 37)], "C")
    polygon(image, [(46, 25 - up), (51, 24 - up), (62, 34 - up), (52, 30 - up), (44, 31)], "w")
    rect(image, 14, 32, 30, 1, "w")
    polygon(image, [(27, 36), (44, 33), (58, 33 - up), (60, 35 - up), (52, 36 - up)], "r")
    polygon(image, [(44, 33), (56, 32 - up), (58, 33 - up), (46, 34)], "R")
    line(image, 14, 37, 61, 36 - up, "D")
    line(image, 14, 38, 60, 37 - up, "w")
    # the saddle, a step up at the back
    polygon(image, [(16, 28), (29, 28), (31, 30), (44, 30), (45, 33), (16, 33)], "n")
    rect(image, 17, 28, 12, 1, "D")
    rect(image, 31, 30, 12, 1, "D")
    # the bars and the little screen in front of them
    stamp(image, ("..cz.", ".9cc.", "99cc9", "9999s"), 47, 21 - up)
    stamp(image, ("kk...", ".kkk.", "...kk"), 43, 21 - up)
    bump = 1 if phase else 0
    stamp(image, BAREHEAD, 14, 7 + bump)
    stamp(image, PASSENGER, 15, 19 + bump)
    stamp(image, RIDER, 29, 6 + bump)
    stamp(image, DRIVER, 29, 20 + bump)
    stamp(image, ("Ovvvq...", "qvvvvvTT", ".qqqqTT2"), 25, 23 + bump)
    finish(image)
    if moving:
        wake(image, 14, 55, water, phase, bow=5, aft=7, fan=12)
    return image


def jet_ski():
    return sheet([jet_ski_frame(False, 0), bob(jet_ski_frame(False, 0)), jet_ski_frame(True, 0), jet_ski_frame(True, 1)])


# --- the launch and the scooter from their ends --------------------------------------------------------

# A vessel that turns is seen end-on for as long as it heads up or down the picture: from the stern as it goes
# away, from the bow as it comes. Its length is drawn as short as a deck's breadth is in the side view, and its
# place in the game lies as deep in the picture as in the side view. The sides stand in the water higher up than the
# end that is near us, so they are cut along the water's own line here and only the near end goes under it.

class EndHull:
    """A hull from its bow or its stern: half how wide the deck is on each row, from `top`, its far end, to `low`,
    its near one, about the line between columns middle - 1 and middle."""

    def __init__(self, middle, widths, top):
        self.middle, self.widths, self.top = middle, widths, top
        self.low = top + len(widths) - 1

    def half(self, y):
        return self.widths[max(0, min(y - self.top, len(self.widths) - 1))]


def lerp_rows(points):
    """Whole half widths, a row each, through (row, half width) points on a round line."""
    rows = []
    for (y0, a), (y1, b) in zip(points, points[1:]):
        for y in range(y0, y1):
            rows.append(round(a + (b - a) * (y - y0) / (y1 - y0)))
    rows.append(round(points[-1][1]))
    return rows


def end_deck(image, hull, salt=71):
    """Grey boards across the hull, and the inside of its two sides."""
    for y in range(hull.top, hull.low + 1):
        half = hull.half(y)
        for x in range(hull.middle - half, hull.middle + half):
            edge = min(x - (hull.middle - half), hull.middle + half - 1 - x)
            key = "d" if (y - hull.top) % 4 != 3 else "D"
            if (y - hull.top) % 4 == 0 and noise(x // 6, y // 4, salt) < 0.5:
                key = "a"
            if edge < 3:
                left = x < hull.middle
                key = ("D" if left else "s") if edge == 2 else ("d" if left else "a")
            dot(image, x, y, key)


def end_rail(image, hull, cap="was"):
    """The gunwale's top round both sides."""
    for y in range(hull.top, hull.low + 1):
        half = hull.half(y)
        dot(image, hull.middle - half - 1, y, cap[1])
        dot(image, hull.middle + half, y, cap[2])
        # where the hull widens the rail runs on along the row, so it has no gap
        for step in range(min(hull.half(y - 1) if y > hull.top else 0, half - 1), half):
            dot(image, hull.middle - step - 1, y, cap[0])
            dot(image, hull.middle + step, y, cap[0])


def launch_cabin(image, middle, foot, half, tall, deep):
    """The wheelhouse from its front or its back: wall, roof seen from above, and what stands on the roof."""
    top = foot - tall
    rect(image, middle - half, top, half * 2, tall, "C")
    rect(image, middle - half, top, 2, tall, "w")
    rect(image, middle + half - 3, top, 3, tall, "s")
    rect(image, middle - half, foot - 1, half * 2, 1, "s")
    for row in range(top + 14, foot - 1, 8):
        rect(image, middle - half + 1, row, half * 2 - 2, 1, "s")
    rect(image, middle - half, top + 20, half * 2, 3, "J")
    # the roof, its front edge hanging over
    left, wide = middle - half - 2, half * 2 + 4
    rect(image, left, top - deep, wide, deep - 3, "s")
    rect(image, left + wide - 3, top - deep, 2, deep, "a")
    rect(image, left + 1, top - deep, wide - 2, 1, "w")
    rect(image, left, top - 3, wide, 1, "a")
    rect(image, left, top - 2, wide, 4, "d")
    rect(image, left, top - 1, wide, 1, "a")
    return top


def bow_rail(image, hull, first, last, near, high=7):
    """The thin steel rail round the fore deck, on rows first to last of the gunwale: no line round it. `near`
    when the bow is the end toward us."""
    edge = {}
    for y in range(first, last + 1):
        for x in range(hull.middle - hull.half(y), hull.middle + hull.half(y)):
            if near or x not in edge:
                edge[x] = y
    outer = sorted(edge)
    for x in outer:
        dot(image, x, edge[x] - high, "C")
        if (x - hull.middle) % 2:
            dot(image, x, edge[x] - high + 4, "a")
    for x in outer[::6] + [outer[-1]]:
        for y in range(edge[x] - high + 1, edge[x]):
            dot(image, x, y, "a")


def end_wake(image, foot, phase, reach, tall, salt=61):
    """Thrown water round the end that is near us: `foot(a)` is the water's row `a` columns from the middle."""
    mid = image.width // 2
    lumps = (0, 0, 1, 1, 2, 2, 1, 1, 0, 0, 0, 1, 1)
    for x in range(mid - reach, mid + reach):
        a = abs(x - mid + 0.5)
        t = a / reach
        high = tall * (1 - t) ** 0.8 * (0.75 + 0.25 * min(t * 4, 1))
        high = max(round(high - (lumps[(round(a) + phase * 5) % len(lumps)] if high > 2 else 0)), 1)
        low = foot(a)
        if t > 0.8 and noise(x + phase, salt) < 0.4:
            continue
        lay_foam(image, x, low - high, low, phase, salt)
    for x, y in ((mid - reach + 4, tall + 1), (mid + reach - 6, tall), (mid - reach // 2, tall + 3), (mid + reach // 2, tall + 2)):
        dot(image, x + phase, foot(abs(x - mid)) - y - phase, "w")


def lap(image, foot, first, last):
    """The water's light line along sides that stand in it above the row it is cut at."""
    mid = image.width // 2
    for x in range(mid - last, mid + last):
        a = abs(x - mid + 0.5)
        if a >= first:
            dot(image, x, foot(a), "z")


LAUNCH_RING = (".wooow.", "wwooowC", "oos.soo", "ow...oo", "oos.soB", "wwooBCs", ".woBBs.")
SEARCHLIGHT_FRONT = ("..CCCCC..", ".CCsssCs.", "CCsyyysCs", "CsyywyysC", "CsywwwysC", "CsyywyysC", "sCsyyysCs", ".sCsssCs.", "..sssss..", ".DD...DD.", "..DDDDD..", "...DDD...", "...DDD...", "..DDDDD..")


def launch_from(end, moving, phase):
    """The launch from its stern, going away from us, or from its bow, coming."""
    image = canvas(56, 104)
    mid = 28
    if end == "away":
        water = 96
        hull = EndHull(mid, lerp_rows([(14, 1), (16, 4), (20, 8), (27, 12), (36, 15), (46, 17), (62, 17), (74, 16), (80, 15)]), 14)
        end_deck(image, hull)
        end_rail(image, hull)
        prop(image, SEARCHLIGHT_BACK, mid - 5, 23)
        top = launch_cabin(image, mid, 77, 12, 30, 15)
        for x in (mid - 9, mid + 3):
            rect(image, x - 1, top + 6, 8, 9, "d")
            rect(image, x, top + 7, 6, 7, "i")
            for j in range(3):
                dot(image, x + 3 - j, top + 7 + j, "U")
        stamp(image, LAUNCH_RING, mid - 4, top + 18)
        half = hull.half(80)
        for y in range(80, water + 7):
            v = (y - 80) / (water - 80)
            h = round(half - 3 * max(v - 0.5, 0))
            for x in range(mid - h, mid + h):
                t = (x - (mid - h)) / (2 * h)
                key = "a" if v < 0.5 and t < 0.55 else "d"
                if t > 0.86 or v > 0.72:
                    key = "D" if t > 0.86 else "d"
                if 83 <= y <= 86:
                    key = "a" if y == 83 else "J"
                if y >= water - 5:
                    key = "d" if y == water - 5 and t < 0.86 else ("D" if y < water - 1 and t < 0.86 else "n")
                dot(image, x, y, key)
        rect(image, mid - half, 80, half * 2, 1, "w")
        rect(image, mid - half, 81, half * 2, 1, "s")
        for x in (mid - 12, mid + 6):
            line(image, x + 2, 82, x + 2, 85, "D")
            stamp(image, TIRE, x, 85)
        rect(image, mid - 1, 83, 2, 12, "D")
        rect(image, mid - 1, 83, 1, 5, "a")
    else:
        water = 88
        hull = EndHull(mid, lerp_rows([(34, 15), (40, 16), (54, 17), (62, 15), (68, 11), (72, 7), (75, 3), (76, 1)]), 34)
        for x in range(mid - 18, mid + 18):
            off = x - mid + 0.5
            a = abs(off)
            rows = [y for y in range(hull.top, hull.low + 1) if hull.half(y) > a - 0.5]
            if not rows:
                continue
            line_y = round(water - (a / 17) ** 1.4 * 16)
            edge, foot = max(rows), line_y + 6
            deep = max(line_y - edge, 1)
            for y in range(edge, line_y + round(6 * max(1 - a / 8, 0)) + 1):
                v = (y - edge) / deep
                if off < 0:
                    key = "s" if v < 0.3 else ("a" if v < 0.75 else "d")
                else:
                    key = "a" if v < 0.2 else ("d" if v < 0.75 else "D")
                if 3 <= y - edge <= 6:
                    key = ("a" if off < 0 else "d") if y - edge == 3 else ("J" if off < 0 else "7")
                if y >= foot - 9:
                    key = "d" if y == foot - 9 else ("D" if y < foot - 6 and off < 0 else "n")
                dot(image, x, y, key)
        end_deck(image, hull)
        end_rail(image, hull)
        top = launch_cabin(image, mid, 56, 12, 28, 15)
        rect(image, mid - 11, top + 6, 22, 10, "d")
        for i in range(3):
            x = mid - 10 + i * 7
            rect(image, x, top + 7, 6, 8, "i")
            for j in range(3):
                dot(image, x + 3 - j, top + 7 + j, "U")
        prop(image, SEARCHLIGHT_FRONT, mid - 5, 45)
        for y in range(76, water + 7):
            dot(image, mid - 1, y, "s" if y < water - 3 else "D")
            dot(image, mid, y, "d" if y < water - 3 else "n")
    roof = top - 15
    wide = 5 if phase else 8
    rect(image, mid - 1, roof - 4, 2, 9, "a")
    rect(image, mid, roof - 4, 1, 9, "d")
    rect(image, mid - wide, roof - 6, wide * 2, 2, "s")
    rect(image, mid - wide, roof - 5, wide * 2, 1, "a")
    stamp(image, (".rR.", "rRRr", "rrrp"), mid - 9, roof + 4)
    stamp(image, ("CwwC", "sCCs", ".ss."), mid + 5, roof + 4)
    finish(image)
    if end == "away":
        bow_rail(image, hull, 14, 27, near=False)
        if moving:
            end_wake(image, lambda a: water - (2 if a > 17 else 0), phase, 25, 8)
    else:
        bow_rail(image, hull, 62, 76, near=True)
        if moving:
            end_wake(image, lambda a: round(water - min(a / 17, 1.25) ** 1.4 * 16), phase, 24, 9)
        else:
            lap(image, lambda a: round(water - (a / 17) ** 1.4 * 16) + 1, 4, 18)
    return image

SEARCHLIGHT_BACK = ("..CCCCC..", ".CwwCCCs.", "CwwCCCCss", "CwCCCCCsa", "CCCCCCssa", "CCCCCssaa", "sCCCsssaa", ".sssssaa.", "..saaaa..", ".DD...DD.", "..DDDDD..")


CAP_FRONT = ("....OOOOOO....", "..OOOOOOOOvv..", ".OOOOOOvvvvvv.", ".OOOOvvvvvvvv.", ".OvvvvvvvvvvV.", ".vvvvvvvvvvVV.", "..qqqqqqqqqq..", ".qqqqqqqqqqqq.", "..2TTTTTTTT2..",
             "..nnUnTTnUnn..", "..nnnnTTnnnn..", "..2TTTTTTTT2..", "...2TTkkTT2...", "....2TTTT2....")
CAP_BACK = ("....OOOOOO....", "..OOOOOOOOvv..", ".OOOOOOvvvvvv.", ".OOOOvvvvvvvv.", ".OvvvvvvvvvvV.", ".vvvvvvvvvvVV.", ".vvvvvvvvvVVV.", ".qqvvvvvvvVqq.", "..bqqqqqqqqb..", "..2bbbbbbbb2..", "...2TTTTTT2...")
HAIR_BACK = ("....bbbbbb....", "..bbBBBBbbbb..", "..bBBBbbbbbb..", ".bbBBbbbbbbbb.", ".nnnnnnnnnnnn.", ".bbbbbbbbbbbb.", ".bbbbbbbbbbbb.", ".bbbbbbbbbbbp.", "..bbbbbbbbpp..", "..2bbbbbbpp2..", "...2TTTTTT2...")
DRIVER_FRONT = ("....vvOOvv....", "..OvvvvvvvvV..", ".OOvvOvvvvvVV.", ".OvkvvvvvvkVV.", "OvvkvvvvvvkvVV", "OvvkVvvvvVkvVV", "TT.kVVVVVVk.TT")
SITS_BACK = ("...vvvvvvvv...", "..OvvvvvvvvV..", ".OOvvvvvvvvVV.", ".OvvvvvvvvvVV.", ".OvkvvvvvvkVV.", ".OvkvvvvvvkVV.", ".vvkVvvvvVkVV.", "..TkVVVVVVkT..", ".qVVVVqqVVVVq.", ".qVVVq..qVVVq.")


def jet_ski_from(end, moving, phase):
    """The scooter and its two boys from behind, going away from us, or from its nose, coming."""
    image = canvas(36, 64)
    mid, water = 18, 56
    up = 2 if moving else 0
    bump = 1 if phase else 0
    if end == "toward":
        # the boy behind leans out to look, then the nose, the bars and the one who drives
        rect(image, mid + 3, 17 + bump, 8, 16 - bump, "v")
        rect(image, mid + 9, 19 + bump, 2, 14 - bump, "V")
        stamp(image, BAREHEAD, mid - 1, 5 + bump)
        polygon(image, [(mid - 10, 36), (mid + 10, 36), (mid + 10, 46 - up), (mid + 2, 58), (mid - 2, 58), (mid - 10, 46 - up)], "s")
        polygon(image, [(mid, 44), (mid + 10, 42), (mid + 10, 46 - up), (mid + 2, 58), (mid, 58)], "a")
        polygon(image, [(mid - 10, 34), (mid + 10, 34), (mid + 10, 42 - up), (mid + 2, 51 - up), (mid - 2, 51 - up), (mid - 10, 42 - up)], "C")
        polygon(image, [(mid - 7, 34), (mid + 7, 34), (mid + 5, 42 - up), (mid + 1, 48 - up), (mid - 1, 48 - up), (mid - 5, 42 - up)], "w")
        for side in (-1, 1):
            for i in range(9):
                x = mid + (i + 1 if side > 0 else -i - 2)
                y = 48 - up - i
                rect(image, x, y - 2, 1, 3, "r" if side < 0 else "R")
        line(image, mid - 10, 43 - up, mid - 2, 52 - up, "D")
        line(image, mid + 9, 43 - up, mid + 1, 52 - up, "D")
        line(image, mid - 1, 52 - up, mid, 52 - up, "D")
        stamp(image, DRIVER_FRONT, mid - 7, 25 + bump)
        rect(image, mid - 9, 32 + bump, 18, 1, "k")
        stamp(image, ("..9cc9..", ".9czzc9.", "99cccc99", "999cc99s"), mid - 4, 30)
        stamp(image, CAP_FRONT, mid - 7, 12 + bump)
    else:
        polygon(image, [(mid - 5, 28), (mid + 4, 28), (mid + 9, 36), (mid + 9, 40), (mid - 10, 40), (mid - 10, 36)], "C")
        rect(image, mid - 10, 36, 20, 14, "C")
        rect(image, mid - 10, 50, 20, 12, "a")
        rect(image, mid - 10, 57, 20, 5, "d")
        rect(image, mid - 10, 49, 20, 1, "w")
        rect(image, mid - 10, 50, 20, 1, "D")
        rect(image, mid - 10, 51, 20, 2, "s")
        rect(image, mid - 9, 46, 4, 2, "r")
        rect(image, mid + 5, 46, 4, 2, "R")
        # the saddle, the step at its back and the jet's mouth
        polygon(image, [(mid - 5, 36), (mid + 4, 36), (mid + 5, 47), (mid - 6, 47)], "n")
        rect(image, mid - 5, 46, 10, 1, "D")
        rect(image, mid - 3, 53, 6, 4, "D")
        rect(image, mid - 2, 54, 4, 3, "n")
        rect(image, mid - 9, 27 + bump, 18, 1, "k")
        stamp(image, ("TT", "TT"), mid - 9, 26 + bump)
        stamp(image, ("TT", "TT"), mid + 7, 26 + bump)
        stamp(image, ("..vvvvvvvv..", "OvvvvvvvvvvV", "OvvvvvvvvvvV", "OvvvvvvvvvvV"), mid - 6, 22 + bump)
        stamp(image, CAP_BACK, mid - 7, 11 + bump)
        stamp(image, SITS_BACK, mid - 7, 33 + bump)
        stamp(image, HAIR_BACK, mid - 7, 23 + bump)
    finish(image)
    if moving:
        end_wake(image, (lambda a: water) if end == "away" else (lambda a: round(water - min(a / 12, 1.2) * 7)), phase, 17, 8 if end == "away" else 7, salt=67)
    elif end == "toward":
        lap(image, lambda a: round(water - min(a / 12, 1.2) * 7) + 1, 4, 10)
    return image


def ends(painter):
    """A vessel's cells seen from its ends: going away under way and still, then coming, two pictures each."""
    return sheet([painter(end, moving, phase) for end in ("away", "toward") for moving in (True, False) for phase in (0, 1)])


def patrol_boat_ends():
    return ends(launch_from)


def jet_ski_ends():
    return ends(jet_ski_from)


# --- the smugglers --------------------------------------------------------------------------------------

# A motor tilted up out of the water: its cowling, its leg down and back, its propeller in the air.
TILTED = (
    "..........ELLLB...", ".........ELLBBBBB.", ".........LLBBBBBSS", ".........RRRRRRRQQ", ".........BBBBBSSSD", "........SSSSSDDDD.", ".......BSSD.......", "......BSSD........", ".....BSSD.........",
    "PP..BSSD..........", ".PPBSSD...........", "..PHSD............", "..HHH.............", ".PPHPPP...........", "PP...PP...........",
)


def lancha_lancheros():
    """The smugglers' go-fast, run up on the sand: a long dark blade of a hull, two motors side by side on
    her stern and tilted up out of the surf, a console with its screen, the fuel drums and something under a
    tarp that will not lie still in the wind."""
    frames = []
    for phase in range(2):
        image = canvas(96, 48)
        hull = Hull(stern=17, bow=93, water=45, middle=25, half=7, rise=7, rake=30, stern_rake=3, close=0.35, power=1.9, under=1)
        motors = canvas(96, 48)
        # the far one first, a tone down
        for x, y, table in ((3, 10, "aadDDbpa"), (1, 20, "CsadDrpC")):
            keys = dict(zip("ELBSDRQP", table))
            keys["H"] = "D"
            one = canvas(20, 16)
            stamp(one, tuple("".join(keys.get(k, k) for k in row) for row in TILTED), 1, 1)
            over(motors, outline(one, "k"), x - 1, y - 1)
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
        over(image, motors)
        if phase:
            stamp(image, ("O", "h"), 65, 24)
        finish(image)
        frames.append(image)
    return sheet(frames)


# The cutters' boat on its davit: her bow up, a rubbed rim, dark inside, her keel in shade.
LIFEBOAT = (
    "..................tt", "tttttttttttttttttttT", "tnnnnnnnnnnnnnnnnntt", "tnnBnnnnBnnnnBnnntt.", "ttttttttttttttttttt.", "oooooooooooooooooo..", "ooooooooooooooooo...",
    ".Booooooooooo333....", "...3333333333.......",
)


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
    # the first storey: doors a person walks through
    top = cabin(image, 35, 62, 78, 29, WHITE, "asCww", deep=8, over_by=2)
    ship_door(image, 40, top + 3, 14, 26, leaf="s", dark="a", light="C")
    ship_door(image, 95, top + 3, 14, 26, leaf="s", dark="a", light="C")
    for x in range(60, 92, 9):
        stamp(image, (".dddd.", "diUiid", "dUiiid", "diiiid", "diiiid", ".dddd."), x, top + 10)
    rect(image, 58, top + 21, 34, 1, "s")
    prop(image, RING, 84, top + 20)
    # the funnel
    for x in range(46, 58):
        t = (x - 46) / 12
        for y in range(18, 32):
            key = "w" if t < 0.3 else ("C" if t < 0.7 else "s")
            if y < 22:
                key = "D" if t < 0.6 else "n"
            elif y in (24, 25, 26):
                key = band if t < 0.7 else DOWN.get(band, band)
            dot(image, x, y, key)
    rect(image, 46, 17, 12, 1, "d")
    # the bridge, its windows all along, a wing over the side
    high = cabin(image, 68, 32, 42, 18, WHITE, "asCww", deep=6, over_by=3)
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
    # aft: the orange boat hanging clear of the deck between two davits, her shadow under her
    rect(image, 13, 57, 20, 2, "n")
    prop(image, LIFEBOAT, 12, 44, edge="n")
    for post, way in ((8, 1), (32, -1)):
        rect(image, post, 36, 2, 23, "s")
        rect(image, post + 1, 37, 1, 22, "a")
        for i, y in enumerate((35, 34, 34, 34, 34, 35, 36)):
            rect(image, post + (0 if way > 0 else 1) + i * way, y, 1, 2, "s")
        rect(image, post + (0 if way > 0 else 1) + 6 * way, 37, 1, 8, "a")
    # forward: the winch
    stamp(image, ("ssssssssssss", "saaaaaaaaaad", "sddddddddddD", "saaaaaaaaaad"), 118, 55)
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
    finish(image)
    rail(image, [(x, hull.far(x) - 1) for x in range(116, 154)], 8)
    rail(image, [(x, hull.far(x) - 1) for x in range(6, 33)], 8)
    if moving:
        wake(image, 6, cutwater(hull), hull.water, 1 if siren else 0, bow=12, aft=8, fan=5)
    return image


def cutter_sheet(*looks):
    return sheet([cutter_frame(*looks, False, False, False), cutter_frame(*looks, True, False, False), cutter_frame(*looks, True, False, True), cutter_frame(*looks, True, True, True)])


def cutter():
    return cutter_sheet(CUTTER_GREY, "nDd", "aJJJ", "J")


def cutter_us():
    return cutter_sheet(WHITE, "nni", None, "o")


# --- things that never sail again: outlined in the structures' dark blue -----------------------------------

# The colours of the mud a wreck lies in, which is ground and takes no outline.
MUD = "Vhqev"


def mud_bank(image, left, right, foot, tall, salt=121):
    """The mud a dead boat has settled in, laid over the finished picture and never outlined: it is ground,
    in the mud's own tones. Its back is lit, its foot is wet, both edges step a pixel or two every few, a
    few clods lie loose outside it, and the hull throws a shadow where it goes in."""
    def step(i, at, most):
        run = at
        while run < i:
            at, run = run, run + 5 + int(noise(run, salt) * 5)
        return int(noise(at, salt + 1) * (most + 0.99))
    for x in range(left, right):
        t = (x - left + 0.5) / (right - left)
        up = round(tall * math.sin(math.pi * t) ** 0.4) - step(x, left - 9, 2)
        low = foot - step(x, left - 5, 2) - round(3 * abs(2 * t - 1) ** 4)
        top = foot - max(up, 1)
        for y in range(top, low):
            key = "V"
            if y < top + 2 and noise(x // 4, salt + 3) < 0.7:
                key = "h"
            elif noise(x // 5, y // 2, salt + 4) < 0.16:
                key = "h"
            elif y > low - 4 and noise(x // 7, salt + 5) < 0.5:
                key = "q"
            dot(image, x, y, key)
        for y in (top - 1, top - 2):
            if key_at(image, x, y) not in ".V":
                dot(image, x, y, "n" if y == top - 1 else "p")
    # where that shadow meets the open it is the hull's own line
    for y in range(foot - tall - 4, foot):
        for x in range(left, right):
            if key_at(image, x, y) == "p" and "." in (key_at(image, x - 1, y), key_at(image, x + 1, y), key_at(image, x, y - 1), key_at(image, x, y + 1)):
                dot(image, x, y, "n")
    for i in range(7):
        x = left - 4 + int(noise(i, salt + 6) * (right - left + 8))
        y = foot - 1 + int(noise(i, salt + 7) * 3)
        if y < image.height - 1 and 0 < x < image.width - 3:
            rect(image, x, y, 2 + i % 2, 1, "hV"[i % 2])


GRASS = ("..G....g.", "G.G..g.G.", ".GeG.GG..", ".veGeGe.G", "..veeveG.", "...vevv..")
SHOOT = ("...g...", "g..G..g", ".GgGgG.", "..eGe..", "g..B..g", ".GeBeG.", "...B...", "...b...", "..bBb..", ".b.b.b.")


def growing(image, rows, x, foot):
    """Something that grew up through the mud, across the hull: with its own dark line, or it would be lost."""
    piece = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(piece, rows, 1, 1)
    over(image, outline(piece, "q"), x - 1, foot - len(rows) - 1)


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
    for x in range(8, 50):
        for y in range(round(hull.centre(x)) + 1, hull.near(x)):
            if y > 57:
                key = "u" if noise(x // 6, y // 2, 133) < 0.8 else "e"
                dot(image, x, y, "9" if y in (58, round(hull.centre(x)) + 1) and noise(x // 4, 134) < 0.7 else key)
    prop(image, COOLER, 73, round(hull.centre(74)) - 4)
    side(image, hull, WHITE, "qev", boot_rows=3, strakes=0, stripe="QLK", stripe_at=3, worn=0.06, wood="sa", dirt=0.45, salt=135)
    weeds(image, hull, 8, 92, 137)
    gunwale(image, hull, cap="wCs", far=False)
    prop(image, RING, 28, hull.near(30) + 3)
    finish(image, "n")
    mud_bank(image, 2, 104, 78, 8)
    growing(image, GRASS, 13, 74)
    growing(image, SHOOT, 89, 76)
    growing(image, GRASS[2:], 60, 78)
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
    return sheet([image, finish(upper, "n")])


# A life raft in its case on the roof: an orange roll under two dark straps.
RAFT_ROLL = ("ttDttttttDtt", "ooDooooooDoo", "BBDBBBBBBDBB")


def lancha_de_pasaje():
    """The old bay launch that crossed for a peso, its stern run up on the mud and its nose down in the
    brown water, in two parts: the hull and its deck, and over it the long white cabin, its door shut and its
    windows open on the dark, a curtain or two still in them."""
    image, upper = canvas(112, 80), canvas(112, 80)
    hull = Hull(stern=4, bow=106, water=71, middle=50, half=8, rise=5, rake=12, stern_rake=2, close=0.62, under=4, tilt=-6)
    deck(image, hull, planks="nbB65", wall="8C", high=3, salt=141)
    gunwale(image, hull, cap="wCs")

    # the cabin leans with the hull, but nothing in it is cut by the lean: each window and the door stand
    # straight at their own height, and the roof, its edge and the stripe step down each at its own columns
    def lean(x):
        return round((x - 12) * 4.2 / 72)
    for x in range(12, 84):
        foot = 52 + lean(x)
        top = foot - 33
        for y in range(top, foot):
            row = y - top
            key = "w" if x < 15 else ("s" if x > 80 or row < 3 else "C")
            if row >= 30 and noise(x // 5, 142) < 0.55:
                key = "s"
            dot(upper, x, y, key)
        band = 43 + lean(x - 5)
        for row, key in enumerate("lKK"):
            dot(upper, x, band + row, key)
    for k, x in enumerate((16, 29, 42, 55)):
        y = 25 + lean(x + 5)
        rect(upper, x, y, 10, 13, "8")
        rect(upper, x + 1, y + 1, 8, 11, "n")
        rect(upper, x, y + 12, 10, 1, "s")
        if k in (0, 2):
            rect(upper, x + 1, y + 1, 4, 11, "E")
            rect(upper, x + 3, y + 1, 1, 11, "F")
            rect(upper, x + 1, y + 11, 4, 1, "F")
        else:
            rect(upper, x + 1, y + 9, 8, 3, "p")
            rect(upper, x + 1, y + 9, 8, 1, "b")
    y = 52 + lean(74) - 27
    rect(upper, 67, y, 16, 27, "K")
    ship_door(upper, 68, y + 1, 14, 26, leaf="8", dark="7", light="9")
    # the roof, rusting through in patches
    for x in range(9, 87):
        over_top = 19 + lean(x + 6)
        for row in range(9):
            key = "l" if row == 0 else ("L" if row < 5 else ("K" if row < 7 else "J"))
            if row == 0 and not 10 <= x < 86:
                continue
            if x > 81 and key in "lL":
                key = "K"
            y = over_top - 8 + row + (lean(x + 1) - lean(x + 6) if row > 6 else 0)
            dot(upper, x, y, key)
    for x, row, wide in ((17, 5, 7), (49, 2, 9), (51, 3, 5), (66, 4, 8), (62, 6, 4), (78, 1, 5)):
        for i in range(wide):
            dot(upper, x + i, 11 + lean(x + i + 6) + row, "3" if i < wide - 2 else "b")
    prop(upper, RING, 44, 25 + lean(48) + 14)
    # what the roof carries: two rafts in their cases, and the lamp
    for x in (21, 36):
        stamp(upper, RAFT_ROLL, x, 8 + lean(x + 6))
    stamp(upper, (".ss.", "syys", "saas", ".dd."), 73, 7 + lean(79))
    side(image, hull, WHITE, "nJK", boot_rows=5, strakes=2, stripe="rR", stripe_at=3, worn=0.1, wood="3b", dirt=0.5, salt=145)
    weeds(image, hull, 40, 98, 147)
    gunwale(image, hull, cap="wCs", far=False)
    for x in (22, 46, 68):
        line(image, x + 2, hull.near(x) + 1, x + 2, hull.near(x) + 4, "t")
        stamp(image, TIRE, x, hull.near(x) + 5)
    finish(image, "n")
    rail(image, [(x, hull.far(x) - 1) for x in range(86, 107)], 8, bars="sa", top="n")
    mud_bank(image, 1, 74, 78, 13, salt=148)
    mud_bank(image, 62, 110, 79, 5, salt=149)
    growing(image, GRASS, 5, 72)
    growing(image, GRASS[2:], 52, 76)
    growing(image, SHOOT, 97, 78)
    return sheet([image, finish(upper, "n")])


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
    # the stem, still whole, and the keel it grows from: two lengths scarfed together, its after end broken
    timber(image, [(66, 47), (86, 42), (84, 8)], 7, 3, "6Bb")
    for x, y in ((73, 44), (79, 36), (83, 24)):
        dot(image, x, y, "n")
    for x in range(7, 73):
        ragged = max(0, (0, 3, 1, 2, 0)[(x - 7) % 5] - (x - 7) // 3) if x < 14 else 0
        # where the ground has come up over it
        buried = max(round(3 * math.sin(math.pi * clamp((x - 20) / 13))), round(4 * math.sin(math.pi * clamp((x - 46) / 16))), 0)
        for row in range(ragged, 6 - buried):
            key = "6" if row == ragged else ("B" if row < 3 else "b")
            dot(image, x, 43 + row, key)
        if buried:
            dot(image, x, 49 - buried, "p")
    for x in (30, 57):
        line(image, x, 43, x + 5, 47, "p")
    for x in (25, 39, 52):
        dot(image, x, 45, "n")
    # what else came in
    net_heap(image, 64, 55, 16, 9, salt=155)
    stamp(image, ("...DD...", "..oooo..", ".tooooo3", "toooooo3", "wwwwwwss", "wwwwwwss", "ooooooB3", ".oooooB.", "..oBBB.."), 79, 44)
    stamp(image, ("..tttttttttttttt", ".6666n666666666b", "66BB66666BBB66bb", "BBBBBBBBBB......"), 20, 53)
    stamp(image, ("55555555555.", "t66666n6666.", "6BB666666BB6", ".....bbbbbbb"), 42, 55)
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

# Each board's seam, body, grain and lit edge: near enough to each other to be one floor.
BOARDS = ("b6Bt", "b6Bt", "b66t", "bB66", "b3B6")
# How far a dock stands over the water: its near piles show that much under its beam.
PILE_WIDE = 5


def pile(image, x, head, foot, wide=PILE_WIDE):
    """A pile driven in the bottom, its top sawn flat, dark and green where the tide reaches."""
    for y in range(head, foot):
        wet = y > foot - 7
        for dx in range(wide):
            key = "6" if dx == 0 else ("b" if dx >= wide - 2 else "B")
            if wet:
                key = {"6": "b", "B": "b", "b": "p"}[key]
            if y == foot - 7 and dx % 3 != 1:
                key = "v"
            dot(image, x + dx, y, key)
    rect(image, x, head, wide, 2, "t")
    rect(image, x + wide - 1, head, 1, 2, "6")
    rect(image, x + 1, head + 1, 2, 1, "6")


def pile_ripple(image, x, foot, wide=PILE_WIDE):
    """The ring a pile stands in, in place of the line under it: it goes on down, the picture does not."""
    rect(image, x - 1, foot, wide + 2, 1, "z")
    rect(image, x, foot, 2, 1, "C")
    rect(image, x + 1, foot + 1, wide - 1, 1, "z")


def plank_key(board, along, across, last, salt):
    """The colour inside a board at `along` its length and `across` its width: lit edge first, seam last."""
    seam, body, grain, lit = BOARDS[int(noise(board, salt) * len(BOARDS))]
    if across == 0:
        return lit
    if across == last:
        return seam
    return grain if noise(board, across, along // 7, salt + 3) < 0.14 else body


def pier(width, height, land, first, far_row, near_row, foot, piles, missing=(), west=False, salt=161):
    """A dock on piles that runs `width` px out over the water: a floor of boards laid across it, a dark beam
    along its near edge, and piles only where there is water under it (`land` px of it lie ashore). East is
    to the right; `west` lays the same dock the other way, lit from the same side."""
    image = canvas(width, height)

    def at(along, wide=1):
        return width - along - wide if west else along
    for along in piles:
        pile(image, at(along + 1, PILE_WIDE), far_row - 4, far_row + 4)
    # the two bearers one sees through a gap
    end = max(piles) + PILE_WIDE
    for y in (far_row + 5, near_row - 8):
        rect(image, at(first, end - first), y, end - first, 2, "b")
        rect(image, at(first, end - first), y + 2, end - first, 1, "p")
    for board in range((end - first) // 6 + 1):
        along = first + board * 6
        if board in missing:
            continue
        a, b = int(noise(board, salt + 1) * 2), int(noise(board, salt + 2) * 2)
        left = at(along, 6)
        for y in range(far_row + a, near_row + b):
            for dx in range(6):
                dot(image, left + dx, y, plank_key(board, y, dx, 5, salt))
        for y in (far_row + 3, near_row - 4):
            dot(image, left + 2, y, "b")
    # the beam under the near ends
    long = 6 * ((end - first) // 6 + 1)
    for dx in range(long):
        x = at(first, long) + dx
        for y in range(near_row, near_row + 5):
            if y == near_row and key_at(image, x, y) != ".":
                continue
            dot(image, x, y, "b" if y < near_row + 2 else "p")
    for along in piles:
        pile(image, at(along, PILE_WIDE), near_row - 3, foot)
    return image, at


def hung_tire(image, x, y):
    line(image, x + 2, y - 3, x + 2, y, "t")
    stamp(image, TIRE, x, y)


def pescadores(west):
    image, at = pier(128, 54, 50, 3, 9, 33, 52, (61, 89, 116), missing=(5, 11, 12), west=west)
    for along in (75, 103):
        hung_tire(image, at(along, 6), 37)
    laid(image, COIL_PALE, at(20, 13), 17, "p")
    prop(image, CRATE, at(49, 10), 12, "p")
    image = finish(image, "n")
    for along in (61, 89, 116):
        pile_ripple(image, at(along, PILE_WIDE), 52)
    return image


def muelle_pescadores():
    """The village dock: a run of odd boards on piles out over the bay, with the tires the boats lean on."""
    return pescadores(False)


def muelle_pescadores_oeste():
    """The same dock where the bay lies to the west."""
    return pescadores(True)


def faro(west):
    image, at = pier(64, 48, 26, 2, 9, 30, 46, (31, 55), missing=(6,), west=west, salt=171)
    hung_tire(image, at(43, 6), 34)
    prop(image, BUCKET, at(11, 9), 14, "b")
    image = finish(image, "n")
    for along in (31, 55):
        pile_ripple(image, at(along, PILE_WIDE), 46)
    return image


def muelle_faro():
    """The lighthouse's little dock, out over the water to the east."""
    return faro(False)


def muelle_faro_oeste():
    """The same dock out over the water to the west."""
    return faro(True)


def pier_across(north):
    """The lighthouse's dock seen along its length: boards laid across between two rows of piles that stand
    outside them. Its far end is over the water when the sea lies north; when it lies south its near end is,
    and shows the face of its beams with a tire hung on it."""
    image = canvas(40, 68)
    left, right, top = 7, 33, 6
    boards = 8 if north else 8
    low = top + boards * 6
    gone = 2 if north else 5
    # the bearers one sees through the gap
    for x in (12, 25):
        rect(image, x, top + 2, 3, low - top - 2, "b")
        rect(image, x + 2, top + 2, 1, low - top - 2, "p")
    beside = (4, 26) if north else (30,)
    for y in beside:
        pile(image, 3, y, y + 15, 4)
        pile(image, 33, y, y + 15, 4)
    for board in range(boards):
        if board == gone:
            continue
        a, b = int(noise(board, 174) * 2), int(noise(board, 175) * 2)
        y = top + board * 6
        for x in range(left + a, right - b):
            for dy in range(6):
                dot(image, x, y + dy, plank_key(board, x, dy, 5, 173))
        for x in (left + 3, right - 5):
            dot(image, x, y + 2, "b")
    if north:
        rect(image, left + 1, low, right - left - 2, 3, "b")
        rect(image, left + 1, low + 2, right - left - 2, 1, "p")
    else:
        rect(image, left, low, right - left, 3, "b")
        rect(image, left, low + 3, right - left, 5, "p")
        hung_tire(image, 17, low + 3)
        pile(image, 5, low - 3, 66)
        pile(image, 30, low - 3, 66)
    prop(image, BUCKET, 20, 34 if north else 12, "b")
    image = finish(image, "n")
    for y in beside:
        rect(image, 2, y + 15, 5, 1, "z")
        rect(image, 33, y + 15, 5, 1, "z")
    if not north:
        pile_ripple(image, 5, 66)
        pile_ripple(image, 30, 66)
    return image


def muelle_faro_sur():
    """The lighthouse's dock where the water lies south of it."""
    return pier_across(False)


def muelle_faro_norte():
    """The lighthouse's dock where the water lies north of it."""
    return pier_across(True)


# --- in the air -------------------------------------------------------------------------------------------------

def avioneta_frame(phase):
    """The patrol plane from the side and a little above: a white high-winged twin with one orange band.
    Its long wing lies across its back, the near half coming at us over its side and the far half going away."""
    image = canvas(96, 64)
    # the far half of the wing and of the tailplane, a tone down, with the far motor out ahead of it
    polygon(image, [(45, 24), (57, 24), (59, 7), (50, 7)], "s")
    rect(image, 50, 7, 9, 3, "B")
    rect(image, 57, 13, 8, 4, "a")
    rect(image, 57, 13, 8, 1, "s")
    polygon(image, [(9, 27), (17, 27), (17, 21), (12, 21)], "s")
    # the body: round, lit along its back, its belly in shade
    for x in range(8, 90):
        t = (x - 8) / 82
        up = 6.5 * clamp(t / 0.34) ** 0.6 if t < 0.5 else 6.5 * math.sqrt(clamp(1 - ((t - 0.5) / 0.5) ** 3))
        down = 7.5 * clamp(t / 0.42) ** 1.1 if t < 0.5 else 7.5 * math.sqrt(clamp(1 - ((t - 0.5) / 0.5) ** 2.6))
        top, low = 29 - round(up), 29 + round(down)
        for y in range(top, low + 1):
            v = (y - top) / max(low - top, 1)
            key = "w" if v < 0.36 else ("C" if v < 0.7 else "s")
            if 24 <= x <= 31:
                key = "t" if v < 0.2 else ("o" if v < 0.7 else "B")
            dot(image, x, y, key)
    # the fin, swept, with its orange tip
    polygon(image, [(3, 10), (11, 10), (25, 26), (9, 29)], "C")
    polygon(image, [(3, 10), (6, 10), (14, 28), (9, 29)], "w")
    for y in range(10, 15):
        for x in range(1, 16):
            if key_at(image, x, y) in "wC":
                dot(image, x, y, "t" if y == 10 else "o")
    line(image, 18, 19, 21, 26, "s")
    # the glass in front, and the cabin's windows on both sides of the wing
    polygon(image, [(68, 24), (77, 24), (84, 29), (68, 29)], "i")
    line(image, 69, 25, 71, 25, "U")
    line(image, 69, 26, 70, 26, "U")
    line(image, 75, 24, 78, 28, "C")
    for x in (36, 60):
        rect(image, x, 26, 4, 4, "i")
        rect(image, x, 26, 2, 1, "U")
    # the near half of the tailplane
    polygon(image, [(8, 30), (18, 30), (12, 40), (4, 40)], "w")
    polygon(image, [(14, 30), (18, 30), (12, 40), (9, 40)], "C")
    rect(image, 4, 39, 8, 1, "s")
    rect(image, 8, 29, 11, 1, "a")
    # the near half of the wing: its root and its shadow on the body, then the long blade itself
    polygon(image, [(41, 24), (59, 24), (56, 32), (39, 32)], "s")
    polygon(image, [(44, 24), (56, 24), (50, 54), (41, 54)], "w")
    polygon(image, [(44, 24), (48, 24), (45, 54), (41, 54)], "C")
    line(image, 47, 26, 45, 47, "s")
    for y in range(48, 54):
        for x in range(38, 54):
            if key_at(image, x, y) != ".":
                dot(image, x, y, "t" if y == 48 else ("B" if x < 43 or y == 53 else "o"))
    rect(image, 44, 23, 13, 1, "a")
    # the near motor: a barrel out ahead of the wing
    rect(image, 50, 37, 15, 6, "C")
    rect(image, 50, 37, 15, 2, "w")
    rect(image, 50, 41, 15, 2, "s")
    rect(image, 63, 37, 2, 6, "a")
    rect(image, 48, 42, 14, 1, "a")
    finish(image, "n")
    # the propellers: a blade across, then the disc it leaves
    for x, y, tall in ((66, 40, 11), (66, 15, 9)):
        blade(image, x, y, tall, phase)
    return image


def blade(image, x, y, tall, phase):
    """A propeller edge on: a thin upright disc of light, or the blade itself standing in it."""
    piece = canvas(5, tall + 2)
    for i in range(tall):
        lit = "C" if phase else ("d" if abs(i - tall // 2) > 1 else "D")
        dot(piece, 1, 1 + i, lit)
        if 1 <= i < tall - 1:
            dot(piece, 2, 1 + i, "w" if phase and i < tall // 2 else ("s" if phase else "D"))
    outline(piece, "n")
    over(image, piece, x - 1, y - 1 - tall // 2)
    dot(image, x + 1, y, "o")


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
    stamp(image, ("TTrTTTTTTTTTTrT5", "ttrttttttttttrt6", "66r6666666666r66", "bbpbbbbbbbbbbpbb", "ttrttttttttttrt6", "66r6666666666r6B", "bbpbbbbbbbbbbpbb", "ttrttttttttttrt6",
        "66r6666666666r6B", "BBpBBBBBBBBBBpBB"), 12, 43)
    finish(image, "n")
    for x0, x1 in ((3, 13), (13, 17), (26, 22), (36, 26)):
        rope(image, [(x0, 23), (x1, 42)], "n")
    return image


def dron_frame(phase):
    """A quadcopter from in front and a little above: a small white box on four thin arms, and a rotor at the
    end of each, a disc of light in one frame and a short blade across it in the other."""
    image = canvas(32, 20)
    rotors = ((7, 2), (24, 2), (5, 12), (26, 12))
    stamp(image, (".wwwwww.", "wwwwwwCs", "wCCCCCCs", "wCCCCCss", "Csssssss"), 12, 6)
    stamp(image, ("DD", "DU"), 15, 11)
    for x, y in rotors:
        if phase:
            rect(image, x - 2, y, 5, 2, "s")
            dot(image, x - 2, y, "C")
        else:
            rect(image, x - 4, y, 9, 1, "C")
            rect(image, x - 3, y + 1, 7, 1, "C")
            dot(image, x - 2, y, "w")
    finish(image, "n")
    # the arms are one line each, in the outline's own colour
    for (x, y), (bx, by) in zip(rotors, ((12, 6), (19, 6), (12, 9), (19, 9))):
        line(image, x, y + (2 if y < 6 else -1), bx, by, "n")
    stamp(image, ("rR",), 15, 6)
    return image


def dron():
    return sheet([dron_frame(0), dron_frame(1)])


# What a picture may show at its edge without an outline: foam, mud and thin steel rails (docs/ART_RULES.md: no
# line on the water or the ground; and a bar one pixel thick has no room for one on each side). By picture, the
# rows of its frame and the colours there; the recipes, check.py and the game's art tests say the same.
RAIL = "Ca"
LOOSE = {
    "creatures/jet_ski": ((31, 43, FOAM),), "creatures/patrol_boat": ((24, 34, RAIL), (58, 69, FOAM)),
    "creatures/jet_ski_ends": ((39, 57, FOAM),), "creatures/patrol_boat_ends": ((5, 27, RAIL), (56, 97, FOAM)),
    "creatures/cutter": ((38, 49, RAIL), (74, 87, FOAM)), "creatures/cutter_us": ((38, 49, RAIL), (74, 87, FOAM)),
    "creatures/esquife": ((30, 32, FOAM),), "creatures/bote_familia": ((42, 44, FOAM),),
    "structures/lancha_turistica": ((65, 79, MUD),), "structures/lancha_de_pasaje": ((33, 46, "sa"), (66, 79, MUD)),
    "structures/muelle_faro": ((46, 47, FOAM),), "structures/muelle_faro_oeste": ((46, 47, FOAM),),
    "structures/muelle_faro_sur": ((45, 45, FOAM), (66, 67, FOAM)), "structures/muelle_faro_norte": ((19, 19, FOAM), (41, 41, FOAM)),
    "structures/muelle_pescadores": ((52, 53, FOAM),), "structures/muelle_pescadores_oeste": ((52, 53, FOAM),),
}

PICTURES = {
    "creatures/fishing_boat": fishing_boat, "creatures/bote_del_68": bote_del_68, "creatures/wreck": lancha_varada, "creatures/esquife": esquife,
    "creatures/bote_remos": bote_remos, "creatures/bote_familia": bote_familia,
    "creatures/patrol_boat": patrol_boat, "creatures/patrol_boat_ends": patrol_boat_ends, "creatures/jet_ski_ends": jet_ski_ends, "creatures/dinghy": dinghy, "creatures/jet_ski": jet_ski, "creatures/lancha_lancheros": lancha_lancheros,
    "creatures/cutter": cutter, "creatures/cutter_us": cutter_us,
    "structures/lancha_turistica": lancha_turistica, "structures/lancha_de_pasaje": lancha_de_pasaje, "structures/campo_de_restos": campo_de_restos,
    "structures/muelle_pescadores": muelle_pescadores, "structures/muelle_pescadores_oeste": muelle_pescadores_oeste, "structures/muelle_faro": muelle_faro,
    "structures/muelle_faro_oeste": muelle_faro_oeste, "structures/muelle_faro_sur": muelle_faro_sur, "structures/muelle_faro_norte": muelle_faro_norte,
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
