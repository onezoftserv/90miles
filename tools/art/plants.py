"""Paints the trees and plants (las-matas-de-verdad, docs/ART_RULES.md) at the size of the people who
walk under them: palms three people tall, a grove of casuarinas, a mango, a manchineel, the trees of the
mangrove and the lighthouse key, shrubs, low plants and the scarecrow.

A frond, a bough or a root is a curve with leaves on it, so the pictures are built from a few shapes that
grow: `frond`, `trunk`, `canopy`, `crown_of`, `needles`, `fan`, `roots`, `footing`; what is small is set by
hand in rows. The light comes from the top left. Colours are the letters of paint.KEYS. The pictures go in
fixes/<area>/, whole, and the area's tool copies them; the same run always gives the same bytes. No packs,
standard library only.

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
from paint import canvas, dot, key_at, line, noise, outline, over, polygon, stamp  # noqa: E402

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


def unspeckle(image, key, most=3):
    """A crumb of `key`, up to `most` px, shut in by the drawing is noise: it takes the tone round it."""
    seen = set()
    for y in range(image.height):
        for x in range(image.width):
            if (x, y) in seen or key_at(image, x, y) != key:
                continue
            crumb, edge, open_side, near = [(x, y)], [(x, y)], False, []
            seen.add((x, y))
            while edge:
                cx, cy = edge.pop()
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1), (1, 1), (-1, 1), (1, -1), (-1, -1)):
                    at = (cx + a, cy + b)
                    under = key_at(image, *at)
                    if under == "." and 0 in (a, b):
                        open_side = True
                    if under not in (".", key):
                        near.append(under)
                    if under == key and at not in seen:
                        seen.add(at)
                        crumb.append(at)
                        edge.append(at)
            if len(crumb) <= most and not open_side and near:
                for cx, cy in crumb:
                    dot(image, cx, cy, max(sorted(set(near)), key=near.count))


def stop_holes(image, most=3):
    """A pinhole in a crown, up to `most` px of the ground shut in by the drawing, is noise too: it takes the
    tone round it."""
    seen = set()
    for y in range(image.height):
        for x in range(image.width):
            if (x, y) in seen or image.alpha(x, y):
                continue
            hole, edge, near = [(x, y)], [(x, y)], []
            seen.add((x, y))
            while edge:
                cx, cy = edge.pop()
                for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    at = (cx + a, cy + b)
                    if not (0 <= at[0] < image.width and 0 <= at[1] < image.height):
                        hole += [at] * most
                    elif image.alpha(*at):
                        near.append(key_at(image, *at))
                    elif at not in seen:
                        seen.add(at)
                        hole.append(at)
                        edge.append(at)
            if len(hole) <= most:
                for cx, cy in hole:
                    dot(image, cx, cy, max(sorted(set(near)), key=near.count))
    return image


def frond(image, points, wide, ramp, back=2, teeth=4, notches=3, hang=0.8):
    """One feathered leaf on its rib: a clean back `back` px high with a few notches cut in it, and under
    the rib a comb of leaflets, `teeth` px from one to the next, that grows from the heart, holds and runs
    out to a point that droops. `hang` is how much the leaflets fall straight down rather than along the
    leaf. Drawn on its own layer with a dark line round it, so the fronds under it stay apart."""
    seam, shade, body, light, edge = ramp
    fine = [bezier(points, i / 600) for i in range(601)]
    along, far = [0.0], 0.0
    for (x0, y0), (x1, y1) in zip(fine, fine[1:]):
        far += math.hypot(x1 - x0, y1 - y0)
        along.append(far)
    layer = png.blank(image.width, image.height)
    # the pixel's nearest leaflet: how far along the rib it grows and how far down it this pixel is
    found = {}
    for i in range(0, 601):
        s = along[i] / far
        if s < 0.05:
            continue
        ax, ay = fine[max(i - 8, 0)]
        bx, by = fine[min(i + 8, 600)]
        size = math.hypot(bx - ax, by - ay) or 1
        dx, dy = (bx - ax) / size, (by - ay) / size
        side = 1 if dx >= 0 else -1
        nx, ny = -dy * side, dx * side
        full = min(1.0, 0.35 + s * 3.2) * (1.0 if s < 0.6 else max(0.0, 1 - (s - 0.6) / 0.4) ** 0.8)
        x, y = fine[i]
        for sign, reach in ((1, wide * full), (-1, back * min(1.0, full * 1.4))):
            vx, vy = dx * 0.55 + nx * sign * 0.85, dy * 0.55 + ny * sign * 0.85 + (hang if sign > 0 else 0)
            size = math.hypot(vx, vy) or 1
            steps = max(1, round(reach * 3))
            for step in range(steps + 1):
                v = reach * step / steps
                px, py = x + vx / size * v, y + vy / size * v
                at = (math.floor(px), math.floor(py))
                off = math.hypot(px - at[0] - 0.5, py - at[1] - 0.5)
                if at not in found or off < found[at][0]:
                    found[at] = (off, along[i], v, v / reach if reach > 0 else 0, sign, s)
    cuts = [far * (0.3 + 0.5 * k / max(1, notches - 1)) for k in range(notches)]
    for (x, y), (_off, run, v, share, sign, s) in found.items():
        if sign > 0:
            # each leaflet a tooth: long at its root side, short at the next one's, a slit between
            tooth = run % teeth / teeth
            if s > 0.12 and (share > 1.02 - 0.5 * tooth or tooth >= 1 - 1.0 / teeth and share > 0.35):
                continue
            key = body if share < 0.5 else shade
            if v < 0.8:
                key = edge
        else:
            if any(0 <= run - cut < 1.6 for cut in cuts) and v > back - 1.6:
                continue
            key = light if s < 0.85 else body
        dot(layer, x, y, key)
    outline(layer, seam)
    unspeckle(layer, seam, 2)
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


# A dry leaf the crown has let go of: a thin rib and its slack leaflets.
DEAD_FROND = (
    "hh.......", "..h......", "...h.....", "....h....", "....h....", "...th....", "..t.ht...", "..t.htt..",
    ".tt.h.t..", ".t.th.tt.", ".6.th..t.", "..tth..t.", ".tt.htt6.", ".t..h.t..", ".6.th.tt.", "..tth..6.",
    "..t.htt..", "..6.h.t..", "...th.6..", "...tht...", "...6ht...", "....ht...", "....h6...", "....6....")


def palm(trunk_curve, heart, fronds, dry=()):
    """A palm on its foot: the fronds behind, the trunk up its curve to the heart of the crown, the fronds
    in front. `heart` and the curve count from the foot, each frond's points from the heart."""
    image = canvas(*PALM_SIZE)
    fx, fy = PALM_FOOT
    hx, hy = fx + heart[0], fy + heart[1]
    back, front = fronds
    for points, wide, ramp, *rest in back:
        frond(image, [(hx, hy)] + [(hx + x, hy + y) for x, y in points], wide, ramp, *rest)
    if dry:
        layer = png.blank(*PALM_SIZE)
        stamp(layer, DEAD_FROND, hx + dry[0], hy + dry[1])
        over(image, outline(layer, "p"))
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
    [([(-8, -18), (-19, -18)], 6, LEAF_BACK), ([(9, -18), (20, -17)], 6, LEAF_BACK), ([(1, -14), (-3, -24)], 5, LEAF_BACK),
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
# Green going ripe, so a nut is told from the trunk behind it.
COCO = ("..qqqq..", ".qttOOq.", "qt55tOOq", "qt5tOOOq", "qttOOObq", "qOOOObbq", ".qOObbq.", "..qqqq..")
# From the heart, in the order they show: two side by side under the leaves, the third below them.
COCOS = ((-8, 1), (-1, 2), (-5, 8))
# What holds them, and the leaves of the heart that hang over their tops.
STALK = (".hh.", ".hh.", "h..h")
COCO_LEAVES = ("..gGGGGGe..", ".gGGqGGqGe.", "gGq.qGq.qGe", "Gq...q...qe")
NEST = (
    ".....ppp..ppp............",
    "....pWWWppWWWp...........",
    "...pWWWWpWWWWEp.pppp.....",
    "...pWWWEFFFWWEppbbbbpp...",
    ".p.pWWFWWWWFEEpbbbbbbtp.p",
    "ptptWFWWWWWEFEbbbbbttTppt",
    ".pttTFWWWWEEFTbbbttTtBht.",
    "..phtTtWWEEFtTttTTtBthp..",
    "..pBhttTtttTtBttttBhhBp..",
    ".pthBhttBhttBthttBhtBhtp.",
    "ptppBBhtthBBthhBtthBBppt.",
    ".p..pbBBhtthBBhttBBbp..p.",
    ".....ppbbBBhhBBbbpp......",
    ".......pppppppppp........",
)
# The tips of two fronds that lie over the ends of the nest.
NEST_FRONDS = ((((-19, -3), (-14, -8), (-7, 1)), LEAF), (((20, -5), (15, -9), (8, 1)), LEAF_DIM))


def palm_common():
    return palm([(0, 0), (0, -12), (-14, -40)], HEARTS["palm"], CROWN)


def palm_bowed():
    return palm([(0, 0), (-1, -12), (-18, -24), (-11, -46)], HEARTS["palm_bowed"], CROWN_LEAN)


def palm_upright():
    return palm([(0, 0), (0, -14), (3, -36)], HEARTS["palm_upright"], CROWN_UP, (6, 1))


def coconuts(count):
    """The overlay of `count` coconuts on the first look's frame, tucked under the leaves of the heart."""
    image = canvas(*PALM_SIZE)
    hx, hy = PALM_FOOT[0] + HEARTS["palm"][0], PALM_FOOT[1] + HEARTS["palm"][1]
    stamp(image, STALK, hx - 2, hy + 1)
    for x, y in COCOS[:count][::-1]:
        stamp(image, COCO, hx + x, hy + y)
    stamp(image, COCO_LEAVES, hx - 6, hy)
    return image


def palm_nest():
    """A gull's nest of sticks set down in the crown: three eggs at one side of it, room for the gull at the
    other, and the tips of two fronds over its ends."""
    image = canvas(*PALM_SIZE)
    hx, hy = PALM_FOOT[0] + HEARTS["palm"][0], PALM_FOOT[1] + HEARTS["palm"][1]
    stamp(image, NEST, hx - 12, hy - 13)
    for points, ramp in NEST_FRONDS:
        frond(image, [(hx + x, hy + y) for x, y in points], 4, ramp, 2, 3, 0)
    return image


# --- trees ----------------------------------------------------------------------------------------

# A spray of leaves: "#" is leaf, "+" the lit edge, "-" the shaded one.
ROUND = (".+#.", "+##-", "####", ".#--")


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
    unspeckle(layer, seam, 9)
    settle(layer, ramp)
    return over(image, layer)


def canopy(image, boughs, ramp, salt, **more):
    """Boughs from the far ones to the near."""
    for i, (cx, cy, rx, ry) in enumerate(boughs):
        bough(image, cx, cy, rx, ry, ramp, salt + i * 17, **more)
    return image


# How a trunk stands: roots that run down and out, each its own length, with ground between them and the
# front one lowest. "L" is the lit side, "M" the wood, "S" the shade, "#" the line; "x" is where the
# trunk's middle comes down (WIDE_FOOT for one 8 px wide, SLIM_FOOT for one of 5 or 6).
WIDE_FOOT = (13, (
    "........#LLMMMSSS#........",
    "........#LLMMMSSS#........",
    ".......#LLMMMMSSSS#.......",
    "......#LLM#LMMSS#SS#......",
    "....##LLM#.#LMSS##SSS#....",
    "..##LLMM#..#LMMS#.#SSS##..",
    ".#LLMMM#...#LMSS#..##SSS#.",
    ".######...#LLMMS#....####.",
    "..........#LMMSS#.........",
    "...........#####.........."))
SLIM_FOOT = (9, (
    "......#LMMSS#.....",
    ".....#LLMMSS#.....",
    ".....#LM#MSSS#....",
    "...##LM##LMS#S#...",
    "..#LMM#.#LMS#SS##.",
    ".#LM##..#LMS#.#SS#",
    ".###...#LMSS#..##.",
    ".......#####......"))


def footing(image, x, foot, ramp, seam):
    """Stands a trunk whose middle is at `x` on the picture's last row."""
    middle, rows = foot
    shade, body, light = ramp
    table = str.maketrans({"L": light, "M": body, "S": shade, "#": seam})
    stamp(image, tuple(row.translate(table) for row in rows), x - middle, image.height - len(rows))


# One long leaf, by where in its lobe it hangs: to the right, straight down.
LEAF_OUT = ("##...", "####.", ".####", "..###", "....#")
LEAF_DOWN = (".##.", "####", "####", ".##.", ".#..")


def lobe(image, cx, cy, rx, ry, ramp, salt, cut=(-0.1, 0.22, 0.8), seam="v", ticks=3):
    """One lobe of a crown of long leaves: they hang down and out in rows, the upper over the lower, each
    in one tone, so the light, the body and the shade end in leaves and the lobe's edge does too. A few
    leaves are marked on it (`ticks`). Its line is a dark green: the black-green one is the crown's."""
    layer = png.blank(image.width, image.height)
    # what shows between the leaves is more leaves, never a hole
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            nx, ny = (x + 0.5 - cx) / (rx * 0.9), (y + 0.5 - cy) / (ry * 0.86)
            if nx * nx + ny * ny <= 1:
                light = -0.5 * nx - 0.68 * ny + 0.5 * math.sqrt(1 - nx * nx - ny * ny)
                dot(layer, x, y, ramp[min(2, sum(1 for level in cut if light - 0.12 > level))])
    rows = []
    for gy in range(-int(ry / 3) - 1, int(ry / 3) + 2):
        for gx in range(-int(rx / 5) - 1, int(rx / 5) + 2):
            x = gx * 5 + (gy % 2) * 2.5 + (noise(gx, gy, salt) - 0.5) * 2
            y = gy * 3 + (noise(gx, gy, salt + 1) - 0.5) * 2
            nx, ny = x / rx, y / ry
            d = nx * nx + ny * ny
            if d > 1.02:
                continue
            light = -0.5 * nx - 0.68 * ny + 0.5 * math.sqrt(max(0, 1 - d)) + (noise(gx, gy, salt + 2) - 0.5) * 0.1
            rows.append((y, x, sum(1 for level in cut if light > level)))
    for y, x, tone in sorted(rows, reverse=True):
        shape = LEAF_DOWN if abs(x) < rx * 0.2 else (LEAF_OUT if x > 0 else tuple(row[::-1] for row in LEAF_OUT))
        for dy, row in enumerate(shape):
            for dx, mark in enumerate(row):
                if mark == "#":
                    dot(layer, round(cx + x) + dx - 2, round(cy + y) + dy - 2, ramp[tone])
    settle(layer, ramp)
    for i in range(ticks):
        # the shade under one leaf, down and out
        x, y = round(cx + rx * ((i + 0.5) / ticks * 1.3 - 0.65)), round(cy + ry * (noise(i, salt, 2) * 0.7 - 0.45))
        way = 1 if x > cx else -1
        for step in range(3):
            under = key_at(layer, x + way * step, y + (step + 1) // 2)
            if under in ramp[1:]:
                dot(layer, x + way * step, y + (step + 1) // 2, ramp[ramp.index(under) - 1])
    outline(layer, seam)
    return over(image, layer)


def crown_of(image, lobes, ramp, seam="v", **more):
    """Lobes from the far ones to the near, (x, y, half width, half height, salt[, where its light starts]),
    with one closed dark line round them all."""
    layer = png.blank(image.width, image.height)
    for x, y, rx, ry, salt, *high in lobes:
        cut = (-0.1, 0.42, high[0]) if high else (-0.1, 0.22, 0.8)
        lobe(layer, x, y, rx, ry, ramp, salt, cut, seam, **more)
    outline(layer, "q")
    return over(image, layer)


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
# The hammock's floor is the mangrove's shade: a tree that stands on it is darker underneath.
HAMMOCK = "qqeGg"
ROOT = "bB3"
ROOT_BACK = "pbb"


def roots(image, x, top, ground, reaches, seam="p"):
    """Prop roots: arches that leave the trunk and splay down to the mud, the far ones first and darker."""
    for reach, foot, rise, tone in reaches:
        limb(image, [(x, top + rise), (x + reach * 0.6, top + rise - 4), (x + reach * 0.92, top + rise + 8), (x + reach, ground + foot)],
             2, 2, tone, seam)


# Where a mangrove's boughs and roots meet: one thick knot, lit on its left.
COLLAR = ("..3BBb...", ".33BBbb..", ".33BBBbb.", "333BBBbbb", "33BBBBbbb", ".3Bb.bbb.")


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
    stamp(image, COLLAR, 28, 41)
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
    stamp(image, COLLAR, 31, 43)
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
    """One the salt killed: silver wood from its broken top to its feet, a root snapped off short."""
    image = canvas(*TREE_SIZE)
    roots(image, 32, 46, 68, [(-15, 0, 3, "nDD"), (14, 0, 4, "nDD")], "n")
    limb(image, [(28, 27), (20, 25), (19, 10)], 2, 1, SNAG, "n")
    limb(image, [(34, 36), (45, 32), (43, 19), (51, 9)], 3, 1, SNAG, "n")
    limb(image, [(44, 26), (51, 27), (57, 21)], 2, 1, SNAG, "n")
    limb(image, [(44, 20), (41, 15), (42, 9)], 1, 1, SNAG, "n")
    limb(image, [(21, 21), (15, 21), (11, 16)], 1, 1, SNAG, "n")
    limb(image, [(30, 40), (22, 40), (13, 34), (10, 28)], 2, 1, SNAG, "n")
    # the long roots: one still reaches the mud, the other hangs in the air where it broke
    roots(image, 32, 48, 71, [(-24, -1, 0, "Dda")], "n")
    limb(image, [(33, 47), (47, 43), (53, 52)], 2, 2, "Dda", "n")
    stamp(image, (".n.n", "nanD", "nDDn", ".nn."), 49, 49)
    limb(image, [(32, 48), (36, 42), (24, 30), (32, 6)], 6, 2, SNAG, "n")
    stamp(image, (".n.", "nsn", "nan"), 30, 5)
    # the trunk splits into the two front arches
    limb(image, [(30, 47), (24, 53), (24, 70)], 4, 2, SNAG, "n")
    limb(image, [(34, 47), (41, 53), (41, 70)], 4, 2, "Dda", "n")
    stamp(image, ("ssadDD", "saaddD", "sadddD", "aadnDD"), 29, 45)
    return image


def almacigo():
    """The gumbo limbo, the tourist tree: a red skin that peels in the sun."""
    image = canvas(*TREE_SIZE)
    canopy(image, [(16, 22, 11, 8), (49, 24, 10, 8)], HAMMOCK, 401)
    limb(image, [(32, 44), (38, 36), (46, 22)], 4, 2, "b3o")
    limb(image, [(31, 42), (24, 34), (18, 22)], 4, 2, "b3o")
    limb(image, [(32, 66), (31, 54), (34, 42), (32, 20)], 8, 4, "B3o")
    # its light and its shade run down the trunk, and the bark curls off it
    for y in range(28, 64):
        cols = [x for x in range(24, 42) if key_at(image, x, y) in "3oB"]
        if cols and y > 40:
            dot(image, cols[0], y, "t")
            dot(image, cols[-1], y, "b")
    for x, y in ((29, 46), (31, 53), (29, 59)):
        stamp(image, ("5555", ".rrr", "..pr"), x, y)
    footing(image, 32, WIDE_FOOT, "B3o", "p")
    canopy(image, [(40, 11, 14, 9), (22, 12, 14, 9), (52, 17, 9, 7), (11, 18, 8, 6), (32, 21, 13, 7)], HAMMOCK, 431)
    return image


def caoba():
    """The mahogany of the hammock: a grooved red-brown bole under a dark dome."""
    image = canvas(*TREE_SIZE)
    dome = {"cut": (0.12, 0.44, 0.95)}
    canopy(image, [(18, 28, 11, 8), (46, 28, 11, 8)], "qqeeG", 501)
    limb(image, [(32, 46), (39, 38), (45, 26)], 4, 2, "pbB")
    limb(image, [(31, 46), (24, 38), (19, 27)], 4, 2, "pbB")
    limb(image, [(31, 66), (32, 56), (32, 44), (32, 24)], 8, 6, "pbB")
    # three long grooves
    for x, y0, y1 in ((30, 38, 52), (32, 47, 63), (34, 36, 50)):
        line(image, x, y0, x, y1, "p")
    footing(image, 32, WIDE_FOOT, "pbB", "n")
    canopy(image, [(33, 10, 14, 9), (45, 16, 13, 9), (53, 25, 8, 7)], "qqeG", 531)
    canopy(image, [(20, 16, 13, 9), (12, 25, 9, 7), (32, 23, 14, 10)], "qqeGg", 571, **dome)
    return image


# --- shrubs ---------------------------------------------------------------------------------------

SHRUB_SIZE = (48, 56)


def fan(image, hx, hy, x, y, reach, ramp, spread=250, rays=15, stalk="h"):
    """One leaf of a fan palm on its stalk: from (hx, hy) out to the hub at x, y, and round the hub a pleated
    wheel that opens away from the stalk, one light ray and one dark by turns, each ray's end on its own."""
    seam, dark, light = ramp
    layer = png.blank(image.width, image.height)
    away = math.degrees(math.atan2(-(y - hy), x - hx))
    for py in range(image.height):
        for px in range(image.width):
            dx, dy = px + 0.5 - x, y - py - 0.5
            far = math.hypot(dx, dy)
            turn = (math.degrees(math.atan2(dy, dx)) - away + 180) % 360 - 180
            if far > reach or abs(turn) > spread / 2:
                continue
            at = (turn / spread + 0.5) * rays
            pleat = at - math.floor(at)
            odd = math.floor(at) % 2
            if far > reach - 2 and odd:
                continue
            dot(layer, px, py, light if not odd else dark)
    line(layer, hx, hy, math.floor(x), math.floor(y), stalk)
    outline(layer, seam)
    return over(image, layer)


# A sea grape's leaf, flat and round as a plate, notched where its stalk comes in: seen full, tipped back,
# turned away. "+" is its lit side, "#" its face, "-" the rim in the shade.
PLATES = (("..+++..", ".+++++#", "+++++##", "++++###", "+++###-", ".####--", "..---.."),
          ("..++++..", ".+++++##", "+++++###", "+++####-", ".####--.", "...--..."),
          ("..++..", ".++++.", "++++##", "++++##", "+++###", "+++##-", ".###--", "..--.."),
          # one half gone red along its rib, so nobody takes it for a fruit
          ("..+++..", ".++++/.", "++++/##", "+++/###", "++/###-", ".+/##-.", "..---.."))


def plate(image, x, y, shape, tone, seam="q"):
    """One leaf, its middle at x, y, with a dark line on its lower right side only."""
    light, body, dark, rib = tone
    rows = PLATES[shape]
    x, y = x - len(rows[1]) // 2, y - len(rows) // 2
    table = str.maketrans({"+": light, "#": body, "-": dark, "/": rib})
    for dx, dy in ((1, 0), (0, 1), (1, 1)):
        stamp(image, tuple("".join(seam if c != "." else "." for c in row) for row in rows), x + dx, y + dy)
    stamp(image, tuple(row.translate(table) for row in rows), x, y)


GRAPES = (".hh.", "mPPP", "PiPi", "PPmP", "PiPi", ".mPP", ".PiP", ".PPi", "..i.")


def uva_caleta():
    """The sea grape: leaves as round as plates, some gone red, and its grapes in two strings."""
    image = canvas(*SHRUB_SIZE)
    limb(image, [(24, 54), (22, 46), (15, 42), (12, 32)], 3, 2, ROOT)
    limb(image, [(25, 54), (27, 46), (34, 42), (37, 32)], 3, 2, ROOT)
    mass = canvas(*SHRUB_SIZE)
    for x, y, rx, ry in ((24, 25, 17, 15), (13, 34, 9, 7), (36, 34, 9, 7), (24, 38, 13, 7)):
        for py in range(y - ry, y + ry + 1):
            for px in range(x - rx, x + rx + 1):
                if ((px + 0.5 - x) / rx) ** 2 + ((py + 0.5 - y) / ry) ** 2 <= 1:
                    dot(mass, px, py, "v")
    over(image, mass)
    lit, mid, low, dim, red = "gGeG", "GGeG", "GeeG", "eeve", "GrbR"
    for x, y, shape, tone in ((35, 43, 1, dim), (13, 43, 1, dim), (24, 44, 0, dim), (42, 37, 2, dim), (7, 38, 0, low), (32, 39, 0, low),
                              (18, 39, 1, low), (43, 30, 0, dim), (4, 31, 2, mid), (12, 34, 0, mid), (25, 36, 0, mid), (37, 33, 3, red),
                              (19, 32, 2, mid), (31, 30, 0, mid), (25, 29, 1, lit), (13, 27, 0, mid), (42, 23, 3, red), (5, 24, 0, lit),
                              (36, 25, 3, red), (29, 22, 0, mid), (20, 22, 0, lit), (12, 20, 0, lit), (40, 16, 2, mid), (33, 17, 0, mid),
                              (25, 15, 1, lit), (8, 16, 1, lit), (16, 14, 0, lit), (34, 10, 1, mid), (27, 8, 0, lit), (19, 8, 1, lit)):
        plate(image, x, y, shape, tone, "q" if tone == dim else "v")
    for x, y in ((14, 41), (34, 38)):
        stamp(image, GRAPES, x, y)
    return image


def guano():
    """The thatch palm: round pleated fans, each on its own stalk out of the top of a thin trunk, green in
    the light and silver under the two that droop."""
    image = canvas(*SHRUB_SIZE)
    limb(image, [(24, 54), (23, 46), (25, 38), (24, 26)], 5, 4, "bB6")
    for y in range(34, 54, 4):
        for x in range(20, 29):
            if key_at(image, x, y) in ("b", "B", "6"):
                dot(image, x, y, "b")
    top = (24, 25)
    fan(image, *top, 24, 12, 9, "qve", 260)
    fan(image, *top, 12, 31, 8, "qes", 230)
    fan(image, *top, 37, 31, 8, "qes", 230)
    # the skirt of dead leaves
    stamp(image, ("..ptthtp..", ".phtthtbp.", "pthtphttbp", "phbp.pthbp", ".pp...pp.."), 19, 27)
    fan(image, *top, 35, 17, 9, "qeG", 250)
    fan(image, *top, 13, 17, 9, "qGg", 250)
    fan(image, *top, 24, 21, 8, "qGg", 240)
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
    canopy(image, [(34, 22, 9, 7)], HAMMOCK, 801)
    limb(image, [(21, 32), (13, 30), (11, 22)], 3, 2, "Dda", "n")
    limb(image, [(24, 50), (16, 44), (32, 42), (20, 32), (28, 18)], 6, 3, "Dda", "n")
    limb(image, [(25, 40), (36, 38), (37, 28)], 3, 2, "Dda", "n")
    footing(image, 24, SLIM_FOOT, "Dda", "n")
    canopy(image, [(26, 10, 13, 8), (12, 20, 9, 7), (37, 17, 9, 7), (25, 21, 12, 7), (39, 28, 7, 5)], HAMMOCK, 831)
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
    """Prop roots with their tree out of sight: an arch of two legs and a third that drops from its back."""
    return low(lambda i: stamp(i, (
        "......3333......",
        "....33BBBB33....",
        "...3Bbp.pbB3b...",
        "..3Bb....3.B3p..",
        "..3b....3B..3b..",
        ".3Bp....3b..3Bp.",
        ".3b....3B....3b.",
        ".3b....3b....3b.",
        ".3b....3b....3b.",
        "3B.....Bb....BBp",
        "3b.....Bb.....Bb",
        "3b.....Bp.....Bb",
        "Bb.....bp.....Bb",
        "bp.....p......bp"), 0, 2))


def arch_low():
    """A low arch and the one behind it, in its shade."""
    return low(lambda i: stamp(i, (
        "........bbbb....",
        "......bbpppbb...",
        "..3333bp....bp..",
        ".3BBBB3b.....bp.",
        "3Bbp.bB3p....bp.",
        "3b.....3b.....bp",
        "3b.....3b.....bp",
        "3b.....BBp....bp",
        "Bb......Bb....bp",
        "bp......Bb....p.",
        "p.......bp......"), 0, 5))


def seedlings():
    """Mangrove pods that took: a thin stalk leaning its own way and its first two leaves."""
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "..........gG....",
        ".......GG.Ge....",
        "..gG.....eG.....",
        "..Ge.gG..B......",
        ".....Ge..3......",
        "...eG....3......",
        "...B......B.gG..",
        "...3......3.Ge..",
        "...3......B...GG",
        "....B.....3..eG.",
        "....3.....3..B..",
        "....B.....B..3..",
        "....3.....3..B..",
        "...bBb...bBb.3..",
        "............bBb."), 0, 1)
    return image


def fallen_log():
    """A trunk that fell long ago: one end broken, the other gone into the mud, moss all along its back."""
    return low(lambda i: stamp(i, (
        ".........B......",
        "........Bb...B..",
        "........Bb..vBbB",
        "........vevBBBpb",
        "....veveBBBBbBb.",
        ".vevBBBBBbbbbbp.",
        "vBBBBbbbbbbbpp..",
        "BBbbbpbbbppp....",
        "bbbbbbppp.......",
        ".ppppp.........."), 0, 5))


def breathers():
    """The black mangrove's breathing roots: blunt fingers of mud, scattered, a wet mark at each foot."""
    return low(lambda i: stamp(i, (
        "......h.........",
        "......h...h.....",
        "..h...hb..h..F..",
        "..h...hb..b..h..",
        "..b...bb..bq.hb.",
        "..bq...bq....hb.",
        "....F........bb.",
        "....h....h...bbq",
        ".h..hb...h......",
        ".h..hb...h.F....",
        ".b..hb.h.b.h..h.",
        ".bq.bb.h.bqhb.h.",
        "....bb.b...hb.b.",
        "....bbqbq..bb.bq",
        "...........bbq.."), 0, 1))


FERN = (
    "......G.........",
    "..g...G....G....",
    "...g..GG..G.....",
    "...Gg..G..G..G..",
    ".g..G..Ge.G.G...",
    "..gGGG.Ge.GeG...",
    "....eGGeeGeG..G.",
    ".gg..eGeeGeeGG..",
    "...GGeeeeeeG....",
    ".....eeeeee.....",
    "......eqee......",
    ".......qq.......",
)
DRY = (
    ".........5......",
    "....5....6......",
    "....6...56...5..",
    ".5...6..6...6...",
    "..5..66.6..66...",
    "..66..6h6..6....",
    "...66.6hh.6h.55.",
    ".....h6hh6h.66..",
    ".566..hhhhh6....",
    "...66hhhhhh.....",
    "......hbhh......",
    ".......bb.......",
)


def fern():
    return low(lambda i: stamp(i, FERN, 0, 4))


def dry_grass():
    return low(lambda i: stamp(i, DRY, 0, 4))


def romerillo():
    """Romerillo: a low cushion of leaves with three white stars, the tea every grandmother makes."""
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "....w.w..g......",
        "...wwyww.G......",
        ".g..www.GG.C.G..",
        "..GgwGwgGGCyC...",
        ".gGGGGGgGeGCGee.",
        "gGGCGgGGGeGGeev.",
        ".GCyCGGeGeeGeve.",
        "..GCeGeeeeGevv.v",
        ".eevev.evev.ev.."), 0, 7)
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
    """A lump of limestone, lit on its shoulder, set in its own shade."""
    return low(lambda i: stamp(i, (
        "....EEEEE.......",
        "..EEWEEEEFF.....",
        ".EEWEEEFFFaa....",
        "EEEEEFFFaaaaD...",
        "EEEFFFDaaaaddD..",
        "FEFFFaDaaaddddD.",
        "FFFaaaaDaddddDD.",
        "aFaaadaaDddddDD.",
        "aaadddddddDDDDn.",
        ".DdddDDDDDDDnn..",
        "..DDnnnnnnnn...."), 1, 5))


