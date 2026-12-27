"""Paints what the file brings: the blink of a photo and its frame, the second American cutter, whoever holds the photo
on each cutter's bow, the log a cutter pushes ahead of it, and the pose for the drone (openspec change
ya-tienes-expediente; docs/v2/art/ya-tienes-expediente.md is the builder's page).

Usage: python3 -I docs/v2/art/painters/medidas_foto.py
"""
import functools
import math
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import boats  # noqa: E402
import felo  # noqa: E402
import gestures  # noqa: E402
import png  # noqa: E402
import rompientes  # noqa: E402
from paint import (KEY_OF, RGBA, canvas, dot, key_at, line, mirrored, outline, over, recoloured,  # noqa: E402
                   rect, stamp)

# ---- the pushed log ------------------------------------------------------------------------------------------------
# Drawn for a cutter to the west (the left): the wave is higher on that side. For one to the east the whole of it is
# mirrored.

LOG = (
    "............kkk.",
    "...........k43k.",
    "..kkkkkkkkkk3kk.",
    ".k454k66663B36Bk",
    "k45654k3333BB3bk",
    "k46B64kB3BBB3Bbk",
    "k46B64k3BBbBBBbk",
    "k45654kBbBBBbbpk",
    ".k454kbbbBbbbpk.",
    "..kkkkkpbbpbpk..",
    "......kkkkkkk...",
)
## The log in two, a moment after it struck: the west half and the east one, each falling outward.
BROKEN = (
    (
        "..kkkk......",
        ".k4554kkk...",
        "k456654k3k..",
        "k46BB64k33k.",
        "k46BB64kB3k.",
        ".k46654kBB3k",
        "..k4554kBBBk",
        "...kkkkbBBbk",
        "....kbbBbB4k",
        ".....kbbk4k.",
        "......kk.k..",
    ),
    (
        "......kkk...",
        "....kk343kk.",
        "...k63kk3B3k",
        "..k6633BB3bk",
        "..k633BB3Bbk",
        ".k433BBBBbbk",
        "k454BB3Bbbk.",
        ".k4k4BBbbpk.",
        "..k.k5bbbk..",
        "....k4kbk...",
        ".....k.k....",
    ),
)
LOG_W, LOG_H, HALF_W = 16, 11, 12
WAVE_W, WAVE_H, WAVE_FRAMES = 48, 32, 4
## Where the log's top left is in a cell of the wave.
LOG_AT = (18, 16)
## The wave a cutter pushes: one breaker that rolls down the sea with the log on its front. It is what today's "golpe de
## mar" is made of (a back dithered into the sea, a white lip in scallops, the hollow under it), lying across. The lip,
## how thick its white is and how far its back shows, at a few places across the cell; the end near the cutter is the
## heavy one, and lower: the wave comes from there.
LIP = ((3, 19), (12, 19), (23, 18), (33, 16), (41, 13))
WHITE = ((3, 1), (9, 4), (16, 5), (26, 4), (34, 2), (41, 1))
BACK = ((3, 1), (11, 6), (19, 8), (30, 5), (41, 0))
SCALLOPS = (0, 1, 2, 2, 1, 1, 0, 0, 1, 1, 2, 3, 3, 2, 1, 0, 0, 1, 1, 1, 0, 0, 1, 2, 2, 1, 0)


def log():
    art = canvas(LOG_W, LOG_H)
    stamp(art, LOG, 0, 0)
    return art


def half(index):
    art = canvas(HALF_W, LOG_H)
    stamp(art, BROKEN[index], 0, 0)
    return art


def between(places, x):
    """The value at x of a curve given at a few places."""
    for (x0, low), (x1, high) in zip(places, places[1:]):
        if x0 <= x <= x1:
            share = (x - x0) / (x1 - x0)
            return low + (high - low) * share * share * (3 - 2 * share)
    return 0


def wave(frame):
    """The wave behind the log: it rolls in three frames, and lies down in a fourth once the log has struck."""
    art = canvas(WAVE_W, WAVE_H)
    if frame == WAVE_FRAMES - 1:
        stamp(art, SPENT, 4, 12)
        return art
    for x in range(LIP[0][0], LIP[-1][0] + 1):
        thick = between(WHITE, x)
        top = round(between(LIP, x) - thick + 1 + (SCALLOPS[(x * 2 + frame * 5 + 9) % len(SCALLOPS)] > 2) * 0.6)
        lip = max(top, round(between(LIP, x) + SCALLOPS[(x + frame * 5) % len(SCALLOPS)]))
        rect(art, x, top, 1, lip - top, "w")
        dot(art, x, lip, "C")
        if thick >= 2:
            dot(art, x, lip + 1, "8")
            if (x + lip) % 2:
                dot(art, x, lip + 2, "8")
        deep = round(between(BACK, x))
        for up in range(1, deep + 1):
            y = top - up
            if up == 1:
                dot(art, x, y, "z")
            elif up <= deep // 2:
                dot(art, x, y, "M" if (x * 5 + y * 3 + frame) % 6 else "z")
            elif (x + y) % 2 == 0:
                dot(art, x, y, "M")
    return art


SPENT = (
    ".....zCCz........zz.....................",
    "..zCwwwwCz...zCCwwCz.....zCCz...........",
    "zCwwz..zwwCCwwwz.zCwwwCCwwwwwCz...zCz...",
    ".zz......zCCz.......zCCCz...zCwwCCwwCz..",
    "....zCCz.......zCCz..........zCCCCz.....",
    "..zCwwwCz...zCCwwwCz...zCCz.........zz..",
    "....zzz.......zCCz...zCwwwCCz....zCCwCz.",
    ".......................zzzz.........zz..",
)


def struck():
    """The log a moment after it hit: its two halves parting as they sink, and the wave lying down."""
    art = wave(WAVE_FRAMES - 1)
    for index in (0, 1):
        over(art, kit.cut(half(index), 0, 0, HALF_W, LOG_H - 2),
             LOG_AT[0] + index * (LOG_W - HALF_W) + (index * 2 - 1) * 5, LOG_AT[1] + 1)
    return art


def pushed(frame, east=False, collar=True):
    """The whole of it, as the game lays it: the wave, the log, and today's collar of debris at its waterline."""
    art = wave(frame)
    over(art, log(), *LOG_AT)
    if collar:
        surf = png.read_png(kit.ART / "sea" / "debris_surf.png")
        over(art, kit.cut(surf, frame % 2 * 18, 0, 18, 4), LOG_AT[0] - 1, LOG_AT[1] + LOG_H - 3)
    return mirrored(art) if east else art


