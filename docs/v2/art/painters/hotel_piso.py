"""Paints the ground the hotel of v2 stands on (docs/v2/art/hotel-piso.md): the paved ground and its edges, the
causeway, the pool and its light, the stage with its bulbs, the loudspeaker and the arch over the road.

It gives `hotel.py` its floor (`floor`), what stands on it (`things`) and what shines (`lights`), so every board of the
hotel has them. The paving is laid from the very tiles it writes, by the masks the game asks for (scripts/art/
terrain_art.gd), so a board shows what the game will show.

Usage: python3 -I docs/v2/art/painters/hotel_piso.py     (it takes no arguments)
"""
import functools
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import png  # noqa: E402
import terrain  # noqa: E402
from paint import RGBA, canvas, dot, key_at, line, noise, outline, over, polygon, rect, soft_noise, stamp  # noqa: E402

T = 16
FILL = 64
NW, NE, SW, SE = terrain.NW, terrain.NE, terrain.SW, terrain.SE
N, E, S, W = terrain.LINK_N, terrain.LINK_E, terrain.LINK_S, terrain.LINK_W
STEP = {N: (0, -1), E: (1, 0), S: (0, 1), W: (-1, 0)}
CORNERS = {NW: (N, W), NE: (N, E), SW: (S, W), SE: (S, E)}
## The key colour that stands for the paving on its tiles, as every ground has one (tools/art/ground.py FILL_KEYS). No
## terrain sheet of the game uses it.
KEY = "U"
## The cells of the map that are PAVED, and those that are water.
PAVED = "=_HrmQtZG"
WATER = "~-pkA"


# ---- what the paving is made of

## The bits of coral and shell cast in the slabs, in the slab's own tones and the palest of the coral's.
FOSSILS = (("F..", ".FF"), ("4F", "F."), ("FF",), (".4", "4F"), ("F4",))


