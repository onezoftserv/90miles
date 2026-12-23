"""Paints the marina you can land on (openspec/changes/donde-caimos, docs/v2/art/donde-caimos-marina.md)."""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
from boats import Hull, WHITE, deck, finish, gunwale, mast, pane, rope, sagging, side  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, rect, stamp  # noqa: E402
from yachts import glass, rails, slab  # noqa: E402

# --- the yachts: the ones of tools/art/yachts.py before they sank, whole, washed and tied up ---------------------

YACHT = (112, 86)
## The first row of water, and the foot of the piece: between them the ripple, and the lines to the dock.
WATER = 76


def fenders(im, hull, spots, key="U"):
    """The round bumpers that keep the paint off the dock."""
    for x in spots:
        y = hull.near(x) + 2
        rect(im, x + 1, y, 1, 3, "n")
        stamp(im, [".nn.", f"n{key}{key}n", "nwCn", "nwCn", "nCsn", f"n{key}{key}n", ".nn."], x - 1, y + 2)


def moored(im, hull, ripple=1):
    """Cut at the water line with the ripple on it, and a line from each end down to the dock."""
    left, right = hull.stern, hull.bow - hull.rake // 2
    for y in range(WATER + 1, YACHT[1]):
        rect(im, 0, y, YACHT[0], 1, ".")
    for x in range(left - 2, right + 3):
        inside = im.alpha(x, WATER) if 0 <= x < YACHT[0] else 0
        if not inside:
            continue
        dot(im, x, WATER, "n")
        if noise(x // 5, ripple) < 0.7:
            dot(im, x, WATER + 1, "z")
        if noise(x // 7, ripple + 1) < 0.35:
            dot(im, x, WATER + 3, "M")
    return im


def cruiser():
    """The one with the pink stripe: her awning rolled out over nobody."""
    im = canvas(*YACHT)
    hull = Hull(stern=10, bow=102, water=WATER, middle=57, half=8, rise=8, rake=22, stern_rake=2, close=0.45, under=2)
    deck(im, hull, planks="65TT1", wall="sC", high=3, salt=211)
    gunwale(im, hull)
    for x in (14, 36):
        rect(im, x, 32, 1, 24, "a")
    slab(im, [(38, 61), (38, 35), (60, 35), (72, 47), (82, 49), (86, 60), (86, 61)], WHITE)
    glass(im, [(42, 39), (59, 39), (69, 48), (42, 48)], bars=11)
    rect(im, 38, 51, 46, 1, "m")
    rect(im, 38, 52, 47, 1, "R")
    for x in (56, 66, 75):
        ellipse(im, x + 2, 56.5, 2.4, 2.4, "a")
        ellipse(im, x + 2, 56.5, 1.4, 1.4, "i")
    for x in range(8, 44):
        stripe = (x // 5) % 2
        for y in range(28, 36):
            dot(im, x, y, ("w", "m")[stripe] if y < 33 else ("s", "R")[stripe])
        for y in range(36, 38 + (1 if x % 5 in (1, 2, 3) else 0)):
            dot(im, x, y, ("C", "R")[stripe])
    side(im, hull, WHITE, "nPR", boot_rows=2, strakes=0, stripe="mR", stripe_at=4, salt=212)
    gunwale(im, hull, far=False)
    for x in (12, 34):
        rect(im, x, 37, 2, hull.near(x) - 37, "s")
        rect(im, x + 1, 37, 1, hull.near(x) - 37, "a")
    finish(im)
    rails(im, [(x, hull.far(x)) for x in range(70, 101)], 8)
    fenders(im, hull, (24, 54, 80), "m")
    return moored(im, hull, 1)


def two_master():
    """The green one of varnished wood, her blue sails rolled and tied as if for a photograph."""
    im = canvas(*YACHT)
    hull = Hull(stern=8, bow=98, water=WATER, middle=60, half=7, rise=8, rake=20, stern_rake=4, close=0.42, power=1.9,
                stern_half=0.65, under=2)
    deck(im, hull, planks="pbB6t", wall="q6", high=3, salt=231)
    gunwale(im, hull, cap="t6B")
    for i in range(11):
        stamp(im, ("t", "6", "B"), 96 + i, hull.near(97) - 3 - round(i * 0.45))
    slab(im, [(26, 64), (26, 49), (52, 49), (56, 64)], "bB6tT", 50)
    rect(im, 24, 46, 32, 3, "e")
    rect(im, 24, 45, 32, 1, "Y")
    for x in (32, 42):
        stamp(im, [".ttt.", "tiiit", "tiUit", "tiiit", ".666."], x - 1, 53)
    slab(im, [(66, 58), (66, 50), (78, 50), (80, 58)], "bB6tT")
    mast(im, 60, 60, 1)
    mast(im, 20, 62, 8)
    side(im, hull, "qqeeY", "ttT", boot_rows=1, strakes=2, stripe="t", stripe_at=3, salt=232)
    gunwale(im, hull, cap="t6B", far=False)
    furled(im, 23, 59, 39, "lUiT")
    finish(im)
    rope(im, [(63, 3), (106, 51)])
    rope(im, [(60, 3), (23, 10)])
    rope(im, [(20, 10), (9, 58)])
    fenders(im, hull, (30, 58, 78), "e")
    return moored(im, hull, 5)


def furled(im, left, right, y, keys):
    """A sail rolled along its boom under its ties: light, body, shade, tie."""
    light, body, shade, tie = keys
    for x in range(left, right):
        t = (x - left) / (right - left)
        fat = 4 + round(3 * math.sin(math.pi * min(1, t + 0.18)))
        tied = (x - left) % 8 == 5
        for row in range(y - fat, y + 1):
            key = light if row < y - fat + 2 else (body if row < y - 1 else shade)
            dot(im, x, row, tie if tied else key)
    rect(im, left - 1, y + 1, right - left + 2, 1, "6")
    rect(im, left - 1, y + 2, right - left + 2, 1, "b")


def sloop():
    """The little white one with the orange stripe, her mast whole again."""
    im = canvas(*YACHT)
    hull = Hull(stern=16, bow=96, water=WATER, middle=60, half=7, rise=7, rake=20, stern_rake=3, close=0.42, power=1.9,
                stern_half=0.7, under=2)
    deck(im, hull, planks="65TT1", wall="sC", high=3, salt=201)
    gunwale(im, hull)
    slab(im, [(36, 63), (36, 47), (40, 44), (66, 44), (76, 50), (80, 61), (80, 63)], WHITE)
    rect(im, 36, 60, 45, 1, "o")
    for x in (42, 52, 62):
        pane(im, x, 51, 6, 4, frame="a")
    rect(im, 21, 58, 13, 6, "p")
    rect(im, 21, 58, 13, 2, "n")
    line(im, 20, 57, 30, 61, "6")
    mast(im, 66, 46, 1, key="asd")
    side(im, hull, WHITE, "nBo", boot_rows=2, strakes=0, stripe="oB", stripe_at=4, salt=202)
    gunwale(im, hull, far=False)
    furled(im, 28, 65, 38, "wCsa")
    finish(im)
    rails(im, [(x, hull.far(x)) for x in range(74, 95)], 8)
    rope(im, [(69, 3), (95, 50)])
    rope(im, [(66, 3), (18, 55)])
    fenders(im, hull, (34, 62), "o")
    return moored(im, hull, 9)


def flybridge():
    """The big one: three decks of white and dark glass, and a cover buttoned over everything that is any use."""
    im = canvas(*YACHT)
    hull = Hull(stern=6, bow=106, water=WATER, middle=55, half=8, rise=8, rake=26, stern_rake=1, close=0.5, under=2)
    deck(im, hull, planks="65TT1", wall="sC", high=3, salt=251)
    gunwale(im, hull)
    slab(im, [(24, 60), (24, 34), (66, 34), (84, 48), (92, 50), (94, 60)], WHITE)
    glass(im, [(28, 38), (66, 38), (79, 47), (28, 47)], bars=13)
    slab(im, [(18, 34), (20, 24), (56, 24), (64, 34)], WHITE)
    rect(im, 14, 33, 52, 2, "s")
    # the cover over the upper wheel, its folds and its buttons
    polygon(im, [(26, 24), (30, 15), (48, 15), (54, 24)], "8")
    polygon(im, [(27, 22), (31, 15), (40, 15), (38, 24), (27, 24)], "9")
    line(im, 30, 15, 47, 15, "z")
    line(im, 44, 17, 47, 23, "7")
    line(im, 36, 17, 35, 23, "8")
    rect(im, 26, 23, 29, 1, "7")
    # the arch with its small round radar
    rect(im, 19, 10, 2, 14, "s")
    rect(im, 14, 9, 12, 2, "C")
    stamp(im, [".www.", "wwCCs", ".sss."], 17, 6)
    side(im, hull, WHITE, "nJK", boot_rows=2, strakes=0, stripe="JJ", stripe_at=4, salt=252)
    gunwale(im, hull, far=False)
    for x in (56, 66, 76):
        rect(im, x, hull.near(x) + 8, 6, 2, "n")
        dot(im, x, hull.near(x) + 8, "U")
    finish(im)
    rails(im, [(x, hull.far(x)) for x in range(76, 105)], 8)
    fenders(im, hull, (18, 44, 86), "K")
    return moored(im, hull, 13)


# --- the dock, laid flat over the water from one side of the picture to the other ---------------------------------

## Its top row in the picture, and how deep the boards, the kerb and the face to the beach are.
DOCK_Y, BOARDS, KERB = 64, 42, 9
DOCK = (336, 98)
OUT = 8
## The lamp posts' feet, with room for nine people between the third and the fourth.
LAMPS = (8, 58, 108, 212, 262, 312)
LAMP_FOOT = 72
## From the wire's hooks down to the row north of the posts' feet.
WIRE = 43
WALK = (276, 28)
## Boards a tone down in a worn streak; and what a lamp makes of them, gold that stays gold in the picture's violet
## light: the ring and the middle, each with the gap between two boards and its lit edge.
DIM = {"6": "B", "t": "6", "5": "t"}
RING = {"B": "6", "6": "Z", "t": "Z", "5": "S", "T": "S"}
CORE = {"B": "t", "6": "S", "t": "S", "5": "W", "T": "W"}


def boards(im, x, y, width, height, across, salt):
    """New planks, all of one width, nailed at both ends: `across` lays them north to south."""
    run, wide = (width, 7) if across else (height, 6)
    length = height if across else width
    for i in range(run):
        plank = i // wide
        base = "t6tt6"[int(noise(plank, salt) * 5)]
        for j in range(length):
            key = base
            if i % wide == wide - 1:
                key = "B"
            elif i % wide == 0:
                key = {"6": "t", "t": "5"}[base]
            elif noise(plank, j // 9, i % wide // 2, salt + 1) < 0.05:
                key = DIM[base]
            if j in (2, length - 3) and i % wide in (2, 4):
                key = "b"
            dot(im, x + (i if across else j), y + (j if across else i), key)


def pool(im, cx, cy, rx, ry):
    """The round of light a lamp lays on the boards, brighter in the middle."""
    before = im.copy()
    for y in range(cy - ry, cy + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            far = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2
            key = key_at(before, x, y)
            if far <= 1 and key in RING:
                dot(im, x, y, (CORE if far < 0.41 else RING)[key])


def dock():
    im = canvas(*DOCK)
    foot = BOARDS + KERB
    # the shade under it, its edge broken by the water, and the piles
    for x in range(DOCK[0]):
        for y in range(foot, foot + 3 + round(2 * noise(x // 6, 81))):
            dot(im, x, y, "J" if y < foot + 2 else "K")
    for x in range(-4, DOCK[0], 52):
        rect(im, x, foot - 2, 9, 12, "B")
        rect(im, x, foot - 2, 2, 12, "6")
        rect(im, x + 7, foot - 2, 2, 12, "b")
        rect(im, x, foot + 1, 9, 2, "p")
        rect(im, x - 1, foot, 1, 10, "p")
        rect(im, x + 9, foot, 1, 10, "p")
        rect(im, x, foot + 9, 9, 1, "p")
        rect(im, x - 2, foot + 10, 13, 1, "z")
    left, wide = OUT + WALK[0], WALK[1]
    # the way down to the sand
    boards(im, left + 3, foot - 1, wide - 6, DOCK[1] - foot, False, 61)
    for x in (left, left + wide - 3):
        rect(im, x, foot - 1, 3, DOCK[1] - foot, "6")
        rect(im, x, foot - 1, 1, DOCK[1] - foot, "T")
        rect(im, x + 2, foot - 1, 1, DOCK[1] - foot, "B")
    for y in range(foot, DOCK[1]):
        dot(im, left - 1, y, "p")
        dot(im, left + wide, y, "p")
    rect(im, left - 1, DOCK[1] - 1, wide + 2, 1, "p")
    # the boards, the kerb at the back and the one over the beach
    boards(im, 0, 0, DOCK[0], BOARDS, True, 41)
    rect(im, 0, 0, DOCK[0], 1, "p")
    rect(im, 0, 1, DOCK[0], 1, "T")
    rect(im, 0, 2, DOCK[0], 2, "5")
    rect(im, 0, 4, DOCK[0], 1, "b")
    for lamp in LAMPS:
        pool(im, OUT + lamp, LAMP_FOOT - DOCK_Y + 7, 18, 8)
    for x in range(DOCK[0]):
        way_down = left + 2 < x < left + wide - 3
        for y, key in enumerate("T5t66BbBP" if not way_down else "T5t"):
            dot(im, x, BOARDS + y, "p" if key == "P" else key)
        if x % 52 == 24 and not way_down:
            rect(im, x, BOARDS + 3, 1, 4, "b")
    boards(im, left + 3, BOARDS + 3, wide - 6, KERB - 3, False, 61)
    # the lamps again, broken up in the water
    for index, lamp in enumerate(LAMPS):
        for row in range(0, 30, 2):
            wide_by = round(5 * (1 - row / 34) * (0.5 + noise(index, row, 71)))
            if noise(index, row, 72) < 0.25 or not wide_by:
                continue
            shift = round((noise(index, row, 73) - 0.5) * 6)
            for x in range(OUT + lamp + shift - wide_by, OUT + lamp + shift + wide_by):
                if not im.alpha(x, foot + 4 + row) if 0 <= x < DOCK[0] and foot + 4 + row < DOCK[1] else False:
                    dot(im, x, foot + 4 + row, "y" if row < 12 else "S")
    return im


# --- what stands on it -------------------------------------------------------------------------------------------

def lamp():
    """A lamp post, lit: its glass on the picture's middle column, 38 px over its foot."""
    im = canvas(13, 48)
    rect(im, 6, 11, 2, 33, "a")
    rect(im, 6, 11, 1, 33, "s")
    rect(im, 5, 30, 4, 2, "d")
    rect(im, 4, 43, 6, 3, "d")
    rect(im, 4, 43, 5, 1, "s")
    stamp(im, ["...DD...", "..DddD..", ".DDDDDD.", ".Wywyyo.", ".wwyyyo.", ".wwwyyo.", ".Wwyyyo.", "..dddd.."], 3, 2)
    return outline(im, "n")


def garland(width, sag):
    """A wire from one lamp to the next with its bulbs, on a cell as tall as the posts so that it sorts with
    them; the game's own `lights` go over the bulbs. Returns the cell and where in it each bulb is."""
    im = canvas(width, WIRE)
    points = sagging(0, 0, width - 1, 0, sag, 12)
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        line(im, x0, y0, x1, y1, "n")
    bulbs, count = [], width // 12
    for i in range(1, count + 1):
        x = round(width * i / (count + 1))
        y = round(sag * math.sin(math.pi * x / (width - 1)))
        dot(im, x, y + 1, "n")
        dot(im, x, y + 3, "y")
        bulbs.append((x, y + 3))
    return im, bulbs


## A left foot as it prints: five toes, the arch hollow on the big toe's side.
SOLE = (
    ".nn..............",
    "nnnn.nn..........",
    "nnnn.nn.nn.......",
    "nnnn....nn.nn....",
    ".nn........nn.nn.",
    "..............nn.",
    "..nnnnnnn........",
    ".nnnnnnnnnnn.....",
    ".nnnnnnnnnnnnn...",
    ".nnnnnnnnnnnnnn..",
    "..nnnnnnnnnnnnn..",
    "...nnnnnnnnnnnn..",
    ".....nnnnnnnnnn..",
    ".......nnnnnnn...",
    ".......nnnnnnn...",
    "......nnnnnnnn...",
    ".....nnnnnnnn....",
    ".....nnnnnnnn....",
    ".....nnnnnnnn....",
    ".....nnnnnnnn....",
    "......nnnnnn.....")
COIN = (".BBB.", "BWyyB", "ByyyB", "ByyoB", ".BBB.")


def price_board():
    """By the foot, and no word for it: a bare sole against a ruler, and four coins."""
    im = canvas(42, 50)
    for x in (5, 33):
        rect(im, x, 32, 4, 16, "s")
        rect(im, x, 32, 1, 16, "w")
        rect(im, x + 3, 32, 1, 16, "a")
    rect(im, 1, 2, 40, 31, "K")
    rect(im, 1, 2, 40, 1, "M")
    rect(im, 1, 2, 1, 31, "L")
    rect(im, 1, 32, 40, 1, "J")
    rect(im, 4, 5, 34, 25, "w")
    rect(im, 4, 29, 34, 1, "C")
    # the ruler: long and short marks from the heel to the big toe
    rect(im, 6, 7, 6, 21, "y")
    rect(im, 11, 7, 1, 21, "o")
    for i, y in enumerate(range(7, 28, 2)):
        rect(im, 6, y, 4 if i % 5 == 0 else 2, 1, "n")
    stamp(im, tuple(row.replace("n", "i") for row in SOLE), 13, 7)
    for y in (6, 12, 18, 24):
        stamp(im, COIN, 31, y)
    return outline(im, "n")


# --- the sheet, the picture's data and the boards ------------------------------------------------------------------

SPANS = {"wire_short": (LAMPS[1] - LAMPS[0] + 1, 6), "wire_long": (LAMPS[3] - LAMPS[2] + 1, 10)}
SHEET = "endings/landfall_marina.png"
BOARD_AT = (33, 84)


def built():
    """The finished sheet, and where each piece lies on it."""
    first, second = DOCK[1], DOCK[1] + YACHT[1]
    return stage.sheet_of({
        "dock": (dock(), 0, 0), "cruiser": (cruiser(), 0, first), "two_master": (two_master(), 112, first),
        "sloop": (sloop(), 224, first), "flybridge": (flybridge(), 0, second), "lamp": (lamp(), 112, second),
        "price_board": (price_board(), 125, second), "wire_short": (garland(*SPANS["wire_short"])[0], 167, second),
        "wire_long": (garland(*SPANS["wire_long"])[0], 218, second)}, DOCK[0])


## What has no dark line round it on purpose: water and what shines in it, thin steel rails, the bulbs; and the
## dock's two ends, which run out of the picture.
OPEN = {"dock": "JKySz", "cruiser": "zMsaC", "flybridge": "zMsaC", "sloop": "zMsaC", "two_master": "zM",
        "wire_short": "y", "wire_long": "y"}


def wired():
    """The wires, each with its place, and every light of the picture: the lamps and the bulbs."""
    wires, lights = [], [(x, LAMP_FOOT - 41) for x in LAMPS]
    for left, right in zip(LAMPS, LAMPS[1:]):
        cell = "wire_short" if right - left < 60 else "wire_long"
        wires.append((cell, (left + SPANS[cell][0] // 2, LAMP_FOOT - 1)))
        lights += [(left + x, LAMP_FOOT - 1 - WIRE + y) for x, y in garland(*SPANS[cell])[1]]
    return wires, lights


def props():
    """(node, texture, region, at, flat, flip). The far row of yachts is the near one's four again, 42 px north."""
    near, far = LAMP_FOOT - 2, LAMP_FOOT - 44
    flat = [("dock", SHEET, "dock", (160, DOCK_Y + DOCK[1]))]
    flat += [(f"shadow_{side}", "shadows/shadow_8x4.png", None, (BOARD_AT[0] + x, BOARD_AT[1] + 1))
             for side, x in (("left", -13), ("right", 15))]
    stands = [("sloop", (4, far)), ("cruiser", (114, far)), ("two_master", (224, far)), ("flybridge", (322, far)),
              ("two_master", (54, near)), ("flybridge", (163, near)), ("cruiser", (274, near))]
    stands += wired()[0] + [("lamp", (x, LAMP_FOOT)) for x in LAMPS] + [("price_board", BOARD_AT)]
    return [prop + (True, False) for prop in flat] + [
        (f"{cell}_{i}", SHEET, cell, at, False, False) for i, (cell, at) in enumerate(stands)]


PLACE = caimos_a.Place(
    "marina", ["~" * 20] * 4 + ["-" * 20] * 5 + ["-" * 14 + "......"] + ["." * 20] * 2, props(),
    {"at": (160, 82), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"},
    # along the sand, up the way in and over the clean boards to whoever stands there
    trail=[(316, 178), (306, 171), (294, 164), (290, 152), (291, 130), (289, 112), (280, 101), (262, 95), (240, 92),
           (222, 90), (200, 88), (180, 86), (166, 85)],
    lights=wired()[1], npc="el_de_la_carpeta", host_at=(82, 90), host_pose="idle_down")
## Its first two pages (lines.md).
SAID = (
    "Todos.",
    "Al lao de la playa, un muelle con más luces que un barrio entero, y cien yates durmiendo. "
    "Ninguno ha ido a ninguna parte.",
    "Sale uno con una carpeta y mira pa' la playa: «Por atracar son cuatro dólares el pie, por noche. "
    "¿Cuántos pies?»")


def boards_of_pieces(made):
    """The small things beside a person on the dock's own planks, and the four yachts on the water."""
    sheet, regions = made
    part = {name: kit.cut(sheet, *where) for name, where in regions.items()}

    def write(name, image, times):
        kit.write(kit.scaled(kit.stacked([image, stage.tinted(image, stage.TINT)], 2), times), name, kit.BOARDS)
    me, him = kit.person(hair="hair_1"), caimos_a.host(PLACE.npc)
    ground = canvas(300, 60)
    boards(ground, 0, 0, 300, 60, True, 41)
    x = 2
    for piece in [kit.pose(me)] + [kit.pose(him, view) for view in ("down", "side", "up")] + [
            part["price_board"], part["lamp"], part["wire_long"]]:
        foot = max(y for y in range(piece.height) for xx in range(piece.width) if piece.alpha(xx, y))
        over(ground, piece, x, 54 - foot if piece.width < 100 else 8)
        x += piece.width + 4
    write("caimos_marina_piezas", ground, 5)
    sea = kit.ground("sea", 460, 100)
    for index, name in enumerate(("cruiser", "two_master", "sloop", "flybridge")):
        over(sea, part[name], index * 114 + 4, 8)
    # somebody up to the chest beside them, as the game cuts who swims
    over(sea, kit.cut(kit.pose(me, "swim"), 0, 0, 32, 23), 100, 64)
    write("caimos_marina_yates", sea, 3)


def main():
    caimos_a.write_people(("hair_planchao", "outfit_blazer", "item_carpeta"), PLACE.npc)
    made = built()
    caimos_a.check(made, OPEN)
    kit.write(made[0], PLACE.name)
    caimos_a.write_data(PLACE, made[1])
    if (stage.DATA / f"{PLACE.name}_ground.png").is_file():
        caimos_a.boards(PLACE, made, SAID[0], SAID[1:])
        boards_of_pieces(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
