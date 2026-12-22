"""Paints the trees and plants (las-matas-de-verdad, docs/ART_RULES.md) at the size of the people who
walk under them: palms three people tall, a grove of casuarinas, a mango, a manchineel, the trees of the
mangrove and the lighthouse key, shrubs, low plants and the scarecrow.

A frond, a bough or a root is a curve with leaves on it, so the pictures are built from a few shapes that
grow: `frond`, `trunk`, `canopy`, `roots`. The light comes from the top left. Colours are the letters of
paint.KEYS. The pictures go in fixes/<area>/, whole, and the area's tool copies them; the same run always
gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/plants.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
import rim  # noqa: E402
from paint import canvas, dot, key_at, line, noise, outline, over, polygon, rect, recoloured, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"
BLACK = png.parse_colour("#000000")


# --- curves ---------------------------------------------------------------------------------------

def bezier(points, t):
    """The point at `t` of a curve through its control points (any number of them)."""
    while len(points) > 1:
        points = [(a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t) for a, b in zip(points, points[1:])]
    return points[0]


def walk(points, steps=240):
    """The pixels a curve passes, in order, each once, with the share of the way and the direction there."""
    found, last = [], None
    for i in range(steps + 1):
        t = i / steps
        x, y = bezier(points, t)
        at = (math.floor(x), math.floor(y))
        if at == last:
            continue
        last = at
        ax, ay = bezier(points, max(t - 0.02, 0))
        bx, by = bezier(points, min(t + 0.02, 1))
        size = math.hypot(bx - ax, by - ay) or 1
        found.append((at[0], at[1], t, (bx - ax) / size, (by - ay) / size))
    return found


# --- palms ----------------------------------------------------------------------------------------

# Leaf ramps, dark to light: between fronds, shade, body, light, edge.
LEAF = "qeGgg"
LEAF_DIM = "qeGGg"
LEAF_BACK = "qveeG"
LEAF_DRY = "pbBh6"


def unspeckle(image, key, into, most=3):
    """A crumb of `key`, up to `most` px, shut in by the drawing is noise: it takes `into`."""
    seen = set()
    for y in range(image.height):
        for x in range(image.width):
            if (x, y) in seen or key_at(image, x, y) != key:
                continue
            crumb, edge, open_side = [(x, y)], [(x, y)], False
            seen.add((x, y))
            while edge:
                cx, cy = edge.pop()
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)):
                    at = (cx + a, cy + b)
                    under = key_at(image, *at)
                    if under == "." and 0 in (a, b):
                        open_side = True
                    if under == key and at not in seen:
                        seen.add(at)
                        crumb.append(at)
                        edge.append(at)
            if len(crumb) <= most and not open_side:
                for cx, cy in crumb:
                    dot(image, cx, cy, into)


def frond(image, points, wide, ramp, up=0.5, gap=4, start=0.1, spread=0.75, phase=0):
    """One feathered leaf on its rib: long leaflets on the under side, shorter ones on the upper, all
    leaning toward the tip, with a slit every `gap` px, so it reads as a comb and not as a blade. Drawn on
    its own layer with a dark line round it, so the fronds under it stay apart."""
    seam, shade, body, light, edge = ramp
    layer = png.blank(image.width, image.height)
    slits, ribs = [], walk(points)
    for i, (x, y, t, dx, dy) in enumerate(ribs):
        if t < start:
            continue
        s = (t - start) / (1 - start)
        full = min(1.0, 0.3 + s * 3.0) * (1 - max(0, s - 0.5) / 0.5 * 0.7)
        slit = (i + phase) % gap == 0
        side = 1 if dx >= 0 else -1
        nx, ny = -dy * side, dx * side
        for sign, length, near, far in ((1, wide * full, body, shade), (-1, wide * full * up, light, light)):
            vx, vy = dx * (1 - spread * 0.4) + nx * sign * spread, dy * (1 - spread * 0.4) + ny * sign * spread + 0.25
            size = math.hypot(vx, vy) or 1
            count = round(length)
            for step in range(1, count + 1):
                px, py = math.floor(x + 0.5 + vx / size * step), math.floor(y + 0.5 + vy / size * step)
                if slit and s > 0.08:
                    slits.append((px, py, step / count, sign))
                dot(layer, px, py, near if step <= max(1, count * 0.55) else far)
    for px, py, share, sign in slits:
        if share > 0.6:
            layer.set(px, py, (0, 0, 0, 0)) if 0 <= px < layer.width and 0 <= py < layer.height else None
        elif sign == 1 and key_at(layer, px, py) == body:
            dot(layer, px, py, shade)
    for x, y, t, _dx, _dy in ribs:
        dot(layer, x, y, edge if t > 0.2 else body)
    outline(layer, seam)
    unspeckle(layer, seam, light)
    return over(image, layer)


def trunk(image, points, top, foot, ramp, ring=5):
    """A ringed palm trunk along a curve that rises from its foot: `top` and `foot` px wide, flared at the
    ground, each ring a dark seam over a lit lip, bowed as a ring seen from a little above."""
    seam, shade, body, light, edge = ramp
    rows = {}
    for i in range(1201):
        x, y = bezier(points, i / 1200)
        rows.setdefault(math.floor(y), (x, i / 1200))
    low = max(rows)
    for y, (x, t) in rows.items():
        up = low - y
        wide = foot + (top - foot) * t + max(0, 3.4 - up)
        left, right = math.floor(x - wide / 2 + 0.5), math.floor(x + wide / 2 + 0.5)
        for col in range(right - left):
            share = (col + 0.5) / (right - left)
            at = (up + (1 if 0.2 < share < 0.8 else 0)) % ring
            key = light if share < 0.3 else (body if share < 0.7 else shade)
            if at == 0:
                key = shade if share < 0.2 else seam
            elif at == ring - 1 and share < 0.7:
                key = edge if share < 0.5 else light
            dot(image, left + col, y, key)
    return rows


PALM_SIZE = (80, 88)
PALM_FOOT = (40, 88)
BARK = "bB6t5"


HEART = ("...g...", ".gGgGe.", "gGGgGev", "vGgGGev", ".vhOhv.", "..bhb..")


def palm(trunk_curve, heart, fronds):
    """A palm on its foot: the fronds behind, the trunk up its curve to the heart of the crown, the fronds
    in front. `heart` and the curve count from the foot, each frond's points from the heart."""
    image = canvas(*PALM_SIZE)
    fx, fy = PALM_FOOT
    hx, hy = fx + heart[0], fy + heart[1]
    back, front = fronds
    for points, wide, ramp, *rest in back:
        frond(image, [(hx, hy)] + [(hx + x, hy + y) for x, y in points], wide, ramp, *rest)
    layer = png.blank(*PALM_SIZE)
    trunk(layer, [(fx + x, fy - 2 + y) for x, y in trunk_curve] + [(hx, hy + 2)], 4, 6, BARK)
    outline(layer, "p")
    over(image, layer)
    for points, wide, ramp, *rest in front:
        frond(image, [(hx, hy)] + [(hx + x, hy + y) for x, y in points], wide, ramp, *rest)
    stamp(image, HEART, hx - 3, hy - 3)
    return image


