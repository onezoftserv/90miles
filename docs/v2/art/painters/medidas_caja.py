"""Paints the aunt's box: how it stands, what moves in it, its rope, and how it goes off on the sea.

`el-encargo` (docs/v2/art/el-encargo.md says what each picture is for and where it stands). Run as
`python3 -I docs/v2/art/painters/medidas_caja.py`; it writes

- docs/v2/art/sheets/encargo.png: twenty cells of 40x40 in a row: CELLS below, and the same ten once the box has been
  ahead of the party by itself;
- docs/v2/art/sheets/encargo_soga.png: the raft's rope over it, two cells: with the feather out and with it in;
- docs/v2/art/sheets/encargo_flota.png: the box in the sea, four cells, and the same four for the one that has been
  ahead;
- docs/v2/art/boards/medidas_caja_*.png: what it looks like where it will stand.

It stands as Felo's things do (felo.py): its point is the bottom middle of the cell and its line closes on row 38.
Letters are paint.KEYS.
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import amarillo  # noqa: E402
import balsa  # noqa: E402
import felo  # noqa: E402
import kit  # noqa: E402
import letters  # noqa: E402
import merengue  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402
import venta  # noqa: E402
from paint import RGBA, canvas, dot, mirrored, over, stamp  # noqa: E402

CELL = felo.CELL
CELLS = ("quieta", "pluma_media", "pluma_punta", "callada", "ojo_entorna", "ojo_oeste", "ojo_este", "ojo_fijo",
         "agachada", "brinco")


def cell():
    return canvas(CELL, CELL)


# ---- the box -----------------------------------------------------------------------------------------

# Seen from the front and a little from above. It is overfull: the two flaps meet nowhere, their edges stand up in the
# middle and it is dark under them. That is what makes a carton of it and not a chest.
CARTON = (
    "....TTTT..TTTTT.........",
    "..TT5555pp55555TTTTT....",
    "TT555555pp5555555555TTT.",
    "55555555pp5555555555555t",
    "55555555nn5555555555555t",
    "555555TTnnTT55555555555t",
    "5555TTnnnnnnTTTT5555555t",
    "TTTTnnnnnnnnnnnnTTTTTTTt",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    ".666666666666666666666B.",
    ".B6666666666666666666BB.",
    "t6666666666666666666666B",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "t666666666666666666666BB",
    "66666666666666666666BBBB",
    "BBBBBBBBBBBBBBBBBBBBBBBb",
)
CARTON_AT = (8, 13)
## The row where the front begins.
LID = 21
# Two strings over the flaps and one round it, and a turn of blue nylon because the first three were not enough. They
# are cream: the feather and the eye are the only white things on it.
STRINGS, ROUND = (15, 18), 28
KNOT = ("..bbbb..", ".bWWBWb.", "WWWBWWWW", "bbBWWWbb", ".bWbbWb.", "bWb..bWb", ".b....b.")
KNOT_AT = (13, 26)
## The sign every carton has for "this side up", printed by whoever had the box before. The aunt has it upside down.
UPSIDE_DOWN = ("...bbb...", "...bbb...", ".bbbbbbb.", "..bbbbb..", "...bbb...", "....b....")
UPSIDE_DOWN_AT = (21, 31)
HOLE = (".nnnn.", "nnnnnn", "nnnnnn", "nnnnnn", ".nnnnT")
HOLE_AT = (23, 23)
SMALL_HOLES = ((9, 25), (12, 23), (20, 24))
## Two lines of a hand nobody can read and a third underlined, all with one ballpoint: where each goes.
WRITING = ((21, 15, "ii.iii.i"), (20, 17, "iii.ii.ii"), (21, 19, "UUUUUUUUU"))


def carton():
    image = cell()
    stamp(image, CARTON, *CARTON_AT)
    for x in STRINGS:
        for y in range(13, 38):
            if image.alpha(x, y):
                dot(image, x, y, "W")
                if y >= LID:
                    dot(image, x + 1, y, "B")
    for x in range(CELL):
        if image.alpha(x, ROUND):
            dot(image, x, ROUND, "W")
            dot(image, x, ROUND + 1, "N")
    stamp(image, KNOT, *KNOT_AT)
    for x, y, words in WRITING:
        stamp(image, (words,), x, y)
    stamp(image, UPSIDE_DOWN, *UPSIDE_DOWN_AT)
    # the corner that gave way, under tape
    stamp(image, ("C...", "CC..", "CCC.", "sCCC", "ssCC"), 8, 33)
    return image


# What the sea leaves on it: a dark foot with some salt at its edge, the ink of the lid half gone, and sargasso, which
# nobody takes off: it comes from under the string on the lid, one strand hangs crooked over the corner to the foot and
# a short one down the front, and a bit is caught under the nylon. Its floats are dull: yellow, and in one even arc, it
# was a wreath. It hangs and has no end on the lid: with leaves that stood up it was a sea monster looking over it, and
# with more than one leaf on the short strand a green claw.
SOAKED = {"6": "B", "t": "6", "B": "b", "W": "E", "C": "s", "s": "a"}
SOAKED_FROM = (34, 33, 33, 32, 32, 32, 33, 33, 34, 34, 34, 33, 33, 34, 34, 34, 34, 34, 34, 34, 33, 33, 32, 32)
SALT = ".WW..W...WW.........W.WW"
## The ink of each line once it has been wet: the first two one tone paler, the third in pieces.
WASHED = ("aa.aa..a", "a.a.aa.aa", "ss..sss.s")
SARGASSO = (
    "......OO.OOO.O.",
    "....OOvOOvvO.Ov",
    "...Ov...v......",
    "...O....O......",
    "..OO....Ov.....",
    "..Ov.....O.....",
    "..Oh.....h.....",
    ".Ot............",
    ".O.O...........",
    "..O.O..........",
    "..Ov...........",
    "...O...........",
    "...OvO.........",
    "....O.O........",
    "....Oh.........",
    "...Ot..........",
    "...Ov..........",
    "..O.O..........",
    ".O..Ov.........",
    "....O..........",
    "...O.v.........",
)
SARGASSO_AT = (3, 16)
CAUGHT = (".O..", ".vO.", "OOv.", ".ht.", "..O.")
CAUGHT_AT = (29, 30)


def travelled(image):
    left, top = CARTON_AT
    for (x, y, _dry), words in zip(WRITING, WASHED):
        for column, key in enumerate(words):
            dot(image, x + column, y, "5" if key == "." else key)
    for x in range(left, left + len(CARTON[0])):
        line = SOAKED_FROM[x - left]
        for y in range(line, top + len(CARTON)):
            if image.alpha(x, y):
                key = paint.key_at(image, x, y)
                salt = SALT[x - left] if y == line else "."
                dot(image, x, y, SOAKED.get(key, key) if salt == "." else salt)
    return image


def sargasso():
    image = cell()
    stamp(image, SARGASSO, *SARGASSO_AT)
    stamp(image, CAUGHT, *CAUGHT_AT)
    paint.outline(image, "q")
    for y in range(LID):  # it goes under the string
        image.set(STRINGS[0], y, RGBA["."])
    return image


# ---- what moves in it --------------------------------------------------------------------------------

# It comes out by its soft side: wide in the hole, notches in one edge, and a shorter tip behind it in the shade. With a
# quill down its middle to a point, and a clean edge, it was a pen in its inkwell; with deep notches at its end, a hand.
PLUMA = (
    ".........www.",
    ".......wwwwwC",
    "......wwwwwwC",
    "..CC.wwwwCwC.",
    "..CCwwwwCww..",
    "..sCwwwCwwwC.",
    "...CwwCwwC...",
    "..CwwwwwwwC..",
    "..wwwwwwC....",
    "..CwwwwC.....",
    "...CwwC......",
    "....CC.......",
)
PLUMA_AT = (23, 14)
## Each eye in the hole's own pixels: half shut, to the west, to the east, and at whoever is looking.
EYES = {
    "ojo_entorna": ("....", "wkkw"),
    "ojo_oeste": ("kkww", "kkww", ".ww."),
    "ojo_este": ("wwkk", "wwkk", ".ww."),
    "ojo_fijo": ("wkkw", "wkkw", ".ww."),
}


## How far into the hole the feather is in each cell that shows it.
PULLED = {"quieta": 0, "pluma_media": 4, "pluma_punta": 6}


def pluma(pulled=0, x=0, y=0):
    """The feather, `pulled` so many pixels into the hole along its own length, and moved by x and y."""
    image = cell()
    stamp(image, PLUMA, PLUMA_AT[0] - pulled + x, PLUMA_AT[1] + pulled + y)
    paint.outline(image, "n")
    for yy in range(CELL):
        for xx in range(CELL):
            if pulled and xx - yy < (2 if pulled < 5 else 4):
                image.set(xx, yy, (0, 0, 0, 0))
    # where it goes in it has no line, but it has one where it lies on the cardboard
    for yy in range(HOLE_AT[1] if pulled else 0):
        for xx in range(1, CELL - 1):
            near = ((xx + 1, yy), (xx, yy - 1))
            if not image.alpha(xx, yy) and any(image.alpha(*at) and paint.key_at(image, *at) != "n" for at in near):
                dot(image, xx, yy, "n")
    return image


def _squat(image):
    """The box as it gathers itself: the lid comes down a pixel."""
    out = cell()
    for y in range(CELL):
        for x in range(CELL):
            if image.alpha(x, y) and y != LID + 1:
                out.set(x, y + (y <= LID), image.get(x, y))
    return out


def caja(name="quieta", alone=False):
    """One cell; `alone` is the box that has been ahead by itself."""
    image = carton()
    stamp(image, HOLE, *HOLE_AT)
    for at in SMALL_HOLES:
        stamp(image, ("nn", "nn"), *at)
    if name in EYES:
        stamp(image, EYES[name], HOLE_AT[0] + 1, HOLE_AT[1] + 1)
    if alone:
        travelled(image)
    paint.outline(image, "n")
    if name == "agachada":
        image = _squat(image)
    if alone:
        over(image, sargasso(), 0, int(name == "agachada"))
    if name == "agachada":
        return over(image, pluma(y=2, x=1))
    if name == "brinco":
        return over(over(cell(), image, 0, -1), pluma(y=-2))
    if name in PULLED:
        over(image, pluma(PULLED[name]))
    return image


# ---- the raft's rope ---------------------------------------------------------------------------------

## The rope goes from the raft's pole up over the lid and down to the pole again, taut, standing off the box on both
## sides: whoever looks back with four people before them sees by the shape alone that it is tied. The way of its
## upper left pixel; it is two wide, and turns every fourth.
ROPE = ((1, 35), (9, 12), (12, 10), (21, 10), (30, 12), (37, 35))
TURN = 4
## Its two cells: the feather, when it is out, lies over the rope; and any other time.
ROPED = ("quieta", "callada")


def soga(name="quieta"):
    """The raft's rope over a cell of the box."""
    core, way = cell(), []
    for (x0, y0), (x1, y1) in zip(ROPE, ROPE[1:]):
        steps, steep = max(abs(x1 - x0), abs(y1 - y0)), abs(y1 - y0) >= abs(x1 - x0)
        for step in range(steps + 1):
            at = round(x0 + (x1 - x0) * step / steps), round(y0 + (y1 - y0) * step / steps)
            if at not in way:
                way.append(at)
                for side in (0, 1):
                    key = "1" if (len(way) + side) % TURN else "t"
                    dot(core, at[0] + side * steep, at[1] + side * (not steep), key)
    rope = paint.outline(core, "n")
    if name == "quieta":
        feather = pluma()
        for y in range(CELL):
            for x in range(CELL):
                if rope.alpha(x, y) and feather.alpha(x, y):
                    # the feather's own line is the rope's edge there: the same pixel in both
                    dot(rope, x, y, "n") if paint.key_at(feather, x, y) == "n" else rope.set(x, y, (0, 0, 0, 0))
    return rope