# ---- the second American cutter -------------------------------------------------------------------------------------
# The same yard and the same paint as today's (tools/art/boats.py, `cutter_frame`): the hull, the slanted band, the
# bridge's lens and the water row are where they are in today's sheet, so the code only changes the picture. What is
# over the deck is another ship's: a tall mast and a crane aft, a ball on the roof, three square windows, no funnel.

CUTTER = (160, 96)
WATER_ROW = 86
## The rubber boat on her after deck, bow aft, with its motor.
RUBBER = (
    "...................ttt..",
    "..ttttttttttttttttttooot",
    ".tnnnnnnnnnnnnnnnnttoooo",
    "tttttttttttttttttttooooo",
    "oooooooooooooooooooooo3.",
    "oooooooooooooooooooooo..",
    ".33333333333333333333...",
    "..ssssssssssssssssaa....",
    "...aaaaaaaaaaaaaaa......",
)
MOTOR = ("DDD", "DaD", "DDD", ".D.")
DOME = ("..www..", ".wwwwC.", "wwwwwCs", "wwwwCCs", "wwwCCss", ".CCsss.", "..aaa..")
LENS = ("..ddddd.", ".dsssaaL", "dssssaaL", "dssaaaaL", "daaaaddL", ".ddddDDL", "...DD...", "..dDDD..")
SIREN = {True: (".yy.", "yRRy", "yrRy"), False: (".pp.", "prrp", "pbrp")}
## Lamp lit, siren lit, moving: today's four frames in today's order.
SHOWS = ((False, False, False), (True, False, False), (True, False, True), (True, True, True))


def sister(lit, siren, moving):
    art = canvas(*CUTTER)
    hull = boats.Hull(stern=6, bow=153, water=WATER_ROW, middle=59, half=8, rise=10, rake=24, stern_rake=2, close=0.55,
                      under=6)
    boats.deck(art, hull, planks=boats.DECK_GREY, wall="sC", high=3, board=4, salt=101)
    boats.gunwale(art, hull, cap="wCs")
    # the mast stands behind the house, with one arm and its lamp
    rect(art, 61, 1, 1, 25, "s")
    rect(art, 62, 1, 1, 25, "a")
    rect(art, 53, 7, 8, 1, "s")
    rect(art, 53, 8, 8, 1, "a")
    stamp(art, ("dd", "oB", "dd"), 54, 9)
    top = boats.cabin(art, 56, 62, 57, 29, boats.WHITE, "asCww", deep=8, over_by=2)
    boats.ship_door(art, 95, top + 3, 14, 26, leaf="s", dark="a", light="C")
    for x in (62, 73, 84):
        rect(art, x - 1, top + 8, 9, 9, "d")
        rect(art, x, top + 9, 7, 7, "i")
        for step in range(4):
            dot(art, x + 4 - step, top + 10 + step, "U")
    rect(art, 60, top + 21, 32, 1, "s")
    boats.prop(art, boats.RING, 64, top + 20)
    high = boats.cabin(art, 70, 32, 40, 18, boats.WHITE, "asCww", deep=6, over_by=3)
    boats.glass_row(art, 73, high + 5, 34, 7, 4, frame="d", gap=2)
    rect(art, 70, high + 14, 40, 1, "s")
    stamp(art, DOME, 79, high - 13)
    stamp(art, SIREN[siren], 95, high - 9)
    x, y = boats.CUTTER_LAMP
    stamp(art, [row.replace("L", "y" if lit else "D") for row in LENS], x - 7, y - 3)
    if lit:
        dot(art, x, y, "w")
    rect(art, 13, 58, 26, 1, "n")
    boats.prop(art, RUBBER, 12, 48, edge="n")
    boats.prop(art, MOTOR, 9, 46, edge="n")
    for x, key in ((46, "t"), (47, "o"), (48, "o"), (49, "B")):
        rect(art, x, 30, 1, 31, key)
    for out in range(26):
        stamp(art, ("t", "o", "B"), 46 - out, 30 - round(out * 0.55))
    rect(art, 45, 28, 6, 3, "o")
    rect(art, 45, 28, 6, 1, "t")
    stamp(art, ("ssssssssssss", "saaaaaaaaaad", "sddddddddddD", "saaaaaaaaaad"), 118, 55)
    boats.side(art, hull, boats.WHITE, "nni", boot_rows=6, strakes=0, dirt=0.1, salt=113)
    for x in range(20, 130, 13):
        stamp(art, ("DDD", "DnD", "DDD"), x, hull.near(x) + 9)
    for x in range(108, 134):
        for y in range(hull.near(x) + 2, min(hull.foot(x), hull.water - 6)):
            slant = x + (y - 60) // 2
            if 116 <= slant < 126:
                dot(art, x, y, "o" if slant < 124 else "3")
    boats.gunwale(art, hull, cap="wCs", far=False)
    boats.finish(art)
    # the crane's cable: after the outline, or it would be three pixels thick
    line(art, 22, 19, 22, 47, "k")
    boats.rail(art, [(x, hull.far(x) - 1) for x in range(116, 154)], 8)
    if moving:
        boats.wake(art, 6, boats.cutwater(hull), hull.water, 1 if siren else 0, bow=12, aft=8, fan=5)
    return art


# ---- whoever holds the photo ----------------------------------------------------------------------------------------
# Somebody on each cutter's foredeck, over the hull and under the deck of the raft. Drawn looking right, for a cutter
# to the west. The body is the game's own (kit.person): a side-on cell without its resting arm.

CREW = (40, 32)
## Where their feet stand in the cell, and on the deck of a cutter's cell.
CREW_FEET, ON_DECK = (15, 30), (125, 55)
WHO = ("guardia", "americana", "americano")
CREW_SHOWS = ("looks", "holds", "sideways", "waves", "waves_2")
NAVY = {"v": "i", "V": "n", "O": "U", "q": "n"}
## A face from the front on a blue wall, and the white border: with the foot of a print, twice as wide.
PHOTO = (
    "kkkkkkkkk",
    "kwwwwwwwk",
    "kwMnnnMwk",
    "kwM555Mwk",
    "kwM555Mwk",
    "kwMM5MMwk",
    "kwrrrrrwk",
    "kwwwwwwwk",
    "kwwwwwwwk",
    "kkkkkkkkk",
)
SIDEWAYS = (
    "kkkkkkkkkk",
    "kwwwwwwwwk",
    "kwwrMMMMwk",
    "kwwrM55nwk",
    "kwwr555nwk",
    "kwwrM55nwk",
    "kwwrMMMMwk",
    "kwwwwwwwwk",
    "kkkkkkkkkk",
)
## Arms: c and s their sleeve, M and m their skin. No arm is ever straight out: a uniform on a bow with a straight arm
## takes aim, or salutes. Holding, the elbow stays by the body and the photo is before the eyes. Waving, they turn to
## us: a bent elbow, and an open hand well clear of the head, which tips from side to side.
ARM_LOOKS = ("kkkk...", "kccck..", "kcccckk", ".kkccmM", "...kkkm")
ARM_HOLDS = (".............MM.", "............kmmk", "............kmmk", "...........kccsk", "..........kccsk.",
             "..........kccsk.", ".........kccsk..", ".........kccsk..", "kk......kccsk...", "kcck.kkkccsk....",
             "kccckccccsk.....", ".kccccccssk.....", "..kssssssk......", "...kkkkkk.......")