CROWN = (
    # behind: up and away, in the shade of the rest
    [([(-9, -19), (-21, -13)], 6, LEAF_BACK), ([(10, -20), (23, -12)], 6, LEAF_BACK), ([(-2, -14), (4, -22)], 5, LEAF_BACK),
     ([(-13, -8), (-20, 9)], 6, LEAF_BACK), ([(13, -8), (21, 8)], 6, LEAF_BACK)],
    # in front: the long ones that arch over and hang
    [([(-16, -19), (-28, 0)], 8, LEAF), ([(17, -18), (29, 1)], 8, LEAF_DIM),
     ([(-11, -11), (-14, 15)], 7, LEAF), ([(11, -10), (15, 15)], 7, LEAF_DIM)],
)
# Tall and straight, its young leaves standing.
CROWN_UP = (
    [([(5, -4), (8, 21)], 5, LEAF_DRY), ([(-8, -18), (-19, -18)], 6, LEAF_BACK), ([(9, -18), (20, -17)], 6, LEAF_BACK), ([(1, -14), (-3, -24)], 5, LEAF_BACK),
     ([(-15, -6), (-22, 11)], 6, LEAF_BACK), ([(14, -7), (19, 12)], 6, LEAF_BACK)],
    [([(-15, -16), (-28, -4)], 8, LEAF), ([(17, -17), (28, -2)], 8, LEAF_DIM),
     ([(-12, -13), (-18, 10)], 7, LEAF), ([(10, -13), (17, 13)], 7, LEAF_DIM), ([(-5, -7), (-6, 13)], 6, LEAF)],
)
# Leaning out over the beach, the crown swept back.
CROWN_LEAN = (
    [([(-8, -17), (-20, -11)], 6, LEAF_BACK), ([(9, -21), (24, -16)], 6, LEAF_BACK), ([(3, -13), (9, -21)], 5, LEAF_BACK),
     ([(-11, -5), (-18, 12)], 6, LEAF_BACK), ([(14, -10), (24, 5)], 6, LEAF_BACK)],
    [([(-15, -16), (-26, 4)], 8, LEAF), ([(18, -20), (30, -4)], 8, LEAF_DIM),
     ([(-9, -9), (-10, 17)], 7, LEAF), ([(12, -12), (18, 13)], 7, LEAF_DIM), ([(5, -6), (6, 13)], 6, LEAF_DIM)],
)


# Where each look's crown is, from its foot: structure_art.tres moves the coconuts, the nest and the gull
# by the difference to the first (`palm_crowns`).
HEARTS = {"palm": (4, -62), "palm_bowed": (-10, -58), "palm_upright": (0, -62)}
COCO = ("..ppp..", ".ptBBp.", "pTtBBbp", "ptBBbbp", "pBBbbbp", ".pbbbp.", "..ppp..")
# From the heart, in the order they show: one either side of the trunk, the third under them.
COCOS = ((-7, 1), (2, 2), (-3, 7))
NEST = (
    ".....ppp..ppp.....",
    ".p..pWWEppWWEp..p.",
    "pTp.pWEFppWEFp.pTp",
    "ptTppEFFppEFFpptTp",
    "pttTTtTTtTTtTTTttp",
    ".p6TtB6TtB6TtB66p.",
    ".pB6tB66tB66tB6Bp.",
    "..pbB6bBB6bBB6bp..",
    "...ppbbbppbbbpp...",
    ".....ppp..ppp.....",
)


def palm_common():
    return palm([(0, 0), (0, -12), (-14, -40)], HEARTS["palm"], CROWN)


def palm_bowed():
    return palm([(0, 0), (-1, -12), (-18, -24), (-11, -46)], HEARTS["palm_bowed"], CROWN_LEAN)


def palm_upright():
    return palm([(0, 0), (0, -14), (3, -36)], HEARTS["palm_upright"], CROWN_UP)


def coconuts(count):
    """The overlay of `count` coconuts on the first look's frame."""
    image = canvas(*PALM_SIZE)
    hx, hy = PALM_FOOT[0] + HEARTS["palm"][0], PALM_FOOT[1] + HEARTS["palm"][1]
    for x, y in COCOS[:count]:
        stamp(image, COCO, hx + x, hy + y)
    return image


def palm_nest():
    """A gull's nest of sticks in the heart of the crown, two eggs over its rim."""
    image = canvas(*PALM_SIZE)
    stamp(image, NEST, PALM_FOOT[0] + HEARTS["palm"][0] - 9, PALM_FOOT[1] + HEARTS["palm"][1] - 11)
    return image


# --- trees ----------------------------------------------------------------------------------------

# A spray of leaves, by how it hangs: "#" is leaf, "+" the lit edge, "-" the shaded one.
ROUND = (".+#.", "+##-", "####", ".#--")
SMALL = (".+.", "+#-", ".#-")
DROOP = (".+#.", "+##-", "+#.-", "#..-")
BROAD = (".++#.", "+###-", "####-", ".##-.")


