"""Paints the ground and the sea from code, no pack needed (la-isla-de-nuevo).

Two kinds of picture:

- terrain/fills.png: what each ground is made of, a 64x64 piece that repeats without a seam, by column,
  with a second look of the same ground on the row under it. ground.gdshader lays them over the island by
  the place in the world, not by the tile, so no tile's pattern is ever seen repeating, and mixes the two
  looks in broad patches. terrain/fill_keys.png is the colour that each one replaces.
- the tile sheets, which hold the shapes: the edges are painted, and what is inside them is the plain key
  colour of its ground, for the shader to fill. Sources of the terrain builder (tools/art/terrain.py), in
  tools/art/fixes/terrain/, named "own_*.png"; the inland sheets are copied as they are.

The shapes of the coast are the drawn pixels of own_sand.png and own_dune.png as they stand, so a shape
is changed by hand there, and this script paints it again.

Usage: python -I tools/art/ground.py [--fixes tools/art/fixes/terrain]   then   python -I tools/art/terrain.py
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import paint  # noqa: E402
import png  # noqa: E402
import terrain  # noqa: E402
from paint import ball, canvas, dot, key_at, noise, rect, soft_noise, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
FIXES = HERE / "fixes" / "terrain"
T = 16
FILL = 64
NW, NE, SW, SE = 1, 2, 4, 8

# Each ground's fill and the key colour that stands for it on the tiles, by column of fills.png.
FILLS = ("beach", "dune", "canopy", "meadow", "hammock", "litter", "mud", "rock", "shingle", "cliff", "needles",
         "reef", "coral", "planks", "steel")
FILL_KEYS = {"beach": "S", "dune": "W", "canopy": "G", "meadow": "O", "hammock": "v", "litter": "b", "mud": "V",
             "rock": "a", "shingle": "s", "cliff": "D", "needles": "h", "reef": "2", "coral": "3", "planks": "6", "steel": "i"}
# The plain sheet's rows (terrain_tiles.json "plain"): which fill each terrain's tiles stand for.
PLAIN_ROWS = ("rock", "shingle", "cliff", "hammock", "needles", "reef", "coral", "mud", "planks", "steel")


# --- what the grounds are made of -------------------------------------------------------------

def scattered(count, gap, salt, size=FILL):
    """Up to `count` points at least `gap` apart on the repeating square."""
    points = []
    for i in range(count * 30):
        x, y = int(noise(i, salt, 1) * size), int(noise(i, salt, 2) * size)
        if all(min(abs(x - a), size - abs(x - a)) ** 2 + min(abs(y - b), size - abs(y - b)) ** 2 >= gap * gap for a, b in points):
            points.append((x, y))
            if len(points) == count:
                break
    return points


def beach(second):
    base, mark, light = ("Z", "t", "S") if second else ("S", "Z", "W")
    image = canvas(FILL, FILL, base)
    for i, (x, y) in enumerate(scattered(26, 9, 11 + second)):
        kind = noise(i, 12, second)
        if kind < 0.45:
            dot(image, x, y, mark, True)
        elif kind < 0.72:
            stamp(image, [mark * 2, "." + light], x, y, True)
        elif kind < 0.9:
            dot(image, x, y, light, True)
        else:
            stamp(image, [mark + "." + mark, "." + mark], x, y, True)
    return image


def dune(second):
    """Dry sand the wind has combed: short curved ripples, each lit above its own shade."""
    base, mark, light = ("4", "S", "W") if second else ("W", "4", "1")
    image = canvas(FILL, FILL, base)
    for i, (x, y) in enumerate(scattered(34 if second else 24, 8, 21 + second)):
        length = 5 + int(noise(i, 22, second) * 7)
        for k in range(length):
            bend = round(math.sin(k / length * math.pi) * 1.4)
            dot(image, x + k, y - bend, mark, True)
            if second and 0 < k < length - 1:
                dot(image, x + k, y - bend - 1, light, True)
    return image


# A leaf and its shade, turned four ways: 1 its lit side, 2 its other.
LEAVES = ((".11", "112", "22."), ("11.", "211", ".22"), ("111", "222"), (".1.", "112", ".2."))


def canopy(second):
    """The top of a thicket: round clumps of small leaves, each lit from the top left and dark under its
    lower edge, one over the other from north to south. The second look is a darker bush, sea grape among
    the rest."""
    # by how much light falls on a leaf: its lit side and its other side
    tones = (("v", "q"), ("e", "v"), ("e", "e"), ("e", "e"), ("G", "e")) if second else (("e", "v"), ("G", "e"), ("G", "G"), ("G", "G"), ("g", "G"))
    image = canvas(FILL, FILL, "q" if second else "v")
    points = sorted(scattered(52 if second else 44, 7.7 if second else 8.4, 34 + second), key=lambda p: p[1])
    for turn in (-FILL, 0):
        for i, (x, y) in enumerate(points):
            wide = 6.4 + noise(i, 31, second) * 1.8
            tall = wide * 0.82
            for yy in range(-7, 8):
                for xx in range(-9, 10):
                    if (xx / (wide + 0.6)) ** 2 + (yy / (tall + 0.8)) ** 2 <= 1:
                        dot(image, x + xx, y + turn + yy + 1, tones[0][1], True)
            leaves = []
            for k in range(30):
                far, angle = math.sqrt((k + 0.5) / 30), k * 2.39996 + noise(i, 32) * 6
                leaves.append((math.sin(angle) * far, math.cos(angle) * far, k))
            for dy, dx, k in sorted(leaves):
                light = 0.62 - dx * 0.3 - dy * 0.42 + (noise(i, k, 33, second) - 0.5) * 0.3
                tone = tones[max(0, min(4, int(light * 5)))]
                leaf = LEAVES[int(noise(i, k, 35) * 4)]
                stamp(image, ["".join({"1": tone[0], "2": tone[1]}.get(c, c) for c in row) for row in leaf],
                      x + round(dx * (wide - 1.4)) - 1, y + turn + round(dy * (tall - 1.2)) - 1, True)
    if second:
        for x, y in scattered(5, 20, 36):
            stamp(image, ["P.", "PP"], x, y, True)
    return image


GRASS = {"tuft": ("e...e", ".G.G.", ".GgG.", "..v.."), "blade": ("G..", ".G.", ".v."), "low": ("e.G", "vGv"), "seed": ("..y", ".G.", ".v.")}


def meadow(second):
    """The floor of the scrub: dry grass, greener where the second look lies."""
    image = canvas(FILL, FILL, "O")
    for i, (x, y) in enumerate(scattered(70 if second else 30, 5.5 if second else 8, 41 + second)):
        r = noise(i, 42, second)
        if second:
            name = "tuft" if r < 0.45 else ("low" if r < 0.8 else "blade")
        else:
            name = "low" if r < 0.35 else ("blade" if r < 0.6 else "")
        if name:
            stamp(image, GRASS[name], x, y, True)
        else:
            dot(image, x, y, "h" if r < 0.85 else "t", True)
            dot(image, x + 1, y, "h", True)
    if second:
        for i, (x, y) in enumerate(scattered(4, 22, 44)):
            stamp(image, [".w.", "wyw", ".w."], x, y, True)
    return image


def hammock(second):
    """Grass in the shade of the trees."""
    image = canvas(FILL, FILL, "v")
    for i, (x, y) in enumerate(scattered(60 if second else 32, 6 if second else 8, 51 + second)):
        r = noise(i, 52, second)
        if r < 0.4:
            stamp(image, ("e..e", ".ee.", ".q.."), x, y, True)
        elif r < 0.62:
            stamp(image, ("G.e", ".e."), x, y, True)
        elif r < 0.8:
            stamp(image, ("hB",), x, y, True)
        else:
            dot(image, x, y, "q", True)
    return image


def litter(second):
    """Fallen leaves, a few still green."""
    image = canvas(FILL, FILL, "V")
    colours = ("B", "b", "h", "b", "B", "p") if not second else ("h", "B", "t", "h", "b", "v")
    shapes = ((".x", "xx"), ("xx.", ".xx"), ("xx",), ("x.", "xx"), (".xx", "xx."))
    for i, (x, y) in enumerate(scattered(150, 3.6, 61 + second)):
        key = colours[int(noise(i, 62, second) * len(colours))]
        shape = shapes[int(noise(i, 63) * len(shapes))]
        stamp(image, [row.replace("x", key) for row in shape], x, y, True)
        dot(image, x + 1, y + len(shape), "p", True)
    return image


def mud(second):
    """Wet mud: black where it is deepest, green where the slime grows, breathing holes and the odd crab's."""
    image = canvas(FILL, FILL, "V")
    for y in range(FILL):
        for x in range(FILL):
            swell = (soft_noise(x, y * 2, 16, 71 + second, FILL) * 2 + soft_noise(x, y, 8, 75 + second, FILL)) / 3
            if swell < (0.3 if second else 0.22):
                dot(image, x, y, "q")
            elif swell > (0.7 if second else 0.8):
                dot(image, x, y, "v")
    for i, (x, y) in enumerate(scattered(24, 9, 72 + second)):
        r = noise(i, 73, second)
        if r < 0.45:
            stamp(image, ("hh..", "..hh"), x, y, True)
        elif r < 0.75:
            stamp(image, (".h.", "hqq"), x, y, True)
        else:
            stamp(image, ("hO",), x, y, True)
    return image