## Where the photo is in the cell. Held up, its lower edge clears by 2 px the line over the bow's rail (row 13 here):
## beside it that long pale line leaves the photo like a barrel, and whoever holds it takes aim.
PHOTO_AT, RAIL_ROW = {"looks": (19, 17), "holds": (24, 1), "sideways": (24, 2)}, 13
ARM_WAVES = (
    (".....k.k.k.", "....kMkMkMk", "....kMkMkMk", "....kMMMMMk", "....kmMMMmk", ".....kmmmk.", ".....kccsk.",
     ".....kccsk.", ".....kccsk.", ".....kccsk.", "kkkkkkccsk.", "ccccccccsk.", "cccccccssk.", "sssssssskk.",
     "kkkkkkkkk.."),
    (".......k.k.k.", "......kMkMkMk", ".....kMkMkMk.", ".....kMMMMMk.", ".....kmMMMmk.", ".....kkmmmk..",
     "......kccsk..", ".....kccsk...", ".....kccsk...", ".....kccsk...", "kkkkkkccsk...", "ccccccccsk...",
     "cccccccssk...", "sssssssskk...", "kkkkkkkkk...."),
)
BUN = (".kk", "knn", "knp", "knp", ".kn", "..k")


@functools.lru_cache(maxsize=None)
def uniform(who):
    """The sheet of the Cuban guard, or of one of the two Americans: the same cut in navy, under the peaked cap."""
    if who == "guardia":
        return kit.person("body_man", 1, "outfit_uniform", "hair_cap")
    sheet = kit.person(*(("body_woman", 2) if who == "americana" else ("body_man", 0)), outfit="outfit_uniform")
    return over(recoloured(sheet, NAVY), recoloured(kit.part("hair_gorra_roja"), {"r": "i", "b": "n"}))


def crew(who, show):
    """One of WHO in one of CREW_SHOWS."""
    waves = show.startswith("waves")
    art, body = canvas(*CREW), kit.pose(uniform(who), "down" if waves else "side")
    ramps, row = png.read_png(kit.ART / "palette" / "skin_ramps.png"), {"guardia": 1, "americana": 2, "americano": 0}
    cloth, fold = ("v", "q") if who == "guardia" else ("i", "n")
    inks = {"M": KEY_OF[ramps.get(1, row[who])[:3]], "m": KEY_OF[ramps.get(2, row[who])[:3]], "c": cloth, "s": fold,
            "k": "k", ".": "."}

    def put(rows, x, y):
        stamp(art, ["".join(inks[key] for key in row) for row in rows], x, y)
    if waves:
        over(art, body, 0, 0)
        # The resting arm on their right goes, and its place in the outline.
        rect(art, 20, 19, 4, 6, ".")
        rect(art, 19, 24, 2, 1, "k")
        if who != "guardia":
            for y in range(19, 24):
                stamp(art, ("ooonno" if y != 21 else "bbbbbb",), 13, y)
        put(ARM_WAVES[show == "waves_2"], 20, 8)
        return closed(art)
    dip = 1 if show == "looks" else 0
    over(art, kit.cut(body, 0, 18, 32, 14), 0, 18)
    # The resting arm goes: the cloth closes over it.
    for y in range(21, 25):
        rect(art, 13, y, 4, 1, cloth)
        dot(art, 13, y, fold)
    if who != "guardia":
        for y in range(19, 24):
            stamp(art, ("Boooot" if y != 21 else "bbbbbb",), 13, y)
        rect(art, 12, 19, 1, 6, "k")
        rect(art, 18, 19, 1, 5, "k")
    over(art, kit.cut(body, 0, 0, 32, 18), 0, dip)
    if who == "americana":
        stamp(art, BUN, 7, 11 + dip)
    stamp(art, SIDEWAYS if show == "sideways" else PHOTO, *PHOTO_AT[show])
    put(*((ARM_LOOKS, 14, 20) if show == "looks" else (ARM_HOLDS, 15, 10)))
    return closed(art)


def paper(show):
    """The photo in a cell of `crew`, all but its dark edge: x, y, w, h. The game draws this much of the cell a second
    time, over itself, out of the night's tint."""
    rows, (x, y) = SIDEWAYS if show == "sideways" else PHOTO, PHOTO_AT[show]
    return x + 1, y + 1, len(rows[0]) - 2, len(rows) - 2