def spray(image, shape, x, y, key, lit, dark):
    for dy, row in enumerate(shape):
        for dx, mark in enumerate(row):
            if mark != ".":
                dot(image, x + dx, y + dy, {"#": key, "+": lit, "-": dark}[mark])


def settle(image, ramp):
    """Tones in clumps, not in dust: a pixel with no neighbour of its own tone takes the one round it."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            key = key_at(source, x, y)
            if key not in ramp:
                continue
            near = [key_at(source, x + a, y + b) for a, b in ((-1, 0), (0, -1), (1, 0), (0, 1))]
            if key in near or "." in near:
                continue
            dot(image, x, y, max(near, key=lambda k: (near.count(k), k in ramp)))


def bough(image, cx, cy, rx, ry, ramp, salt, shape=ROUND, step=3, cut=(0.08, 0.4, 0.86), seam="q"):
    """One cushion of leaves lit from the top left: sprays laid from the dark ones to the light, so its
    edge is leaves and its light lies on it in clumps. Drawn on its own layer with a dark line round it."""
    layer = png.blank(image.width, image.height)
    high, wide = len(shape), len(shape[0])
    spots = []
    for gy in range(-int(ry / step) - 1, int(ry / step) + 2):
        for gx in range(-int(rx / step) - 1, int(rx / step) + 2):
            x = gx * step + (gy % 2) * step / 2 + (noise(gx, gy, salt) - 0.5) * 2
            y = gy * step + (noise(gx, gy, salt + 1) - 0.5) * 1.6
            nx, ny = x / rx, y / ry
            d = nx * nx + ny * ny
            if d > 1:
                continue
            light = -0.45 * nx - 0.75 * ny + 0.55 * math.sqrt(1 - d) + (noise(gx, gy, salt + 2) - 0.5) * 0.3
            spots.append((sum(1 for level in cut[:len(ramp) - 2] if light > level), cx + x - wide / 2, cy + y - high / 2))
    for level, x, y in sorted(spots, key=lambda s: (s[0], s[2])):
        tone = level + 1
        spray(layer, shape, round(x), round(y), ramp[tone], ramp[min(tone + (1 if level else 0), len(ramp) - 1)], ramp[tone - 1])
    outline(layer, seam)
    unspeckle(layer, seam, ramp[1])
    settle(layer, ramp)
    return over(image, layer)


def canopy(image, boughs, ramp, salt, **more):
    """Boughs from the far ones to the near."""
    for i, (cx, cy, rx, ry) in enumerate(boughs):
        bough(image, cx, cy, rx, ry, ramp, salt + i * 17, **more)
    return image


def limb(image, points, wide_from, wide_to, ramp, seam="p"):
    """A trunk, a branch or a root along a curve, lit on its left, with a dark line round it."""
    shade, body, light = ramp
    layer = png.blank(image.width, image.height)
    for i in range(401):
        t = i / 400
        x, y = bezier(points, t)
        ax, ay = bezier(points, max(t - 0.02, 0))
        bx, by = bezier(points, min(t + 0.02, 1))
        wide = wide_from + (wide_to - wide_from) * t
        flat = abs(bx - ax) > abs(by - ay)
        left = math.floor((y if flat else x) - wide / 2 + 0.5)
        for col in range(max(1, round(wide))):
            share = (col + 0.5) / max(1, round(wide))
            key = light if share < 0.34 else (body if share < 0.7 else shade)
            if round(wide) <= 1:
                key = body
            dot(layer, math.floor(x) if flat else left + col, left + col if flat else math.floor(y), key)
    outline(layer, seam)
    return over(image, layer)


TREE_SIZE = (64, 72)
MANGLE = "qveGg"
ROOT = "bB3"
ROOT_BACK = "pbb"


def roots(image, x, top, ground, reaches):
    """Prop roots: arches that leave the trunk and splay down to the mud, the far ones first and darker."""
    for reach, foot, rise, tone in reaches:
        limb(image, [(x, top + rise), (x + reach * 0.6, top + rise - 4), (x + reach * 0.92, top + rise + 8), (x + reach, ground + foot)],
             2, 2, tone)


def pods(image, spots):
    """The mangrove's seedlings, long green pods that hang ready to drop."""
    for x, y in spots:
        stamp(image, ("qOq", "qGq", "qGq", "qOq", ".q."), x - 1, y)


def mangrove_a():
    """A round crown on a trunk that stands clear of the mud on its arches."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(47, 26, 12, 8), (17, 25, 12, 8)], MANGLE, 101)
    roots(image, 32, 42, 68, [(-15, 0, 4, ROOT_BACK), (16, 0, 3, ROOT_BACK), (-3, 0, 8, ROOT_BACK)])
    limb(image, [(33, 48), (35, 44), (29, 38), (32, 24)], 5, 4, ROOT)
    limb(image, [(33, 42), (39, 36), (45, 26)], 3, 2, ROOT)
    limb(image, [(31, 40), (25, 35), (19, 26)], 3, 2, ROOT)
    roots(image, 32, 45, 71, [(-25, -1, 0, ROOT), (25, -1, -1, ROOT), (-9, 0, 5, ROOT), (10, 0, 4, ROOT)])
    canopy(image, [(40, 12, 14, 9), (23, 14, 15, 10), (51, 21, 9, 7), (11, 22, 9, 7), (32, 23, 14, 8)], MANGLE, 131)
    pods(image, ((26, 31), (41, 30), (12, 30)))
    return image


def mangrove_b():
    """Taller, its trunk thrown to one side by an old wind."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(20, 27, 11, 7), (45, 20, 12, 9)], MANGLE, 203)
    roots(image, 34, 45, 68, [(-17, 0, 2, ROOT_BACK), (14, 0, 5, ROOT_BACK)])
    limb(image, [(35, 51), (40, 44), (24, 38), (28, 18)], 5, 4, ROOT)
    limb(image, [(33, 41), (41, 34), (46, 24)], 3, 2, ROOT)
    roots(image, 35, 47, 71, [(-24, -2, 1, ROOT), (22, -1, -2, ROOT), (-8, 0, 6, ROOT), (9, 0, 4, ROOT)])
    canopy(image, [(32, 9, 12, 8), (18, 16, 13, 9), (42, 14, 13, 9), (50, 24, 8, 6), (26, 25, 14, 8), (11, 25, 8, 6)], MANGLE, 233)
    pods(image, ((22, 33), (47, 31)))
    return image


