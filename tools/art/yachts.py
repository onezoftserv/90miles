"""Paints the yacht graveyard (yates-de-verdad, docs/ART_RULES.md): six pleasure boats settled on the reef
flat, each at the size of the people who dive to it, shut with what it holds showing on deck, then with its
hatch forced and its goods gone, and the bank of sand that is left once the sea has buried one.

The hulls are boats.py's. The game cuts each picture at its water line, as it does every boat's, and
lays the ripple there; the weed that grew up a hull is part of the picture. The sheet goes in
fixes/structures/yates.png, whole, and structures.py copies it. The same run always gives the same
bytes. No packs, standard library only.

Usage: python -I tools/art/yachts.py [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from boats import Hull, WHITE, clamp, deck, finish, gunwale, mast, pane, prop, rope, rust, sagging, sheet, side  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, noise, over, polygon, rect, stamp  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parent / "fixes"
WIDTH, HEIGHT = 112, 96
# The first row under water; scenes/levels/sunken_vault_look.gd lays it 4 px south of the berth's centre.
WATER = 78
# Rows of hull drawn under the line: the shader fades four and cuts the rest.
UNDER = 7


# --- how a wreck lies -----------------------------------------------------------------------------------

def lean(image, foot, by):
    """The picture heeled over: each row above `foot` moved `by` of its height to the right."""
    out = png.blank(image.width, image.height)
    for y in range(image.height):
        shift = round((foot - y) * by) if y < foot else 0
        for x in range(image.width):
            if 0 <= x - shift < image.width:
                out.set(x, y, image.get(x - shift, y))
    return out


def pitch(image, centre, by):
    """The picture trimmed by the stern: each column right of `centre` moved up by `by` of its distance."""
    out = png.blank(image.width, image.height)
    for x in range(image.width):
        shift = round((x - centre) * by)
        for y in range(image.height):
            if 0 <= y + shift < image.height:
                out.set(x, y, image.get(x, y + shift))
    return out


def settle(image, salt, weed=0.55):
    """The outlined wreck cut a few rows under its water line, with weed grown up it from there."""
    ends = [x for x in range(image.width) if image.alpha(x, WATER - 1)]
    left, right = min(ends), max(ends)
    for y in range(WATER + UNDER, image.height):
        for x in range(image.width):
            image.set(x, y, (0, 0, 0, 0))
    for x in range(left + 1, right):
        if key_at(image, x, WATER - 2) in ".k" or noise(x // 3, salt + 2) >= weed:
            continue
        tall = round(1 + 5 * noise(x // 2, salt + 1) ** 1.5)
        for i in range(-UNDER + 1, tall):
            if key_at(image, x, WATER - 1 - i) not in ".k":
                dot(image, x, WATER - 1 - i, "v" if i < tall - 2 else ("e" if (x + i) % 2 else "G"))
    return image


# --- what stands on a deck --------------------------------------------------------------------------------

def slab(image, points, ramp, shade_from=None):
    """A moulded side of a deckhouse: its polygon in the body colour, lit along its top, in shade towards the
    bow and along its foot."""
    seam, shade, body, light, edge = ramp
    shape = canvas(image.width, image.height)
    polygon(shape, points, body)
    low, high = min(p[1] for p in points), max(p[1] for p in points)
    left, right = min(p[0] for p in points), max(p[0] for p in points)
    turn = shade_from if shade_from is not None else right - (right - left) * 0.12
    for y in range(shape.height):
        for x in range(shape.width):
            if not shape.alpha(x, y):
                continue
            key = body
            if x < left + (right - left) * 0.3 and y < low + (high - low) * 0.6:
                key = light
            if x >= turn or y >= high - 2:
                key = shade
            if not shape.alpha(x, y - 1):
                key = edge if x < turn else body
            dot(image, x, y, key)


def glass(image, points, dark="n", body="i", shine="U", bars=0):
    """A band of tinted window: dark under its top edge, a slanted gleam, a post each `bars` px."""
    shape = canvas(image.width, image.height)
    polygon(shape, points, body)
    left = min(p[0] for p in points)
    for y in range(shape.height):
        for x in range(shape.width):
            if not shape.alpha(x, y):
                continue
            key = body
            if not shape.alpha(x, y - 1) or not shape.alpha(x + 1, y):
                key = dark
            elif (x + y - left) % 17 in (5, 6, 9):
                key = shine
            if bars and (x - left) % bars == bars - 1:
                key = "s"
            dot(image, x, y, key)


def rails(image, points, tall, key="s", post=8, dark="a"):
    """A pulpit rail: two wires on posts, following the deck's edge."""
    for i, (x, y) in enumerate(points):
        dot(image, x, y - tall, key)
        if i % 2 == 0:
            dot(image, x, y - tall // 2, dark)
        if i % post == 0 or i == len(points) - 1:
            for up in range(tall):
                dot(image, x, y - up, key if up > tall // 2 else dark)


def forced(image, x, y, width=11, height=8, lid="C"):
    """A hatch forced open: the black hole of the cabin, splinters on its lip, its lid thrown back."""
    rect(image, x - 1, y - 1, width + 2, height + 2, "a")
    rect(image, x, y, width, height, "k")
    rect(image, x, y + height - 2, width, 2, "n")
    for i in range(0, width, 3):
        dot(image, x + i, y, "s")
    for i in range(6):
        rect(image, x + width + 1 + i // 2, y - 3 + i, 3, 1, lid if i % 3 else "s")
    dot(image, x + 2, y + height, "w")
    dot(image, x + 5, y + height + 1, "s")


SURFBOARD = (
    "...yy...", "..yyyo..", ".yywyyo.", ".ywyyyo.", "yywyyyyo", "ywyyyyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo",
    "rrrrrrrp", "wwwwwwws", "rrrrrrrp", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "ywyryyyo", "yyyryyyo", "yyyryyyo", "yyyyyyoo",
    ".yyyyyo.", ".yyyyyo.", ".oyyyoo.", "..oyoo..", "...oo...")
GRILL = ("...aa.....", "..rrrrrr..", ".rRwRRrrr.", "rRwRRRrrrp", "rRRRRRrrrp", "ssssssssss", "nyoyooyonn", "DddddddDDD", ".DdddddDD.", "..DDDDDD..", "..a....a..", ".a..aa..a.", ".a......a.")
CANS = ("ssrssGssoss", "sCrsCGsCosC", "rrrGGGoooRR", "tttttttttt6", "6bbbbbbbbb6", "tTtttTttttt", "BbBBbbBBbBB", "tTttttTtttt", "6bbbbbbbbb6", "BBBBBBBBBBB")
TOOLBOX = ("....ssssss....", "...s......s...", "..rrrrrrrrrr..", ".rRRRRRRRRRRr.", "rRRRRRRRRRRRrp", "nnnnnnnnnnnnnn", "rRRRRwssRRRRrp", "rRRRRsasRRRRrp", "rrrrrrrrrrrrpp", "pppppppppppppp")
FLARES = ("..aaaa....", ".a....a...", "oooooooooo", "ottttttttB", "owwwwwwwoB", "oworwrworB", "owwwwwwwoB", "oooooooooB", "BBBBBBBBBB")
TANK = (".sss.", ".ada.", ".yyo.", "yywyo", "ywyyo", "ywyyo", "ywyyo", "kkkkk", "ywyyo", "ywyyo", "ywyyo", "yyyoo", "DDDDD")
DIVE_FLAG = ("rrrrrrrrrrww", "RRRRRRRRwwwr", "RRRRRRwwwrrr", "RRRRwwwRrrrr", "RRwwwRRRrrrp", "wwwRRRRrrrpp", "wwRRRRrrrppp", "rrrrrrrrppp.")
NOWHERE_FLAG = ("GGGGGGGmmmmmm...", "GgggGGGmmmmmmmm.", "GgggGyyyymmmmmmm", "GGGGyywyyymmmmmm", "GGGGyyyyyymmmmmm", "GGGGyyyyyommmmmm", "eGGGGyyoommmmmm.", "eeGGGGGmmmRmmm..", ".eeeGGGmRRRRmmm.", "..eeeeeRRRRRRm..")


# --- the six ------------------------------------------------------------------------------------------------

def miss_hialeah(opened):
    """A little white sloop on her side, her mast snapped, a surfboard strapped to the cabin."""
    image = canvas(WIDTH, HEIGHT)
    hull = Hull(stern=14, bow=98, water=WATER, middle=61, half=8, rise=7, rake=20, stern_rake=3, close=0.42, power=1.9, stern_half=0.7, under=10)
    deck(image, hull, planks="65TT1", wall="sC", high=3, salt=201)
    gunwale(image, hull)
    rails(image, [(x, hull.far(x)) for x in range(76, 97)], 8)
    # the low cabin trunk, rounded at its front
    slab(image, [(34, 64), (34, 47), (38, 44), (66, 44), (76, 50), (80, 62), (80, 64)], WHITE)
    for x in range(36, 70):
        dot(image, x, 45, "w")
        dot(image, x, 46, "s")
    rect(image, 34, 61, 46, 1, "o")
    for x in (56, 66):
        pane(image, x, 51, 6, 5, frame="a")
    # the well of the cockpit and its tiller
    rect(image, 19, 59, 14, 7, "p")
    rect(image, 19, 59, 14, 2, "n")
    line(image, 18, 58, 28, 62, "6")
    line(image, 18, 59, 28, 63, "B")
    # what is left of the mast, and the rest of it over the side
    mast(image, 71, 52, 24)
    stamp(image, ("6..", "6.t", "66t", "B6t"), 71, 21)
    side(image, hull, WHITE, "pro", boot_rows=1, strakes=0, stripe="oB", stripe_at=4, worn=0.08, wood="sa", dirt=0.5, salt=202)
    gunwale(image, hull, far=False)
    if opened:
        forced(image, 39, 50, 11, 11)
        rope(image, [(36, 44), (35, 50), (37, 54)], "t")
    else:
        rect(image, 40, 48, 11, 14, "s")
        rect(image, 41, 49, 9, 13, "a")
        prop(image, SURFBOARD, 41, 33)
        line(image, 36, 45, 53, 46, "b")
        line(image, 36, 58, 53, 59, "b")
    image = pitch(lean(image, WATER, -0.2), 56, 0.06)
    finish(image)
    # the top of the mast lies in the water with a rag of sail and its stays still on
    for i in range(27):
        x, y = 76 + i, 46 + round(i * 1.15)
        if x < WIDTH - 2:
            stamp(image, ("k", "6", "B", "k"), x, y - 1)
    rope(image, [(63, 24), (76, 46)], "k")
    rope(image, sagging(63, 24, 95, 55, 6), "k")
    for i in range(12):
        for j in range(3 + round(5 * noise(i // 2, 207))):
            dot(image, 84 + i, 57 + round(i * 1.15) + j, "w" if j < 2 else "C")
    return settle(image, 203)


def dulce_vida(opened):
    """A little cruiser gone down by the stern, her striped awning up, the grill set and a crate of cans."""
    image = canvas(WIDTH, HEIGHT)
    hull = Hull(stern=10, bow=102, water=WATER + 2, middle=60, half=8, rise=8, rake=22, stern_rake=2, close=0.45, under=12)
    deck(image, hull, planks="65TT1", wall="sC", high=3, salt=211)
    gunwale(image, hull)
    rails(image, [(x, hull.far(x)) for x in range(70, 101)], 9)
    # the awning's far posts
    for x in (14, 36):
        rect(image, x, 34, 1, 24, "a")
    slab(image, [(38, 64), (38, 38), (60, 38), (72, 50), (82, 52), (86, 63), (86, 64)], WHITE)
    glass(image, [(42, 42), (59, 42), (69, 51), (42, 51)], bars=11)
    rect(image, 38, 54, 46, 1, "m")
    rect(image, 38, 55, 47, 1, "R")
    for x in (56, 66, 75):
        ellipse(image, x + 2, 59.5, 2.4, 2.4, "a")
        ellipse(image, x + 2, 59.5, 1.4, 1.4, "i")
    # the striped awning over the cockpit
    for x in range(8, 44):
        top = 31 + round(1.5 * math.sin((x - 8) / 36 * math.pi * 2 + 2))
        stripe = (x // 5) % 2
        for y in range(top, top + 8):
            dot(image, x, y, ("w", "R")[stripe] if y < top + 5 else ("s", "r")[stripe])
        for y in range(top + 8, top + 10 + (1 if x % 5 in (1, 2, 3) else 0)):
            dot(image, x, y, ("C", "r")[stripe])
    side(image, hull, WHITE, "pRm", boot_rows=1, strakes=0, stripe="mR", stripe_at=4, worn=0.05, wood="sa", dirt=0.45, salt=212)
    gunwale(image, hull, far=False)
    for x in (12, 34):
        rect(image, x, 40, 2, hull.near(x) - 40, "s")
        rect(image, x + 1, 40, 1, hull.near(x) - 40, "a")
    prop(image, GRILL, 18, 49)
    if opened:
        forced(image, 46, 55, 11, 8)
        prop(image, ("srs", "CrC", "srs"), 72, 48)
        prop(image, ("sCss", "GGGs", "sCss"), 88, 54)
    else:
        rect(image, 44, 54, 9, 10, "s")
        rect(image, 45, 55, 7, 9, "C")
        dot(image, 50, 60, "a")
        prop(image, CANS, 70, 43)
        line(image, 68, 53, 73, 43, "t")
        line(image, 81, 43, 84, 54, "t")
    image = pitch(image, 40, 0.17)
    return settle(finish(image), 213)


def segunda_hipoteca(opened):
    """A grey trawler with more rust than paint, her net boom up and a red toolbox left at the stern."""
    image = canvas(WIDTH, HEIGHT)
    old = "DdaFE"
    hull = Hull(stern=6, bow=104, water=WATER + 1, middle=58, half=9, rise=12, rake=16, stern_rake=2, close=0.5, under=12)
    deck(image, hull, planks="npbB6", wall="da", high=4, salt=221)
    gunwale(image, hull, cap="Fad")
    # the wheelhouse stands forward, as on a trawler
    slab(image, [(56, 62), (56, 26), (82, 26), (84, 62)], ("d", "s", "C", "w", "w"), 79)
    rect(image, 53, 22, 33, 4, "e")
    rect(image, 53, 21, 33, 1, "Y")
    rect(image, 53, 25, 33, 1, "q")
    pane(image, 60, 31, 8, 9, frame="a")
    pane(image, 72, 31, 8, 9, frame="a", glass="n")
    line(image, 73, 38, 79, 32, "s")
    line(image, 75, 34, 78, 39, "s")
    for x, y, tall in ((58, 42, 9), (61, 41, 5), (68, 41, 12), (71, 43, 5), (76, 41, 7), (80, 42, 14), (64, 27, 3), (82, 27, 6)):
        for i in range(tall):
            dot(image, x, y + i, "3" if i < tall - 2 else "2")
            if i < tall // 2:
                dot(image, x + 1, y + i, "b" if i < 2 else "3")
    rect(image, 74, 13, 3, 8, "D")
    rect(image, 74, 13, 1, 8, "a")
    # the mast and its boom, with the block that lifted the net
    mast(image, 44, 60, 9)
    for i in range(34):
        stamp(image, ("6", "B", "b"), 43 - i, 42 - round(i * 0.62))
    side(image, hull, old, "pbB", boot_rows=1, strakes=3, stripe="sa", stripe_at=2, worn=0.3, wood="b3", dirt=0.5, salt=226)
    gunwale(image, hull, cap="Fad", far=False)
    for x, tall in ((12, 7), (22, 5), (37, 8), (49, 6), (63, 9), (74, 6), (88, 7)):
        rust(image, x, hull.near(x) + 3, tall)
    if opened:
        forced(image, 22, 55, 14, 8, "F")
        prop(image, ("aa.", ".aa", "..a"), 13, 60)
    else:
        rect(image, 32, 55, 10, 8, "d")
        rect(image, 32, 55, 10, 2, "a")
        prop(image, TOOLBOX, 14, 52)
    image = pitch(lean(image, WATER, 0.07), 56, -0.05)
    finish(image)
    rope(image, [(49, 11), (13, 23)])
    rope(image, [(12, 24), (12, 36), (13, 40)])
    rope(image, sagging(50, 11, 100, 52, 3))
    return settle(image, 227)


def viento_prestao(opened):
    """A green two-master lying over, her blue sail still furled along the boom."""
    image = canvas(WIDTH, HEIGHT)
    hull = Hull(stern=8, bow=100, water=WATER, middle=62, half=7, rise=9, rake=20, stern_rake=4, close=0.42, power=1.9, stern_half=0.65, under=10)
    deck(image, hull, planks="pbB6t", wall="q6", high=3, salt=231)
    gunwale(image, hull, cap="t6B")
    # the bowsprit
    for i in range(12):
        stamp(image, ("t", "6", "B"), 97 + i, hull.near(98) - 3 - round(i * 0.45))
    slab(image, [(26, 66), (26, 51), (52, 51), (56, 66)], "bB6tT", 50)
    rect(image, 24, 48, 32, 3, "e")
    rect(image, 24, 47, 32, 1, "Y")
    for x in (42, 49):
        ellipse(image, x + 1.5, 58, 2.6, 2.6, "t")
        ellipse(image, x + 1.5, 58, 1.6, 1.6, "i")
    slab(image, [(66, 60), (66, 52), (78, 52), (80, 60)], "bB6tT")
    # the two masts, the tall one forward
    mast(image, 60, 62, 5)
    mast(image, 20, 64, 20)
    side(image, hull, "qqeeY", "ttT", boot_rows=1, strakes=2, stripe="t", stripe_at=3, worn=0.05, wood="B6", dirt=0.4, salt=232)
    gunwale(image, hull, cap="t6B", far=False)
    if opened:
        forced(image, 29, 53, 10, 10, "6")
        rect(image, 23, 41, 37, 2, "B")
        rect(image, 23, 41, 37, 1, "6")
        rope(image, [(30, 43), (31, 47)], "t")
        rope(image, [(46, 43), (45, 46)], "t")
    else:
        rect(image, 31, 54, 7, 11, "b")
        rect(image, 32, 55, 5, 10, "B")
        dot(image, 36, 60, "y")
        # the furled sail: a fat roll under its ties
        for x in range(22, 60):
            fat = 5 + round(4 * math.sin(math.pi * clamp((x - 20) / 42)) + noise(x // 4, 233))
            tie = (x - 22) % 9 == 6
            for y in range(41 - fat, 42):
                key = "l" if y < 41 - fat + 3 else ("U" if y < 39 else "i")
                if (x + y) % 11 == 0:
                    key = "i"
                dot(image, x, y, "T" if tie else key)
        rect(image, 22, 42, 38, 1, "6")
        rect(image, 22, 43, 38, 1, "b")
    image = pitch(lean(image, WATER, 0.16), 56, 0.03)
    finish(image)
    rope(image, [(74, 8), (108, 55)])
    rope(image, [(72, 8), (30, 27)])
    rope(image, [(71, 9), (62, 62)])
    rope(image, [(29, 27), (12, 62)])
    return settle(image, 234)


def pulmon_libre(opened):
    """A divers' boat, low and flat, her flag still on its pole and the tanks in their rack."""
    image = canvas(WIDTH, HEIGHT)
    hull = Hull(stern=6, bow=104, water=WATER + 3, middle=66, half=8, rise=5, rake=18, stern_rake=1, close=0.6, under=10)
    deck(image, hull, planks="7899M", wall="sC", high=3, salt=241)
    gunwale(image, hull)
    for x in (22, 62):
        rect(image, x, 34, 1, 28, "a")
    # the console with its wheel and its screen
    slab(image, [(67, 68), (67, 50), (80, 50), (82, 68)], WHITE, 77)
    polygon(image, [(70, 50), (74, 39), (82, 39), (80, 50)], "s")
    polygon(image, [(72, 50), (75, 41), (80, 41), (78, 50)], "c")
    line(image, 74, 48, 77, 42, "w")
    rect(image, 70, 54, 7, 4, "n")
    rect(image, 71, 55, 2, 1, "G")
    stamp(image, (".DDD.", "D.D.D", "DDDDD", "D.D.D", ".DDD."), 62, 53)
    # a bench rack with holes for the tanks
    rect(image, 26, 61, 32, 3, "s")
    rect(image, 26, 64, 32, 5, "a")
    rect(image, 26, 60, 32, 1, "w")
    if opened:
        for x in range(28, 56, 7):
            rect(image, x, 60, 5, 2, "n")
        prop(image, tuple(reversed(TANK[:9])), 47, 55)
        forced(image, 84, 58, 10, 6)
    else:
        for x in range(28, 56, 7):
            prop(image, TANK, x, 49)
        rect(image, 84, 58, 10, 5, "C")
        rect(image, 84, 58, 10, 1, "w")
        rect(image, 88, 60, 2, 1, "a")
    side(image, hull, WHITE, "nKL", boot_rows=1, strakes=0, stripe="lLK", stripe_at=3, worn=0.05, wood="sa", dirt=0.5, salt=242)
    gunwale(image, hull, far=False)
    # the canvas top on its four posts
    for x in (18, 58):
        rect(image, x, 36, 2, hull.near(x) - 36, "s")
        rect(image, x + 1, 36, 1, hull.near(x) - 36, "a")
    for x in range(13, 69):
        sag = round(2.4 * math.sin((x - 13) / 55 * math.pi))
        for row in range(8):
            key = "z" if row == 0 else ("l" if row < 4 else ("L" if row < 6 else "J"))
            if x > 63:
                key = {"z": "l", "l": "L", "L": "K", "J": "J"}[key]
            dot(image, x, 29 + sag + row, key)
    # the ladder over the stern
    for x in (7, 12):
        rect(image, x, 60, 1, 18, "s")
    for y in (64, 69, 74):
        rect(image, 8, y, 4, 1, "C")
    # the flag on its pole at the bow
    rect(image, 88, 24, 2, 38, "s")
    rect(image, 89, 24, 1, 38, "a")
    prop(image, DIVE_FLAG, 91, 25)
    image = pitch(image, 56, -0.03)
    return settle(finish(image), 243)


def cero_impuestos(opened):
    """The biggest one on the flat, bow to the sky, two decks of smoked glass and a flag from nowhere."""
    image = canvas(WIDTH + 8, HEIGHT + 30)
    hull = Hull(stern=5, bow=112, water=WATER + 14, middle=74, half=8, rise=9, rake=30, stern_rake=2, close=0.45, under=14)
    deck(image, hull, planks="65TT1", wall="sC", high=3, salt=251)
    gunwale(image, hull)
    rails(image, [(x, hull.far(x)) for x in range(74, 111)], 9)
    # the main saloon
    slab(image, [(18, 78), (22, 54), (66, 54), (84, 70), (92, 78)], WHITE, 82)
    glass(image, [(26, 58), (65, 58), (78, 69), (24, 69)], bars=13)
    # the flying bridge over it, and the arch with its dishes
    slab(image, [(24, 54), (28, 40), (50, 40), (64, 54)], WHITE, 56)
    glass(image, [(38, 43), (49, 43), (58, 51), (37, 51)])
    rect(image, 16, 52, 52, 2, "s")
    rect(image, 16, 51, 52, 1, "w")
    polygon(image, [(18, 52), (24, 30), (28, 30), (24, 52)], "C")
    polygon(image, [(20, 52), (24, 30), (25, 30), (22, 52)], "w")
    rect(image, 22, 28, 18, 3, "C")
    rect(image, 22, 28, 18, 1, "w")
    rect(image, 38, 31, 2, 9, "s")
    ellipse(image, 28, 25, 4, 3.4, "C")
    ellipse(image, 27, 24, 2.2, 1.6, "w")
    rect(image, 35, 18, 1, 10, "a")
    # an empty cradle where the lifeboat was, its falls hanging
    for x in (8, 16):
        for i in range(8):
            dot(image, x + round(3 * math.sin(i / 7 * 1.5)) - 2, 66 - i, "d")
            dot(image, x + round(3 * math.sin(i / 7 * 1.5)) - 1, 66 - i, "s")
    side(image, hull, WHITE, "noy", boot_rows=1, strakes=0, stripe="yo", stripe_at=5, worn=0.03, wood="sa", dirt=0.3, salt=252)
    gunwale(image, hull, far=False)
    for x in (30, 42, 54, 66):
        y = hull.near(x) + 9
        rect(image, x, y, 7, 3, "n")
        rect(image, x, y, 7, 1, "a")
    if opened:
        forced(image, 82, 66, 11, 6)
        stamp(image, ("..kk.kkk..", "C.kkkkkkk.", ".kkkkkkkkC", "kkkkkkkkk.", ".kkCkkkk..", "C.k..kkC.."), 42, 60)
    else:
        prop(image, FLARES, 84, 61)
    slope = 0.36
    image = pitch(image, 30, slope)
    finish(image)
    out = canvas(WIDTH, HEIGHT)
    over(out, image, -1, -16)
    rope(out, [(26, 12), (27, 1)], "s")
    prop(out, NOWHERE_FLAG, 28, 1)
    # cut what the shift left on the frame's rim
    return settle(out, 253, 0.45)


def buried():
    """What the sand leaves of any of them: a mast, a rail and the lip of a bow out of a long bank."""
    image = canvas(WIDTH, HEIGHT)
    hull = Hull(stern=30, bow=96, water=WATER + 6, middle=70, half=6, rise=12, rake=14, stern_rake=2, under=4)
    side(image, hull, WHITE, "sss", boot_rows=0, strakes=0, stripe="aa", stripe_at=3, worn=0.2, wood="sa", dirt=0.6, salt=261)
    gunwale(image, hull, far=False)
    rails(image, [(x, hull.near(x)) for x in range(66, 95)], 9)
    mast(image, 50, 76, 24)
    stamp(image, ("6..", "6.t", "66t", "B6t"), 50, 21)
    image = lean(image, WATER, 0.18)
    for x in range(6, 106):
        t = (x - 6) / 100
        up = 17 * math.sin(math.pi * t) ** 0.8 * (1 - 0.45 * math.exp(-((t - 0.78) / 0.1) ** 2)) + 1.5 * math.sin(x * 0.23)
        top = WATER - max(round(up), 1)
        for y in range(top, WATER + 5):
            row = y - top
            key = "S"
            if row == 0:
                key = "W"
            elif (row + round(2 * math.sin(x * 0.16))) % 6 == 5 and noise(x // 7, row // 6, 262) < 0.7:
                key = "Z"
            if t > 0.72 and row > 1:
                key = "Z" if key == "S" else "t"
            if y >= WATER - 2:
                key = "t"
            dot(image, x, y, key)
    # a rag of sail still flies from the stump
    for i in range(15):
        for j in range(9 - i // 3 + round(2 * noise(i // 2, 264))):
            dot(image, 59 - i, 31 + j + round(1.5 * math.sin(i * 0.5)), "w" if j < 2 else ("s" if (i + j) % 6 == 0 or i > 12 else "C"))
    finish(image)
    rope(image, [(60, 27), (92, 57)])
    return settle(image, 263, 0.0)


def yates():
    six = (miss_hialeah, dulce_vida, segunda_hipoteca, viento_prestao, pulmon_libre, cero_impuestos)
    return sheet([boat(False) for boat in six] + [boat(True) for boat in six] + [buried()])


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    args = parser.parse_args(argv)
    path = args.out / "structures" / "yates.png"
    path.parent.mkdir(parents=True, exist_ok=True)
    png.write_png(path, yates())
    print("yachts:", path)


if __name__ == "__main__":
    main()