# ---- in the sea --------------------------------------------------------------------------------------

## The last row of the box that stays dry. It goes as it was tied, upright, and rocks.
DRY = 31


def flota(eye, beat, alone=False):
    whole = caja("ojo_fijo" if eye else "quieta", alone)
    dry, down = cell(), felo.WATER - 1 - DRY
    for y in range(CELL):
        for x in range(CELL):
            # one side up and then the other, by whole columns: the hole stays in one piece
            lean = (x < 14) - (x > 22) if beat else (x > 22) - (x < 14)
            row = y + down + lean
            if whole.alpha(x, y) and 0 <= row < felo.WATER:
                dry.set(x, row, whole.get(x, y))
    # where one part goes up and the next comes down there is a step: its corner gets its line back
    for y in range(1, felo.WATER):
        for x in range(1, CELL - 1):
            near = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
            if not dry.alpha(x, y) and any(dry.alpha(*at) and paint.key_at(dry, *at) not in "nq" for at in near):
                dot(dry, x, y, "n")
    left = CARTON_AT[0] - 1
    return felo._in_the_sea(dry, dict.fromkeys(range(left, left + 26), felo.WATER - 1), beat)


def flotas(alone=False):
    return [flota(eye, beat, alone) for eye in (False, True) for beat in (0, 1)]