def cells(count, gap, salt):
    """For every pixel, its nearest point and how much nearer it is than the second nearest."""
    points = scattered(count, gap, salt)
    field = []
    for y in range(FILL):
        row = []
        for x in range(FILL):
            best = [(1e9, 0), (1e9, 0)]
            wx, wy = x + soft_noise(x, y, 8, salt + 5, FILL) * 4, y + soft_noise(x, y, 8, salt + 6, FILL) * 4
            for index, (a, b) in enumerate(points):
                dx, dy = abs(wx - a) % FILL, abs(wy - b) % FILL
                d = min(dx, FILL - dx) ** 2 + (min(dy, FILL - dy) * 1.25) ** 2
                if d < best[0][0]:
                    best = [(d, index), best[0]]
                elif d < best[1][0]:
                    best[1] = (d, index)
            row.append((best[0][1], math.sqrt(best[1][0]) - math.sqrt(best[0][0])))
        field.append(row)
    return field


def rock(second):
    """Old reef limestone, warm and pale: broad worn plates, each with a lit edge and a crack in its shade;
    the second look is the pitted "diente de perro"."""
    field = cells(26 if second else 15, 9 if second else 13, 81 + second)
    image = canvas(FILL, FILL, "F")
    share = 0.8 if second else 0.6
    for y in range(FILL):
        for x in range(FILL):
            own, _ = field[y][x]
            up, left = field[(y - 1) % FILL][x][0], field[y][(x - 1) % FILL][0]
            down, right = field[(y + 1) % FILL][x][0], field[y][(x + 1) % FILL][0]
            if (down != own or right != own) and noise(min(own, down), max(own, down), 82) < share:
                dot(image, x, y, "a")
            elif (up != own or left != own) and noise(min(own, up), max(own, up), 82) < share:
                dot(image, x, y, "E")
            elif noise(own, 83, second) < 0.25 and noise(x, y, 84) < 0.05:
                dot(image, x, y, "a")
    for i, (x, y) in enumerate(scattered(34 if second else 14, 7, 85 + second)):
        r = noise(i, 86, second)
        if r < 0.5:
            stamp(image, ("dd", "EE") if second else ("a.", ".E"), x, y, True)
        elif r < 0.75:
            stamp(image, (".aa.", "aDDa", ".EE.") if second else ("aa", ".."), x, y, True)
        else:
            stamp(image, ("EE", "EE") if second else ("E",), x, y, True)
    return image


