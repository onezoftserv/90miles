"""Paints the two neighbours who come back (vecinos-que-vuelven): the couple in a rowboat and the bottle with a form."""
import functools
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import balsa  # noqa: E402
import gestures  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from amarillo import HUD, HUD_NIGHT, SIGHT_PX, VIEW, bare_island, by_night, finish, shade, stand  # noqa: E402
from paint import KEYS, RGBA, canvas, dot, key_at, mirrored, outline, over, recoloured, rect  # noqa: E402
from vecinos import (  # noqa: E402
    LINE, MIDDLE, PLACE, RIDERS, SCREEN, SKINS, TALL, WIDE, afloat, cell, murk, put, shore, wake)

PEOPLE = kit.SHEETS / "people"
RECIPE = kit.HERE / "people_vuelven.json"

# ---- the two of them

# Clothes, light to dark, and the paint each of them put on the boat: light, body, body, shade.
CLOTHES = {"ella": "1mPi", "el": "Geqn"}
PAINT = {"ella": "1mmP", "el": "GeeV"}
SKIN = {"ella": 1, "el": 0}
WEARS = {"ella": ("body_woman", "outfit_vestido", "hair_la_del_bote"),
         "el": ("body_man", "outfit_camiseta", "hair_el_del_bote")}


@functools.cache
def person(who):
    body, outfit, hair = WEARS[who]
    return kit.person(body, SKIN[who], outfit, hair, "", [KEYS[key] for key in CLOTHES[who]], PEOPLE)


GESTURES = kit.HERE / "gestures_vuelven.txt"


def _lay(out, sheet, cell_at, rows, by, flip=False):
    """GesturePainter._lay: some rows of a cell of a sheet, moved."""
    source = kit.cut(sheet, cell_at[0] * 32, cell_at[1] * 32, 32, 32)
    source = mirrored(source) if flip else source
    for y in rows:
        for x in range(32):
            if source.alpha(x, y) and 0 <= x + by[0] < 32 and 0 <= y + by[1] < 32:
                out.set(x + by[0], y + by[1], source.get(x, y))


@functools.cache
def gesture(who):
    """The frames of what one of them does ashore, put together as GesturePainter does: legs, torso, head, arms."""
    body, outfit, hair = WEARS[who]
    clothed = kit.person(body, SKIN[who], outfit, "", "", kit.CLOTH, PEOPLE)
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update({key: RGBA[tone] for key, tone in zip("WXYZ", SKINS[SKIN[who]])})
    for key, at in zip("1234", ((13, 22), (15, 22), (14, 22), (12, 22))):
        colours[key] = clothed.get(*at)
    made = gestures.settle(gestures.parse(GESTURES.read_text(encoding="utf-8")))
    out = []
    for frame in next(one for one in made if one.name == {"ella": "cruza", "el": "norte"}[who]).frames:
        image = canvas(32, 32)
        _lay(image, clothed, frame.source, range(25, 32), frame.legs)
        _lay(image, clothed, frame.source, range(18, 25), frame.torso)
        head = frame.head_from or frame.source
        _lay(image, clothed, head, range(18), frame.head, frame.head_flip)
        _lay(image, kit.part(hair, PEOPLE), head, range(32), frame.head, frame.head_flip)
        for (x, y), key in frame.pixels.items():
            image.set(x, y, colours[key])
        out.append(kit._swap(image, {png.parse_colour(a): png.parse_colour(KEYS[b])
                                     for a, b in zip(kit.CLOTH, CLOTHES[who])}))
    return out


TORSO = (
    "...k##k.",
    "..kABSk.",
    ".kABBSk.",
    ".kABBSk.",
    ".kABBSk.",
    ".kBBSSk.",
    ".kBSSLk.",
    ".kBSSLk.",
)
# The arms of whoever sits, seen from the side and looking right: one out to where north is, one on the oar, both on
# the oar, and both folded.
POINT = (
    "...........kkk...",
    "..........k(()kkk",
    "....kkkkkkk()(((k",
    ".kkkk(((((())kkk.",
    "kAAA())))))]k....",
    "kABBS))]]]kk.....",
    "kBBSkkkkkk.......",
    ".kkk.............",
)
PULL = (
    ".kkk....",
    "kABBk...",
    "kABBSk..",
    ".k())k..",
    ".k()))k.",
    "..k())(k",
    "...k)))k",
    "....kkk.",
)
FOLDED = (
    ".kkk.....",
    "kABBkkk..",
    "kABBSk(k.",
    "kBBk((()k",
    ".k())))]k",
    ".k)))]]k.",
    "..kkkkk..",
)