def stones():
    """Two lumps that split from one."""
    return low(lambda i: stamp(i, (
        "........EEEE....",
        "......EEEEFFa...",
        "...E.EEEFFaaaD..",
        ".EEEEDFFFaaadD..",
        "EEEFFaDaaaaddDD.",
        "EFFFaadDadddDDn.",
        "aFaaaddDDDDDDn..",
        ".DddDDDnnnnnn...",
        "..nnnn.........."), 0, 7))


def sprout():
    """What grows in a crack: four blades out of a split in the rock."""
    image = canvas(*LOW_SIZE)
    stamp(image, (
        "......G.........",
        "......GG........",
        ".......G...e....",
        "..G....G..ee....",
        "..GG...Ge.e.....",
        "....G..Ge.e..ee.",
        "....GG.Gee..e...",
        ".....GeGeeee....",
        "..FFF.GGeeFF....",
        "..DDFFqqqqDDF...",
        "....DDDDqqD.....",
        ".........DDD...."), 1, 4)
    return image


LOW_PLANTS = (arches, arch_low, seedlings, fallen_log, breathers, fern, dry_grass, romerillo, purslane, boulder, stones, sprout)


# --- landmarks ------------------------------------------------------------------------------------

MANGO_SIZE = (64, 72)
MANGO = (".b.", "yo.", "yoo", "oor", "orR", ".r.")