def mangrove_c():
    """Two trunks from one mat of roots under a wide low crown."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(32, 24, 16, 9)], MANGLE, 303)
    roots(image, 24, 46, 68, [(-6, 0, 5, ROOT_BACK), (18, 0, 2, ROOT_BACK)])
    roots(image, 42, 46, 68, [(-14, 0, 3, ROOT_BACK), (5, 0, 6, ROOT_BACK)])
    limb(image, [(23, 52), (24, 44), (18, 40), (21, 26)], 4, 3, ROOT)
    limb(image, [(42, 52), (41, 44), (47, 38), (43, 24)], 4, 3, ROOT)
    roots(image, 23, 48, 71, [(-17, -1, 0, ROOT), (8, 0, 4, ROOT)])
    roots(image, 43, 48, 71, [(17, -1, -1, ROOT), (-9, 0, 4, ROOT)])
    canopy(image, [(22, 15, 14, 9), (44, 14, 14, 9), (32, 12, 11, 7), (10, 24, 8, 7), (54, 23, 8, 7), (24, 27, 13, 8), (44, 27, 12, 8)], MANGLE, 331)
    pods(image, ((17, 35), (36, 35), (50, 35)))
    return image


SNAG = "das"


def mangrove_dead():
    """One the salt killed: silver wood, its roots still holding."""
    image = canvas(*TREE_SIZE)
    roots(image, 32, 46, 68, [(-15, 0, 3, ROOT_BACK), (14, 0, 4, ROOT_BACK)])
    limb(image, [(28, 27), (20, 25), (19, 10)], 2, 1, SNAG, "n")
    limb(image, [(34, 36), (45, 32), (43, 19), (51, 9)], 3, 1, SNAG, "n")
    limb(image, [(44, 26), (51, 27), (57, 21)], 2, 1, SNAG, "n")
    limb(image, [(44, 20), (41, 15), (42, 9)], 1, 1, SNAG, "n")
    limb(image, [(21, 21), (15, 21), (11, 16)], 1, 1, SNAG, "n")
    limb(image, [(30, 40), (22, 40), (13, 34), (10, 28)], 2, 1, SNAG, "n")
    limb(image, [(33, 53), (38, 44), (23, 30), (32, 6)], 6, 2, SNAG, "n")
    stamp(image, (".n.", "nsn", "nan"), 30, 5)
    roots(image, 32, 48, 71, [(-24, -1, 0, ROOT), (23, -1, 0, ROOT), (-8, 0, 5, ROOT), (9, 0, 5, ROOT)])
    return image


def almacigo():
    """The gumbo limbo, the tourist tree: a red skin that peels in the sun."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(16, 22, 11, 8), (49, 24, 10, 8)], MANGLE, 401)
    limb(image, [(32, 44), (38, 36), (46, 22)], 4, 2, "3oo")
    limb(image, [(31, 42), (24, 34), (18, 22)], 4, 2, "3oo")
    layer = png.blank(*TREE_SIZE)
    limb(layer, [(32, 70), (31, 54), (34, 42), (32, 20)], 8, 4, "33o")
    for x, y, rows in ((29, 52, ("tt", ".r")), (33, 60, ("rt", "rt", ".r")), (31, 45, ("rt",)), (29, 63, ("t.", "tr")), (32, 38, ("tr",)), (34, 49, ("r", "r"))):
        stamp(layer, rows, x, y)
    over(image, layer)
    stamp(image, (".pp......pp.", "p33pooo3p33p", "p3oooo333r3p", ".pppppppppp."), 26, 68)
    canopy(image, [(40, 11, 14, 9), (22, 12, 14, 9), (52, 17, 9, 7), (11, 18, 8, 6), (32, 21, 13, 7)], MANGLE, 431)
    return image


def caoba():
    """The hardwood of the hammock: a grey bole on buttresses under a dark dome."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(18, 28, 11, 8), (46, 28, 11, 8)], "qveGG", 501)
    limb(image, [(32, 46), (39, 38), (45, 26)], 4, 2, "Dda", "n")
    limb(image, [(31, 46), (24, 38), (19, 27)], 4, 2, "Dda", "n")
    layer = png.blank(*TREE_SIZE)
    limb(layer, [(31, 70), (32, 56), (32, 44), (32, 24)], 9, 6, "Ddd", "n")
    for y in range(36, 68):
        if noise(y, 7) < 0.45:
            dot(layer, 30 + int(noise(y, 8) * 5), y, "D")
        if noise(y, 9) < 0.35:
            dot(layer, 28, y, "a")
    over(image, layer)
    stamp(image, ("....nn.......nn...", "..nnadn....nDDnn..", ".naaddnnnnnDdDDDn.", ".nnnnnnnnnnnnnnnn."), 23, 68)
    canopy(image, [(32, 9, 14, 8), (20, 16, 13, 9), (45, 16, 13, 9), (12, 25, 9, 7), (53, 25, 8, 7), (32, 25, 14, 9)], "qveGG", 531)
    return image


# --- shrubs ---------------------------------------------------------------------------------------

SHRUB_SIZE = (48, 56)


def fan(image, cx, cy, reach, ramp, first, last, blades=8, squash=0.85):
    """A fan palm's leaf: a pleated half-wheel out of one point, each pleat lit on one side and dark on
    the other, its rim cut into the blades' ends."""
    seam, shade, body, light = ramp
    layer = png.blank(image.width, image.height)
    for y in range(image.height):
        for x in range(image.width):
            dx, dy = x + 0.5 - cx, (cy - y - 0.5) / squash
            far = math.hypot(dx, dy)
            turn = math.degrees(math.atan2(dy, dx))
            while turn < first:
                turn += 360
            if turn > last or far > reach:
                continue
            at = (turn - first) / (last - first) * blades
            pleat = at - math.floor(at)
            if far > reach * (0.72 + 0.28 * (1 - abs(2 * pleat - 1))):
                continue
            key = light if pleat > 0.55 else (body if pleat > 0.2 or far < reach * 0.5 else shade)
            if far < reach * 0.3:
                key = shade
            dot(layer, x, y, key)
    outline(layer, seam)
    return over(image, layer)