def sitter(who, arms, left=False, says=False):
    """One of them on their thwart, seen from the side, with the head they have ashore: a pixel higher while they
    talk, which each does on a beat of their own. `left` turns them round, still lit from the top left."""
    ramp, skin = dict(zip("ABSL", CLOTHES[who])), SKIN[who]
    out = canvas(40, 34)
    head = kit.pose(person(who), "side")
    rect(head, 0, 18, 32, 14, ".")
    put(out, TORSO, 12, 17, skin, **ramp, **{"#": SKINS[skin][1]})
    put(out, TORSO[1:], 12, 19, skin, **ramp)
    if says and who == "ella":
        put(head, ("nn",), 18, 17)
    over(out, head, 0, -1 if says else 0)
    if arms == "folded":
        put(out, FOLDED, 13, 18, skin, **ramp)
    else:
        if arms == "point":
            put(out, POINT, 15, 15, skin, **ramp)
        put(out, PULL, 13, 19, skin, **ramp)
    closed(out, "k")
    return relit(mirrored(out)) if left else out


def closed(image, keys, top=0):
    """Closes what is open to the sea from row `top` down with `keys`, by turns: a chin that left its neck, or the
    foam up the steps of a bow, where one row of it a column leaves gaps."""
    was = image.copy()
    for y in range(top, image.height):
        for x in range(image.width):
            if key_at(was, x, y) in ".J" and any(key_at(was, x + dx, y + dy) not in ".kJwCxM1"
                                                 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                dot(image, x, y, keys[(x + y) % len(keys)])
    return image


def relit(image):
    """The hat and the bald head of somebody turned round, light on their left again: each row of theirs keeps its
    shape and has its tones the other way round."""
    for y in range(12):
        row = [key_at(image, x, y) for x in range(image.width)]
        for tones in ("1mP", "wCs", "123"):
            there = [x for x, key in enumerate(row) if key in tones and (tones != "1mP" or "m" in row)
                     and (tones != "123" or "m" not in row)]
            for x, other in zip(there, reversed(there)):
                dot(image, x, y, row[other])
    return image


# ---- the boat from its side

HALF = 23


def rail(x):
    """The near rail of the boat by column: it rises to a bow at both ends."""
    u = (x - 31.5) / HALF
    return 35 - round(5 * u * u)


# How far past the middle each one's paint goes, plank by plank from the rail down: neither gave way.
SEAM = (5, -4, 3)


def hull_side(left, right):
    hull = cell()
    for x in range(9, 55):
        u = abs(x - 31.5) / HALF
        top = rail(x)
        foot = 42 if u < 0.72 else 42 - round((u - 0.72) / 0.28 * 8)
        for y in range(top, foot + 1):
            down = y - top
            plank, row = divmod(down - 1, 3) if down else (0, 0)
            edge = 32 + SEAM[min(plank, 2)] - (row == 1)
            ramp = PAINT[left if x < edge else right]
            tone = 3 if row == 2 or y == 42 or x > 52 else 0 if row == 0 and plank == 0 and x % 7 < 5 else 1
            dot(hull, x, y, "T" if down == 0 else ramp[tone])
    return hull


def inside_side():
    """What shows of the inside over the near rail: the far rail, the ribs' dark and the thwart between the two."""
    far, top = cell(), 30
    for x in range(10, 54):
        for y in range(top, rail(x)):
            dot(far, x, y, "6" if y == top else "B" if y == top + 1 else "b" if y < top + 3 else "p")
    return outline(far, "k")


def oar(image, x, y, away, long=13):
    """An oar over the near rail at x, y: its blade ends `away` px to the side, in the water."""
    layer = canvas(image.width, image.height)
    side = 1 if away > 0 else -1
    for i in range(-3, long):
        px, py = round(x + away * i / long), y + i
        dot(layer, px, py, "T")
        if i >= long - 5:
            dot(layer, px + side, py, "t")
            if i > long - 5:
                dot(layer, px + 2 * side, py, "6")
    over(image, outline(layer, "k"))
    px, py = round(x + away), y + long - 1
    put(image, ("wCwwCw", ".x__C."), px - 1 - 2 * (side < 0), py)
    return image


def bote(beat, left="ella", right="el"):
    """The boat from its side, each looking and rowing out over their own bow."""
    dry, hull = cell(), hull_side(left, right)
    over(dry, inside_side())
    over(dry, sitter(left, "point", True, not beat), -1, 8)
    over(dry, sitter(right, "point", says=bool(beat)), 25, 8)
    over(dry, outline(hull.copy(), "k"))
    water = shore(hull, 41)
    out = afloat(dry, murk(water), water, beat, 3)
    oar(out, 18, 34 + beat, -7 if beat else -3, 13 - beat)
    oar(out, 45, 34 + beat, 3 if beat else 7, 13 - beat)
    return out


def bote_uno(beat, ahead, behind):
    """After an answer the boat goes one way at last, over the bow of whoever was right. He takes his turn at the oar
    and says nothing; she folds her arms, with her back to where they are going."""
    dry, hull = cell(), hull_side(ahead, behind)
    over(dry, inside_side())
    if behind == "ella":
        over(dry, sitter(behind, "folded", says=bool(beat)), 25, 8)
    else:
        over(dry, sitter(behind, "pull", True), 18, 8)
    over(dry, sitter(ahead, "point", True, not beat), -1, 8)
    over(dry, outline(hull.copy(), "k"))
    water = shore(hull, 41)
    out = afloat(dry, murk(water), water, beat, 3)
    oar(out, 18, 34 + beat, -5 if beat else 3, 13 - beat)
    if behind == "el":
        oar(out, 40, 34 + beat, -5 if beat else 3, 13 - beat)
    return out


# ---- the boat from an end

END_TOP, END_MID, END_FOOT = 15, 26, 39


def half_wide(y):
    """Half the boat's width at its rail, seen from an end, by row: a bow at both ends."""
    if y <= END_MID:
        return 11.5 * (1 - ((END_MID - y) / (END_MID - END_TOP + 1)) ** 2.4)
    return 11.5 * (1 - ((y - END_MID) / (END_FOOT - END_MID + 1)) ** 1.8)


def oar_out(image, x, y, side, lift, held=0):
    """An oar that leaves the boat to the side: the blade is flat on the water `lift` px lower than the rail. `held` is
    how much of it lies inboard, across whoever rows: there it has a shade under it and no line round it."""
    layer, inboard = canvas(image.width, image.height), []
    long = 15
    for i in range(-held, long):
        px, py = x + side * i, round(y + lift * i / long)
        if i < 0:
            inboard.append((px, py))
            continue
        dot(layer, px, py, "T")
        if i > long - 6:
            dot(layer, px, py + 1, "t")
            if i > long - 5:
                dot(layer, px, py + 2, "6")
    outline(layer, "k")
    over(image, layer)
    if lift > 2:
        # a blade that is down breaks the water under it
        put(image, ("wCwwCw",), min(x + side * (long - 5), x + side * long) - (side < 0), y + lift + 3)
    for px, py in inboard:
        dot(image, px, py, "T")
        dot(image, px, py + 1, "b")
    return image


def bote_punta(beat, near, far):
    """The boat seen from an end: `near` faces us over their own bow and `far` has their back to us. Each leans to
    the side of their own oar, so the two heads are two and not one on top of the other."""
    dry, hull = cell(), cell()
    spans = {y: (math.ceil(31.5 - half_wide(y)), math.floor(31.5 + half_wide(y))) for y in range(END_TOP, END_FOOT + 1)}
    for y, (left, right) in spans.items():
        for x in range(left, right + 1):
            dot(dry, x, y, "b" if y < 24 else "p")
        dot(dry, left, y, "T")
        dot(dry, right, y, "t")
    outline(dry, "k")
    # the near bow: two sides that meet at the stem, the rail along their top
    for x in range(20, 44):
        rows = [y for y, (left, right) in spans.items() if y >= END_MID and left <= x <= right]
        if not rows:
            continue
        top = max(rows)
        off = abs(x - 31.5)
        for i in range(8 - (off > 8) - (off > 10)):
            plank, row = divmod(i - 1, 3) if i else (0, 0)
            lit = x < 32
            tone = 3 if row == 2 or i == 7 else 0 if lit and plank == 0 and row == 0 else 1
            if not lit and row == 1:
                tone = 3
            dot(hull, x, top + i, ("T" if lit else "t") if i == 0 else PAINT[near][tone])
    oar_out(dry, 42, 21, 1, 5 if beat else 1)
    back = kit.cut(kit.pose(person(far), "up"), 0, 0, 32, 25)
    # what shows of a sleeve behind the other one's head is in the shade, not a white speck
    over(back, recoloured(kit.cut(back, 0, 18, 32, 7), {"1": CLOTHES[far][1], "w": CLOTHES[far][1]}), 0, 18)
    over(dry, back, 19, 1)
    over(dry, kit.cut(kit.pose(person(near), "down"), 0, 0, 32, 25), 14, 11)
    over(dry, outline(hull.copy(), "k"))
    water = shore(hull)
    out = afloat(dry, murk(water), water, beat, 3)
    lift = 1 if beat else 5
    oar_out(out, 23, 34 + beat, -1, lift, 5)
    put(out, ("()", "))", ".]"), 23, 33 + beat, SKIN[near])
    return closed(out, "wC", 32)


# ---- the bottle that asks

# The form through the glass, rounded as the glass is: two boxes to choose from, and grey rules for what they say.
FORM = (
    "...wwwwwwww..",
    ".wwwwwwwwwwC.",
    "wnnnnnwwwwwwC",
    "wnwwwnwssssCC",
    "wnwwwnwwwwwCC",
    "wnwwwnwsssCCC",
    "wnnnnnwwwwwCC",
    "wwwwwwwwwwCCC",
    "wnnnnnwwwwCCC",
    "wnwwwnwssssCC",
    "wnwwwnwwwCCCC",
    "wnwwwnwsssCC.",
    ".nnnnnCCCCC..",
)
NECK = (
    "..kkkkkk..",
    ".k5666BBk.",
    ".kbbbbbbk.",
    "kgwGGGGeek",
    ".kvvvvvvk.",
    ".kTTTT66k.",
    ".kgwGGeek.",
)
PENCIL = (
    ".kkkkkkkkkkk..",
    "kRRsyyyyyyTTk.",
    "krrsooooootUUk",
    ".wCwwCwwCwCwC.",
)


# Where the mark goes: the box above is the first answer and the one below the second, as their points at the rail are.
# The cross is in the pencil's own blue, and the letter that comes back has it too.
MARK = ("U.U", ".U.", "U.U")
BOXES = {"si": 31, "no": 37}


def correo(beat, marked=""):
    """A big round bottle, corked, with a form in it and a pencil on a string for whoever answers; `marked` is the box
    that has been checked, "si" or "no"."""
    dry, hull = cell(), cell()
    for y in range(25, 43):
        for x in range(20, 42):
            dx, dy = (x - 30.5) / 10.1, (y + 0.5 - 35.5) / 10.4
            far = dx * dx + dy * dy
            if far <= 1:
                light = -0.55 * dx - 0.5 * dy + 0.55 * math.sqrt(1 - far)
                dot(hull, x, y, "veGg"[sum(1 for cut in (-0.1, 0.3, 0.8) if light > cut)])
    over(dry, hull)
    outline(dry, "k")
    put(dry, FORM, 24, 28)
    if marked:
        put(dry, MARK, 26, BOXES[marked])
    put(dry, ("w.", "w.", "w."), 22, 31)
    put(dry, NECK, 26, 19)
    water = shore(hull)
    out = closed(afloat(dry, murk(water), water, beat, 4), "wC", 38)
    # the string runs from the neck to the pencil, which floats
    for x, y in ((36, 24), (37, 24), (38, 24), (39, 25), (40, 25), (41, 26), (42, 27), (43, 28), (44, 29), (45, 30),
                 (45, 31), (46, 32), (46, 33), (47, 34), (47, 35), (47, 36), (47, 37), (47, 38)):
        dot(out, x, y + (beat if x < 45 else 0), "1")
    put(out, PENCIL, 46, 39 + (1 - beat))
    return out


# ---- the two letters that come back, as item icons

# Twelve rows of twelve, inside a clear edge, as bag_icons.py has them; the black line is grown round them.
LETTERS = {
    # your own form: one box with the mark in it, the printed lines beside it, and the first line somebody wrote under
    "respuesta_mar": (
        "....66Bb....",
        "....6BBb....",
        "..ggGGGGee..",
        ".gwwwwwwwwe.",
        "gwUnnnUwwwCe",
        "gwnUwUnwssCe",
        "gwnwUwnwwwCv",
        "gwnUwUnwsCCv",
        "gwUnnnUwwCCv",
        ".wwwwwwwwCv.",
        ".GUUUwUUCCv.",
        "..eeeeeevv..",
    ),
    # and a page all in that same hand, with a flower tied to the neck
    "respuesta_mar_2": (
        "...66Bb.mm..",
        "...6BBmmymm.",
        "..ggGGGmmPm.",
        ".gGGGGGeP...",
        ".g4444444ee.",
        "gG4UU4UU5Gee",
        "gG44444445ee",
        "gG4UUU4U5Gev",
        "gG44444445ev",
        ".G4UU4U45ev.",
        ".G44444455v.",
        "..eeeeeevv..",
    ),
}


def letter(name):
    icon = canvas(16, 16)
    put(icon, LETTERS[name], 2, 2)
    return outline(icon, "k")


# ---- the sheet

# The rows from the top. The first four are the boat going round, a quarter each; a row named after an answer is what
# is drawn once it has been given, as the run's own marks have it (vecino:bote:si).
ROWS = {
    "bote": bote,
    "bote_2": lambda beat: bote_punta(beat, "ella", "el"),
    "bote_3": lambda beat: bote(beat, "el", "ella"),
    "bote_4": lambda beat: bote_punta(beat, "el", "ella"),
    "bote_si": lambda beat: bote_uno(beat, "ella", "el"),
    "bote_no": lambda beat: bote_uno(beat, "el", "ella"),
    "correo": correo,
    "correo_si": lambda beat: correo(beat, "si"),
    "correo_no": lambda beat: correo(beat, "no"),
}
ROWS = {name: functools.cache(paint) for name, paint in ROWS.items()}
TURN = ("bote", "bote_2", "bote_3", "bote_4")
ANSWERS = ("bote_si", "bote_no", "correo_si", "correo_no")
# What is open to the sea on purpose: foam, the blades' splash, what lies under the water, and the pencil's string.
OPEN = ("w", "C", "x", "M", "J", "1")


def sheet():
    out = canvas(WIDE * 2, TALL * len(ROWS))
    for row, paint in enumerate(ROWS.values()):
        for beat in range(2):
            over(out, paint(beat), WIDE * beat, TALL * row)
    return out


# ---- the two looks, as files

DATA = kit.SHEETS.parent / "data"
LOOKS = (("la_del_bote", "ella", "cruza"), ("el_del_bote", "el", "norte"))
PARTS = (
    ("hair_la_del_bote", "Pamela rosada", "Pink sun hat", 2),
    ("hair_el_del_bote", "Careta y snorkel", "Diving mask and snorkel", 2),
    ("outfit_camiseta", "Camiseta", "Undershirt", 1),
)


## What names the sheet in the game: the neighbours' node of the crossing, which has theirs already (vecinos.py).
IN_THE_CROSSING = """; The second sheet of the neighbours, for game/scenes/crossing/crossing.tscn, over what vecinos-de-mar put in it
; (crossing_vecino.txt). The lines with a ; stay out.

; 1. After the last [ext_resource]:
[ext_resource type="Texture2D" path="res://assets/art/sea/vecinos_dos.png" id="45_vecinos_dos"]

; 2. The last line of the node "Vecino", under its script:
second_sheet = ExtResource("45_vecinos_dos")
"""


def data_files():
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(balsa.part_file(*entry), encoding="utf-8", newline="\n")
    DATA.mkdir(parents=True, exist_ok=True)
    for name, who, does in LOOKS:
        body, outfit, hair = WEARS[who]
        text = balsa.look_file(name, SKIN[who], outfit, hair, "", [KEYS[key] for key in CLOTHES[who]], does)
        text = text.replace('body_id = &"body_man"', f'body_id = &"{body}"')
        text += f'waits_in = &"{does}_side"\n'
        (DATA / f"{name}.tres").write_text(text, encoding="utf-8", newline="\n")
    (DATA / "crossing_vecinos_dos.txt").write_text(IN_THE_CROSSING, encoding="utf-8", newline="\n")


# ---- the boards

HER, HIM = "ella", "el"


def someone(hair="hair_1", colour="blue", skin=1):
    return kit.person(hair=hair, cloth=kit.PLAYERS[colour], skin=skin)


def sea_board(names, per_row, hour="day", beat=0, times=5, who=True, turned=False):
    """Rows of the sheet on the open sea, with a person of the game first for size."""
    rows = []
    for at in range(0, len(names), per_row):
        left = 26 if who else 2
        row = kit.ground("sea", left + 66 * per_row, 52)
        if who:
            over(row, kit.pose(someone()), 0, 16)
        for i, name in enumerate(names[at:at + per_row]):
            picture = ROWS[name](beat)
            over(row, mirrored(picture) if turned else picture, left + 66 * i, 2)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    return kit.scaled(kit.stacked(rows, 1), times)


def ashore(who, frame=0, left=False):
    figure = gesture(who)[frame]
    return mirrored(figure) if left else figure


def on_ground(figures, under="beach", hour="day", tall=38, wide=34):
    """People in a line, one to a place; a number is so many empty pixels."""
    row = kit.ground(under, sum(f if isinstance(f, int) else wide for f in figures), tall)
    x = 0
    for figure in figures:
        if not isinstance(figure, int):
            stand(row, figure, x + wide // 2, tall - 7)
            x += wide
        else:
            x += figure
    return kit.at_hour(row, hour) if hour != "day" else row


def pair(second=0, settled=False):
    """The two on the sand as cells of a line, she on the left, in one second of their six; `settled`, once somebody
    has made peace between them."""
    if settled:
        return kit.pose(person(HER), "side"), mirrored(kit.pose(person(HIM), "side"))
    return ashore(HER, second, True), ashore(HIM, second)


def board_people():
    walk = [kit.pose(someone())] + [kit.pose(person(who), way) for who in (HER, HIM) for way in ("down", "side", "up")]
    rows = [on_ground(walk + [6] + list(pair()), hour=hour) for hour in ("day", "night", "fog")]
    states = on_ground([4, *pair(), 14, *pair(2), 14, *pair(5), 14, *pair(settled=True)], wide=33)
    wide = max(row.width for row in rows + [states])
    filled = []
    for row, hour in zip(rows + [states], ("day", "night", "fog", "day")):
        whole = kit.at_hour(kit.ground("beach", wide, row.height), hour)
        filled.append(over(whole, row))
    kit.write(kit.scaled(kit.stacked(filled, 1), 5), "vuelven_gente", kit.BOARDS)


def board_same():
    """The boat over the sand, with the two of them ashore: her clothes and his are the same in both."""
    rows = []
    for hour in ("day", "night"):
        row = canvas(224, 52)
        over(row, kit.ground("sea", 132, 52))
        over(row, kit.ground("beach", 92, 52), 132)
        over(row, ROWS["bote"](0), 0, 2)
        over(row, ROWS["bote_si"](0), 66, 2)
        for figure, x in zip(pair(), (160, 192)):
            stand(row, figure, x, 40)
        rows.append(kit.at_hour(row, hour))
    kit.write(kit.scaled(kit.stacked(rows, 1), 6), "vuelven_los_mismos", kit.BOARDS)


# What the two letters are not, a line each: every loose paper of the game, every book, photo and map, and its bottles
# and cups.
TOLD_FROM = (
    ("nota_llegaste_tarde", "receta_suero", "receta_calafateo", "la_lista", "menu_lancha", "cancionero", "periodico",
     "bitacora_guardia", "carta_de_caridad", "cartas_de_la_yuma", "sobre_tres_generaciones", "cartas_de_caridad"),
    ("libreta_ramon", "lista_de_caridad", "cuaderno_maestra", "cuaderno_yunior", "manual_reservista", "ration_book",
     "diario_capitan", "diario_periodo_especial", "foto_del_hijo", "foto_familia", "charts", "mapa_sin_norte",
     "pedazo_mapa"),
    ("bottle_note", "broken_bottle", "rum", "suero_casero", "pastillas_vencidas", "chismosa", "chismosa_seca",
     "cerveza", "milordo", "agua_hervida", "agua_de_piscina", "rain_cup", "still_cup", "seawater_cup", "well_cup"),
)


def board_letters():
    rows = []
    for hour in ("day", "night"):
        for names in TOLD_FROM:
            row = kit.ground("beach", 20 * (max(map(len, TOLD_FROM)) + 2) + 8, 20)
            others = [png.read_png(kit.ART / "items" / f"{name}.png") for name in names]
            for i, icon in enumerate([letter(name) for name in LETTERS] + others):
                over(row, icon, 2 + 20 * i + (8 if i > 1 else 0), 2)
            rows.append(kit.at_hour(row, hour))
    close = kit.scaled(kit.stacked(rows, 1), 4)
    # each on the sand where the game lays it, three cells from where one lands, with whoever comes for it
    lying = png.blank(close.width, 210)
    wide = close.width // 6 - 1
    for i, name in enumerate(LETTERS):
        island = coast().copy()
        shade(island, HERS[0], HERS[1] + 6, 6, 2)
        over(island, letter(name), HERS[0] - 8, HERS[1] - 8)
        stand(island, kit.pose(someone("hair_0", "blue", 2), "up"), LANDED[0], LANDED[1] - 8)
        over(lying, kit.scaled(kit.cut(island, 122, 616, wide, 70), 3), i * (wide * 3 + 8), 0)
    kit.write(kit.stacked([close, lying], 4), "vuelven_cartas", kit.BOARDS)


# ---- where the words hang

@functools.cache
def heads():
    """For each picture somebody speaks from: who, the column of the head and the highest row of the hat, on frame 0."""
    found = {}
    for name in ("bote", "bote_si", "bote_no"):
        ahead, behind = (HER, HIM) if name != "bote_no" else (HIM, HER)
        picture = ROWS[name](0)
        for who, columns in ((ahead, range(8, 32)), (behind, range(33, 56))):
            tops = [min((y for y in range(TALL) if picture.alpha(x, y)), default=TALL) for x in columns]
            found[name, who] = (columns[0] + SPEAKS[name, who], min(tops))
    return found


# The column of each one's hat, counted from the start of their half of the picture.
SPEAKS = {("bote", HER): 14, ("bote", HIM): 9, ("bote_si", HER): 14, ("bote_si", HIM): 9, ("bote_no", HIM): 14,
          ("bote_no", HER): 9}
# The game's large letters, and how wide their bubbles may be (vecinos-de-mar, "With the large letters").
LARGE, LARGE_PX = letters.build(letters.DEFAULT_LETTERS)[1][1], 280
# Where hers keeps to, off the riders' columns, in the west and in the east; and his, clear of the meters.
HERS_WITHIN = {-1: (0, RIDERS[0] - 3), 1: (RIDERS[1] + 2, 639)}
HIS_WITHIN = (138, 639)
# While the boat goes round, what is said hangs over its middle, clear of the tallest of the four.
ROUND = (0, -44)


def rows_in(text, most, face):
    """`text` in the rows it takes at `most` px in one of the game's two sizes of letters, all about as long."""
    def broken(wide):
        rows = [""]
        for word in text.split(" "):
            longer = f"{rows[-1]} {word}".strip()
            if rows[-1] and letters.width_of(longer, face) > wide:
                rows.append(word)
            else:
                rows[-1] = longer
        return rows
    fewest = len(broken(most))
    narrow = max(letters.width_of(word, face) for word in text.split(" "))
    return broken(next(wide for wide in range(narrow, most + 1) if len(broken(wide)) == fewest))


def bubble(screen, text, x, tip, over_top=None, large=False, most=balsa.WORDS_PX, within=(0, 639)):
    """The game's own bubble with its own letters, its tail's last pixel on (x, tip), or stacked 2 px over an older one
    whose top is `over_top` (SpeechBubble._clear_older). The plate keeps to the columns `within`, its tail where it
    was. Returns its top row."""
    face, tall = (LARGE[1], 16) if large else (balsa.SMALL[1], 10)
    space = letters.width_of(" ", face) + 1
    rows = rows_in(text, most - space, face)
    label = max(letters.width_of(row, face) for row in rows) + space
    wide, high = label + 6, tall * len(rows) + (5 if large else 3)
    if over_top is not None:
        tip = over_top - 3
    left, top = x - (label + 1) // 2 - 3, tip - 3 - high + 1
    left = max(within[0], min(within[1] - wide + 1, left))
    rect(screen, left + 1, top, wide - 2, high, "1")
    rect(screen, left, top + 1, wide, high - 2, "1")
    rect(screen, left + 1, top + 1, wide - 2, high - 2, "n")
    for i, row in enumerate(rows):
        at, line = left + 3 + (label - letters.width_of(row, face)) // 2, top + (15 if large else 10) + i * tall
        for shift, key in ((1, "n"), (0, "1")):
            letters.draw(screen, row, at + shift, line + shift, face, RGBA[key])
    for row in range(3):
        half = 2 - row
        rect(screen, x - half - 1, top + high - 1 + row, half * 2 + 3, 1, "1")
        rect(screen, x - half, top + high - 1 + row, half * 2 + 1, 1, "n")
    dot(screen, x, top + high + 2, "1")
    return top


def large_prompt(screen, text, x, top):
    """A held prompt with the large letters: the ring, the key's cap and the words, one row of 16."""
    cap, text = LARGE[2]["E"], f" {text}"
    wide = letters.width_of(text, LARGE[1]) + cap.advance + 18
    left = x - wide // 2
    balsa.plate(screen, left, top, wide, 16)
    for yy in range(10):
        for xx in range(10):
            if 3 <= math.hypot(xx - 4.5, yy - 4.5) <= 5:
                dot(screen, left + 3 + xx, top + 3 + yy, "i")
    for shift, key in ((1, "n"), (0, "1")):
        for px, py in cap.pixels():
            dot(screen, left + 15 + px + shift, top + 12 + shift - py, key)
        letters.draw(screen, text, left + 15 + cap.advance + shift, top + 13 + shift, LARGE[1], RGBA[key])


def at_sea():
    """The captured crossing without its own prompt, and the raft's wake."""
    out = png.read_png(kit.CAPTURES / "sea_crossing.png")
    over(out, kit.cut(kit.ground("sea", 160, 16), 0, 0, 136, 11), 241, 198)
    over(out, kit.cut(png.read_png(kit.ART / "structures" / "raft.png"), 0, 50, 96, 10), SCREEN[0] - 48, 198)
    wake(out, SCREEN[0], 208)
    return out


def at_sea_large():
    """The same with the large letters: the capture made for them, the neighbour's words and the warning put away."""
    out = png.read_png(kit.CAPTURES / "sea_large_letters.png")
    for x, y, wide, high in ((8, 104, 272, 42), (246, 80, 148, 11)):
        over(out, kit.cut(kit.ground("sea", 288, 160), 0, 0, wide, high), x, y)
    return out


def alongside(screen, name, side=-1, lower=0, beat=0):
    """A picture of the sheet beside the raft, `lower` px further down as it drifts off. Returns its point."""
    x, y = SCREEN[0] + side * PLACE[0], SCREEN[1] + PLACE[1] + lower
    picture = ROWS[name](beat)
    over(screen, mirrored(picture) if side > 0 else picture, x - MIDDLE, y - LINE)
    return x, y


def hangs(name, who, side=-1):
    """How far from the anchor the tail of what `who` says ends."""
    column, top = heads()[name, who]
    return (column - MIDDLE if side < 0 else MIDDLE - 1 - column), top - LINE - 2


MEETINGS = (
    (-1, "¡El norte es pa'llá!", "¡Eso dijiste ayer, y amanecimos en casa de tu mamá!", "Darle la razón a ella", 308),
    (1, "¡Tú otra vez! Anda, dile quién tiene la razón.", "Díselo tú a ella, que a mí no me oye.",
     "Darle la razón a él", 334),
)


def they_argue(large=False):
    """The first time in the west and another run's in the east, both bubbles up and one of the two points asking."""
    asked = []
    for side, hers, his, answer, rider in MEETINGS:
        screen = at_sea_large() if large else at_sea()
        x, y = alongside(screen, "bote", side)
        dx, dy = hangs("bote", HER, side)
        top = bubble(screen, hers, x + dx, y + dy, None, large, within=HERS_WITHIN[side])
        dx, dy = hangs("bote", HIM, side)
        bubble(screen, his, x + dx, y + dy, top, large, LARGE_PX if large else balsa.WORDS_PX, HIS_WITHIN)
        if large:
            large_prompt(screen, answer, 294, 189)
        else:
            balsa.prompt(screen, f"{balsa.KEY} {answer}", rider, 198)
        asked.append(screen)
    return kit.scaled(kit.stacked(asked, 2), 2)


def screens_at_sea():
    kit.write(they_argue(), "vuelven_pantalla_palabras", kit.BOARDS)
    kit.write(they_argue(True), "vuelven_pantalla_letras", kit.BOARDS)
    # nobody answered: round it goes, and her goodbye hangs over the middle
    passed = at_sea()
    x, y = alongside(passed, "bote_2", -1, 40)
    bubble(passed, "Ni una palabra. Ahí hay años de matrimonio.", x + ROUND[0], y + ROUND[1])
    kit.write(kit.scaled(passed, 2), "vuelven_pantalla_vueltas", kit.BOARDS)
    won = at_sea()
    x, y = alongside(won, "bote_no", -1, 12)
    dx, dy = hangs("bote_no", HIM)
    bubble(won, "¡Por fin! Once años esperando un testigo.", x + dx, y + dy)
    kit.write(kit.scaled(won, 2), "vuelven_pantalla_no", kit.BOARDS)
    post = at_sea()
    alongside(post, "correo", 1)
    bubble(post, "Una botella con una planilla: «¿Hay alguien ahí? Marque con una equis».", 308, 152)
    balsa.prompt(post, f"{balsa.KEY} Marcar que sí", 334, 198)
    kit.write(kit.scaled(post, 2), "vuelven_pantalla_correo", kit.BOARDS)


# ---- on the next beach

# The middle of the cell the party lands on, of hers and of his on the captured coast cay. The game's own rule gave
# these (NpcPlacement.cell_for with no place named, and 2 tiles apart for him): three cells north, three east.
LANDED = (168, 680)
HERS, HIS = (168, 632), (216, 680)


@functools.cache
def coast():
    return bare_island()


def beach(people, hour="day", told="", settled=False, second=0):
    island = coast().copy()
    hers, his = pair(second, settled)
    for figure, (x, y) in sorted([(hers, HERS), (his, HIS)] + people, key=lambda one: one[1][1]):
        stand(island, figure, x, y)
    eyes = people[0][1]
    view = finish(island, "day")
    if hour == "night":
        lit = by_night(kit.cut(island, *VIEW), [(x, y - 6, SIGHT_PX) for _, (x, y) in people], (), VIEW[:2])
        shot = png.read_png(kit.CAPTURES / "night" / "coast_cay_plain_2_frame.png")
        for x, y, w, h in HUD + HUD_NIGHT:
            over(lit, kit.cut(shot, x, y, w, h), x, y)
        view = lit
    if told:
        near = min((HERS, HIS), key=lambda at: abs(at[0] - eyes[0]) + abs(at[1] - eyes[1]))
        balsa.prompt(view, f"{balsa.KEY} {told}", near[0] - VIEW[0], near[1] - VIEW[1] - PROMPT_OVER - 10)
    return view


# How far over their point the prompt's foot is: over her hat and his snorkel.
PROMPT_OVER = 28


def screens_ashore():
    first = someone("hair_0", "blue", 2)
    alone = beach([(mirrored(kit.pose(first, "side")), (190, 638))], told="Hablar con la del bote")
    kit.write(kit.scaled(alone, 2), "vuelven_pantalla_playa", kit.BOARDS)
    four = [(mirrored(kit.pose(first, "side")), (190, 640)),
            (kit.pose(someone("hair_1", "yellow", 1), "up"), (170, 660)),
            (mirrored(kit.pose(someone("hair_2", "red", 0), "side")), (240, 676)),
            (kit.pose(someone("hair_3", "green", 1), "side"), (192, 686))]
    kit.write(kit.scaled(beach(four, "night", second=2), 2), "vuelven_pantalla_noche", kit.BOARDS)


def boards():
    kit.write(sea_board(tuple(ROWS), 3), "vuelven_mar", kit.BOARDS)
    kit.write(sea_board(tuple(ROWS), 3, "night"), "vuelven_mar_noche", kit.BOARDS)
    kit.write(kit.stacked([sea_board(tuple(ROWS), 9, hour, times=2) for hour in ("day", "dawn", "night", "fog")], 2),
              "vuelven_horas", kit.BOARDS)
    kit.write(kit.stacked([sea_board(tuple(ROWS), 9, beat=beat, times=2) for beat in range(2)], 2), "vuelven_tiempos",
              kit.BOARDS)
    kit.write(sea_board(tuple(ROWS), 9, times=2, turned=True), "vuelven_este", kit.BOARDS)
    board_people()
    board_same()
    board_letters()
    screens_at_sea()
    screens_ashore()


def check():
    found = []
    for name, paint in ROWS.items():
        for beat in range(2):
            found += kit.problems(paint(beat), ("k",), f"{name} {beat}", OPEN)
    for name in LETTERS:
        found += kit.problems(letter(name), ("k",), name)
    for who in (HER, HIM):
        found += kit.problems(person(who), ("k",), who)
        for index, frame in enumerate(gesture(who)):
            found += kit.problems(frame, ("k",), f"{who} {index}")
    return found


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    data_files()
    kit.write(sheet(), "vecinos_dos")
    for name in LETTERS:
        kit.write(letter(name), name)
    boards()
    found = check()
    for problem in found:
        print(problem)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