STONES = ((".EEF.", "EEFFFd", "FFFaad", ".aaad."), (".Cs.", "CssaD", ".aaD."), (".FF.", "FFaad", ".add."), (".CEE", "CEEFa", ".FFa"),
          ("EF.", "Fad", ".d."), ("aa.", "add", ".D."), ("Cs", "aD"), ("EE", "Fa"))


def shingle(second):
    """A bed of round pebbles, the big ones on top."""
    image = canvas(FILL, FILL, "a")
    for y in range(FILL):
        for x in range(FILL):
            if noise(x, y, 91) < 0.3:
                dot(image, x, y, "d")
    for pass_, (count, gap, shapes) in enumerate(((190, 3.2, STONES[4:]), (62 if second else 46, 6.4, STONES[:4]))):
        for i, (x, y) in enumerate(sorted(scattered(count, gap, 92 + second + pass_ * 3), key=lambda p: p[1])):
            stamp(image, shapes[int(noise(i, 93, second, pass_) * len(shapes))], x, y, True)
    return image


TEETH = (("...E....", "..EFd...", "..FFdD..", ".EFadDq.", ".FFadDq.", "EFaadDDq", "FFaadDDq", "qqqqqqq."), ("..E..", ".EFd.", ".FadD", "EFadq", "FaaDq", ".qqq."), (".E..", "EFd.", "FaDq", ".qq."))