GRAPES = (".nPn.", "nPmPn", "nmPPn", "nPPin", ".nPn.", "..n..")


def uva_caleta():
    """The sea grape: leaves as round as plates, some gone red, and the grapes in strings."""
    image = canvas(*SHRUB_SIZE)
    limb(image, [(24, 54), (22, 46), (15, 40), (12, 30)], 3, 2, ROOT)
    limb(image, [(25, 54), (27, 46), (33, 40), (36, 28)], 3, 2, ROOT)
    canopy(image, [(13, 34, 11, 9), (35, 34, 11, 9), (24, 24, 13, 9)], "qveGg", 601, shape=BROAD, step=4)
    canopy(image, [(16, 25, 11, 8), (33, 26, 11, 8), (24, 36, 13, 9)], "qveGg", 641, shape=BROAD, step=4)
    for x, y in ((10, 27), (31, 22), (38, 34), (20, 19)):
        stamp(image, (".oo.", "orrr", "rrrp", ".rp."), x, y)
    for x, y in ((12, 36), (30, 35), (21, 40)):
        stamp(image, GRAPES, x, y)
    return image


def guano():
    """The thatch palm: a thin trunk in its old skirt and pleated fans, green above and silver below."""
    image = canvas(*SHRUB_SIZE)
    fan(image, 24, 26, 22, "qqve", 40, 140, 7)
    limb(image, [(24, 54), (23, 44), (25, 34), (24, 22)], 5, 3, "bB6")
    for y in range(29, 53, 4):
        for x in range(20, 29):
            if key_at(image, x, y) in ("b", "B", "6"):
                dot(image, x, y, "b")
    fan(image, 24, 22, 14, "pbht", 232, 308, 6, 1.0)
    fan(image, 17, 22, 13, "qDas", 165, 265, 6)
    fan(image, 31, 22, 13, "qDda", 275, 375, 6)
    fan(image, 16, 20, 14, "qeGg", 75, 200, 8)
    fan(image, 32, 20, 14, "qveG", -20, 105, 8)
    fan(image, 24, 23, 12, "qeGg", 20, 160, 7)
    return image


FLOWER = (".mR.R.", "mRRrRR", ".RryrR", "mRrorr", "RRrRRr", ".r..r.")


def marpacifico():
    """The hibiscus somebody planted: a bush at a person's chest, red flowers with their yellow tongue."""
    image = canvas(*SHRUB_SIZE)
    canopy(image, [(12, 43, 8, 8), (36, 43, 8, 8), (24, 34, 12, 8)], MANGLE, 701)
    canopy(image, [(15, 37, 9, 7), (33, 37, 9, 7), (24, 44, 14, 9), (10, 48, 7, 5), (38, 48, 7, 5)], MANGLE, 733)
    for x, y in ((12, 33), (28, 29), (33, 40), (19, 42), (6, 44), (27, 48)):
        stamp(image, FLOWER, x, y)
    return image


def yana():
    """The buttonwood: a trunk the wind wrung like a cloth, its leaves all to one side."""
    image = canvas(*SHRUB_SIZE)
    canopy(image, [(34, 22, 9, 7)], MANGLE, 801)
    limb(image, [(21, 32), (13, 30), (11, 22)], 3, 2, "Dda", "n")
    limb(image, [(24, 54), (14, 46), (32, 42), (20, 32), (28, 18)], 6, 3, "Dda", "n")
    limb(image, [(25, 40), (36, 38), (37, 28)], 3, 2, "Dda", "n")
    stamp(image, ("...nn......nn..", "..naannnnnnddn.", ".ndddnn..nnDDDn", ".nnnnn....nnnnn"), 16, 52)
    canopy(image, [(26, 10, 13, 8), (12, 20, 9, 7), (37, 17, 9, 7), (25, 21, 12, 7), (39, 28, 7, 5)], MANGLE, 831)
    return image


SHRUBS = (uva_caleta, guano, marpacifico, yana)
TREES = (mangrove_a, mangrove_b, mangrove_c, mangrove_dead, almacigo, caoba)


def sheet(pieces):
    """Pictures of one size side by side."""
    made = [piece() for piece in pieces]
    image = png.blank(made[0].width * len(made), made[0].height)
    for i, piece in enumerate(made):
        over(image, piece, i * piece.width)
    return image


# --- low plants: one cell each --------------------------------------------------------------------

LOW_SIZE = (16, 16)


def low(*layers):
    image = canvas(*LOW_SIZE)
    for layer in layers:
        layer(image)
    return image


def arches():
    """Prop roots with their tree out of sight: two arches, one over the other."""
    return low(lambda i: limb(i, [(9, 5), (5, 4), (4, 10), (4, 14)], 1, 1, ROOT_BACK),
               lambda i: limb(i, [(3, 14), (3, 4), (8, 1), (12, 5), (13, 15)], 2, 2, ROOT),
               lambda i: limb(i, [(8, 5), (9, 9), (9, 14)], 1, 1, ROOT))


def arch_low():
    return low(lambda i: limb(i, [(12, 6), (14, 9), (14, 14)], 1, 1, ROOT_BACK),
               lambda i: limb(i, [(2, 15), (2, 5), (9, 4), (11, 14)], 2, 2, ROOT))