def paving(second):
    """Slabs of pale concrete a metre wide, with the odd bit of coral stone in them. The joints are broken lines a tone
    under the slab, so that sixty slabs in a row are a road and not a grid. The second look is the same road where the
    wind leaves sand on it and one slab has cracked."""
    image = canvas(FILL, FILL, "E")
    for i in range(16):
        x, y = i % 4 * T, i // 4 * T
        for k in range(T):
            if noise(i, k // 3, 1) < 0.86:
                dot(image, x + 15, y + k, "F")
            if noise(i, k // 3, 2) < 0.86:
                dot(image, x + k, y + 15, "F")
        for k in range(1, 6):
            if noise(i, k, 3) < 0.45:
                dot(image, x + k + 1, y, "4")
        for k in range(1 + (noise(i, 4) < 0.5)):
            shape = FOSSILS[int(noise(i, k, 5) * len(FOSSILS))]
            stamp(image, shape, x + 3 + int(noise(i, k, 6) * 9), y + 3 + int(noise(i, k, 7) * 9))
    if second:
        for i in range(120):
            x, y = int(noise(i, 11) * FILL), int(noise(i, 12) * FILL)
            if soft_noise(x, y, 16, 13, FILL) > 0.52:
                stamp(image, ("4S",) if i % 3 else ("4",), x, y, True)
        line(image, 33, 20, 36, 23, "F")
        line(image, 36, 23, 37, 27, "F")
        line(image, 37, 27, 42, 30, "F")
    return image


@functools.lru_cache(maxsize=None)
def fill(second):
    return paving(second)


@functools.lru_cache(maxsize=None)
def second_at(x, y):
    """Where the second look lies, as ground.gdshader spreads it: broad soft patches."""
    return int(soft_noise(x, y, 88, 211) + soft_noise(x, y, 26, 212) * 0.35 > 0.88)


# ---- its tiles

## A kerb's stones are 8 px long; which of them has lost its whitewash, by its place in the cell.
BARE = {(N, 1), (S, 0)}


def sides_of(mask, links):
    """The sides across which a tile of this corner mask and these links meets more paving: the two together say all of
    it, so a tile can be drawn to its cell's edge where no paving is, and run on where there is."""
    found = links
    for side, corners in terrain.SIDE_CORNERS.items():
        if mask & corners:
            found |= side
    return found


def kerb(side, k):
    """The kerb at step k along a side, from outside in: its whitewashed top, then its shade toward the slabs (north and
    west, which the light leaves dark) or its lit front (south and east) with the edge that falls to the ground."""
    top = "E" if k % 8 == 7 or (side, k // 8) in BARE and k % 8 in (3, 4, 5) else "w"
    if side in (N, W):
        return top, "F"
    return "d", "F" if k % 8 == 7 else "1", top


@functools.lru_cache(maxsize=None)
def tile(mask, links):
    """One cell of paving, KEY where the fill goes: a side with no paving beyond it has its kerb on the cell's edge."""
    sides = sides_of(mask, links)
    image = canvas(T, T, KEY)
    for k in range(T):
        if not sides & W:
            stamp(image, ["".join(kerb(W, k))], 0, k)
        if not sides & N:
            for y, key in enumerate(kerb(N, k)):
                if y == 0 or k > 0 or sides & W:
                    dot(image, k, y, key)
    for k in range(T):
        if not sides & E:
            stamp(image, ["".join(reversed(kerb(E, k)))], T - 3, k)
        if not sides & S:
            for y, key in enumerate(kerb(S, k)):
                if y == 0 or k < T - 1 or sides & E:
                    dot(image, k, T - 1 - y, key)
    if not sides & E and not sides & N:
        stamp(image, ("ww.", "www"), T - 3, 0)
    if not sides & W and not sides & S:
        stamp(image, ("ww", "w1", ".d"), 0, T - 3)
    if not sides & E and not sides & S:
        stamp(image, ("w1d", "11d", "dd."), T - 3, T - 3)
    for x, y, gone in ((0, 0, not sides & (N | W)), (T - 1, 0, not sides & (N | E)), (0, T - 1, not sides & (S | W)),
                       (T - 1, T - 1, not sides & (S | E))):
        if gone:
            dot(image, x, y, ".")
    inner_corners(image, mask, sides)
    return image


## Where two sides run on but the cell between them is not paved, the kerbs of the two neighbours meet in a corner.
INNER = {NW: ("ww", "wF"), NE: ("w1d", "ww1", "FFw"), SW: ("Fww", "w11", "w1d"), SE: ("www", "w11", "w1d")}


def inner_corners(image, mask, sides):
    for corner, (a, b) in CORNERS.items():
        if not mask & corner and sides & a and sides & b:
            rows = INNER[corner]
            stamp(image, rows, T - len(rows[0]) if b == E else 0, T - len(rows) if a == S else 0)


## What the sea shows of the causeway, on the cells of water beside it: its side of rough stones where the paving is to
## the north, a sliver of it in shade where it is to the west, and the foam that comes and goes along it.
FOAM_FRAMES = 8
STONES = ("FEFFdqFEFFFdqFFd", "FFadqdFFFaadqaFa", "adddqdaaddDdqdad", "qddqqqddDqqqqddq", "nqnnnqnnnqnnnnqn")


@functools.lru_cache(maxsize=None)
def foot(paved_sides, frame):
    """The cell of water that has paving across `paved_sides`, at a frame of the shore's own eight."""
    image = canvas(T, T)

    def wash(k):
        return (0, 1, 2, 1)[(frame // 2 + int(noise(k // 4, 61) * 3)) % 4]
    for k in range(T):
        out = wash(k)
        if paved_sides & S:
            dot(image, k, T - 1, "w")
            dot(image, k, T - 2, "x" if out else ".")
            dot(image, k, T - 3, "x" if out > 1 and k % 4 < 2 else ".")
        if paved_sides & E:
            dot(image, T - 1, k, "w")
            dot(image, T - 2, k, "x" if out else ".")
            dot(image, T - 3, k, "x" if out > 1 and k % 4 < 2 else ".")
        if paved_sides & W:
            stamp(image, ("dqw" if k % 5 else "qnw",), 0, k)
            dot(image, 3, k, "w" if out > 1 else ("x" if out else "."))
            dot(image, 4, k, "x" if out > 1 else ".")
    if paved_sides & N:
        stamp(image, STONES, 0, 0)
        for k in range(T):
            out = wash(k + 3)
            dot(image, k, 5, "w")
            dot(image, k, 6, "w" if out > 1 else ("x" if out else "."))
            dot(image, k, 7, "x" if out > 1 and k % 5 else ".")
    return image


# ---- laying it as the game does

def paved_at(hotel, x, y):
    return hotel.glyph(x, y) in PAVED


@functools.lru_cache(maxsize=None)
def paved_sides(x, y):
    import hotel
    return sum(side for side, (dx, dy) in STEP.items() if paved_at(hotel, x + dx, y + dy))


@functools.lru_cache(maxsize=None)
def looks(x, y):
    """The corner mask and the links of a paved cell, as TerrainArt.corner_mask and links give them."""
    import hotel
    sides, mask = paved_sides(x, y), 0
    for corner, (a, b) in CORNERS.items():
        if sides & a and sides & b and paved_at(hotel, x + STEP[b][0], y + STEP[a][1]):
            mask |= corner
    return mask, sum(side for side, both in terrain.SIDE_CORNERS.items() if sides & side and not mask & both)


@functools.lru_cache(maxsize=None)
def laid(x, y):
    """The finished cell at x, y of the map."""
    out, shape = png.blank(T, T), tile(*looks(x, y))
    for yy in range(T):
        for xx in range(T):
            pixel = shape.get(xx, yy)
            if pixel == RGBA[KEY]:
                at = x * T + xx, y * T + yy
                pixel = fill(second_at(*at)).get(at[0] % FILL, at[1] % FILL)
            out.set(xx, yy, pixel)
    return out


# ---- the pool

## The picture lies half a cell over the rim on every side, so its coping covers the rim's inner kerb.
POOL_AT = (11 * T + 8, 18 * T + 8)
POOL_SIZE = (10 * T, 5 * T)
## The water in it, from the picture's corner: the middle nine cells by four, less the coping.
BASIN = (8, 8, 144, 64)
WALL = 13
POOL_FRAMES = 4


## The slow net of light a still pool throws on its floor: the seams between cells of about this size.
NET = (19, 13)


def threads(x, y, frame):
    """How near a point is to that net, 0 on a thread, and to where three threads meet. Every cell's middle goes round
    a small circle in the four frames, so the net breathes and comes back."""
    turn = frame / POOL_FRAMES * math.tau
    cx, cy = x // NET[0], y // NET[1]
    near = []
    for iy in range(cy - 2, cy + 3):
        for ix in range(cx - 2, cx + 3):
            phase = turn + noise(ix, iy, 33) * math.tau
            px = (ix + 0.2 + noise(ix, iy, 31) * 0.6) * NET[0] + math.cos(phase) * 1.8
            py = (iy + 0.2 + noise(ix, iy, 32) * 0.6) * NET[1] + math.sin(phase) * 1.4
            near.append(math.hypot(x - px, (y - py) * 1.3))
    near.sort()
    return near[1] - near[0], near[2] - near[0]


def pool_floor(x, y, frame):
    """The tiles of the floor through still water: x, y from the basin's corner."""
    sway = round(math.sin((y + frame * 4) / 16 * math.tau) * 0.7)
    joint = (x + sway) % 8 == 0 or (y + round(math.sin((x + frame * 4) / 16 * math.tau) * 0.6)) % 8 == 5
    thread, knot = threads(x, y, frame)
    if knot < 1.3:
        return "w"
    if knot < 3.4 and thread < 1.5:
        return "C"
    if thread < 1.5:
        return "x"
    return "c" if joint else "z"


@functools.lru_cache(maxsize=None)
def pool(frame=0):
    """The pool by day: the slabs of the rim's inner half, the coping, the wall under the north side and the water."""
    image = canvas(*POOL_SIZE)
    for y in range(image.height):
        for x in range(image.width):
            at = POOL_AT[0] + x, POOL_AT[1] + y
            image.set(x, y, fill(0).get(at[0] % FILL, at[1] % FILL))
    bx, by, bw, bh = BASIN
    # the coping: white stone round a row of small turquoise tiles
    rect(image, bx - 4, by - 4, bw + 8, bh + 8, "w")
    for y in range(-3, bh + 3):
        for x in range(-3, bw + 3):
            if not 0 <= x < bw or not 0 <= y < bh:
                along = x if not 0 <= y < bh else y
                dot(image, bx + x, by + y, "Q" if along % 4 == 3 else "X")
    rect(image, bx - 1, by - 1, bw + 2, bh + 2, "w")
    rect(image, bx - 4, by + bh + 4, bw + 8, 1, "F")
    for y in range(bh):
        for x in range(bw):
            if y < WALL:
                key = "N" if y < 2 else ("c" if (x % 8 == 0 or y % 4 == 1) else "Q")
                if y == 2:
                    key = "C"
            else:
                key = pool_floor(x, y, frame)
                if (x < 4 or y < WALL + 3) and key in "zxw":
                    key = "Y"
            dot(image, bx + x, by + y, key)
    steps(image, bx + bw, by + bh)
    ladder(image, bx + 104, by - 9)
    return image


## Where the two lamps of the pool are, in the wall under the ladder's side, from the basin's corner.
LAMPS = ((36, 8), (108, 8))


@functools.lru_cache(maxsize=None)
def pool_lit(frame=0):
    """The pool by night, drawn by its own light: the brightest by the two lamps in its north wall, a tone down with
    every step away from them. Its coping is the day's, and gets no light but the night's."""
    image, night = pool(frame).copy(), canvas(*POOL_SIZE)
    bx, by, bw, bh = BASIN
    down = {"w": "z", "C": "x", "z": "Y", "x": "X", "Y": "Q", "c": "N", "X": "N", "Q": "L", "N": "K"}
    for y in range(bh):
        for x in range(bw):
            key = key_at(image, bx + x, by + y)
            far = min(math.hypot((x - lx) * 0.8, (y - ly) * 1.05) for lx, ly in LAMPS)
            if key in "zxYcXQNwC":
                if far > 27 + (noise(x // 4, y // 3, 36) - 0.5) * 5:
                    key = down.get(key, key)
                elif far < 13 and y >= WALL and key in "zcY":
                    key = {"z": "x", "c": "Y", "Y": "x"}[key]
                elif y < WALL and far < 7:
                    key = {"Q": "x", "c": "z", "N": "Y"}.get(key, key)
            dot(night, bx + x, by + y, key)
    for lx, ly in LAMPS:
        stamp(night, (".xxxx.", "xwwwwx", "xwwwwx", ".xxxx."), bx + lx - 3, by + ly - 2)
    ladder(night, bx + 104, by - 9)
    for y in range(by):
        for x in range(POOL_SIZE[0]):
            night.set(x, y, RGBA["."])
    return night


def steps(image, x1, y1):
    """Three round steps down into the pool from the corner at x1, y1, by the walk to the stage."""
    for y in range(-24, 0):
        for x in range(-30, 0):
            far = math.hypot((x + 0.5) / 30, (y + 0.5) / 24) * 3
            if far < 3:
                part = far % 1
                key = "w" if part > 0.86 else ("c" if part < 0.16 and far > 1 else "x")
                dot(image, x1 + x, y1 + y, key)


def ladder(image, x, y):
    """A steel ladder on the north side: two rails that rise over the coping and three rungs under the water."""
    for rung in (13, 17, 21):
        rect(image, x + 1, y + rung, 8, 1, "C")
        rect(image, x + 1, y + rung + 1, 8, 1, "9")
    for rail in (0, 8):
        rect(image, x + rail, y, 2, 24, "w")
        rect(image, x + rail + 1, y + 1, 1, 23, "a")
        dot(image, x + rail, y, "C")
        for k in range(12, 24):
            dot(image, x + rail, y + k, "C")
            dot(image, x + rail + 1, y + k, "9")
        dot(image, x + rail + 2, y + 9, "F")


# ---- the lobby's floor

## The porch of the main building, sixteen cells by three, less its kerb.
LOBBY_AT = (30 * T, 20 * T)
LOBBY_SIZE = (16 * T, 3 * T - 3)


@functools.lru_cache(maxsize=None)
def lobby():
    """The lobby's floor: pale tiles half a metre wide, polished, with a small turquoise lozenge where four of them meet
    and a border of the hotel's colour round it, as the old houses have it."""
    wide, tall = LOBBY_SIZE
    image = canvas(wide, tall, "E")
    for y in range(tall):
        for x in range(wide):
            edge = min(x, wide - 1 - x, y, tall - 1 - y)
            if edge in (0, 6):
                key = "F"
            elif edge < 6:
                along = x if min(y, tall - 1 - y) == edge else y
                key = "X" if edge in (2, 3) and along % 6 in (1, 2, 3) and not (edge == 3 and along % 6 != 2) else "1"
            else:
                u, v = (x - 8) % 16, (y - 6) % 16
                far = min(u, 16 - u) + min(v, 16 - v)
                key = "X" if far <= 1 else ("F" if far == 2 or u == 8 and v % 4 != 1 or v == 8 and u % 4 != 1 else "E")
            dot(image, x, y, key)
    return image


# ---- the stage

STAGE_AT = (23 * T, 21 * T)


@functools.lru_cache(maxsize=None)
def stage():
    """A low platform of varnished boards on the paving: the hotel's colour round it, and the varnish gone where whoever
    sings has always stood."""
    image = canvas(4 * T, 2 * T)
    rect(image, 0, 0, 64, 29, "w")
    rect(image, 1, 1, 62, 27, "X")
    rect(image, 2, 2, 60, 25, "5")
    for row in range(5):
        y = 2 + row * 5
        rect(image, 2, y + 4, 60, 1, "6")
        joint = 8 + int(noise(row, 71) * 44)
        rect(image, joint, y, 1, 4, "6")
        for i in range(4):
            x = 3 + int(noise(row, i, 72) * 50)
            rect(image, x, y + int(noise(row, i, 73) * 4), 4 + int(noise(row, i, 74) * 5), 1, "T" if i % 2 else "2")
    for y in range(9, 24):
        for x in range(18, 47):
            far = math.hypot((x - 32) / 12, (y - 16) / 6.2) + (noise(x // 3, y, 75) - 0.5) * 0.22
            if far < 1 and key_at(image, x, y) in "5T2":
                dot(image, x, y, "T")
            if far < 0.55:
                dot(image, x, y, "4" if key_at(image, x, y) != "6" else "5")
    rect(image, 0, 28, 64, 1, "2")
    rect(image, 0, 29, 64, 3, "N")
    for x in range(0, 64, 4):
        rect(image, x, 29, 1, 3, "L")
    rect(image, 0, 31, 64, 1, "7")
    for x, y in ((0, 0), (63, 0), (0, 31), (63, 31)):
        dot(image, x, y, ".")
    return image


## The string over the stage: its bulbs lit, their glass off, and how far each hangs. The fifth socket has none.
BULBS = (("R", "r"), ("y", "h"), ("c", "9"), ("g", "e"), None, ("o", "3"), ("m", "P"))
STRING_SIZE = (72, 44)
STRING_AT = (STAGE_AT[0] - 4, STAGE_AT[1] + 4 - STRING_SIZE[1])


def bulb_places():
    """Each bulb's column in the string's picture and the row it hangs from: the cord sags."""
    return [(12 + i * 8, round(3 + 5 * (1 - ((i - 3) / 4) ** 2))) for i in range(len(BULBS))]


@functools.lru_cache(maxsize=None)
def string(lit=0):
    """The masts at the back corners of the stage and the string of bulbs between them: 0 off, 1 and 2 lit, every other
    bulb a little stronger in turn."""
    image = canvas(*STRING_SIZE)
    for x in (5, 64):
        rect(image, x, 2, 3, 40, "w")
        rect(image, x + 2, 2, 1, 40, "C")
        for y in range(7, 40, 10):
            rect(image, x, y, 3, 4, "X")
            rect(image, x + 2, y, 1, 4, "N")
        rect(image, x - 1, 40, 5, 3, "a")
        rect(image, x - 1, 40, 4, 1, "s")
        rect(image, x, 1, 3, 1, "2")
    outline(image, "n")
    places = [(6, 3)] + bulb_places() + [(66, 3)]
    for (x0, y0), (x1, y1) in zip(places, places[1:]):
        line(image, x0, y0, x1, y1, "n")
    for i, (x, y) in enumerate(bulb_places()):
        dot(image, x, y, "n")
        dot(image, x, y + 1, "n")
        if BULBS[i] is None:
            continue
        on, off = BULBS[i]
        strong = lit and (i + lit) % 2
        glass = {"l": "w" if lit else "s", "b": on if lit else off, "m": "w" if strong else (on if lit else off)}
        stamp(image, [row.translate(str.maketrans(glass)) for row in ("lmb", "bbb", ".b.")], x - 1, y + 2)
    return image


def bulbs(lit):
    """The lit glass alone, which the night's tint leaves as it is."""
    whole, glass = string(lit), canvas(*STRING_SIZE)
    dark = string(0)
    for y in range(whole.height):
        for x in range(whole.width):
            if whole.get(x, y) != dark.get(x, y) or whole.get(x, y) == RGBA["w"] and 8 < x < 62:
                glass.set(x, y, whole.get(x, y))
    return glass


# ---- the loudspeaker

HAT = (
    "........tTtTtt.........",
    ".......tTtTtTth........",
    ".......TtTtTtth........",
    ".......RRRRRRrr........",
    "...tTtTtTtTtTttTtTtt...",
    ".tTtTtTtTtTtTttTtTtthh.",
    "tTtthhhhhhhhhhhhhttthhh",
    ".hhh..............hhh..",
)


@functools.lru_cache(maxsize=None)
def speaker():
    """The loudspeaker on its post, its mouth to the pool, under the hat of palm leaf somebody gave it."""
    image = canvas(30, 42)
    rect(image, 18, 18, 2, 21, "w")
    rect(image, 19, 18, 1, 21, "C")
    for y in range(24, 38, 8):
        rect(image, 18, y, 1, 4, "X")
        rect(image, 19, y, 1, 4, "N")
    # the horn: a cone that opens to the left, and the box of its motor
    for x in range(6, 21):
        half = 2.6 + 6.4 * ((20 - x) / 14) ** 1.7
        for y in range(4, 26):
            depth = (y + 0.5 - 15) / half
            if abs(depth) <= 1:
                dot(image, x, y, "w" if depth < -0.45 else ("C" if depth < 0.05 else ("s" if depth < 0.6 else "a")))
    rect(image, 20, 11, 5, 8, "s")
    rect(image, 20, 11, 5, 1, "C")
    rect(image, 24, 11, 1, 8, "a")
    rect(image, 20, 17, 5, 2, "a")
    for y in range(4, 26):
        for x in range(1, 13):
            far = math.hypot((x + 0.5 - 6) / 4.6, (y + 0.5 - 15) / 9.2)
            deep = math.hypot((x + 0.5 - 6.6) / 3.0, (y + 0.5 - 15) / 7.2)
            if far <= 1:
                dot(image, x, y, "X" if deep > 1 else ("q" if deep < 0.45 else ("d" if y < 16 or x < 6 else "a")))
    for y in range(8, 16):
        if key_at(image, 2, y) == "X":
            dot(image, 2, y, "w")
    stamp(image, HAT, 5, 1)
    outline(image, "q")
    stamp(image, (".qqqqqq.", "qsssaadq", "qqqqqqqq"), 15, 38)
    return image


# ---- the microphone

@functools.lru_cache(maxsize=None)
def microphone():
    """The microphone on its stand, a chrome one with ribs as old as the song, which nobody ever takes in."""
    image = canvas(9, 18)
    head = ("..qqqqq..", ".qwCCsaq.", "qwqCqsqaq", "qCqCqsqaq", "qwwCCssaq", "qCqsqaqdq", ".qsaaadq.", "..qqqqq..")
    stamp(image, head + ("...qsq...",) * 7 + (".qqqsqqq.", "qssssaadq", "qqqqqqqqq"), 0, 0)
    return image


# ---- the arch

## Its foot, at the middle of the road: on the paving, a pixel over the kerb. The opening is the road's three cells.
ARCH_AT = (63 * T + 8, 46 * T - 4)
ARCH_SIZE = (74, 78)
PALM = (
    "....NN..NNN...",
    ".NNNNNNNNNNN..",
    "NNN.NNNNN..NN.",
    "NN.NNN8NNN..N.",
    "N..NN.8.NNN...",
    "..NN..8..NN...",
    "..N...8...N...",
    "......88......",
    "......88......",
    ".....88.......",
    ".....88.......",
    "....888.......",
    "..88888888....",
)
TWO = (
    ".NNNNN.", "NNNNNNN", "NN...NN", ".....NN", "....NNN", "...NNN.", "..NNN..", ".NNN...", "NNN....", "NNNNNNN",
    "NNNNNNN",
)
SIX = (
    "..NNNN.", ".NNNNN.", "NNN....", "NN.....", "NNNNNN.", "NNNNNNN", "NN...NN", "NN...NN", "NN...NN", "NNNNNNN",
    ".NNNNN.",
)
STAR = ("...y...", "...y...", "yyyyyyy", ".yyyyy.", "..yyy..", ".yytyy.", ".y...y.")


def loose_star():
    """The fifth star, that hangs by one point from the one nail it has left."""
    image = canvas(15, 15)
    points = []
    for k in range(10):
        far, angle = (5.8 if k % 2 == 0 else 2.7), math.radians(k * 36 + 22)
        points.append((7.5 + math.sin(angle) * far, 7.5 - math.cos(angle) * far))
    polygon(image, points, "y")
    for y in range(15):
        for x in range(15):
            if key_at(image, x, y) == "y" and key_at(image, x, y + 1) == ".":
                dot(image, x, y, "t")
    return outline(image, "n")


@functools.lru_cache(maxsize=None)
def arch_posts():
    """What stands on the ground: the two posts, each with its foot in the turquoise the hotel gives its walls."""
    image = canvas(*ARCH_SIZE)
    for x in (2, 65):
        rect(image, x, 30, 7, 46, "w")
        rect(image, x + 5, 30, 2, 46, "C")
        rect(image, x, 62, 7, 14, "X")
        rect(image, x + 5, 62, 2, 14, "N")
        rect(image, x, 61, 7, 1, "2")
        rect(image, x, 36, 7, 2, "s")
    return outline(image, "n")


@functools.lru_cache(maxsize=None)
def arch_top():
    """What goes over whoever passes: the board on its beam, with a palm, twenty-six, the place where a letter was and
    five stars, the last on one nail."""
    image = canvas(*ARCH_SIZE)
    for x in range(1, 73):
        rise = round(5 * math.sin((x - 1) / 71 * math.pi) ** 0.8)
        rect(image, x, 8 - rise, 1, 22 + rise, "w")
        dot(image, x, 8 - rise, "2")
        dot(image, x, 9 - rise, "2")
    rect(image, 1, 23, 72, 1, "2")
    rect(image, 1, 24, 72, 10, "N")
    rect(image, 1, 33, 72, 1, "L")
    rect(image, 1, 34, 72, 2, "7")
    rect(image, 71, 11, 2, 12, "C")
    outline(image, "n")
    for rows, x, y in ((PALM, 9, 8), (TWO, 28, 10), (SIX, 38, 10)):
        # they stand off the board on their screws: the light leaves a thin shade to the right and under
        stamp(image, [row.translate(str.maketrans("N8", "CC")) for row in rows], x + 1, y + 1)
        stamp(image, rows, x, y)
    # the other palm is gone: the board kept its paler shape, and the holes
    stamp(image, [row.translate(str.maketrans("N8", "CC")) for row in PALM], 50, 8)
    for x, y in ((51, 10), (61, 10), (56, 15), (53, 20), (59, 20)):
        dot(image, x, y, "d")
    for i in range(5):
        stamp(image, [row.translate(str.maketrans("yt", "QQ")) for row in STAR] if i == 4 else STAR, 6 + i * 13, 25)
    # its nail is where the star was; the rest of it hangs under the board, clear of the post
    over(image, loose_star(), 50, 29)
    dot(image, 60, 30, "w")
    for x, y in ((3, 19), (4, 20), (3, 20), (68, 13), (69, 13), (69, 14), (40, 5), (41, 5)):
        dot(image, x, y, "E")
    return image


# ---- what the hotel's boards ask for

def under_roof(image, corner, x0, y0, wide, tall):
    """The shade the game lays under a roof (decals/shade.png's hut rows): darkest at the wall, thin at the front."""
    for y in range(tall):
        dark = (58 - 40 * y / max(1, 3 * T - 1)) / 255
        for x in range(wide):
            px, py = x0 + x - corner[0], y0 + y - corner[1]
            if 0 <= px < image.width and 0 <= py < image.height:
                r, g, b, a = image.get(px, py)
                image.set(px, py, (round(r * (1 - dark)), round(g * (1 - dark)), round(b * (1 - dark)), a))


## The four porches of the bungalows: their first cell.
PORCHES = ((48, 20), (53, 20), (61, 29), (61, 36))


def floor(image, corner, state):
    """The paving, the pool and the stage painted on the bare ground of a window of the island."""
    import hotel
    dry(image, corner)
    frame = state.get("frame", 0)
    for y in range(corner[1] // T, (corner[1] + image.height) // T + 1):
        for x in range(corner[0] // T, (corner[0] + image.width) // T + 1):
            at = x * T - corner[0], y * T - corner[1]
            if paved_at(hotel, x, y):
                over(image, laid(x, y), *at)
            elif hotel.glyph(x, y) in "~-kA" and paved_sides(x, y):
                over(image, foot(paved_sides(x, y), (frame + x + y) % FOAM_FRAMES), *at)
    over(image, pool(frame % POOL_FRAMES), POOL_AT[0] - corner[0], POOL_AT[1] - corner[1])
    over(image, stage(), STAGE_AT[0] - corner[0], STAGE_AT[1] - corner[1])
    over(image, lobby(), LOBBY_AT[0] - corner[0], LOBBY_AT[1] - corner[1])
    under_roof(image, corner, *LOBBY_AT, 16 * T, 3 * T)
    for x, y in PORCHES:
        under_roof(image, corner, x * T, y * T, 3 * T, T)


def dry(image, corner):
    """The bare ground was taken with sea where the walk runs along the bay, so its shore bites into the sand north of
    it. With the walk there that sand is whole."""
    beach = kit.ground("beach", FILL, FILL)
    for y in range(23 * T + 6, 24 * T):
        for x in range(31 * T, 43 * T):
            px, py = x - corner[0], y - corner[1]
            if 0 <= px < image.width and 0 <= py < image.height and key_at(image, px, py) in "wxXYNQcz":
                image.set(px, py, beach.get(x % FILL, y % FILL))


## What the pool and the stage open in the night (NightDarkness): the middle and the reach of each circle. The pool's
## end on its rim; the stage's hold the trio, the string and the whole front row of whoever dances, so that the guard's
## edge cuts nobody in two.
POOL_GLINTS = tuple((x, y, 42) for y in (328, 344) for x in (212, 238, 264, 290, 316))
STAGE_GLINTS = ((384, 350, 72), (416, 350, 72))
## The bulbs' one light on the ground, a PointLight2D as a window's.
STAGE_POOL = (400, 350, 72)


STOP_AT = (63 * T + 8, 68 * T)
## The arrow post of the fork that is always ahead of this island (RumboPost).
POST_CELL = (18, 40)


def palm_look(x, y):
    """Which of its three palms the game stands on a cell of this island: StructureArt.palm_look, in numbers."""
    full = 0xffffffff
    value = 5381
    for letter in f"coast_cay_veintiseis_palmas:{x},{y}":
        value = value * 33 + ord(letter) & full
    value = (value ^ value >> 16) * 0x85ebca6b & full
    value = (value ^ value >> 13) * 0xc2b2ae35 & full
    return ((value ^ value >> 16) >> 8) % 3


def dark_at(x, y, circles):
    """How much of the night NightDarkness lays on a point of the island."""
    import amarillo
    seen = 0.0
    for at_x, at_y, reach in circles:
        seen = max(seen, min(1.0, (reach - math.hypot(x + 0.5 - at_x, y + 0.5 - at_y)) / amarillo.EDGE_PX))
    return amarillo.DARKNESS * (1 - math.ceil(seen * amarillo.EDGE_STEPS) / amarillo.EDGE_STEPS)


def shining_pool(state):
    """The pool's own light as a board lays it: under the dark that is left there. `hotel.screen` lays it behind whoever
    is in the pool or on its rim."""
    import amarillo
    night, circles = pool_lit(state.get("frame", 0) % POOL_FRAMES).copy(), list(POOL_GLINTS)
    if state.get("player"):
        circles.append((state["player"][0], state["player"][1] - 6, amarillo.SIGHT_PX))
    for y in range(night.height):
        for x in range(night.width):
            r, g, b, a = night.get(x, y)
            if a:
                dark = dark_at(POOL_AT[0] + x, POOL_AT[1] + y, circles)
                night.set(x, y, (round(r * (1 - dark)), round(g * (1 - dark)), round(b * (1 - dark) + 7.65 * dark), a))
    return night


def things(state):
    import hotel
    show = state.get("show") and state.get("hour") == "night"
    glass = bulbs(1 + state.get("frame", 0) % 2) if show else None
    found = [hotel.Thing(string(0), *STRING_AT, foot=STAGE_AT[1] + 2, lit=glass)]
    # it hangs on the place `altavoz`, so its cell's middle is the row it is sorted by
    found.append(hotel.Thing(speaker(), 22 * T + 5 - 19, 20 * T + 12 - 40, foot=20 * T + 8,
                             shade=("12x7", 22 * T + 6, 20 * T + 12)))
    found.append(hotel.Thing(microphone(), 25 * T - 4, 22 * T + 11 - 17, foot=22 * T + 11))
    x, y = ARCH_AT[0] - ARCH_SIZE[0] // 2, ARCH_AT[1] - ARCH_SIZE[1] + 2
    # the left post's shade on the paving; the right one stands behind the booth
    found.append(hotel.Thing(arch_posts(), x, y, foot=ARCH_AT[1], shade=("12x7", x + 5, ARCH_AT[1] - 1)))
    found.append(hotel.Thing(arch_top(), x, y, foot=ARCH_AT[1], z=1))
    # the five palms that are left, two coconuts each, as the game stands them
    for x, y in hotel.cells("P"):
        look = palm_look(x, y)
        x, y = x * T + 8, y * T + 8
        palm = png.read_png(kit.ART / "structures" / (("palm", "palm_bowed", "palm_upright")[look] + ".png"))
        nuts = png.read_png(kit.ART / "structures" / "palm_coconuts_2.png")
        over(palm, nuts, *((0, 0), (-14, 4), (-4, 0))[look])
        found.append(hotel.Thing(palm, x - 40, y - 88, foot=y, shade=("12x7", x, y - 2)))
    # the stop is the game's own picture; its foot is the south edge of the row north of the guard's
    stop = png.read_png(kit.ART / "structures" / "parada.png")
    found.append(hotel.Thing(stop, STOP_AT[0] - stop.width // 2, STOP_AT[1] - stop.height, foot=STOP_AT[1]))
    # the game's arrow post, where the hotel's layout wants it, pointing to the first of the two islands of the fork
    x, y = hotel.feet(*POST_CELL)
    post = kit.cut(png.read_png(kit.ART / "structures" / "rumbo_post.png"), 0, 0, 30, 32)
    found.append(hotel.Thing(post, x - 15, y - 28, foot=y, find=(x - 15, y - 28, x + 15, y + 4)))
    if state.get("hour") == "night":
        found.append(hotel.Thing(canvas(*POOL_SIZE), *POOL_AT, foot=0, flat=True, lit=shining_pool(state)))
    return found


def lights(state):
    import hotel
    if state.get("hour") != "night":
        return []
    found = [hotel.Light(x, y, reach, pool=False) for x, y, reach in POOL_GLINTS]
    if state.get("show"):
        found += [hotel.Light(x, y, reach, pool=False) for x, y, reach in STAGE_GLINTS] + [hotel.Light(*STAGE_POOL)]
    return found


# ---- the sheets

def tiles_sheet():
    """The tiles as the game's own ground sheets have them (tools/art/terrain.py), 4 to a row: the sixteen corner masks,
    then the thirty-one thin pieces in the order of THINS."""
    sheet = canvas(4 * T, 12 * T)
    for index, (mask, links) in enumerate([(mask, 0) for mask in range(16)] + list(terrain.THINS)):
        over(sheet, tile(mask, links), index % 4 * T, index // 4 * T)
    return sheet


def game_sheets():
    """The same tiles where the game's three sheets of plain grounds want them: the row of plain.png (mask m at column
    m), the sixteen rows of plain_shore.png (sand mask s at column s, own mask d on row d) and a sheet of thin pieces
    (piece k at column k, sand mask s on row s). A paved cell looks the same whatever sand lies under it."""
    plain, shore, thin = canvas(16 * T, T), canvas(16 * T, 16 * T), canvas(len(terrain.THINS) * T, 16 * T)
    for mask in range(16):
        over(plain, tile(mask, 0), mask * T, 0)
        for sand in range(16):
            if not mask & ~sand:
                over(shore, tile(mask, 0), sand * T, mask * T)
    for k, (mask, links) in enumerate(terrain.THINS):
        for sand in range(16):
            if not mask & ~sand:
                over(thin, tile(mask, links), k * T, sand * T)
    return plain, shore, thin


def foot_sheet():
    """Frame f of the water beside the paving at column f, by which of its four sides have paving (north 1, east 2,
    south 4, west 8) on that row; row 0 is empty."""
    sheet = canvas(FOAM_FRAMES * T, 16 * T)
    for sides in range(1, 16):
        for frame in range(FOAM_FRAMES):
            over(sheet, foot(sides, frame), frame * T, sides * T)
    return sheet


def sheets():
    """Every finished picture by its file's name, with the outline it must have and the edges open on purpose."""
    fills = canvas(FILL, FILL * 2)
    over(fills, fill(0), 0, 0)
    over(fills, fill(1), 0, FILL)
    plain, shore, thin = game_sheets()
    rows = [kit.side_by_side([look(frame) for frame in range(POOL_FRAMES)]) for look in (pool, pool_lit)]
    water = kit.stacked(rows, 0, ".")
    glass = tuple({key for pair in BULBS if pair for key in pair} | {"w", "s"})
    return {
        "suelo_pavimento_fills": (fills, (), ()), "suelo_pavimento_tiles": (tiles_sheet(), (), ()),
        "suelo_pavimento_plain": (plain, (), ()), "suelo_pavimento_shore": (shore, (), ()),
        "suelo_pavimento_thin": (thin, (), ()), "pedraplen": (foot_sheet(), (), ()),
        "hotel_piscina": (water, (), ()), "hotel_lobby": (lobby(), (), ()), "hotel_tarima": (stage(), (), ()),
        "hotel_bombillos": (kit.side_by_side([string(0), bulbs(1), bulbs(2)]), ("n",), glass),
        "hotel_altavoz": (speaker(), ("q",), ()), "hotel_microfono": (microphone(), ("q",), ()),
        "hotel_arco": (kit.side_by_side([arch_posts(), arch_top()]), ("n",), ()),
    }


def check():
    """What must hold: the palette, the outlines, and that every paved cell of the map finds its tile in the sheets."""
    import hotel
    found = []
    for name, (image, outlined, open_edge) in sheets().items():
        found += kit.problems(image, outlined, name, open_edge)
    plain, _, thin = game_sheets()
    for x, y in hotel.cells(PAVED):
        mask, links = looks(x, y)
        if links:
            cell = thin.crop(terrain.THINS.index((mask, links)) * T, 15 * T, T, T)
        else:
            cell = plain.crop(mask * T, 0, T, T)
        if cell.pixels != tile(mask, links).pixels:
            found.append(f"the paved cell {x}, {y} has no tile of its own")
    return found


# ---- the boards

def somebody(look="man"):
    kinds = {"man": dict(hair="hair_1"),
             "red": dict(body="body_woman", skin=2, hair="hair_3", cloth=kit.PLAYERS["red"]),
             "green": dict(skin=0, hair="hair_2", cloth=kit.PLAYERS["green"])}
    return kit.person(**kinds[look])


def person(pose, x, y, look="man", frame=0):
    import hotel
    return hotel.person(kit.pose(somebody(look), pose, frame), x, y)


def swimmer(x, y, look="red"):
    """Somebody in the water with their point at x, y, cut and ringed as the game does it."""
    import animales
    import hotel
    image = canvas(48, 48)
    animales.swimmer(image, somebody(look), 24, 24)
    return hotel.Thing(image, x - 24, y - 24, foot=y, who=(x, y, hotel.PLAYER))


def window(corner, size, hour="day", player=None, extra=(), **state):
    """A piece of the hotel as the game shows it, with no HUD."""
    import hotel
    state = dict(state, hour=hour, player=player)
    return hotel.screen(corner, state, player, extra, hud=False, size=size)


def board_ground():
    """The paving on every ground it crosses, by day, at dusk, at night with somebody on it, and in fog."""
    import amarillo
    import hotel
    wide, tall = 7 * T, 5 * T
    road = {(x, 2) for x in range(7)} | {(3, 3), (3, 4)}

    def at(x, y):
        return (min(max(x, 0), 6), min(max(y, 0), 4)) in road if not 0 <= x < 7 or not 0 <= y < 5 else (x, y) in road
    rows = []
    for hour in ("day", "dusk", "night", "fog"):
        row = []
        for name in ("beach", "dune", "meadow", "rock", "shallows", "deep"):
            if name in ("shallows", "deep"):
                image = hotel.bare((740, 470) if name == "shallows" else (700, 1010), wide, tall)
            else:
                image = kit.ground(name, wide, tall)
            for y in range(5):
                for x in range(7):
                    sides = sum(side for side, (dx, dy) in STEP.items() if at(x + dx, y + dy))
                    if at(x, y):
                        shape = tile(0, sides)
                        for yy in range(T):
                            for xx in range(T):
                                pixel = shape.get(xx, yy)
                                if pixel == RGBA[KEY]:
                                    pixel = fill(0).get((x * T + xx) % FILL, (y * T + yy) % FILL)
                                if pixel[3]:
                                    image.set(x * T + xx, y * T + yy, pixel)
                    elif sides and name in ("shallows", "deep"):
                        over(image, foot(sides, (x + y) % FOAM_FRAMES), x * T, y * T)
            amarillo.stand(image, kit.pose(somebody()), 56, 42)
            if hour == "dusk":
                for y in range(tall):
                    for x in range(wide):
                        r, g, b, a = image.get(x, y)
                        image.set(x, y, tuple(round(v * t) for v, t in zip((r, g, b), hotel.DUSK)) + (a,))
            elif hour == "night":
                image = amarillo.by_night(image, [(56, 36, amarillo.SIGHT_PX)])
            elif hour == "fog":
                image = kit.at_hour(image, "fog")
            row.append(image)
        rows.append(kit.side_by_side(row, 3))
    return kit.scaled(kit.stacked(rows, 3), 2)


def board_things():
    """Everything of this piece that stands or lies, beside a person, at 5x."""
    import amarillo
    first = kit.ground("dune", 300, 92)
    amarillo.stand(first, kit.pose(somebody()), 20, 76)
    for image, x in ((speaker(), 38), (microphone(), 76)):
        over(first, image, x, 80 - image.height)
    for x, lit in ((92, 0), (196, 1)):
        over(first, stage(), x + 4, 48)
        over(first, string(lit), x, 52 - STRING_SIZE[1])
    over(first, microphone(), 124, 60)
    amarillo.stand(first, kit.pose(somebody("red")), 226, 66)
    over(first, microphone(), 228, 60)
    second = kit.ground("dune", 300, 100)
    x = 10
    for image in (arch_posts(), arch_top()):
        over(second, image, x, 12)
        x += 84
    for image in (arch_posts(), arch_top()):
        over(second, image, x + 20, 12)
        if image is not arch_top():
            amarillo.stand(second, kit.pose(somebody("green")), x + 56, 92)
    third = canvas(300, 86, "n")
    over(third, pool(0), 0, 3)
    over(third, kit.cut(pool_lit(0), 0, 0, 136, 80), 164, 3)
    fourth = kit.cut(lobby(), 0, 0, 148, 45)
    floors = canvas(300, 45, "n")
    over(floors, fourth, 0, 0)
    slabs = [kit.cut(fill(look), 0, 0, 64, 45) for look in (0, 1)]
    over(floors, slabs[0], 156, 0)
    over(floors, slabs[1], 228, 0)
    return kit.scaled(kit.stacked([first, second, third, floors], 4), 5)


def board_pool():
    """The pool by day, at dusk and at night with whoever swims and one on the rim."""
    rows = []
    for hour in ("day", "dusk", "night"):
        # by day the hotel's guests have the middle of it
        who = [swimmer(318, 334)] if hour == "day" else [swimmer(228, 344), swimmer(280, 330, "green")]
        who.append(person("down", 252, 376))
        rows.append(window((168, 272), (264, 116), hour, None, who))
    return kit.scaled(kit.stacked(rows, 3), 4)


def board_road():
    """The causeway from the arch to the stop, by day and at night."""
    who = [person("down", 1000, 756), person("up", 1032, 900, "red"), person("down", 1016, 1112, "green")]
    cut = (900, 660), (240, 470)
    return kit.scaled(kit.side_by_side([window(*cut, "day", None, who), window(*cut, "night", (1032, 900), who)], 4), 3)


## The singer's point on the stage (hotel_gente), and how far over it her words hang: over the string and its bulbs.
SINGER_AT = (390, 360)
SINGER_WORDS = 66
## How far over the guard's feet his words hang while he waves (hotel_gente).
WAVING_WORDS = 33


def screens():
    import hotel
    corner = (96, 200)
    # by day, from the walk before the stage: the guests in the pool, and nobody on the stage
    day = hotel.screen(corner, {"hour": "day"}, None, [person("side", 392, 392)])
    # nine at night: she speaks, and whoever came for the raft has stopped to look
    at = (336, 374)
    show = hotel.screen(corner, {"hour": "night", "show": "trio", "clock": 21}, at, [person("up", *at)])
    words = "¡Buenas noches, Veintiséis Palmas! Esta noche, en vivo, ¡la de siempre!"
    hotel.call(show, words, SINGER_AT[0] - corner[0], SINGER_AT[1] - SINGER_WORDS - corner[1])
    # the stop at half past three: he has walked somebody out and says goodbye, his cap in the air. Nobody is near
    # enough to the stop's own cell to read it, so no prompt is up
    at, his, corner = (1048, 1112), hotel.feet(62, 68), (728, 932)
    state = {"hour": "night", "guard": his, "guard_facing": "side", "guard_act": "adios", "guard_beat": 1, "clock": 3.5}
    stop = hotel.screen(corner, state, at, [person("side", *at)])
    hotel.call(stop, "Hasta ahorita, ¿verdad? Acuérdese, que dejamos el cuento a la mitad.", his[0] - corner[0],
               his[1] - WAVING_WORDS - corner[1])
    # at dusk on the road, somebody back from the stop goes in under the arch
    arch = hotel.screen((704, 582), {"hour": "dusk", "clock": 19}, None, [person("up", 1024, 762)])
    return {"hotel_piso_pantalla_dia": day, "hotel_piso_pantalla_show": show, "hotel_piso_pantalla_arco": arch,
            "hotel_piso_pantalla_parada": stop}


def whole():
    """The whole hotel in one picture, by day, with everybody's things on it."""
    return window((96, 160), (1040, 640), "day")


BOARDS = {"hotel_piso_suelos": board_ground, "hotel_piso_cosas": board_things, "hotel_piso_piscina": board_pool,
          "hotel_piso_pedraplen": board_road, "hotel_isla": whole}


def main(argv):
    """No argument paints all; the name of a board paints it alone, "screens" the whole screens, "sheets" the sheets."""
    found = check()
    if found:
        raise SystemExit("\n".join(found[:20]))
    if not argv or "sheets" in argv:
        for name, (image, _, _) in sheets().items():
            kit.write(image, name)
    for name, paint_it in BOARDS.items():
        if not argv or name in argv:
            kit.write(paint_it(), name, kit.BOARDS)
    if not argv or "screens" in argv:
        for name, image in screens().items():
            kit.write(kit.scaled(image, 2), name, kit.BOARDS)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