# ---- the boards --------------------------------------------------------------------------------------

## What the box does now and then, a cell and its seconds. The feather goes in and, a while later, comes out; between
## the two an eye may look one way, the other, and at whoever is there; and it clucks.
IN = (("pluma_media", 0.08), ("pluma_punta", 0.08), ("callada", 0.7))
LOOKS = (("ojo_entorna", 0.1), ("ojo_oeste", 0.7), ("ojo_este", 0.7), ("ojo_entorna", 0.1), ("ojo_fijo", 1.0),
         ("ojo_entorna", 0.06), ("callada", 1.0))
OUT = (("pluma_punta", 0.1), ("pluma_media", 0.1))
CLUCKS = (("agachada", 0.08), ("brinco", 0.12), ("agachada", 0.08), ("brinco", 0.12), ("agachada", 0.08))
## The same when it cannot hop: under its rope, or in two people's hands.
SHAKES = (("pluma_media", 0.1), ("quieta", 0.1), ("pluma_media", 0.1))
## How far behind whoever hauls it alone it goes, how much lower it lies then (HeavyLook.LOW_PX), and how high two
## carry it.
BEHIND, LOW, LIFTED = 24, -2, 4


def set_down(image, draws):
    """Things and people by the row of their point, each over its shadow: (x, y, picture, its anchor, its shadow,
    how high it is held)."""
    for x, y, _picture, _anchor, size, _up in draws:
        felo.shade(image, x, y, size)
    for x, y, picture, (left, top), _size, up in sorted(draws, key=lambda one: one[1]):
        over(image, picture, x - left, y - top - up)
    return image