def closed(image):
    """Black in every clear pixel beside one that is not: whatever the arms left open."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if not source.alpha(x, y) and any(key_at(source, x + dx, y + dy) not in (None, "", ".", "k")
                                              for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
                                              if 0 <= x + dx < image.width and 0 <= y + dy < image.height):
                dot(image, x, y, "k")
    return image


# ---- the blink of the photo -----------------------------------------------------------------------------------------

STAR = 41
FLASH_FRAMES = 4
CORNER = 10
## The red dot's place in the first corner. And how thick the border of the print is at the left, the top, the right and
## the foot, its two dark lines included.
DOT_AT, PRINT_EDGES = (6, 6), (3, 3, 3, 6)


def in_star(x, y, core, long, wide, down):
    """Inside a star with a round middle and four points that end in one pixel, the lower one `down` long; x, y from
    its middle pixel."""
    if y > abs(x):
        long = down
    x, y = max(abs(x), abs(y)), min(abs(x), abs(y))
    return math.hypot(x, y) <= core or (x <= long and y <= wide * (1 - x / (long + 1)) ** 1.4)


## The blink: it opens, it is whole, it closes; and the still one, small and pale, for whoever has the flashes reduced.
## Each: the star, the one inside it, and the colours of the two. While it is whole its lower point is 6 px shorter than
## the others: under a drone that has come down to look, a long one is a blade that falls on the fire.
BLINK = (((4, 9, 3, 9), (3, 7, 2, 7), "Cw"), ((7, 19, 7, 13), (5, 16, 5, 10), "Cw"),
         ((2.3, 12, 2.6, 8), (1.4, 10, 1.5, 6), "Cw"), ((3, 8, 2.6, 8), (2, 6, 1.6, 6), "sC"))


def flash(frame):
    outer, inner, inks = BLINK[frame]
    art, middle = canvas(STAR, STAR), STAR // 2
    for y in range(STAR):
        for x in range(STAR):
            at = (x - middle, y - middle)
            dot(art, x, y, inks[1] if in_star(*at, *inner) else inks[0] if in_star(*at, *outer) else ".")
    return outline(art, "n")


def corner(recording=False):
    """The top left corner of the frame round whoever is in the photo, with the red dot of a camera's screen inside it;
    or without it, for the other three, which are its mirrors."""
    art = canvas(CORNER, CORNER)
    rect(art, 1, 1, 8, 2, "w")
    rect(art, 1, 1, 2, 8, "w")
    if recording:
        rect(art, *DOT_AT, 2, 2, "R")
    return outline(art, "n", corners=True)


def print_border():
    """What the frame ends as: the white border of a print, thin at the top and the sides and 4 px at the foot, to be
    stretched over a rect of any size (a nine-patch of PRINT_EDGES)."""
    left, top, right, foot = PRINT_EDGES
    art = canvas(left + 4 + right, top + 4 + foot)
    rect(art, 0, 0, art.width, art.height, "n")
    rect(art, 1, 1, art.width - 2, art.height - 2, "w")
    rect(art, left - 1, top - 1, 6, 6, "n")
    rect(art, left, top, 4, 4, ".")
    return art


def framed(image, x, y, width, height):
    """The frame round a rect of a picture: its white runs just outside the rect."""
    plain = corner()
    over(image, corner(True), x - 3, y - 3)
    over(image, mirrored(plain), x + width + 3 - CORNER, y - 3)
    over(image, upside_down(plain), x - 3, y + height + 3 - CORNER)
    over(image, upside_down(mirrored(plain)), x + width + 3 - CORNER, y + height + 3 - CORNER)
    return image


def printed(image, x, y, width, height):
    """The border of a print round the same rect: what the frame is for its last 0.4 s."""
    piece, (left, top, right, foot) = print_border(), PRINT_EDGES
    for yy in range(-top, height + foot):
        for xx in range(-left, width + right):
            cell = (left + xx if xx < 0 else left if xx < width else left + 4 + xx - width,
                    top + yy if yy < 0 else top if yy < height else top + 4 + yy - height)
            if piece.alpha(*cell) and 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                image.set(x + xx, y + yy, piece.get(*cell))
    return image


def upside_down(image):
    out = canvas(image.width, image.height)
    for y in range(image.height):
        over(out, kit.cut(image, 0, y, image.width, 1), 0, image.height - 1 - y)
    return out


# ---- the pose -------------------------------------------------------------------------------------------------------

def gesture(name, facing, sheet, skin, cloth, recipe=None):
    """The frames of a gesture on somebody's sheet, as GesturePainter lays them."""
    recipe = recipe or HERE / "gestures_medidas_foto.txt"
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update({key: ramps.get(at, skin)[:3] + (255,) for at, key in enumerate("WXYZ")})
    colours.update({key: png.parse_colour(text)[:3] + (255,) for key, text in zip("1234", cloth)})
    made = gestures.settle(gestures.parse(recipe.read_text(encoding="utf-8")))
    out = []
    for frame in next(one for one in made if (one.name, one.facing) == (name, facing)).frames:
        standing, whole = kit.cut(sheet, frame.source[0] * 32, frame.source[1] * 32, 32, 32), canvas(32, 32)
        over(whole, kit.cut(standing, 0, 25, 32, 7), frame.legs[0], 25 + frame.legs[1])
        over(whole, kit.cut(standing, 0, 18, 32, 7), frame.torso[0], 18 + frame.torso[1])
        head = kit.cut(standing, 0, 0, 32, 18)
        if not frame.behind:
            over(whole, head, *frame.head)
        for (x, y), key in frame.pixels.items():
            whole.set(x, y, colours[key])
        if frame.behind:
            over(whole, head, *frame.head)
        out.append(whole)
    return out


# ---- the sea of the boards ------------------------------------------------------------------------------------------
# Everything where the game puts it (scenes/crossing/crossing_cutter_look.gd, scripts/crossing/crossing_cutter.gd and
# resources/cutter_tuning.tres), so that what the boards show is what a player would see.

DECK = (320, 180)
SEA_ENDS = (4, 356)
## With two, the one to the east lies this much higher in the sweep, so that they are not one ship and its mirror.
EAST_UP = 12
## In the chase whoever carries a photo comes down to beside the raft, the west one and the east one this much lower
## than today's cutter, in the first third of the way: so the photo clears the crossing's strip and its rows of words.
CHASE_DOWN = (22, 32)
NEAR_LANE, FAR_LANE, HALF_LANES, PERIOD_S = 7.0, -0.5, 1.5, 5.0
## How a piece comes down the sea (Crossing.beat_speed_px, BlowPath.held_px): over the last 4 s it is held back, so that
## it is drawn touching the front of the raft in the moment it hits.
DOWN_PX_S, APPROACH_S, HELD_PX = 35.2, 4.0, 36
LOGS_S = (4.0, 7.0)
GLINT = {"log": 28, "raft": 96, "beam": 32}
## How far apart the circles that open the dark under a beam are: today's for one, and for two a little more, so that
## the two of them, their logs, a lamp and four torches fit in the 32 lights there are.
GLINT_STEPS = (20, 24)


def lane_x(seconds, side):
    """The middle of a cutter's beam at a moment of the sweep; side -1 is the west."""
    share = seconds % PERIOD_S / PERIOD_S
    swing = share * 2 if share < 0.5 else 2 - share * 2
    return round(DECK[0] + side * (NEAR_LANE + (FAR_LANE - NEAR_LANE) * swing) * 16)


def hull_at(side, closing=0.0):
    """The top left of a cutter's cell: in its place in the sweep, or `closing` in on the raft in the chase."""
    far, near = (64, 96) if side < 0 else (416, 384)
    top = DECK[1] - 55 - WATER_ROW - (EAST_UP if side > 0 else 0)
    close = DECK[1] - 16 - 8 - WATER_ROW + CHASE_DOWN[side > 0]
    return round(far + (near - far) * closing), round(top + (close - top) * min(1.0, closing * 3))


def beam(view, lens, x, top):
    """Its light, under the hull: from the lens to the lane where the hull ends, and from there down the sea. Its core
    is a second light half as wide, and no line: a yellow line from a ship's bow to a raft is a shot."""
    def ends(half):
        def row(y):
            if y < lens[1] or y >= SEA_ENDS[1]:
                return 0, 0
            share = min(1.0, (y - lens[1]) / (top - lens[1]))
            return round(lens[0] + (x - half - lens[0]) * share), round(lens[0] + (x + half - lens[0]) * share)
        return row
    felo.lit(view, 0.26, ends(HALF_LANES * 16), "C")
    felo.lit(view, 0.14, ends(HALF_LANES * 8), "w")