def seedlings():
    """Mangrove pods that took: a stalk and its first two leaves."""
    image = canvas(*LOW_SIZE)
    for x, y in ((2, 6), (10, 4), (6, 8)):
        limb(image, [(x + 1, y + 3), (x + 1, 14)], 1, 1, "bBB")
        stamp(image, ("qq.qq", "qGqgq", ".qeq."), x - 1, y)
        dot(image, x, y + 1, "G")
    return image


def fallen_log():
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "....pp..........",
        "...p6bp....pp...",
        ".pppBbppppp6bpp.",
        "p6666t666666666p",
        "ptT5pBGGeB6BBBbp",
        "p5pTpBGeeBBBbBbp",
        "ptT5pBeeBBbBBbbp",
        "p6666bbbbbbbbbp.",
        ".pppppppppppppp."), 0, 6)
    return image


def breathers():
    """The black mangrove's breathing roots, fingers up out of the mud."""
    image = canvas(*LOW_SIZE)
    for x, y in ((3, 7), (8, 4), (13, 8), (5, 11), (11, 11), (1, 12)):
        for row in range(y, 16):
            dot(image, x, row, "F" if row < y + 2 else "a")
            dot(image, x + 1, row, "D" if row > y else "n")
            dot(image, x - 1, row, "n")
        dot(image, x, y - 1, "n")
    return image


def tuft(image, x, y, blades, dark, body, light):
    """Grass from one root: the blades behind dark, each in front a lit back over its own shade."""
    for i, (mx, my, tx, ty) in enumerate(blades):
        near = i >= len(blades) // 2
        for px, py, t, _dx, _dy in walk([(x + 0.5, y + 0.5), (x + mx, y + my), (x + tx, y + ty)]):
            if near and t < 0.75:
                dot(image, px, py + 1, dark)
            dot(image, px, py, (light if t > 0.45 else body) if near else (body if t > 0.6 else dark))
    return image


BLADES = ((-2, -9, -4, -12), (2, -9, 5, -11), (0, -9, 1, -13), (-5, -8, -7, -5), (5, -7, 7, -4),
          (-3, -8, -6, -9), (3, -8, 6, -8), (-4, -3, -7, -1), (4, -4, 7, -1), (-1, -8, -2, -11), (1, -6, 3, -9))


def fern():
    return tuft(canvas(*LOW_SIZE), 7, 14, BLADES, "v", "G", "g")


def dry_grass():
    return tuft(canvas(*LOW_SIZE), 7, 14, BLADES[::-1][3:] + BLADES[3:6], "h", "6", "5")


def romerillo():
    """Romerillo: a low cushion with white stars, the tea every grandmother makes."""
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "....qqqqqq......",
        "..qqGgwGGeqq....",
        ".qGggwywGGeeq...",
        ".qwgGGwGGewGeq..",
        "qwywGgGGewyweq..",
        "qGwGGewGeGweevq.",
        "qGGGewyweeGevvq.",
        ".qGeeGweevwevq..",
        ".qqeGeeevwywqq..",
        "...qqvveevwq....",
        ".....qqqqqq....."), 1, 4)
    return image


def purslane():
    """Purslane: a mat of fat leaves, a flower or two."""
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "......g....m....",
        "..g..gGe..mym...",
        ".gGe.GGeeGGme...",
        "gGeeGgGvgGeGGe..",
        ".evgGeevGGeevgG.",
        "eGGGevGgeevgGeev",
        ".vvevvGeevvvevv."), 0, 9)
    return image


def boulder():
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "....nnnnn.......",
        "..nnEEEEFnnn....",
        ".nEEEEFFFaaan...",
        "nEEEFFFFaaaddn..",
        "nEFFFFnaaaddddn.",
        "nFFFanaaaadddDn.",
        "nFaaanaadddddDn.",
        "naaaddnddddDDDn.",
        ".nddddDDDDDDnn..",
        "..nnnnnnnnnn...."), 1, 6)
    return image


def stones():
    image = canvas(*LOW_SIZE)
    stamp(image, (
        ".......nnnn.....",
        ".....nnEEFFnn...",
        "..nnnEEEFFaaan..",
        ".nEEEnFFFaaadn..",
        "nEEFFanaaadddDn.",
        "nFFaaadnddddDDn.",
        ".naadddDnDDDnn..",
        "..nnnnnnnnnn...."), 0, 8)
    return image


def sprout():
    """What grows in a crack: a tuft with two stones to hold it."""
    image = canvas(*LOW_SIZE)
    for points, ramp in (([(7, 12), (4, 8), (2, 8)], "veG"), ([(8, 12), (11, 7), (13, 7)], "vee"), ([(8, 12), (7, 6), (9, 3)], "eGg")):
        limb(image, points, 1, 1, ramp, "q")
    stamp(image, (".nn......nn..", "nEFn....nFan.", "naann..nnadn.", ".nnn....nnnn."), 1, 12)
    return image


LOW_PLANTS = (arches, arch_low, seedlings, fallen_log, breathers, fern, dry_grass, romerillo, purslane, boulder, stones, sprout)


# --- landmarks ------------------------------------------------------------------------------------

MANGO_SIZE = (64, 72)
MANGO = (".b.", "yo.", "yoo", "oor", "orR", ".r.")


def mata_mango():
    """The keeper's mango, older than the lighthouse's last coat of paint: a dome of long dark leaves with
    the fruit hanging under it on strings."""
    image = canvas(*MANGO_SIZE)
    more = {"shape": DROOP, "cut": (0.1, 0.5, 1.0)}
    canopy(image, [(16, 36, 13, 10), (48, 36, 13, 10), (32, 38, 14, 9)], "qveGg", 901, **more)
    limb(image, [(33, 50), (42, 44), (50, 34)], 4, 2, "bB6")
    limb(image, [(31, 50), (22, 44), (15, 34)], 4, 2, "bB6")
    limb(image, [(32, 70), (33, 60), (30, 50), (32, 34)], 9, 6, "bB6")
    stamp(image, ("...pp......ppp...", ".pp6Bpp..ppBbbp..", "p66BBbbppbBbbbbpp", ".ppppppppppppppp."), 24, 68)
    canopy(image, [(32, 11, 16, 9), (18, 18, 14, 10), (47, 18, 14, 10), (32, 24, 15, 9), (12, 30, 10, 8), (53, 30, 9, 8), (23, 34, 12, 8), (42, 34, 12, 8)],
           "qveGg", 931, **more)
    # new leaves come out red
    for x, y in ((27, 5), (12, 14), (50, 12)):
        stamp(image, (".o2.", "o3.3", "3..."), x, y)
    for x, y in ((9, 38), (19, 42), (28, 39), (37, 42), (46, 40), (54, 36), (24, 29), (42, 27)):
        stamp(image, ("ppp..", "p..p.", "p...p", "p...p", "p...p", ".p.p.", "..p.."), x - 1, y)
        stamp(image, MANGO, x, y)
    return image