def box_at(x, y, name="quieta", alone=False, up=0, tied=False):
    picture = caja(name, alone)
    if tied:
        over(picture, soga(name))
    return x, y, picture, (CELL // 2, CELL - felo.FOOT_PX), (23, 5), up


# The end of the blue nylon, from the box to the hand of whoever has it. The game draws it between points: a light pixel
# and a dark one under it, or beside it where it is steep; and over its end two by two pixels of their own skin, so that
# it never ends in the air.
NYLON = ("N", "7")
## The upper left pixel of the hand off their point, for a box on their right, or for who faces right: the fists they
## walk with; at the hip of who shows their back; and who goes to a side, the hand in front and the one behind.
HANDS = {"down": (1, -7), "up": (6, -7), "front": (4, -7), "rear": (-5, -7)}
## These two are not drawn on them, so they bring their line.
LINED = ("up", "rear")
## When its other end is higher than their mouth it comes down beside the hair to their elbow, and only then goes to the
## hand: x on their right and on their left, and y.
BESIDE_HAIR, ELBOW, MOUTH = {1: 8, -1: -10}, -9, -16
## So near to right over or under them, it goes by their right.
UNDER = 4
SAGS = 2


def nylon(image, points, sag=0):
    way = []
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        steps, steep = max(abs(x1 - x0), abs(y1 - y0) + sag, 1), abs(y1 - y0) > abs(x1 - x0)
        way += [(round(x0 + (x1 - x0) * i / steps),
                 round(y0 + (y1 - y0) * i / steps + sag * 4 * i / steps * (1 - i / steps)), steep)
                for i in range(steps + 1)]
    for x, y, steep in way:
        dot(image, x + steep, y + (not steep), NYLON[1])
    for x, y, _steep in way:
        dot(image, x, y, NYLON[0])


def held(image, box, person, who, way, sag=0):
    """The string from the box, drawn at `box`, to the hand of who stands at `person` and faces `way`."""
    dx, dy = box[0] - person[0], box[1] - person[1]
    side = 1 if dx >= -UNDER else -1
    hand, turn = way, side
    if way in ("east", "west"):
        turn = 1 if way == "east" else -1
        hand = "front" if side == turn or abs(dy) <= 6 and abs(dx) > abs(dy) else "rear"
    left, top = HANDS[hand]
    left = left if turn > 0 else -2 - left
    if dy > 0 and abs(left + 1 - dx) <= 14 and top >= dy - 28:
        return  # the box itself is before that hand
    if abs(dx) > abs(dy):
        start = dx - 12 * (1 if dx > 0 else -1), dy - 9
    else:
        start = dx + min(max(BESIDE_HAIR[side] - dx, -10), 10), dy - (9 if dy < 0 else 25)
    points = [start, (left + (left < 0), top + (start[1] > top))]
    if start[1] < MOUTH:
        points.insert(1, (BESIDE_HAIR[side], ELBOW))
    x, y = person
    skin = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    if hand in LINED:
        for px, py in ((0, -1), (1, -1), (0, 2), (1, 2), (2 if left > 0 else -1, 0), (2 if left > 0 else -1, 1)):
            dot(image, x + left + px, y + top + py, "k")
    nylon(image, [(x + px, y + py) for px, py in points], sag)
    for index, shade in enumerate((1, 1, 1, 2)):
        image.set(x + left + index % 2, y + top + index // 2, skin.get(shade, who[1])[:3] + (255,))


def hauled(image, x, y, who, way, name="quieta", alone=False, frame=1, wide=True):
    """The box at x, y and whoever hauls it `way`, a tile and a half before it, with the furrow it leaves."""
    dx, dy = {"east": (1, 0), "west": (-1, 0), "south": (0, 1), "north": (0, -1)}[way]
    hx, hy = x + dx * BEHIND, y + dy * BEHIND
    for step in range(3, 33 if wide else 15, 3):
        for side in (-3, 3):
            px, py = x - dx * step + dy * side, y + 3 - dy * step + dx * side
            for at in ((px, py), (px + 1, py)):
                if 0 <= at[0] < image.width and 0 <= at[1] < image.height:
                    under, share = image.get(*at), (0.75, 0.5, 0.25)[min(step // 12, 2)]
                    image.set(*at, tuple(round(a * share + b * (1 - share)) for a, b in zip(RGBA["6"], under)))
    turn = {"south": "down", "north": "up"}.get(way, way)
    figure = one_at(hx, hy, who, f"carry_{'side' if turn == way else turn}_{frame}", dx < 0)
    set_down(image, [box_at(x, y, name, alone, LOW), figure])
    held(image, (x, y - LOW), (hx, hy), who, turn, SAGS if dx else 0)
    return image


def carried(image, x, y, places, alone=False, name="quieta"):
    """The box between two: `places` has the pose, the place from the box and whether it is mirrored, of each."""
    pair = list(zip((venta.BLUE, venta.RED), places))
    set_down(image, [one_at(x + dx, y + dy, who, pose, turned) for who, (pose, dx, dy, turned) in pair]
             + [box_at(x, y, name, alone, LIFTED)])
    for who, (pose, dx, dy, turned) in pair:
        way = pose.split("_")[1]
        held(image, (x, y - LIFTED), (x + dx, y + dy), who, way if way != "side" else "west" if turned else "east")
    return image


def one_at(x, y, who, pose="look_down_0", turned=False):
    """Somebody of the game at a frame of a gesture, "<gesture>_<frame>"."""
    name, frame = pose.rsplit("_", 1)
    figure = venta.moving(who, name, int(frame))
    return x, y, mirrored(figure) if turned else figure, (16, 27), (12, 7), 0


def standing_at(x, y, who, way="down", turned=False, frame=0):
    figure = venta.dressed(who, way, frame)
    return x, y, mirrored(figure) if turned else figure, (16, 27), (12, 7), 0


def board_things():
    """Every cell beside a person: as the aunt tied it, with its rope, and once it has been ahead by itself; and the
    ones that say most by night and in fog."""
    first, second = ({name: caja(name, alone) for name in CELLS} for alone in (False, True))
    tied = [over(caja(*look), soga(look[0])) for look in (("quieta", False), ("ojo_fijo", False), ("quieta", True))]
    some = [first["quieta"], first["callada"], first["ojo_fijo"], tied[0], second["quieta"], second["ojo_fijo"],
            tied[2]]
    strips = [list(first.values())[:7], [*list(first.values())[7:], *tied, cell()],
              list(second.values())[:7]]
    rows = [kit.line_up(row, gap=2) for row in strips]
    return kit.scaled(kit.stacked(rows + [kit.line_up(some, hour=hour, gap=2) for hour in ("night", "fog")]), 4)


def board_moments():
    """What it does, cell by cell: it looks out; it takes the feather in; it clucks, loose and then tied; and it looks
    out once it has travelled."""
    rows = []
    for ground, scene, alone in (("beach", IN + LOOKS + OUT, False), ("beach", IN + OUT, False),
                                 ("planks", CLUCKS, False), ("shingle", IN + LOOKS + OUT, True)):
        row = kit.ground(ground, 40 * 14, 44)
        for index, name in enumerate(["quieta", *(name for name, _seconds in scene), "quieta"]):
            x = 20 + 40 * index
            felo.shade(row, x, 40, (23, 5))
            over(row, caja(name, alone), x - 20, 40 - 38)
        for index, name in enumerate(["quieta", *(name for name, _seconds in SHAKES), "quieta"]):
            if scene is CLUCKS:
                over(row, box_at(0, 0, name, tied=True)[2], 40 * (8 + index), 40 - 38)
        rows.append(row)
    return kit.scaled(kit.stacked(rows), 2)


def board_in_hand():
    """Hauled by one to each side, a tile and a half behind them; carried by two; by the raft that brought it."""
    blue = venta.BLUE
    hauls = []
    for name, way, wide, high, at in (("quieta", "east", 100, 86, (44, 60)), ("agachada", "west", 100, 86, (62, 60)),
                                      ("quieta", "south", 62, 86, (31, 48)), ("quieta", "north", 62, 86, (31, 74))):
        hauls.append(hauled(kit.ground("beach", wide, high), *at, blue, way, name))
    held = []
    for alone, places in ((False, (("carry_side_1", -20, 0, False), ("carry_side_4", 20, 0, False))),
                          (False, (("carry_up_1", 0, -16, False), ("carry_up_4", 0, 16, False))),
                          (True, (("carry_down_1", -20, 0, False), ("carry_down_4", 20, 0, False)))):
        held.append(carried(kit.ground("beach", 108, 86), 54, 58, places, alone))
    landed = []
    for alone, name in ((False, "quieta"), (True, "ojo_oeste")):
        image = kit.ground("beach", 182, 86)
        balsa.raft(image, 38, 72, 1, 1)
        chair = (161, 71, felo.sillon(), (CELL // 2, CELL - felo.FOOT_PX), (23, 5), 0)
        landed.append(set_down(image, [box_at(127, 74, name, alone)] + ([] if alone else [chair]) + (
            [standing_at(162, 70, blue, "side", True)] if alone else [])))
    rows = [kit.side_by_side(hauls, 2), kit.side_by_side(held, 2), kit.side_by_side(landed, 2)]
    return kit.scaled(kit.stacked(rows, 2), 4)


def aboard(name="quieta", alone=False, tied=False, hour="day", on=None, says="", leaks=(), **how):
    """felo.raft() with the box on it; the drop of the leak at its foot hangs beside it."""
    beside = BESIDE in leaks

    def put(image, x, y):
        over(image, box_at(0, 0, name, alone, 0, tied)[2], x - CELL // 2, y + felo.FOOT_PX - CELL)
        if beside:
            left, top = x - felo.POINT[0] + BESIDE[0] - 4, y - felo.POINT[1] + BESIDE[1] - 12
            over(image, felo._strip("fx/leak_spurt", 1, 9), left, top)
    image = felo.raft("", {}, felo.crew(), on=on, also=put, leaks=[at for at in leaks if at != BESIDE], **how)
    if beside:
        cx, cy = on[1] if on else felo.DECK
        felo._drop(image, cx + DROP_X, cy + BESIDE[1])
    if hour != "day":
        image = kit.at_hour(image, hour)
    if hour == "night" and not on:
        felo.dark(image, [(*felo.DECK, 96)])
    if says:
        felo.bubble(image, *(sum(parts) for parts in zip(felo.DECK, felo.POINT, BUBBLE)), says)
    return image


## The most that leak at once are three (`max_leaks`), and of those on this side only one is beside the box
## (`CrossingLeaks.DECK_SPOTS`).
LEAKS = ((24, -8), (8, 8), (24, 8))
## That one's drop would lie on the eye, so with the box aboard it hangs beside it, its middle so far from the deck's
## middle and as high as ever. The jet and the point to plug stay.
BESIDE, DROP_X = LEAKS[0], 44
## Loose, it slides so far to the low side with each roll of the raft (`CrossingRide.roll`).
SLIDES = 2


## Where the Node2D of its "¡Sin amarrar!" hangs from its point: the same with the sargasso on.
BUBBLE = (-1, -17)


def board_deck():
    """Loose and tied: one rider, two, and four with two companions and two leaks; its bubble; at night and in fog."""
    both = ("papo", "dayana")
    rows = [
        [aboard(riders=1), aboard("ojo_fijo", tied=True, riders=1), aboard(alone=True, tied=True, riders=2)],
        [aboard(companions=both), aboard("ojo_oeste", tied=True, companions=both, sail=1),
         aboard(alone=True, tied=True, companions=both, leaks=LEAKS)],
        [aboard(riders=1, says="¡Sin amarrar!"), aboard(tied=True, hour="night", riders=4),
         aboard("ojo_fijo", hour="fog", riders=2)]]
    return kit.scaled(kit.stacked([kit.side_by_side(row, 4) for row in rows]), 4)


def going(image, x, y, seconds, alone=False):
    """The box `seconds` after it went over at x, y: the splash, then itself astern, and from the third second on, the
    eye."""
    if seconds < 0.2:
        over(image, felo._strip("sea/salpicon", 2, 48), x - 24, y - 31)
        return
    look = flota(seconds >= LOOKS_BACK, int(seconds / felo.FLOAT_S) % 2, alone)
    over(image, look, x - CELL // 2, y + round(felo.ASTERN * seconds) - felo.WATER)


LOOKS_BACK = 2.4


def board_overboard():
    """Its four cells in the sea, both looks, by day, by night and in fog, beside a person; and going."""
    rows = []
    for hour in ("day", "night", "fog"):
        row = kit.ground("sea", 30 + 8 * 41, 42)
        over(row, venta.dressed(venta.BLUE), 0, 6)
        for index, picture in enumerate(flotas() + flotas(True)):
            over(row, picture, 32 + 41 * index, 1)
        rows.append(kit.scaled(kit.at_hour(row, hour) if hour != "day" else row, 4))
    moments = []
    for seconds in (0, 0.7, 2.8):
        image, (cx, cy) = kit.ground("sea", 236, 214), (90, 84)
        going(image, cx + felo.OVERBOARD[0], cy + felo.OVERBOARD[1], seconds)
        felo.raft("", {}, felo.crew(), riders=2, on=(image, (cx, cy)))
        moments.append(image)
    return kit.stacked(rows + [kit.scaled(kit.side_by_side(moments, 4), 2)])


## The launch that tows, and the raft astern of it (crossing_tow_look.gd): from the boat's middle to the raft's, where
## the ropes are tied, and the row of each cell the sea comes up to.
TOWED, ROPES, WET = 65, ((-7, 28, -24, 47), (7, 28, 24, 47)), {"launch_deck": 66, "raft": 59}


def in_tow(image, cx, cy, name="quieta", alone=False, riders=2):
    """The box on the raft that a launch pulls: nobody is aboard, and nobody ties it."""
    for sheet, tall, y in (("raft", 64, cy + TOWED), ("launch_deck", 80, cy)):
        hull = kit.cut(felo._strip(f"structures/{sheet}", 0, 96), 0, 0, 96, WET[sheet])
        over(image, hull, cx - 48, y - tall // 2)
        for x in range(cx - 40, cx + 40):
            if hull.alpha(x - cx + 48, WET[sheet] - 1):
                key = felo.FOAM[0][x % len(felo.FOAM[0])]
                dot(image, x, y - tall // 2 + WET[sheet], key if key != "." else "z")
    for x0, y0, x1, y1 in ROPES:
        for dx, key in ((-1, "n"), (1, "n"), (0, "t")):
            paint.line(image, cx + x0 + dx, cy + y0, cx + x1 + dx, cy + y1, key)
    x, y = cx + felo.POINT[0], cy + TOWED + felo.POINT[1]
    over(image, caja(name, alone), x - CELL // 2, y + felo.FOOT_PX - CELL)
    for index, who in enumerate(felo.crew()[:riders]):
        felo.rider(image, who, cx - 12 + index * 8, cy)
    return image


def board_tow():
    panels = []
    for hour, how in (("day", {}), ("day", {"name": "ojo_fijo", "riders": 4}), ("night", {"alone": True})):
        image = in_tow(kit.ground("sea", 126, 154), 63, 50, **how)
        if hour == "night":
            image = kit.at_hour(image, hour)
            felo.dark(image, [(63, 50, 96)])
        panels.append(image)
    return kit.scaled(kit.stacked([kit.side_by_side(panels, 4)]), 4)


def board_grounds():
    """Where it can be waiting, on every ground, as it gets there; and on the last island, with its rope beside it, and
    with two."""
    rope = png.read_png(kit.ART / "items" / "rope.png")
    rows = []
    for grounds, hour in ((("beach", "dune", "meadow", "hammock"), "day"), (("rock", "shingle", "mud", "steel"), "day"),
                          (("dune", "rock", "steel", "beach"), "night")):
        panels = []
        for index, ground in enumerate(grounds):
            image = kit.ground(ground, 96, 58)
            ropes = {"steel": 1, "mud": 0}.get(ground, 0) + (ground == "beach" and hour == "night") * 2
            draws = [standing_at(20, 44, venta.BLUE), box_at(58, 46, "ojo_oeste" if index % 2 else "quieta", True)]
            for number in range(ropes):
                draws.append((84, 48 - 13 * number, rope, (8, 14), (12, 7), 0))
            panels.append(set_down(image, draws))
        row = kit.side_by_side(panels, 2)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    return kit.scaled(kit.stacked(rows, 2), 4)


## At night the eye shines: a hole in the dark (`NightDarkness`, the group `night_glints`) at the big hole, as wide.
EYE, EYE_LIT = (6, -13), 6


# ---- whole screens, over the captures ----------------------------------------------------------------

def afloat(image, boat, left, top, water):
    """A boat as the game draws it: cut at its row `water`, with a line of foam there and its foot dim under it."""
    for y in range(water + 4):
        for x in range(boat.width):
            if boat.alpha(x, y) and 0 <= left + x < image.width and 0 <= top + y < image.height:
                share = 1.0 if y < water else 0.81 if y == water else 0.25
                tone, under = RGBA["z"] if y == water else boat.get(x, y), image.get(left + x, top + y)
                image.set(left + x, top + y, tuple(round(a * share + b * (1 - share))
                                                   for a, b in zip(tone[:3], under)) + (255,))


def seen(island, draws, eyes, frame, hud, hour="day", ring=(), glints=()):
    """The 640x360 screen of whoever stands at `eyes`, under the HUD of a captured one."""
    corner = eyes[0] - 320, eyes[1] - 180
    set_down(island, draws)
    view = kit.cut(island, *corner, 640, 360)
    if ring:
        ripple(view, ring[0] - corner[0], ring[1] - corner[1], ring[2])
    if hour == "night":
        lights = [(x, y - 6, amarillo.SIGHT_PX) for x, y in hour_eyes(draws)] + [*glints]
        view = amarillo.by_night(view, lights, (), corner)
    shot = png.read_png((kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES) / f"{frame}_frame.png")
    for x, y, wide, high in hud:
        over(view, kit.cut(shot, x, y, wide, high), x, y)
    return view


def hour_eyes(draws):
    return [(x, y) for x, y, _picture, _anchor, size, _up in draws if size == (12, 7)]


## The game's ripple (NoiseRing) goes out to the 8 tiles the cluck is heard at, and fades on its way.
HEARD = 128


def ripple(image, cx, cy, grown):
    radius, share = HEARD * grown, 0.7 * (1 - grown)
    for step in range(48 * 24):
        turn = step / (48 * 24) * math.tau
        x, y = round(cx + radius * math.cos(turn)), round(cy + radius * math.sin(turn))
        if 0 <= x < image.width and 0 <= y < image.height and (x, y) not in ripple.done:
            ripple.done.add((x, y))
            image.set(x, y, tuple(round(v + (255 - v) * share) for v in image.get(x, y)[:3]) + (255,))
    ripple.done.clear()


ripple.done = set()
SAID = {
    "lid": "En la tapa dice: «Pa' tu primo. No la abras.» Y algo cacareó.",
    "gone": "Se fue la caja. Cacareando, pero flotando.",
}
HAUL = f"{balsa.KEY} Cargar la caja de tu tía"
## The prompt's lower edge over the box's point: 2 px clear of the sargasso.
PROMPT_OVER = 29


def asks(view, x, y):
    """One press takes hold of it, so the prompt has no ring beside it (hold_time_s 0)."""
    wide, top = balsa.width(HAUL) + 8, y - PROMPT_OVER - balsa.ROW
    balsa.plate(view, x - wide // 2, top, wide, balsa.ROW)
    balsa.written(view, HAUL, x - wide // 2 + 4, top)


def heard(view, text, side):
    """The game's window of written sounds (WrittenSounds): a row, and an arrow on the side it comes from."""
    wide = letters.width_of(text, felo.SMALL) + 20
    paint.rect(view, 4, 344, wide, 13, "n")
    letters.draw(view, text, 14, 353, felo.SMALL, RGBA["1"])
    for column in range(4):
        x = 8 + column if side < 0 else 4 + wide - 5 - column
        paint.rect(view, x, 349 - column, 1, column * 2 + 1, "y")


def screens():
    me = venta.BLUE
    # the first beach: it has seen somebody come; and in hand, on the way to the raft
    beach = png.read_png(kit.CAPTURES / "sandbar_plain_1.png")
    found = seen(beach.copy(), [box_at(450, 730, "ojo_este"), standing_at(478, 735, me, "side", True)], (478, 735),
                 "sandbar_plain_1", felo.HUD)
    asks(found, 450 - 158, 730 - 555)
    bar = beach.copy()
    hauled(bar, 468, 572, me, "north")
    going_up = seen(bar, [], (468, 572 - BEHIND), "sandbar_plain_1", felo.HUD)
    merengue.window(going_up, (SAID["lid"],), 306)
    kit.write(kit.scaled(kit.stacked([found, going_up], 2), 2), "medidas_caja_pantalla_playa", kit.BOARDS)
    # a cluck in hand, and the patrol boat within its eight tiles
    coast = png.read_png(kit.CAPTURES / "coast_cay_plain_2.png")
    boat = kit.cut(png.read_png(kit.ART / "creatures" / "patrol_boat.png"), 0, 0, 112, 76)
    afloat(coast, boat, 660 - 56, 142 - 46, 68)
    hauled(coast, 580, 232, me, "west", "brinco")
    clucks = seen(coast, [], (556, 232), "coast_cay_plain_2", amarillo.HUD, ring=(580, 232, 0.62))
    kit.write(kit.scaled(clucks, 2), "medidas_caja_pantalla_lancha", kit.BOARDS)
    # at sea: a swell took it, and it looks back; and by night, tied, with everybody aboard
    sea = kit.ground("sea", 640, 360)
    cx, cy = felo.RAFT_AT
    going(sea, cx + felo.OVERBOARD[0], cy + felo.OVERBOARD[1], 2.8)
    felo.raft("", {}, felo.crew(), riders=2, on=(sea, (cx, cy)))
    dark = kit.ground("sea", 640, 360)
    aboard("ojo_fijo", tied=True, on=(dark, (cx, cy)), companions=("papo", "dayana"))
    dark = kit.at_hour(dark, "night")
    felo.dark(dark, [(cx, cy, 96)])
    for view, pieces in ((sea, ()), (dark, felo.NIGHT_HUD[0][1])):
        for name, some in (("sea_leak", merengue.SEA_HUD), ("night/coast_cay_plain_2_frame", pieces)):
            shot = png.read_png(kit.CAPTURES / f"{name}.png")
            for x, y, wide, high in some:
                over(view, kit.cut(shot, x, y, wide, high), x, y)
    merengue.window(sea, (SAID["gone"],), 82)
    kit.write(kit.scaled(kit.stacked([sea, dark], 2), 2), "medidas_caja_pantalla_mar", kit.BOARDS)
    # it got there first: 34 steps from the raft, by ear, and it knows who is coming; and by night, beside it
    rock = png.read_png(kit.CAPTURES / "rock_colony_plain_4.png")
    things = [box_at(606, 930, "ojo_oeste", True), standing_at(500, 974, me, "side", frame=3)]
    ahead = seen(rock.copy(), things, (500, 974), "reef_traps_plain_3", amarillo.HUD)
    heard(ahead, "La caja cacarea", 1)
    # by night from five tiles off: in the dark there is an eye
    night = seen(rock.copy(), [box_at(606, 930, "ojo_oeste", True), standing_at(526, 944, me, "side")], (526, 944),
                 "reef_traps_plain_3", amarillo.HUD, "night", glints=[(606 + EYE[0], 930 + EYE[1], EYE_LIT)])
    kit.write(kit.scaled(kit.stacked([ahead, night], 2), 2), "medidas_caja_pantalla_lejos", kit.BOARDS)


def problems(first, second, floats):
    found = []
    for row in (first, second):
        for name, picture in zip(CELLS, row):
            # the sargasso has a line of its own; what is left of the feather at the hole has the dark of the hole
            found += kit.problems(picture, ("n", "q"), f"encargo {name}")
    for name in ROPED:
        found += kit.problems(soga(name), ("n",), f"encargo_soga {name}")
    for index, picture in enumerate(floats):
        found += kit.problems(picture, ("n", "q"), f"encargo_flota {index}", ("w", "C", "x", "M", "J"))
    return found


def main():
    first, second = [caja(name) for name in CELLS], [caja(name, True) for name in CELLS]
    kit.write(kit.side_by_side(first + second), "encargo")
    kit.write(kit.side_by_side([soga(name) for name in ROPED]), "encargo_soga")
    kit.write(kit.side_by_side(flotas() + flotas(True)), "encargo_flota")
    boards = {"cosas": board_things(), "momentos": board_moments(), "a_mano": board_in_hand(), "balsa": board_deck(),
              "al_agua": board_overboard(), "remolque": board_tow(), "suelos": board_grounds()}
    for name, board in boards.items():
        kit.write(board, f"medidas_caja_{name}", kit.BOARDS)
    screens()
    found = problems(first, second, flotas() + flotas(True))
    print("\n".join(found) or "medidas_caja: no problems", file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