def cliff(second):
    """The brink: rows of broken limestone teeth over the dark."""
    image = canvas(FILL, FILL, "D")
    for y in range(FILL):
        for x in range(FILL):
            if noise(x // 2, y, 101) < 0.42:
                dot(image, x, y, "q")
    for pass_, (count, gap, shapes) in enumerate(((60, 5.6, TEETH[1:]), (30 if second else 22, 9.5, TEETH[:2]))):
        for i, (x, y) in enumerate(sorted(scattered(count, gap, 102 + second + pass_ * 3), key=lambda p: p[1])):
            stamp(image, shapes[int(noise(i, 103, second) * len(shapes))], x, y, True)
    return image


def needles(second):
    """What casuarinas shed: straw-coloured needles, all ways."""
    image = canvas(FILL, FILL, "h")
    for i, (x, y) in enumerate(scattered(130 if second else 90, 4, 111 + second)):
        key = "t" if noise(i, 112) < 0.4 else ("V" if noise(i, 112) < 0.75 else "B")
        dx, dy = ((3, 1), (2, 2), (3, -1), (1, 3), (3, 0))[int(noise(i, 113) * 5)]
        paint.line(image, x, y, x + dx, y + dy, key, True)
    return image


def reef(second):
    """A reef's flat top, bare at low water: pitted pale rock, clear puddles, living bits of colour."""
    image = canvas(FILL, FILL, "s")
    for y in range(FILL):
        for x in range(FILL):
            wet = (soft_noise(x, y, 16, 121 + second, FILL) * 2 + soft_noise(x, y, 8, 123, FILL)) / 3
            if wet < (0.44 if second else 0.34):
                dot(image, x, y, "Y")
    for y in range(FILL):
        for x in range(FILL):
            if key_at(image, x, y) == "Y" and key_at(image, x, (y - 1) % FILL) in "sa":
                dot(image, x, y, "X" if noise(x, 124) < 0.8 else "Y")
            elif key_at(image, x, y) == "s" and key_at(image, x, (y + 1) % FILL) == "Y":
                dot(image, x, y, "C")
    for i, (x, y) in enumerate(scattered(48, 6, 125 + second)):
        r = noise(i, 126, second)
        if key_at(image, x, y) in "YX":
            if r < 0.5:
                dot(image, x, y, "x", True)
        elif r < 0.6:
            stamp(image, ("aa", ".C"), x, y, True)
        elif r < 0.7:
            stamp(image, (".m.", "mPm"), x, y, True)
        elif r < 0.8:
            stamp(image, ("e.", "ee"), x, y, True)
        else:
            stamp(image, ("a",), x, y, True)
    return image


CORALS = (("..RR..", ".RmmR.", "RmRmRb", ".bRRb."), (".22.", "2122", "3223", ".BB."), ("t.t.", "ttTt", ".tt.", ".B.."), (".PP.", "PmmP", ".pp."))


def coral(second):
    """Living coral: brains, fans and fingers over brown rock."""
    image = canvas(FILL, FILL, "3")
    for y in range(FILL):
        for x in range(FILL):
            if noise(x, y, 131, second) < 0.16:
                dot(image, x, y, "B")
    for i, (x, y) in enumerate(sorted(scattered(74 if second else 58, 6.2, 132 + second), key=lambda p: p[1])):
        stamp(image, CORALS[int(noise(i, 133, second) * len(CORALS))], x, y, True)
    return image


def planks(second):
    """The boards of a wreck's floor: eight pixels each, grey with salt, the odd one broken through."""
    image = canvas(FILL, FILL, "B")
    for row in range(FILL // 8):
        base = "B" if noise(row, 141, second) < 0.62 else "b"
        rect(image, 0, row * 8, FILL, 8, base)
        rect(image, 0, row * 8 + 7, FILL, 1, "p")
        joint = int(noise(row, 142, second) * 4) * 16 + 7
        rect(image, joint, row * 8, 1, 7, "p")
        for side in (-2, 2):
            dot(image, joint + side, row * 8 + 3, "n", True)
        for i in range(9):
            x, y = int(noise(row, i, 143, second) * FILL), row * 8 + int(noise(row, i, 144) * 6)
            for k in range(3 + int(noise(row, i, 145) * 6)):
                dot(image, x + k, y, ("6" if base == "B" else "B") if noise(row, i, 146) < 0.5 else ("b" if base == "B" else "p"), True)
    if second:
        for x, y in scattered(5, 18, 147):
            stamp(image, (".nnnn.", "nkkkkn", ".nnnnn"), x, y, True)
    return image


def steel(second):
    """A ship's deck: grey plates, a row of rivets by each weld, rust running from them."""
    image = canvas(FILL, FILL, "d")
    for y in range(FILL):
        for x in range(FILL):
            if noise(x // 3, y, 151, second) < 0.1:
                dot(image, x, y, "a")
    for at in (0, 32):
        rect(image, 0, at, FILL, 1, "q")
        rect(image, 0, at + 1, FILL, 1, "a")
        shift = 0 if at else 16
        for x in (shift, shift + 32):
            rect(image, x, at, 1, 32, "q")
            rect(image, x + 1, at + 1, 1, 31, "a")
        for x in range(4, FILL, 8):
            dot(image, x, at + 3, "s")
            dot(image, x, at + 4, "D")
    for i, (x, y) in enumerate(scattered(16 if second else 6, 12, 152 + second)):
        for k in range(3 + int(noise(i, 153) * 6)):
            dot(image, x, y + k, "B" if k < 3 else "b", True)
            if noise(i, k, 154) < 0.6:
                dot(image, x + 1, y + k, "b", True)
    return image


def fills():
    sheet = canvas(FILL * len(FILLS), FILL * 2)
    for column, name in enumerate(FILLS):
        for second in (0, 1):
            sheet.paste(globals()[name](second), column * FILL, second * FILL)
    return sheet


def fill_keys():
    image = canvas(len(FILLS), 1)
    for column, name in enumerate(FILLS):
        dot(image, column, 0, FILL_KEYS[name])
    return image


# --- the shapes of the tiles --------------------------------------------------------------------

def shape_of(sheet, mask):
    """The pixels the tile of a corner mask draws, from a sheet laid out by mask."""
    ox, oy = mask % 4 * T, mask // 4 * T
    return {(x, y) for y in range(T) for x in range(T) if sheet.alpha(ox + x, oy + y)}


def steps_in(shape):
    """How far each pixel of a shape is from the nearest clear pixel of its tile (1 beside it); 99 for a
    shape with none."""
    clear = [(x, y) for y in range(T) for x in range(T) if (x, y) not in shape]
    return {(x, y): min((math.hypot(cx - x, cy - y) for cx, cy in clear), default=99) for x, y in shape}


def beach_tile(sheet, ox, oy, shape):
    """The beach on a shape: the shore keeps its lip (the foam's tests read it), then a hand of damp sand."""
    for (x, y), d in steps_in(shape).items():
        dot(sheet, ox + x, oy + y, "t" if d < 1.5 else ("Z" if d < 4.3 + noise(x, y, 3) * 0.6 else "S"))


def sand_sheet(shapes):
    """The beach, one tile a corner mask, and its marks."""
    sheet = canvas(4 * T, 5 * T)
    for mask in range(16):
        beach_tile(sheet, mask % 4 * T, mask // 4 * T, shape_of(shapes, mask))
    marks = ((), ((5, 9, ("tt..", "..tt")), (11, 4, ("W",))),
             ((4, 5, (".1.", "121", "ttt")), (11, 11, ("t",))), ((9, 6, ("Bt", ".B")), (3, 12, ("t", "t"))))
    for column, drawn in enumerate(marks):
        rect(sheet, column * T, 4 * T, T, T, "S")
        for x, y, rows in drawn:
            stamp(sheet, rows, column * T + x, 4 * T + y)
    return sheet


# el-hilo-de-arena: the two banks of a strip one cell wide, a pixel for each step along it. At the cell's ends they
# lie on the line of the wide shores; between, each swells by a pixel, one early and one late: together they hold a
# whole islet (a lone patch of mud or rock on the strip), and they never move at the same place, which read as the
# joints of a bamboo cane.
STRIP_DOWN = ((4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4), (11, 11, 11, 11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 12, 11))
STRIP_ALONG = ((4, 3, 3, 3, 3, 3, 3, 3, 3, 3, 4, 4, 4, 4, 4, 4), (11, 11, 11, 11, 11, 11, 12, 12, 12, 12, 12, 12, 12, 12, 12, 11))


# How far an arm widens where it leaves wider ground.
FLARE = 3
# A tip of a painted ground on the sand: its two edges, a pixel for each step from the side it leaves by. It is short
# and draws in to a blunt nose, a little to one side; an end as long and wide as the strip read as a peg stuck in the
# slab beside it, and a sharp one as a bone.
TIP = ((4, 4, 4, 5, 5, 6), (11, 11, 11, 11, 10, 9))


def thin_shape(shapes, mask, links):
    """The tile of a corner mask with an arm to each linked side; an arm that leaves a corner of wider ground
    starts at that ground's own shore, or the two would meet in a notch."""
    down = {(x, y) for y in range(T) for x in range(STRIP_DOWN[0][y], STRIP_DOWN[1][y] + 1)}
    along = {(x, y) for x in range(T) for y in range(STRIP_ALONG[0][x], STRIP_ALONG[1][x] + 1)}
    half = T // 2
    halves = {terrain.LINK_N: {p for p in down if p[1] < half}, terrain.LINK_S: {p for p in down if p[1] >= half},
              terrain.LINK_W: {p for p in along if p[0] < half}, terrain.LINK_E: {p for p in along if p[0] >= half}}
    across = {terrain.LINK_N: terrain.LINK_S, terrain.LINK_S: terrain.LINK_N, terrain.LINK_E: terrain.LINK_W, terrain.LINK_W: terrain.LINK_E}
    parts = [shape_of(shapes, mask)]
    for side in halves:
        if not links & side:
            continue
        parts.append(halves[side])
        if mask & terrain.SIDE_CORNERS[across[side]]:
            parts.append({(x, y) for x, y in halves[across[side]] if 0 < x < T - 1 and 0 < y < T - 1})
    return joined(parts, FLARE if mask else 1)


def joined(parts, flare):
    """The parts as one shape, the crook where two of them meet filled `flare` pixels deep and the nicks between
    them filled. The outer ring stays as it is: the next cell meets it there."""
    inner = [(x, y) for y in range(1, T - 1) for x in range(1, T - 1)]
    shape, round_ones = set().union(*parts), set().union(*(crooks(part, inner) for part in parts))
    for _ in range(flare):
        shape |= crooks(shape, inner) - round_ones
    while True:
        nicks = {(x, y) for x, y in inner if (x, y) not in shape and sum(p in shape for p in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))) >= 3}
        if not nicks:
            return shape
        shape |= nicks


def crooks(shape, inner):
    """The clear pixels in the corner of three drawn ones."""
    return {(x, y) for x, y in inner if (x, y) not in shape
            and any((x + dx, y) in shape and (x, y + dy) in shape and (x + dx, y + dy) in shape for dx in (-1, 1) for dy in (-1, 1))}


def sand_thins(shapes):
    """el-hilo-de-arena: the beach where it is one cell wide, a piece for each of terrain.THINS."""
    sheet = canvas(4 * T, terrain.THIN_ROWS * T)
    for k, (mask, links) in enumerate(terrain.THINS):
        beach_tile(sheet, k % 4 * T, k // 4 * T, thin_shape(shapes, mask, links))
    return sheet


def tips():
    """The tips of the painted grounds, a key-coloured tile for each single link in the order N, E, S, W."""
    sheet = canvas(4 * T, T)
    for along in range(len(TIP[0])):
        for across in range(TIP[0][along], TIP[1][along] + 1):
            for column, (x, y) in enumerate(((across, along), (T - 1 - along, across), (T - 1 - across, T - 1 - along), (along, T - 1 - across))):
                dot(sheet, column * T + x, y, "S")
    return sheet


def dune_sheet(shapes):
    """The dune on the beach: a low bank, its lee side in shade, its edge blown ragged."""
    sheet = canvas(4 * T, 5 * T)
    for mask in range(16):
        shape = shape_of(shapes, mask)
        ox, oy = mask % 4 * T, mask // 4 * T
        for x, y in shape:
            open_south = y + 1 < T and (x, y + 1) not in shape
            open_side = any(0 <= x + dx < T and (x + dx, y) not in shape for dx in (-1, 1)) or (y > 0 and (x, y - 1) not in shape)
            near_south = y + 2 < T and (x, y + 2) not in shape
            dot(sheet, ox + x, oy + y, "t" if open_south and noise(x, 7) < 0.75 else ("Z" if open_south or near_south and noise(x, 8) < 0.6 else ("4" if open_side else "W")))
    oats = ("..h..", ".t.h.", ".O.O.", "O.O.O", ".OvO.")
    stamp(sheet, (".O", "Ov"), 7, 7)
    marks = ((), ((3, 6, oats),), ((10, 9, ("4SS4", ".44.")), (3, 3, ("S",))), ((8, 4, (".O", "O.", "Ov")), (4, 11, ("SS",))))
    for column, drawn in enumerate(marks):
        rect(sheet, column * T, 4 * T, T, T, "W")
        for x, y, rows in drawn:
            stamp(sheet, rows, column * T + x, 4 * T + y)
    return sheet


# A thicket's edge runs in from the outer side by this much, and its bumps repeat every tile.
HEDGE_IN = 2.2
BUMPS = ((0.0, 6.0), (6.0, 11.0), (11.0, 16.0))


def bump(t, salt):
    """How far the edge swells out at `t` along it, 0 at the notches between two clumps. The notches at the
    tile's ends stay put, so tiles join."""
    t = t % T
    for index, (low, high) in enumerate(BUMPS):
        shift_low = 0 if index == 0 else (noise(index, salt) - 0.5) * 2.4
        shift_high = 0 if index == len(BUMPS) - 1 else (noise(index + 1, salt) - 0.5) * 2.4
        low, high = low + shift_low, high + shift_high
        if low <= t < high:
            return math.sin((t - low) / (high - low) * math.pi) ** 0.6 * 1.9
    return 0.0


def thicket_shape(mask, salt, around=0):
    """The pixels of a thicket's tile by its corner mask: each side whose two corners are bare pulls in and
    swells in clumps, each bare corner is round. With `around` px also outside the tile, for the shading."""
    west, east = not mask & (NW | SW), not mask & (NE | SE)
    north, south = not mask & (NW | NE), not mask & (SW | SE)
    inside = set()
    for y in range(-around, T + around):
        for x in range(-around, T + around):
            px, py = x + 0.5, y + 0.5
            dw = px - HEDGE_IN - 1.2 + bump(py, salt + 1) if west else 99.0
            de = T - px - HEDGE_IN - 1.2 + bump(py, salt + 2) if east else 99.0
            dn = py - HEDGE_IN - 1.4 + bump(px, salt + 3) if north else 99.0
            ds = T - py - HEDGE_IN - 0.6 + bump(px, salt + 4) if south else 99.0
            if min(dw, de, dn, ds) <= 0:
                continue
            keep = True
            for bit, cx, cy, across, down in ((NW, 0, 0, dw, dn), (NE, T, 0, de, dn), (SW, 0, T, dw, ds), (SE, T, T, de, ds)):
                if mask & bit:
                    continue
                if across < 90 and down < 90:
                    r = 6.2
                    if across < r and down < r and math.hypot(r - across, r - down) > r:
                        keep = False
                elif across > 90 and down > 90 and math.hypot(px - cx, py - cy) < 3.6:
                    keep = False
            if keep:
                inside.add((x, y))
    return inside


def thicket_tile(shape, salt=0, front=4, whole=None):
    """Paints a thicket on the pixels of `shape`: an outline, a lit crown on its top and left, a dark front
    with the stems showing on its south, and the canopy's key inside. `whole`: the shape with the pixels
    round the tile, so an edge that lies past the border is known."""
    all_round = whole if whole is not None else shape
    tile = canvas(T, T)

    def bare(x, y):
        return (x, y) not in all_round and (whole is not None or (0 <= x < T and 0 <= y < T))
    for x, y in shape:
        if not (0 <= x < T and 0 <= y < T):
            continue
        below = next((k for k in range(1, front + 3) if bare(x, y + k)), 99)
        above = next((k for k in range(1, 4) if bare(x, y - k)), 99)
        side = min(next((k for k in range(1, 4) if bare(x - k, y)), 99), 99)
        right = next((k for k in range(1, 4) if bare(x + k, y)), 99)
        if min(below, above, side, right) == 1:
            key = "q"
        elif below <= front + (noise(x // 2, salt, 5) > 0.5):
            r = noise(x, y, salt, 6)
            key = ("q" if r < 0.3 else "v") if below <= 2 else ("e" if r < 0.6 else "v")
        elif above == 2 or side == 2:
            key = "g" if noise(x // 2, y // 2, salt, 7) < 0.78 else "G"
        elif right == 2:
            key = "e"
        elif above == 3 and noise(x, y, salt, 8) < 0.45:
            key = "g"
        else:
            key = "G"
        dot(tile, x, y, key)
    return tile


def brush_sheet():
    """The scrub's own tiles: 16 corner masks, four lone bushes and four whole pieces."""
    sheet = canvas(4 * T, 6 * T)
    for mask in range(16):
        sheet.paste(thicket_tile(thicket_shape(mask, 0), 0, whole=thicket_shape(mask, 0, 6)), mask % 4 * T, mask // 4 * T)
    for column in range(4):
        sheet.paste(lone_bush(column), column * T, 4 * T)
        sheet.paste(canvas(T, T, "G"), column * T, 5 * T)
    return sheet


# The bushes by themselves: a big one, then three small enough for a shore cell.
BUSHES = (
    ("....qqqqq.....",
     "..qqgGggGqqq..",
     ".qgGGgGGGgGGq.",
     "qgGgGGGgGGGGeq",
     "qGGGGgGGGGgGeq",
     "qGgGGGGeGGGGeq",
     "qGGGeGGGGGGeeq",
     "qeGGGGGeGGeevq",
     ".qeGGeGGGeevq.",
     ".qqeeveeeevqq.",
     "..qqvvvvvqqq..",
     "....qqqqq....."),
    ("...qqqq....",
     ".qqgGgGqq..",
     "qgGGGGgGGq.",
     "qGgGGGGGGeq",
     "qGGGgGGGeeq",
     "qeGGGGeGevq",
     ".qeeGGeevq.",
     ".qqvevvqq..",
     "...qqqq...."),
    ("......qqq..",
     ".qqq.qgGGq.",
     "qgGGqgGgGGq",
     "qGmGGGGGGeq",
     "qGGGgGGmGeq",
     "qeGGGGeGevq",
     ".qeeveeevq.",
     "..qqvvvqq..",
     "....qqq...."),
    ("..qqqqq....",
     ".qgGGgGqq..",
     "qgGPGGGgGq.",
     "qGPPGGGGGeq",
     "qGGGgGPGeeq",
     "qeGGGPPeevq",
     ".qeeGGeevq.",
     "..qqvvvqq..",
     "....qqq...."),
)


def lone_bush(column):
    """A bush by itself: a big one, a small round one, one in flower and a sea grape."""
    tile = canvas(T, T)
    rows = BUSHES[column]
    stamp(tile, rows, (T - len(rows[0])) // 2, T - 2 - len(rows))
    return tile


# The sprig of a shore cell too narrow for a bush.
SPRIG = ("..q..q..", ".qgqqGq.", "qGeGgeeq", ".qeGeqq.", "..qvvq..", "...qq...")


def shore_brush_sheet(sand):
    """The scrub where the sand under it is cut by the sea: column the sand's mask, 16 rows of own masks, in
    three looks. The thicket is cut two pixels inside the sand and gets its edge there too, so no bush ever
    hangs over the water. A bush by itself (own mask 0) is one of the small ones, or the sprig, moved whole
    onto the sand: never cut (art-coast-pass D1)."""
    sheet = canvas(16 * T, 3 * 16 * T)
    sprig = canvas(T, T)
    stamp(sprig, SPRIG, 4, 5)
    for s in range(15):
        deep = steps_in(shape_of(sand, s))
        dry = {p for p, d in deep.items() if d > 2.9}
        edge = terrain.sheet_tile(sand, s)
        for look in range(3):
            if s:
                found = terrain.fitted(edge, terrain.shore_field(edge), [lone_bush(look + 1), sprig], [2, 1, 0])
                sheet.paste(found[2], s * T, look * 16 * T)
            for own in range(16):
                if own & ~s or s and not own:
                    continue
                shape = thicket_shape(own, look * 10 if own == 0 else 0)
                shape = {p for p in shape if p in dry}
                if len(shape) < 14:
                    continue
                border = {(x, y) for x, y in shape}
                sheet.paste(thicket_tile(border, look, 3), s * T, (look * 16 + own) * T)
    return sheet


def plain_sheet():
    """Row by row of the plain sheet, the full tile: one whole piece of its key."""
    sheet = canvas(T, len(PLAIN_ROWS) * T)
    for row, name in enumerate(PLAIN_ROWS):
        rect(sheet, 0, row * T, T, T, FILL_KEYS[name])
    return sheet


def ragged(mask, x, y, salt):
    """Whether a pixel of an inland tile lies on the side of its marked corners, the edge ragged but the same
    at every border two tiles share."""
    def share(px, py):
        u, v = px / T, py / T
        nw, ne, sw, se = (1.0 if mask & bit else 0.0 for bit in (NW, NE, SW, SE))
        return (nw * (1 - u) + ne * u) * (1 - v) + (sw * (1 - u) + se * u) * v
    level = share(x + 0.5, y + 0.5)
    near = min(x, y, T - 1 - x, T - 1 - y)
    shake = (soft_noise(x, y, 4, salt) - 0.5) * 0.5
    return level + shake * min(near / 3.0, 1.0) > 0.5


def two_grounds(inner, outer, rows, edge, salt):
    """A sheet of 16 corner masks by `rows` looks: `inner` where the corner holds the feature, `outer`
    elsewhere, and `edge(tile, x, y, inside, probe)` painting where they meet."""
    sheet = canvas(16 * T, rows * T)
    for row in range(rows):
        for mask in range(16):
            tile = canvas(T, T, outer)

            def probe(x, y, mask=mask, row=row):
                return ragged(mask, min(max(x, 0), T - 1), min(max(y, 0), T - 1), salt + row * 7)
            for y in range(T):
                for x in range(T):
                    key = inner if probe(x, y) else outer
                    key = edge(x, y, probe) or key
                    dot(tile, x, y, key)
            sheet.paste(tile, mask * T, row * T)
    return sheet


def litter_edge(x, y, probe):
    here = probe(x, y)
    other = [probe(x + dx, y + dy) != here for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    if any(other) and noise(x, y, 121) < 0.55:
        return "e" if here else "B"
    return None


def pool_edge(x, y, probe):
    """Black water in the mud: a lit lip above it, its bank's shade on the water."""
    if probe(x, y):
        if not probe(x, y - 1) or not probe(x, y - 2):
            return "n"
        if not probe(x - 1, y) or not probe(x + 1, y):
            return "n"
        return "u" if noise(x // 4, y, 131) < 0.06 and 0 < y < T - 1 and 4 <= x < 12 else None
    if probe(x, y + 1):
        return "h"
    if probe(x, y - 1) or probe(x - 1, y) or probe(x + 1, y):
        return "p"
    return None


def soil_edge(x, y, probe):
    """Thin soil on the rock: its rim is a line of shade below and dry earth above."""
    if probe(x, y):
        return "V" if not (probe(x - 1, y) and probe(x + 1, y) and probe(x, y - 1) and probe(x, y + 1)) else None
    return "d" if probe(x, y - 1) else None


def cliff_edge(x, y, probe):
    """Where the flat rock ends: its last pixels catch the light and the drop starts black."""
    if probe(x, y):
        return "q" if not (probe(x, y - 1) and probe(x - 1, y) and probe(x + 1, y)) else None
    if probe(x, y + 1) or probe(x + 1, y) or probe(x - 1, y):
        return "W"
    if probe(x, y + 2):
        return "E"
    return "d" if probe(x, y - 1) else None


def pebble_edge(x, y, probe):
    here = probe(x, y)
    if here != probe(x, y + 1) and noise(x, y, 141) < 0.7:
        return "d" if here else "E"
    return None


def glade_sheet(front_only=False):
    """The inside of the scrub: thicket where the corner holds it, the floor of a clearing elsewhere.
    `front_only`: what stands before a body there, the same thicket and tall grass."""
    sheet = canvas(16 * T, 4 * T)
    for row in range(4):
        for mask in range(16):
            whole = glade_shape(mask, 6)
            shape = {(x, y) for x, y in whole if 0 <= x < T and 0 <= y < T}
            tile = canvas(T, T) if front_only else canvas(T, T, "O")
            if front_only:
                grass_front(tile, mask, row, shape)
            paint.over(tile, thicket_tile(shape, row, 4, whole))
            if not front_only and mask == 0:
                floor_marks(tile, row)
            sheet.paste(tile, mask * T, row * T)
    return sheet


def glade_shape(leafy, around):
    """The thicket round a clearing, by the corners that hold it: a leafy corner is a round quarter that
    reaches 8.6 px, a side with two of them is a hedge."""
    inside = set()
    for y in range(-around, T + around):
        for x in range(-around, T + around):
            px, py = min(max(x + 0.5, 0), T), min(max(y + 0.5, 0), T)
            u, v = px / T, py / T
            nw, ne, sw, se = (1.0 if leafy & bit else 0.0 for bit in (NW, NE, SW, SE))
            level = (nw * (1 - u) + ne * u) * (1 - v) + (sw * (1 - u) + se * u) * v
            wave = 0.07 * math.sin(px / T * 6 * math.pi) * math.sin(py / T * 6 * math.pi)
            if level + wave > 0.47:
                inside.add((x, y))
    return inside


def grass_front(tile, mask, row, shape):
    for x in range(T):
        tall = 3 + int(noise(x, row, mask, 151) * 5)
        for k in range(tall):
            y = T - 1 - k
            if (x, y) not in shape:
                dot(tile, x, y, "g" if k == tall - 1 and noise(x, row, 152) < 0.5 else ("e" if noise(x, k, row, 153) < 0.4 else "v" if k < 2 else "O"))


def floor_marks(tile, row):
    marks = ((), ((4, 6, GRASS["tuft"]),), ((9, 3, GRASS["seed"]), (3, 10, GRASS["low"])), ((7, 9, ("..w", ".wy", "..w")),))[row]
    for x, y, rows in marks:
        stamp(tile, rows, x, y)


# --- the sea ------------------------------------------------------------------------------------

def water():
    """One 64 px square of open water in the deep ramp's four colours: small crescents of light, each over a
    line of its own shade, far apart; the shader lays it twice, one over the other, and recolours it."""
    dark, base, light, glint = "JKLM"
    image = canvas(FILL, FILL, base)
    for i, (x, y) in enumerate(scattered(30, 9.5, 201)):
        length = 5 + int(noise(i, 202) * 6)
        for k in range(length):
            drop = 0 if 2 <= k <= length - 3 else 1
            dot(image, x + k, y + drop, light, True)
            if drop == 0:
                dot(image, x + k, y + 1, dark, True)
        if noise(i, 203) < 0.34:
            for k in range(length // 2 - 1, length // 2 + 1):
                dot(image, x + k, y, glint, True)
    return image


FOAM_ROWS = 16
FOAM_LAND = 5


def foam_strip():
    """The wash on a straight shore: 8 frames side by side, 17 px apart; row FOAM_LAND - 1 is the last sand
    pixel. A lace comes in, breaks white on the edge, runs up the sand and slides back."""
    sheet = canvas(8 * 17, FOAM_ROWS)
    ahead = (5.6, 4.4, 3.2, 2.0, 0.8, 0.2, 1.6, 3.2)  # how far out the wave's front stands, by frame
    up = (0, 0, 0, 1, 2.4, 1.6, 0.6, 0)
    for frame in range(8):
        for x in range(T):
            wave = 0.9 * math.sin((x / T) * 2 * math.pi) + 0.5 * math.sin((x / T) * 4 * math.pi + 1)
            for row in range(FOAM_ROWS):
                out = row - FOAM_LAND + 1  # 1 is the first water pixel
                key = "."
                if out == 1 or (out == 2 and (frame in (3, 4) and noise(x, frame, 210) < 0.45 or noise(x, frame, 211) < 0.35)):
                    key = "w"
                elif out <= 0 and -out < up[frame] + wave * 0.6:
                    key = "w" if -out >= up[frame] + wave * 0.6 - 1.4 else "x"
                elif out == 2:
                    key = "x"
                front = ahead[frame] + wave
                if out >= 3 and abs(out - front) < 0.75:
                    key = "w" if noise(x // 2, frame, 212) < 0.7 else "x"
                elif 3 <= out < front and noise(x, out, frame, 213) < 0.12:
                    key = "x"
                dot(sheet, frame * 17 + x, row, key)
    return sheet


def pieces(shapes_from):
    """Every source by its file name. `shapes_from` is the folder of today's sand and dune shapes."""
    sand_shapes = png.read_png(pathlib.Path(shapes_from) / "own_sand.png")
    dune_shapes = png.read_png(pathlib.Path(shapes_from) / "own_dune.png")
    sand = sand_sheet(sand_shapes)
    return {
        "fills.png": fills(), "fill_keys.png": fill_keys(),
        "own_sand.png": sand, "own_sand_thin.png": sand_thins(sand_shapes), "own_tips.png": tips(), "own_dune.png": dune_sheet(dune_shapes), "own_brush.png": brush_sheet(),
        "own_brush_shore.png": shore_brush_sheet(sand), "own_plain.png": plain_sheet(),
        "thicket.png": glade_sheet(), "thicket_front.png": glade_sheet(True),
        "leaf_litter.png": two_grounds("b", "v", 4, litter_edge, 301),
        "mud.png": two_grounds("q", "V", 4, pool_edge, 311),
        "penon.png": two_grounds("O", "a", 6, soil_edge, 321),
        "farallon.png": two_grounds("D", "a", 6, cliff_edge, 331),
        "chinas.png": two_grounds("s", "a", 6, pebble_edge, 341),
        "own_water.png": water(), "own_foam.png": foam_strip(),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--fixes", default=str(FIXES))
    args = parser.parse_args(argv)
    folder = pathlib.Path(args.fixes)
    for name, image in pieces(folder).items():
        png.write_png(folder / name, image)
        print(f"ground: {name} ({image.width}x{image.height})")
    return 0


if __name__ == "__main__":
    sys.exit(main())