def mata_mango():
    """The keeper's mango, older than the lighthouse's last coat of paint: a dome of long dark leaves with
    the fruit hanging under it on strings."""
    image = canvas(*MANGO_SIZE)
    crown_of(image, ((14, 36, 11, 8, 11), (50, 36, 11, 8, 12), (32, 38, 13, 8, 13)), "vvve", "q", ticks=0)
    limb(image, [(33, 52), (43, 46), (50, 36)], 4, 2, "bB6")
    limb(image, [(31, 52), (22, 46), (15, 36)], 4, 2, "bB6")
    limb(image, [(32, 64), (33, 58), (30, 50), (32, 34)], 8, 6, "bB6")
    footing(image, 32, WIDE_FOOT, "bB6", "p")
    crown_of(image, ((32, 11, 14, 9, 21), (16, 19, 12, 9, 22), (48, 19, 12, 9, 23), (10, 31, 8, 8, 24), (54, 31, 8, 8, 25),
                     (32, 24, 13, 9, 26), (22, 35, 11, 8, 27), (43, 35, 11, 8, 28)), "veGg")
    for x, y in ((9, 38), (19, 43), (28, 40), (37, 43), (46, 41), (54, 37), (24, 30), (42, 28)):
        stamp(image, ("ppp..", "p..p.", "p...p", "p...p", "p...p", ".p.p.", "..p.."), x - 1, y)
        stamp(image, MANGO, x, y)
    return image