def lay_ship(view, sheet, frame, side, at, who="", show="holds"):
    """A cutter with its feet in the water, and whoever is on its bow."""
    ship = kit.cut(sheet, frame * CUTTER[0], 0, *CUTTER)
    if who:
        over(ship, crew(who, show), ON_DECK[0] - CREW_FEET[0], ON_DECK[1] - CREW_FEET[1])
    rect(ship, 0, WATER_ROW, CUTTER[0], CUTTER[1] - WATER_ROW, ".")
    for x in range(CUTTER[0]):
        if ship.alpha(x, WATER_ROW - 1):
            dot(ship, x, WATER_ROW, "z")
    over(view, mirrored(ship) if side > 0 else ship, *at)


def lay_paper(view, side, at, who, show):
    """The photo on a cutter's bow in its own colours, over a picture that the night has already tinted."""
    x, y, width, height = paper(show)
    left, top = ON_DECK[0] - CREW_FEET[0] + x, at[1] + ON_DECK[1] - CREW_FEET[1] + y
    lit = kit.cut(crew(who, show), x, y, width, height)
    over(view, mirrored(lit) if side > 0 else lit, at[0] + (CUTTER[0] - left - width if side > 0 else left), top)


def player(index):
    return felo.crew()[index]


CLOTHES = ("blue", "red", "yellow", "green")
SKINS = (1, 1, 0, 2)


def rowing(index, frame, west=False):
    rows = gesture("row", "side", player(index), SKINS[index], kit.PLAYERS[CLOTHES[index]], gestures.DEFAULT_RECIPE)
    return mirrored(rows[frame]) if west else rows[frame]


def lay_raft(view, tied=(), loose=(), sail=False):
    """The raft, with its sail up or with none; `tied` and `loose` are (player, x, y) from the deck's middle, a loose
    one with the frame of the oar too."""
    cx, cy = DECK
    if sail:
        over(view, felo._strip("structures/raft_sail", 4, 64), cx - 32, cy + 12 - 72)
    felo._middle(view, felo._strip("structures/raft", 0, 96), cx, cy)
    if sail:
        over(view, felo._strip("structures/raft_sail", 0, 64), cx - 32, cy + 12 - 72)
    people = [(y, x, kit.pose(player(who), "crouch")) for who, x, y in tied]
    people += [(y, x, rowing(who, frame, x < 0)) for who, x, y, frame in loose]
    for y, x, picture in sorted(people, key=lambda one: one[:2]):
        over(view, picture, cx + x - 16, cy + y - 27)


## The closed eye of scripts/ui/body_marks.gd, inside its dark plate.
SHUT_EYE = ("nnnnnnn", "n1nnn1n", "nn111nn", "nn1n1nn", "nnnnnnn")


def lay_eyes(view, tied, loose):
    """While a light lies on the raft: the open eye over whoever is loose and the closed one over whoever is tied, 3 px
    over the head, as BodyMarks places both. Over the dark, as all of the HUD is."""
    cx, cy = DECK
    seen = png.read_png(kit.ART / "ui" / "eye_open_plate.png")
    for people, wide, tall in ((tied, 7, 5), (loose, 11, 7)):
        for who, x, y, *frame in people:
            picture = rowing(who, frame[0], x < 0) if frame else kit.pose(player(who), "crouch")
            head = next(row for row in range(32) if any(picture.alpha(column, row) for column in range(32)))
            at = cx + x - wide // 2, cy + y - 27 + head - 3 - tall
            if frame:
                over(view, seen, *at)
            else:
                stamp(view, SHUT_EYE, *at)