GROVE_SIZE = (96, 104)
NEEDLES = "qveeG"
HAIR = (".+##", "+##-", "+#-.", "#.#-", "-.-.")


def casuarina(image, x, ground, height, west, spread, salt, tiers=6):
    """An Australian pine: a thin mast bent by the wind under plumes of needles that hang like hair, longer
    on the side the wind blows to, with daylight between them. `west` is how far its top leans."""
    curve = [(x, ground), (x + 1, ground - height * 0.35), (x - west * 0.25, ground - height * 0.7), (x - west, ground - height + 5)]
    more = {"shape": HAIR, "cut": (0.05, 0.35, 0.95)}
    plumes = []
    for tier in range(tiers):
        t = 0.4 + 0.58 * tier / (tiers - 1)
        bx, by = bezier(curve, t)
        small = 1 - (t - 0.4) / 0.6 * 0.72
        for side in (1, -1):
            long = spread * small * (1.0 if side < 0 else 0.66) * (0.9 + noise(tier, side + 2, salt) * 0.2)
            plumes.append((side, bx + side * long * 0.62, by + (0 if side < 0 else 4), long * 0.68, max(3.2, 5.6 * small), tier))
    for side, cx, cy, rx, ry, tier in plumes:
        if side > 0:
            bough(image, cx, cy, rx, ry, "qvvee", salt + tier, **more)
    limb(image, curve, 5, 1, "bBF", "n")
    for side, cx, cy, rx, ry, tier in plumes:
        if side < 0:
            bough(image, cx, cy, rx, ry, NEEDLES, salt + 50 + tier, **more)
    tx, ty = bezier(curve, 1)
    return bough(image, tx - 1, ty - 1, 4, 5, NEEDLES, salt + 99, **more)


def casuarinas():
    """Three thin casuarinas the wind keeps bent to the west, on a mat of their own needles."""
    image = canvas(*GROVE_SIZE)
    casuarina(image, 82, 97, 78, 13, 15, 1001, 6)
    casuarina(image, 27, 98, 68, 11, 14, 1101, 5)
    casuarina(image, 54, 101, 97, 17, 19, 1201, 7)
    for x, y in ((82, 97), (27, 98), (54, 101)):
        stamp(image, ("..nnFBbnn..", "nnbBbbBbbnn", "..nnnnnnn.."), x - 6, y)
    return image


# --- the manchineel (a creature: black outline, four frames) ----------------------------------------

MANZANILLO_SIZE = (56, 60)
MANZANITA = (".kkk.", "kgyGk", "kgGGk", "kGGek", ".kkk.")
DROP = (".k.", "kwk", "kCk", ".k.")
# Where the milk drips from the leaves, by frame of the rain.
DRIPS = (((6, 33), (13, 40), (20, 47), (35, 36), (40, 49), (49, 38), (45, 30), (10, 52), (17, 35)),
         ((6, 40), (13, 47), (20, 36), (35, 44), (40, 34), (49, 46), (45, 51), (10, 35), (32, 52)))