GROVE_SIZE = (96, 104)


def needles(image, x, y, reach, drop, thick, side, salt, hair=3):
    """One bough of a casuarina: it leaves the mast upward, bends over and sinks, and tufts of needles
    hang from it like hair. The light is on its back, most of it on the side the light comes from."""
    layer = png.blank(image.width, image.height)
    for i in range(reach + 1):
        share = i / max(1, reach)
        top = round(y - math.sin(min(1, share * 1.5) * math.pi) * 1.5 + drop * share ** 1.7)
        deep = max(1, round(thick * (1 - share * 0.8)))
        # tufts two needles wide, a slit between, the longest where the bough bends
        tuft = (i + salt) // 3
        if (i + salt) % 3 < 2 and i > 1:
            deep += round(2.6 + noise(tuft, salt, 5) * 2.6 + math.sin(share * math.pi) * hair) - ((i + salt) % 3)
        for row in range(deep):
            low = row / max(1, deep - 1)
            if side < 0:
                key = "G" if row == 0 or (row == 1 and share > 0.3) else ("e" if low < 0.75 else "v")
            else:
                key = "G" if row == 0 and share < 0.4 else ("e" if low < 0.45 else "v")
            dot(layer, x + side * i, top + row, key)
    return layer


def casuarina(image, x, ground, height, west, spread, salt, boughs=9):
    """An Australian pine: a thin mast bent by the wind under boughs that hang from it left and right by
    turns, longer on the side the wind blows to, up to one thin shoot. `west` is how far its top leans."""
    curve = [(x, ground), (x + 1, ground - height * 0.35), (x - west * 0.25, ground - height * 0.7), (x - west, ground - height + 6)]
    limb(image, curve, 5, 2, "bBF", "n")
    crown = png.blank(image.width, image.height)
    low = 0.4
    # the mast is covered from the lowest bough up, in the shade of the boughs
    for px, py, t, _dx, _dy in walk(curve):
        if t >= low:
            half = 3 * (1 - (t - low) / (1 - low)) + 1
            for col in range(math.ceil(-half), math.floor(half) + 1):
                dot(crown, px + col, py, "e" if col < 1 else "v")
    tx, ty = (round(v) for v in bezier(curve, 1))
    stamp(crown, ("G.", "G.", "Ge", "Ge", "Ge", "Gee", "Geev", "eeev"), tx - 1, ty - 6)
    for tier in range(boughs):
        share = tier / (boughs - 1)
        bx, by = bezier(curve, low + (0.95 - low) * share)
        side = -1 if tier % 2 == 0 else 1
        round_out = min(1.0, 0.72 + share * 1.6) * (1 - share * 0.72)
        long = max(3, round(spread * round_out * (1.0 if side < 0 else 0.8) * (0.85 + noise(tier, salt) * 0.35)))
        one = needles(crown, round(bx) - side, round(by) - 1, long, 3 + round(3 * (1 - share)), round(4 - 2 * share), side, salt + tier, 3 - 2.4 * share)
        # a short gap of dark under the bough, near the mast
        for yy in range(crown.height - 1):
            for xx in range(crown.width):
                if abs(xx - bx) < long * 0.5 and one.alpha(xx, yy) and not one.alpha(xx, yy + 1) and crown.alpha(xx, yy + 1):
                    dot(crown, xx, yy + 1, "q")
        over(crown, one)
    unspeckle(crown, "q", 2)
    settle(crown, "veG")
    outline(crown, "q")
    return over(image, crown)