def lay_log(view, seconds, arrives, east, frame=0, lane=0):
    """A pushed log at a moment of the sweep, `lane` tiles off the raft; gives back what it clears in the dark."""
    left = arrives - seconds
    held = 0 if lane else HELD_PX * max(0.0, 1 - left / APPROACH_S)
    x, foot = DECK[0] + lane * 16, round(DECK[1] - left * DOWN_PX_S + 8 - held)
    over(view, pushed(frame, east), x - WAVE_W // 2, foot - LOG_AT[1] - LOG_H)
    return x, foot - 6, GLINT["log"]


def strip(view, share):
    """The crossing's strip as crossing_hud.gd draws it today: the cay left behind, the raft `share` of the way, the one
    ahead, and the Stream's gauge."""
    x, y, wide, tall = 220, 68, 200, 23
    balsa.plate(view, x, y, wide, tall)
    for left, top, width, height, key in ((x, y, wide, 1, "B"), (x, y, 1, tall, "B"), (x, y + tall - 1, wide, 1, "b"),
                                          (x + wide - 1, y, 1, tall, "b")):
        rect(view, left, top, width, height, key)
    marks, foot, here = png.read_png(kit.ART / "ui" / "crossing_marks.png"), y + 2, x + 21 + round(158 * share)
    for cell, left in ((0, x + 2), (3, here - 9), (1, x + wide - 20)):
        over(view, kit.cut(marks, cell * 18, 0, 18, 12), left, foot)
    for column in range(x + 2, x + wide - 2):
        crest = (column - x - 2) % 7 < 4
        view.set(column, y + 12, RGBA["M"] if crest and column < here else RGBA["7"] if crest else RGBA["8"])
        for row in range(1, 4):
            view.set(column, y + 12 + row, RGBA["7"] if column < here else RGBA["8"])
    rect(view, x + 19, y + 17, 162, 4, "n")
    rect(view, x + 20, y + 18, 160, 2, "8")
    rect(view, x + 20, y + 18, 10, 2, "o")


## Where the rows of what is said at sea begin, under that strip.
SAID = 93


def words(view, text, top, wide=392, called=False):
    """A row or two of the HUD's words in the middle of the screen; `called` has the red edge of a danger."""
    rows = balsa.rows_of(text, wide)
    across = max(map(balsa.width, rows)) + 8
    balsa.plate(view, 320 - across // 2, top, across, balsa.ROW * len(rows))
    if called:
        left, tall = 320 - across // 2, balsa.ROW * len(rows)
        for x, y, width, height in ((left + 1, top, across - 2, 1), (left + 1, top + tall - 1, across - 2, 1),
                                    (left, top + 1, 1, tall - 2), (left + across - 1, top + 1, 1, tall - 2)):
            rect(view, x, y, width, height, "R")
    for index, row in enumerate(rows):
        balsa.written(view, row, 320 - balsa.width(row) // 2, top + index * balsa.ROW)


## Where the five islands lie on the clock's row of miles, and the ends of that row.
MILE_NODES, MILE_ENDS = (317, 334, 353, 375, 398), (309, 428)


def sea_hud(view, night, day, mile):
    """The captured crossing's panels, with the day and the mile of a later one."""
    if night:
        shot = rompientes.capture("noche_encima")
        rect(shot, 218, 80, 208, 13, ".")
    else:
        shot = canvas(640, 360)
        for x, y, width, height in ((4, 4, 133, 56), (189, 4, 15, 11), (206, 4, 228, 26), (260, 32, 120, 10),
                                    (4, 62, 132, 22), (220, 68, 200, 12), (276, 318, 88, 10), (151, 329, 338, 29),
                                    (491, 327, 46, 10), (491, 339, 63, 10)):
            over(shot, kit.cut(png.read_png(kit.CAPTURES / "sea_with_hud.png"), x, y, width, height), x, y)
    for text, y, width in ((f"Día {day}", 7, 26), (f"Milla {mile} de 90", 17, 90)):
        for yy in range(y, y + 10):
            for xx in range(209, 209 + width):
                shot.set(xx, yy, shot.get(300, 12))
        balsa.written(shot, text, 209, y)
    left, right = MILE_ENDS
    here = left + (right - left - 6) * mile // 90
    if mile > 6:
        rect(shot, left - 1, 20, 12, 6, "n")
    for x in MILE_NODES + (left + 1,):
        if x < here:
            rect(shot, x - 1, 21, 3, 3, "1")
    rect(shot, left, 22, here - left, 1, "1")
    rect(shot, here - 2, 19, 5, 7, "n")
    rect(shot, here - 1, 20, 2, 5, "y")
    # Today's strip in the place of the captured one, and nothing of the rows that were said then.
    rect(shot, 216, 64, 210, 30, ".")
    rompientes.veiled(view, shot)
    strip(view, 0.3)


def sheets():
    """Every sheet by its name, with the colours its outline may be and those its edge may show besides."""
    return {
        "medidas_foto_cutter_2": (kit.side_by_side([sister(*show) for show in SHOWS]), ("k", "n"),
                                  ("w", "C", "z", "x", "s", "a", "c")),
        "medidas_foto_cubierta": (kit.stacked([kit.side_by_side([crew(who, show) for show in CREW_SHOWS])
                                               for who in WHO], 0, "."), ("k",), ()),
        "medidas_foto_tronco": (log(), ("k",), ()),
        "medidas_foto_tronco_roto": (kit.side_by_side([half(0), half(1)]), ("k",), ()),
        "medidas_foto_espuma": (kit.side_by_side([wave(frame) for frame in range(WAVE_FRAMES)]), (), ()),
        "medidas_foto_flash": (kit.side_by_side([flash(frame) for frame in range(FLASH_FRAMES)]), ("n",), ()),
        "medidas_foto_marco": (kit.side_by_side([corner(True), corner()]), ("n",), ()),
        "medidas_foto_copia": (print_border(), ("n",), ()),
    }


def lay_cutter(view, sheet, frame, side, at, x, lights, who="", show="holds", step=GLINT_STEPS[0]):
    """A cutter with its beam at x, and what the two of them clear in the dark."""
    left, top = at
    lens = (left + (boats.CUTTER_LAMP[0] if side < 0 else CUTTER[0] - 1 - boats.CUTTER_LAMP[0]),
            top + boats.CUTTER_LAMP[1])
    beam(view, lens, x, top + CUTTER[1])
    lights.append((left + CUTTER[0] // 2, top + CUTTER[1] // 2, math.hypot(*CUTTER) / 2))
    lights += [(x, y, GLINT["beam"]) for y in range(top + CUTTER[1], SEA_ENDS[1] + 1, step)]
    lay_ship(view, sheet, frame, side, at, who, show)


def of_the_game(name):
    return png.read_png(kit.ART / "creatures" / f"{name}.png")


def two_cutters(seconds, tied, loose, text, chase=0.0, hour="night"):
    """The whole screen with both of them: a moment of the sweep, or of the chase (0 to 1 of the way in), when both
    lights hold the raft and nothing is pushed any more."""
    view, lights = rompientes.capture("mar").copy(), [(*DECK, GLINT["raft"])]
    for index, arrives in enumerate(() if chase else LOGS_S):
        if seconds < arrives:
            lights.append(lay_log(view, seconds, arrives, index == 1, (index + 1) % 3))
    second = sheets()["medidas_foto_cutter_2"][0]
    pair = ((-1, of_the_game("cutter_us"), "americano", "holds"), (1, second, "americana", "sideways"))
    for side, sheet, who, show in pair:
        # In the chase their sirens take turns: one is lit while the other is dark.
        frame = (3 if side < 0 else 2) if chase else 1
        lay_cutter(view, sheet, frame, side, hull_at(side, chase), DECK[0] if chase else lane_x(seconds, side), lights,
                   who, show, GLINT_STEPS[1])
    lay_raft(view, tied, loose)
    if hour == "night":
        view = kit.at_hour(view, "night")
        felo.dark(view, lights)
        for side, _sheet, who, show in pair:
            lay_paper(view, side, hull_at(side, chase), who, show)
    sea_hud(view, hour == "night", 4, 47)
    if chase or abs(lane_x(seconds, -1) - DECK[0]) < 24 + 32:
        lay_eyes(view, tied, loose)
    words(view, text, SAID, 312, text == LINES["seen"])
    return view


def one_cutter(seconds, lane, text):
    """The first crossing, alone and by day, with the raft paddled `lane` tiles to the dark side: the Cuban cutter to
    the west, the card's photo on its bow and its log going by in the lane that was left."""
    view, shift = rompientes.capture("mar").copy(), -lane * 16
    lay_log(view, seconds, LOGS_S[0], False, 1, -lane)
    lay_cutter(view, of_the_game("cutter"), 1, -1, hull_at(-1), lane_x(seconds, -1) + shift, [], "guardia", "holds")
    lay_raft(view, (), [(0, 30, 3, 1)], True)
    sea_hud(view, False, 1, 3)
    words(view, text, SAID, 312)
    return view


# ---- the two islands of the boards ----------------------------------------------------------------------------------

## The plane: where the middle of its cell flies over the ground, and its lens from there, looking right: it hangs under
## the nose, so that the star leaves the nose, the cabin and the propellers whole.
PLANE, PLANE_UP, PLANE_LENS = (96, 64), 64, (30, 14)
## How far it flies in 0.6 s.
PLANE_ON = 86
## The drone: its cell's foot over the ground, how far under that foot the star hangs (on its body it would hide it
## whole), and how low it dips to look.
DRONE, DRONE_UP, DRONE_LENS, DRONE_DIP = (32, 20), 36, 4, 12
## What the frame goes round: somebody standing, from the point they stand on; and a fire.
PERSON_BOX, FIRE_BOX = (-14, -28, 28, 32), (-11, -20, 22, 26)


def shaded(image, x, y, half):
    amarillo.shade(image, x, y, *half, 1 - 78 / 255)


def lay_plane(image, x, y):
    """The plane over the ground at x, y; gives back where its lens is."""
    cell = kit.cut(png.read_png(kit.ART / "structures" / "avioneta.png"), 0, 0, *PLANE)
    over(image, cell, x - PLANE[0] // 2, y - PLANE_UP - PLANE[1] // 2)
    return x + PLANE_LENS[0], y - PLANE_UP + PLANE_LENS[1]


def lay_drone(image, x, y, dip=0):
    """The drone over the ground at x, y, `dip` px lower than it flies; gives back where its lens is."""
    cell = kit.cut(png.read_png(kit.ART / "structures" / "dron.png"), 0, 0, *DRONE)
    over(image, cell, x - DRONE[0] // 2, y - DRONE_UP + dip - DRONE[1])
    return x, y - DRONE_UP + dip + DRONE_LENS


def lay_flash(image, at, frame):
    over(image, flash(frame), at[0] - STAR // 2, at[1] - STAR // 2)


def round_it(image, box, x, y, late=False):
    """The frame round `box` from the point x, y: the four corners, or `late`, in its last 0.4 s, the print."""
    (printed if late else framed)(image, x + box[0], y + box[1], box[2], box[3])


def island_words(view, text):
    words(view, text, 306 if len(balsa.rows_of(text, 392)) == 1 else 296)


## Where whoever is in the photo stands on the reef.
ON_REEF = (328, 936)


def plane_screen(late=False):
    """Island 3 by day, the plane within its 11 tiles: the moment of the photo; or `late`, 0.6 s after it, when the
    frame has become a print and the plane has flown on."""
    island = balsa.cleared(png.read_png(kit.CAPTURES / f"{balsa.ISLAND}.png"))
    x, y = ON_REEF
    ground = (x - 92 + (PLANE_ON if late else 0), y - 24)
    shaded(island, *ground, (34, 6))
    amarillo.stand(island, kit.pose(player(0)), x, y)
    lens = lay_plane(island, *ground)
    round_it(island, PERSON_BOX, x, y, late)
    if not late:
        lay_flash(island, lens, 1)
    view = balsa.finish(island, "day")
    island_words(view, LINES["plane"])
    return view


## The night of the drone: the fire's light, how far somebody sees, and how far one sees round whoever is photographed
## while the blink is whole.
FIRE_PX, SIGHT_PX, BLINK_PX = 56, 38, 72
ON_CAY = (184, 672)


def posing(index, facing="down", frame=0):
    return gesture("posa", facing, player(index), SKINS[index], kit.PLAYERS[CLOTHES[index]])[frame]


def by_drone(ground, people, fire, drone, corner, size, blink=None, dip=DRONE_DIP, who=PERSON_BOX, at=None,
             late=False):
    """A cut of an island by night with the drone over it. `people` are (picture, x, y); `blink` is a frame of the
    flash or none; the frame goes round `who` from the point `at`, and is a print when it is `late`. The light, the
    flash and the frame are over the dark, as the drone's own light is."""
    world = ground.copy()
    shaded(world, drone[0], drone[1], (6, 3.5))
    if fire:
        amarillo.shade(world, fire[0], fire[1] + 1, 7, 3)
        flame = kit.cut(png.read_png(kit.ART / "structures" / "fire.png"), 16, 0, 16, 16)
        over(world, flame, fire[0] - 8, fire[1] - 14)
    for picture, x, y in sorted(people, key=lambda one: one[2]):
        amarillo.stand(world, picture, x, y)
    lens = lay_drone(world, *drone, dip)
    view = kit.cut(world, *corner, *size)
    circles = [(people[0][1], people[0][2] - 6, SIGHT_PX)] if people else []
    pools = [(fire[0], fire[1] - 6, FIRE_PX)] if fire else []
    if blink == 1 and at:
        circles.append((at[0], at[1] - 10, BLINK_PX))
    view = amarillo.by_night(view, circles + pools, pools, corner)
    dot(view, lens[0] - corner[0], lens[1] - DRONE_LENS - 14 - corner[1], "R")
    if at:
        round_it(view, who, at[0] - corner[0], at[1] - corner[1], late)
    if blink is not None:
        lay_flash(view, (lens[0] - corner[0], lens[1] - corner[1]), blink)
    return view


def drone_screen(blink, text, late=False):
    x, y = ON_CAY
    view = by_drone(amarillo.bare_island(), [(posing(0), x, y)], (x + 26, y + 2), (x + 44, y - 26), amarillo.VIEW[:2],
                    amarillo.VIEW[2:], blink, at=(x, y), late=late)
    shot = png.read_png(kit.CAPTURES / "night" / f"{amarillo.ISLAND}_frame.png")
    for left, top, width, height in amarillo.HUD:
        over(view, kit.cut(shot, left, top, width, height), left, top)
    island_words(view, text)
    return view


def moments():
    """The photo at 4x. Above, the blink in its order: it opens, it is whole, its points, and the frame as it ends, a
    print. Below, the still one for reduced flashes; a fire with nobody by it; and four who pose, in one print."""
    island, (x, y), size = amarillo.bare_island(), (258, 772), (96, 104)
    # a gull of the capture that would stand in the picture
    over(island, kit.cut(island, 240, 748, 20, 22), 204, 748)
    corner_at, fire, drone = (x - 40, y - 80), (x + 24, y + 2), (x + 26, y - 12)
    above = [by_drone(island, [(posing(0, frame=index // 2), x, y)], fire, drone, corner_at, size, blink, at=(x, y),
                      late=blink is None)
             for index, blink in enumerate((0, 1, 2, None))]
    still = by_drone(island, [(posing(0), x, y)], fire, drone, corner_at, size, 3, at=(x, y))
    alone = by_drone(island, [], fire, drone, corner_at, size, 1, who=FIRE_BOX, at=fire)
    group = [(posing(index, frame=index % 2), x - 30 + index * 22, y - 8 + index % 2 * 6) for index in (1, 0, 2, 3)]
    wide = (size[0] * 2 + 2, size[1])
    all_four = by_drone(island, group, (x + 8, y + 22), (x + 2, y - 28), (x - 92, y - 78), wide,
                        who=(-44, -30, 94, 38), at=(x, y - 6), late=True)
    return kit.scaled(kit.stacked([kit.side_by_side(above, 2), kit.side_by_side([still, alone, all_four], 2)], 2), 4)


def things():
    """Every drawing beside a person, at 4x."""
    wide = 398
    ships, sea, deck = kit.ground("sea", wide, 98), kit.ground("sea", wide, 40), kit.ground("steel", wide, 38)
    second = sheets()["medidas_foto_cutter_2"][0]
    lay_ship(ships, of_the_game("cutter_us"), 1, -1, (20, 3), "americano", "holds")
    lay_ship(ships, second, 1, 1, (218, 3), "americana", "sideways")
    others = kit.ground("sea", wide, 98)
    lay_ship(others, second, 0, -1, (20, 3), "americano", "waves")
    lay_ship(others, second, 3, 1, (218, 3))
    over(sea, kit.pose(player(0), "swim"), 4, 4)
    over(sea, png.read_png(kit.ART / "sea" / "debris.png"), 46, 12)
    for index in range(WAVE_FRAMES):
        over(sea, pushed(index) if index < WAVE_FRAMES - 1 else struck(), 80 + index * 52, 4)
    over(sea, pushed(0, True), 80 + WAVE_FRAMES * 52, 4)
    over(sea, kit.pose(player(1), "swim"), 80 + WAVE_FRAMES * 52 + 56, 4)
    for index in range(10):
        over(deck, crew(WHO[index // 5], CREW_SHOWS[index % 5]), 2 + index * 39, 3)
    sand = kit.ground("beach", wide, 50)
    for index, show in enumerate(CREW_SHOWS):
        over(sand, crew("americano", show), 2 + index * 38, 10)
    for frame in range(FLASH_FRAMES):
        over(sand, flash(frame), 198 + frame * 50, 1)
    poses = kit.ground("beach", wide, 51)
    amarillo.stand(poses, kit.pose(player(0)), 18, 37)
    for index, (facing, frame) in enumerate((facing, frame) for facing in ("down", "side", "up") for frame in (0, 1)):
        amarillo.stand(poses, posing(index % 4, facing, frame), 54 + index * 34, 37)
    amarillo.stand(poses, posing(0), 268, 37)
    round_it(poses, PERSON_BOX, 268, 37)
    over(poses, kit.cut(png.read_png(kit.ART / "structures" / "fire.png"), 0, 0, 16, 16), 304, 23)
    round_it(poses, FIRE_BOX, 312, 37, True)
    over(poses, kit.cut(png.read_png(kit.ART / "structures" / "dron.png"), 0, 0, *DRONE), 346, 14)
    return kit.scaled(kit.stacked([ships, others, sea, deck, sand, poses], 2), 4)


def check(painted):
    """What a builder's test would find: colours, outlines, and the places the code reads off a cutter's sheet."""
    found = []
    for name, (sheet, outlined, edge) in painted.items():
        found += kit.problems(sheet, outlined, name, edge)
    second, today = painted["medidas_foto_cutter_2"][0], of_the_game("cutter_us")
    if (second.width, second.height) != (today.width, today.height):
        found.append("the second cutter's sheet is not the size of today's")
    lens_x, lens_y = boats.CUTTER_LAMP
    for frame in range(4):
        for y in range(lens_y - 2, lens_y + 3):
            if key_at(second, frame * CUTTER[0] + lens_x, y) not in ("D" if frame == 0 else "yw"):
                found.append(f"the second cutter's lens is not at {lens_x},{y} in frame {frame}")
    bow = ON_DECK[0] - CREW_FEET[0], ON_DECK[1] - CREW_FEET[1]
    for show in ("holds", "sideways"):
        x, y, width, height = paper(show)
        if y + height + 1 > RAIL_ROW - 2:
            found.append(f"the photo is not 2 px over the rail in {show}")
        for name, sheet in (("cutter", of_the_game("cutter")), ("cutter_us", today), ("the second", second)):
            if any(key_at(sheet, bow[0] + column, bow[1] + RAIL_ROW) != "k" for column in range(x, x + width)):
                found.append(f"the line over the rail of {name} is not on row {RAIL_ROW} of the crew's cell")
        corners = [(bow[0] + x + dx * width, bow[1] + y + dy * height) for dx in (0, 1) for dy in (0, 1)]
        if max(math.hypot(px - CUTTER[0] / 2, py - CUTTER[1] / 2) for px, py in corners) > math.hypot(*CUTTER) / 2 - 24:
            found.append(f"the night lies on the photo in {show}")
    for index, who in enumerate(WHO):
        for show in range(len(CREW_SHOWS)):
            cell = kit.cut(painted["medidas_foto_cubierta"][0], show * CREW[0], index * CREW[1], *CREW)
            if not cell.alpha(CREW_FEET[0], CREW_FEET[1]) and not cell.alpha(CREW_FEET[0] - 1, CREW_FEET[1]):
                found.append(f"{who} does not stand on row {CREW_FEET[1]} in {CREW_SHOWS[show]}")
    return found


## The lines of lines.md that the boards show.
LINES = {
    "loose": "Expediente 4817, quietud, por favor. La última foto salió movida.",
    "tied": "Expediente 4817: falta su foto de frente. Mire hacia la luz, por favor.",
    "seen": "¡Nos vieron, y por los dos laos! Péinate, que de esta foto no se escapa nadie.",
    "cuban": "Se solicita a la persona de la foto. Si es usted, pare. Si no es, también.",
    "plane": "¡Te retrató! Y sin peinarte. Ahora pareces culpable de algo. Eso es un guardacostas.",
    "posed": "Posaste, y saliste bien. Eso es lo malo: ahora sí te van a conocer. Eso es un guardacostas.",
}


def main():
    painted = sheets()
    found = check(painted)
    for name, (sheet, _outlined, _edge) in painted.items():
        kit.write(sheet, name)
    three = [(0, -28, -2), (3, -12, 6), (2, 12, -2)]
    boards = {
        "cosas": things(),
        "momentos": moments(),
        "dos": kit.scaled(two_cutters(3.25, [(0, -26, 3)], [(1, 30, 3, 1)], LINES["loose"]), 2),
        "cuatro": kit.scaled(kit.stacked([two_cutters(2.95, three, [(1, 30, 5, 2)], LINES["tied"]),
                                          two_cutters(2.9, three, [(1, 30, 5, 0)], LINES["seen"], 0.8)], 2), 2),
        "una": kit.scaled(one_cutter(3.0, 4, LINES["cuban"]), 2),
        "avioneta": kit.scaled(kit.stacked([plane_screen(), plane_screen(True)], 2), 2),
        "dron": kit.scaled(kit.stacked([drone_screen(1, LINES["posed"]), drone_screen(3, LINES["posed"], True)], 2), 2),
    }
    for name, board in boards.items():
        kit.write(board, f"medidas_foto_{name}", kit.BOARDS)
    if found:
        raise SystemExit("\n".join(found))
    print(f"medidas_foto: {len(painted)} sheets, {len(boards)} boards, no problem")


if __name__ == "__main__":
    main()