def black_edge(image):
    """What acts wears black: every drawn pixel beside a clear one."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if source.alpha(x, y) and any(not (0 <= x + a < image.width and 0 <= y + b < image.height) or not source.alpha(x + a, y + b)
                                          for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                dot(image, x, y, "k")
    return image


def manzanillo(stir=0, rain=-1):
    """Good shade and little green apples: a wide crown of shining leaves. `stir` moves its boughs a pixel,
    `rain` is the frame of the milk that drips off it."""
    image = canvas(*MANZANILLO_SIZE)
    ramp = "qeGgg"
    more = {"cut": (0.02, 0.62, 1.4)}
    sway = [(0, 0), (1, 0), (0, 1), (-1, 0), (1, 0), (0, 0), (-1, 0)] if stir else [(0, 0)] * 7
    deep = [(15, 26, 9, 7), (41, 26, 9, 7)]
    canopy(image, deep, "qveGG", 1301, **more)
    limb(image, [(28, 42), (36, 36), (43, 25)], 3, 2, "DdF", "k")
    limb(image, [(28, 42), (20, 36), (13, 25)], 3, 2, "DdF", "k")
    limb(image, [(28, 57), (29, 46), (26, 38), (28, 22)], 6, 4, "DdF", "k")
    stamp(image, ("...kk....kk...", ".kkFdkkkkDDkk.", "kFddkddDDkDDDk", ".kkkkkkkkkkkk."), 21, 55)
    near = [(28, 10, 13, 8), (15, 15, 11, 8), (41, 15, 11, 8), (10, 23, 7, 6), (46, 23, 7, 6), (28, 21, 13, 8)]
    canopy(image, [(cx + dx, cy + dy, rx, ry) for (cx, cy, rx, ry), (dx, dy) in zip(near, sway)], ramp, 1331, **more)
    for i, (x, y) in enumerate(((8, 24), (20, 24), (32, 26), (44, 23), (14, 14), (37, 12), (25, 9))):
        stamp(image, MANZANITA, x + sway[(i + 1) % 7][0], y + sway[(i + 2) % 7][1])
    for x, y in ((14, 55), (43, 54)):
        stamp(image, MANZANITA, x, y)
    if rain >= 0:
        for x, y in DRIPS[rain]:
            stamp(image, DROP, x, y)
    return black_edge(image)


MANZANILLO = (manzanillo, lambda: manzanillo(1), lambda: manzanillo(0, 0), lambda: manzanillo(1, 1))


# --- the straw militiaman --------------------------------------------------------------------------

SCARECROW_SIZE = (40, 56)
CAP = (
    "...nnnnnnnn....",
    "..nOOOOvvvVn...",
    ".nOOvvvvvvVVn..",
    ".nOvvvvvvvVVn..",
    ".nvvvVrrVvVVn..",
    ".nVVVVrrVVVVn..",
    "nqqqqqqqqqVVn..",
    ".nnnnnnnnnnnn..",
)
HEAD = (
    ".pppT555555nn..",
    "pthpT5555556pp.",
    "phtpp5p55p5pthp",
    ".pttTp5555p56hp",
    "phtpp5p55p5p6p.",
    ".ppT55555555tp.",
    "..pTpbpbpbp6p..",
    "..p5555555Bp...",
    "..pt5555tBhp...",
    "...phtthpp.....",
)
STRAW = (".pppp", "phtht", "pttht", ".phtt", "phtht", ".pppp")
GULL_ON_ARM = (
    "....nnn..",
    "...nwwwn.",
    "...nwnwoo",
    "n..nwwwn.",
    "nnnCwwwn.",
    "niiaCwwn.",
    ".niaaCn..",
    "..nnyn...",
    "...nyn...",
)
CARDBOARD = ("T5555556", "5bbb5bb6", "55555556", "5bb5bbb6", "55555556", "6666666B")


def espantapajaros():
    """A scarecrow in a militiaman's shirt, on guard since 2003, a card on its chest and a gull on its arm."""
    image = canvas(*SCARECROW_SIZE)
    # the pole in its heap of stones
    limb(image, [(19, 54), (19, 36)], 3, 3, "bB6", "n")
    stamp(image, ("...nnn..nnnn...", "..nEFannEFFan..", ".nEFFadnFaadan.", "nFaadnnnnndddDn", "nnnnnnnnnnnnnnn"), 12, 51)
    # the arms: a broomstick through two sleeves, straw for hands
    stamp(image, STRAW, 1, 21)
    stamp(image, tuple(row[::-1] for row in STRAW), 34, 21)
    layer = png.blank(*SCARECROW_SIZE)
    polygon(layer, [(5, 21), (14, 19), (25, 19), (34, 21), (34, 26), (26, 27), (26, 40), (13, 40), (13, 27), (5, 26)], "v")
    for x in range(5, 34):
        for y in range(18, 41):
            if key_at(layer, x, y) != "v":
                continue
            if key_at(layer, x, y - 1) == "." or x == 13 and y > 27:
                dot(layer, x, y, "O")
            elif x >= 23 and y > 26 or (y >= 25 and (x < 13 or x > 25)):
                dot(layer, x, y, "V")
    for x, y0, y1 in ((16, 34, 39), (21, 36, 39), (10, 22, 24), (29, 22, 24)):
        line(layer, x, y0, x, y1, "V")
    # the hem in rags, with the straw coming out
    for x, drop in ((13, 2), (14, 1), (17, 2), (18, 3), (21, 1), (22, 2), (25, 2)):
        for d in range(drop):
            dot(layer, x, 40 + d, "V")
    for x, drop in ((15, 3), (16, 2), (20, 3), (23, 3), (24, 1), (19, 1)):
        for d in range(drop):
            dot(layer, x, 40 + d, "t" if d % 2 == 0 else "h")
    outline(layer, "n")
    # a patch from another shirt
    stamp(layer, ("789", "898", "987"), 22, 35)
    over(image, layer)
    line(image, 15, 20, 16, 27, "t")
    line(image, 24, 20, 23, 27, "t")
    dot(image, 19, 21, "y")
    dot(image, 19, 24, "y")
    stamp(image, CARDBOARD, 16, 27)
    outline_at = [(x, 26) for x in range(16, 24)] + [(x, 33) for x in range(16, 24)] + [(15, y) for y in range(27, 33)] + [(24, y) for y in range(27, 33)]
    for x, y in outline_at:
        dot(image, x, y, "p")
    stamp(image, HEAD, 12, 10)
    stamp(image, CAP, 13, 3)
    stamp(image, GULL_ON_ARM, 28, 11)
    return image


PICTURES = {
    "structures/espantapajaros": espantapajaros,
    "creatures/manzanillo_arbol": lambda: sheet(MANZANILLO),
    "structures/mata_mango": mata_mango,
    "structures/casuarinas": casuarinas,
    "structures/palm": palm_common,
    "structures/palm_bowed": palm_bowed,
    "structures/palm_upright": palm_upright,
    "structures/palm_coconuts_1": lambda: coconuts(1),
    "structures/palm_coconuts_2": lambda: coconuts(2),
    "structures/palm_coconuts_3": lambda: coconuts(3),
    "structures/palm_nest": palm_nest,
    "terrain/trees": lambda: sheet(TREES),
    "terrain/shrubs": lambda: sheet(SHRUBS),
    "terrain/low_plants": lambda: sheet(LOW_PLANTS),
}
# The cell of a sheet that holds more than one picture.
CELLS = {
    "terrain/trees": TREE_SIZE,
    "terrain/shrubs": SHRUB_SIZE,
    "terrain/low_plants": LOW_SIZE,
    "creatures/manzanillo_arbol": MANZANILLO_SIZE,
}
# Grass at a person's feet has no line round it: it belongs to the ground.
UNLINED = ("terrain/low_plants",)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*", default=[])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    outlines = palette.outline_set()
    for name in args.names or PICTURES:
        image, cell = PICTURES[name](), CELLS.get(name)
        # a closed line round every piece, each in its own cell (docs/ART_RULES.md)
        cell = cell or (image.width, image.height)
        if name not in UNLINED:
            image = rim.rim(image, outlines, cell=cell, outline=BLACK if name.startswith("creatures/") else None)
        path = pathlib.Path(args.out) / (name + ".png")
        path.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(path, image)
        print(f"plants.py: {name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