def casuarinas():
    """Three thin casuarinas the wind keeps bent to the west."""
    image = canvas(*GROVE_SIZE)
    for x, foot, height, west, spread, salt, boughs in ((81, 100, 80, 12, 15, 1001, 9), (26, 100, 68, 9, 15, 1101, 8), (52, 104, 97, 14, 18, 1201, 11)):
        tree = canvas(GROVE_SIZE[0], foot)
        casuarina(tree, x, foot - 4, height, west, spread, salt, boughs)
        footing(tree, x, SLIM_FOOT, "bBF", "n")
        over(image, tree)
    return image


# --- the manchineel (a creature: black outline, four frames) ----------------------------------------

MANZANILLO_SIZE = (56, 60)
MANZANITA = (".kkk.", "kyyOk", "kyOOk", "kOOvk", ".kkk.")
# Two little apples on one stalk, in the line of the leaves: the black is for what stands against the sand.
PAIR = ("...h....", ".qqhqq..", "qyOqyOq.", "qOOvyOOq", ".qvqOOvq", "..q.qqq.")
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
    """Good shade and little yellow-green apples: a low, wide, heavy crown, darker than the mango's. `stir`
    moves its boughs a pixel, `rain` is the frame of the milk that drips off it."""
    image = canvas(*MANZANILLO_SIZE)
    sway = [(0, 0), (1, 0), (0, 1), (-1, 0), (1, 0), (0, 0), (-1, 0), (0, 1)] if stir else [(0, 0)] * 8
    crown_of(image, ((14, 28, 10, 7, 41), (42, 28, 10, 7, 42), (28, 29, 12, 7, 43)), "qvvv", "q", ticks=0)
    limb(image, [(28, 45), (38, 42), (36, 35), (44, 27)], 4, 2, "DdF", "k")
    limb(image, [(28, 45), (18, 42), (20, 35), (12, 27)], 4, 2, "DdF", "k")
    limb(image, [(28, 54), (29, 46), (26, 38), (28, 24)], 6, 4, "DdF", "k")
    footing(image, 28, SLIM_FOOT, "DdF", "k")
    near = ((28, 9, 12, 7, 51, 0.85), (15, 15, 10, 7, 52, 0.8), (41, 15, 10, 7, 53, 0.95), (9, 24, 7, 6, 54, 1.2), (47, 24, 7, 6, 55, 1.5),
            (28, 19, 12, 7, 56, 1.0), (19, 28, 9, 6, 57, 1.5), (37, 28, 9, 6, 58, 1.5))
    crown_of(image, [(x + dx, y + dy, *rest) for (x, y, *rest), (dx, dy) in zip(near, sway)], "veGg")
    for i, (x, y) in enumerate(((5, 28), (15, 32), (26, 25), (34, 32), (44, 28))):
        stamp(image, PAIR, x + sway[i][0], y + sway[i][1])
    for x, y in ((9, 54), (43, 53)):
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
            image = rim.rim(stop_holes(image), outlines, cell=cell, outline=BLACK if name.startswith("creatures/") else None)
        path = pathlib.Path(args.out) / (name + ".png")
        path.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(path, image)
        print(f"plants.py: {name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
