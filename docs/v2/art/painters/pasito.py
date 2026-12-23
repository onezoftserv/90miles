"""Paints the other three passengers of `un-pasito-al-fondo`: the courier, the exes, the inspector, and what they bring.

docs/v2/art/un-pasito-al-fondo.md says what each picture is for. Run as `python3 -I docs/v2/art/painters/pasito.py`,
after pasajeros.py and animales.py, whose places by the arrow and aboard it uses; it writes

- docs/v2/art/sheets/people/: four heads, four sets of clothes and the bag, from people_pasito.json, each with its
  .tres; docs/v2/art/data/: the four look files, and the three *_frames.tres that name the sheets below;
- docs/v2/art/sheets/bultos.png, bultos_flota.png, maletin.png, recado.png, raya.png;
- docs/v2/art/boards/pasito_*.png.

What they do with their hands is no sheet: gestures_pasito.txt is written as tools/art/gestures.txt is, and the
boards put it together as the game's GesturePainter does. Letters are paint.KEYS.
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import amarillo  # noqa: E402
import animales  # noqa: E402
import balsa  # noqa: E402
import felo  # noqa: E402
import gestures  # noqa: E402
import lata  # noqa: E402
import pasajeros  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, key_at, line, mirrored, outline, over, rect, stamp  # noqa: E402

PEOPLE, DATA = kit.SHEETS / "people", kit.OUT / "data"
RECIPE = kit.HERE / "people_pasito.json"
GESTURES = kit.HERE / "gestures_pasito.txt"

# ---- who they are ------------------------------------------------------------------------------------

## What each one is put together from. The courier and the inspector have the colours vecinos.py paints them in.
WHO = {
    "paquete": {"body": "body_man", "skin": 1, "outfit": "outfit_del_paquete", "hair": "hair_del_paquete",
                "item": "item_jaba_paquete", "cloth": ("#fbf236", "#df7126", "#8f563b", "#663931")},
    "la_ex": {"body": "body_woman", "skin": 0, "outfit": "outfit_la_ex", "hair": "hair_la_ex",
              "cloth": ("#8be8e0", "#4fc7d1", "#2fa9c4", "#2670a8")},
    "el_ex": {"body": "body_man", "skin": 2, "outfit": "outfit_el_ex", "hair": "hair_el_ex",
              "cloth": ("#ffffff", "#cbdbfc", "#639bff", "#5b6ee1")},
    "civil": {"body": "body_man", "skin": 0, "outfit": "outfit_de_civil", "hair": "hair_de_civil",
              "cloth": ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")},
}
EXES = ("la_ex", "el_ex")
## The gestures each look file keeps: their own first, then the game's.
GESTURES_OF = {"paquete": ("aguanta", "callao", "serio", "mudo", "crouch"),
               "la_ex": ("espalda", "brazos", "aparte", "oye", "crouch"),
               "el_ex": ("espalda", "brazos", "aparte", "oye", "crouch"),
               "civil": ("abraza", "crouch", "sit")}
## Every part's two names and its layer: clothes 1, head 2, what is held 3.
PARTS = (
    ("outfit_del_paquete", "Camisa abierta del paquete", "The TV man's open shirt", 1),
    ("hair_del_paquete", "Pelado aplastado por la jaba", "Hair flattened by a bag", 2),
    ("item_jaba_paquete", "Jaba con el disco de la semana", "Bag with the week's disk", 3),
    ("outfit_la_ex", "Vestido de estar en su mitad", "Dress for her half of the house", 1),
    ("hair_la_ex", "Pelo rojo y medio sombrero", "Red hair and half a hat", 2),
    ("outfit_el_ex", "Pijama de rayas", "Striped pajamas", 1),
    ("hair_el_ex", "Calva, bigote y la otra mitad", "Bald head, moustache and the other half", 2),
    ("outfit_de_civil", "Uniforme con chancletas", "Uniform with flip-flops", 1),
    ("hair_de_civil", "Gorra de inspector, que no se quita", "Inspector's cap he will not take off", 2),
)
pasajeros.WHO.update(WHO)
pasajeros.GESTURES_OF.update(GESTURES_OF)


def somebody(name):
    return kit.person(folder=PEOPLE, **WHO[name])


def acting(name, gesture, facing, frame=0):
    """A frame of one of these gestures or, if there is none of that name, of the game's."""
    own = pasajeros.acts(GESTURES)
    recipe = own if (gesture, facing) in own else pasajeros.acts(kit.ROOT / "tools" / "art" / "gestures.txt")
    return pasajeros.frame_on(name, recipe[gesture, facing][frame])


def files():
    DATA.mkdir(parents=True, exist_ok=True)
    for name in WHO:
        path = DATA / f"pasajero_{name}.tres"
        path.write_text(pasajeros.look_file(name), encoding="utf-8", newline="\n")
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(amarillo.part_file(*entry), encoding="utf-8", newline="\n")

# ---- the nine bundles --------------------------------------------------------------------------------

## The line round everything they bring: the dark tone of what stands about (docs/ART_RULES.md; tools/art/check.py wants
## it under structures/). Black is for people. It is the "n" of the drawings below.
LINE = "n"

## A bundle: cloth of one colour with a tiny picture of what is on, and its darkest tone along the foot and the right,
## which is all that parts it from the next one. The news is plain grey with two aerials: there is nothing to see. The
## baseball is the ball itself, its two seams as tall as it is: with one, or a broken one, it is a figure on a bag.
BUNDLES = {
    "noticiero": (".CCCCCs.", "CuuuuCRs", "CucuuCss", "suuuusns", ".saaaaa."),
    "munequitos": (".yyyyyy.", "yynyynyt", "yyyyyyyt", "ynyyyynt", "yynnnnyt", ".ttttth."),
    "pelota": (".rwwwwr.", "wwrwwrws", "wwrwwrws", "wrwwwwrs", ".ssssaa."),
    "novela": (".mWmmmmmmmmmmWm.", "mmWmmRRmRRmmmWmP", "mmWmmRRRRRmmmWPP", "mmWmmPRRRPmmPWPP", "PmZmmmPRPmPPPZPi",
               ".PZPPPPPPPPPPZi."),
    "pelicula": (".UUUyUUU.", "UUyyyyyUi", "UUUyyyUUi", "UUUyUyUUi", ".iiiiiii."),
    "peces": (".XooXo.", "XonoooN", "XXooXoN", "XXXXXNN", ".NNNN8."),
    "cocina": (".GwwG..", "GwyywwG", "wwyywwG", "GCwwwCe", ".eeeev."),
    "misterio": (".PyyPPPP.", "PyyPPwPPi", "PyyPPPPPi", "PPyyPPwPi", ".iiiiiii."),
    "musica": (".owwwwo.", "oowoowob", "owwowwob", "owwowwob", ".bbbbbb."),
}
## Who goes first, and then whoever is on top.
FALL = ("noticiero", "munequitos", "pelota", "novela", "musica", "misterio", "cocina", "peces", "pelicula")
## The stack from the deck up; what is lost is taken out and the rest sinks.
STACK = (("novela",), ("pelicula", "peces"), ("cocina", "misterio"), ("musica", "pelota"), ("munequitos", "noticiero"))
BULTOS = (48, 40)
## The stack's foot: the first column right of its middle, and the row its line closes on.
STACK_AT = (24, 38)


## How far each row of the stack goes over to the side it leans to, by how many rows there are, from the deck up: the
## first beat, and the second.
OVER = {5: ((0, 1, 3, 5, 7), (0, 1, 3, 6, 9)), 4: ((0, 1, 3, 6), (0, 1, 4, 8)), 3: ((0, 2, 5), (0, 2, 7)),
        2: ((0, 4), (0, 5)), 1: ((0,), (1,))}
## The two aerials of the news, from its top left corner: bare wire, for with a line round them they are ears. They
## stand, and they swing out as it goes.
AERIALS = {0: ((3, -2, 0, -6), (4, -2, 7, -6)), 1: ((3, -2, 2, -7), (4, -2, 9, -5)),
           -1: ((3, -2, -2, -5), (4, -2, 5, -7))}


def bundle(name):
    rows = BUNDLES[name]
    image = canvas(len(rows[0]), len(rows))
    stamp(image, rows, 0, 0)
    return image


def tilted(image, side, steps=1):
    """A bundle going over to `side`: `steps` pixels lower at that end of it."""
    if not side:
        return image
    out = canvas(image.width, image.height + steps)
    for x in range(image.width):
        along = x if side > 0 else image.width - 1 - x
        low = along * (steps + 1) // image.width
        for y in range(image.height):
            out.set(x, y + low, image.get(x, y))
    return out


def rows_left(left):
    """The stack with `left` bundles: what has gone is out, and the rest has come down."""
    gone = FALL[:9 - left]
    return [row for row in ([name for name in row if name not in gone] for row in STACK) if row]


def stack(left=9, side=0, beat=0):
    """The stack in its cell, straight (side 0) or leaning."""
    image, foot, wires = canvas(*BULTOS), STACK_AT[1], ()
    rows = rows_left(left)
    for level, row in enumerate(rows):
        pictures = [bundle(name) for name in row]
        wide, tall = sum(p.width for p in pictures), max(p.height for p in pictures)
        x = STACK_AT[0] - wide // 2 + side * OVER[len(rows)][beat][level]
        for name, picture in zip(row, pictures):
            top = foot - picture.height
            # The last ones left have nothing under them to go over: they stand on one edge.
            steps = 3 if len(rows) == 1 else 1 if level else 0
            up = steps if len(rows) == 1 and side else 0
            over(image, tilted(picture, side if steps else 0, steps), x, top - up)
            if name == "noticiero":
                wires = [(x + x0, top + y0, x + x1, top + y1) for x0, y0, x1, y1 in AERIALS[side]]
            x += picture.width
        foot -= tall
    outline(image, LINE)
    for wire in wires:
        line(image, *wire, LINE)
    return image


## The rope that holds it, light between two dark lines, down to the planks on both sides: its knot, and how far out.
KNOT = (".TTT.", "TT5TT", "T5B5T", ".TTT.")
ROPE_OUT = 12


def tied(left=9):
    """The stack with a rope over it, made fast to the planks at both sides: twice and crossed in front while it is
    tall, once and close over the top when little is left, or there would be more rope than bundles."""
    image, rows = stack(left), rows_left(left)
    foot, middle = STACK_AT[1] - 1, STACK_AT[0]
    # Tall, it is held by the shoulders: over the top row the rope would cross a smile and a screen.
    under = rows[:4] if len(rows) == 5 or len(rows[-1]) > 1 else rows[:3]
    crown = [bundle(name) for name in under[-1]]
    west = middle - sum(p.width for p in crown) // 2
    east = west + sum(p.width for p in crown) - 1
    top = foot + 1 - sum(max(bundle(name).height for name in row) for row in under)
    rope, twice = canvas(*BULTOS), len(rows) > 3
    if twice:
        line(rope, west + 1, top, middle + ROPE_OUT - 1, foot, "T")
        line(rope, east - 1, top, middle - ROPE_OUT, foot, "T")
    else:
        half = sum(bundle(name).width for name in rows[-1]) // 2 + 1
        high = foot - sum(max(bundle(name).height for name in row) for row in rows)
        points = [(middle - half - 4, foot), (middle - half, high + 1), (middle - half + 1, high),
                  (middle + half - 2, high), (middle + half - 1, high + 1)]
        for start, end in zip(points, points[1:] + [(middle + half + 3, foot)]):
            line(rope, *start, *end, "T")
    for x in range(BULTOS[0]):
        for y in range(BULTOS[1]):
            if rope.alpha(x, y):
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    if not rope.alpha(x + dx, y + dy):
                        # Where it lies on the bundles its edge is brown; the dark line is for the outside.
                        dot(image, x + dx, y + dy, "b" if key_at(image, x + dx, y + dy) not in "." + LINE else LINE)
    over(image, rope)
    if not twice:
        return over(image, outline(_knot(), LINE), east - 3, foot - 5)
    cross = max((y for y in range(top, foot) if rope.alpha(middle, y) or rope.alpha(middle - 1, y)), default=top)
    return over(image, outline(_knot(), "b"), middle - 4, cross - 2)


def _knot():
    knot = canvas(7, 6)
    stamp(knot, KNOT, 1, 1)
    return knot


## Overboard: a cell for each, in the order they fall, two beats one under the other. Its point is the first column
## right of the middle and the first wet row.
FLOTA = (24, 20)
FLOTA_AT = (12, 14)
FOAM = ("wCxwwCC.xCwwC.CwwCx.CCww", "CwwC.xCwwC.CCwx.wwCC.Cww")


def afloat(name, beat):
    """A bundle that has gone over: a pixel lower on the second beat, behind a line of foam that stays."""
    image, picture = canvas(*FLOTA), bundle(name)
    x0, water = FLOTA_AT[0] - picture.width // 2, FLOTA_AT[1]
    top = water - picture.height + 1 + beat
    over(image, picture, x0, top)
    outline(image, LINE)
    if name == "noticiero":
        for ax, ay, bx, by in AERIALS[beat]:
            line(image, x0 + ax, top + ay, x0 + bx, top + by, LINE)
    rect(image, 0, water, image.width, image.height - water, ".")
    for x in range(x0 - 1, x0 + picture.width + 1):
        inside = min(x - x0 + 1, x0 + picture.width - x)
        for down in range(1, 4):
            if inside >= 2 * down - (x % 3 == 0):
                dot(image, x, water + down, "J")
        key = FOAM[beat][x]
        dot(image, x, water, key if key != "." else "M")
    return image


# ---- the message and the line ------------------------------------------------------------------------

## A sheet folded into a dart: its nose is on the side of whoever it is for. Drawn to the west; the second beat is a
## breath of air under it.
RECADO = (16, 12)
DARTS = ((
    ".............nn.",
    "..........nnnwn.",
    ".......nnnwwwn..",
    "....nnnwwwwwwn..",
    ".nnnwwwwwwwCn...",
    "nwwwwwwwwsCCn...",
    ".nnnwwwssCCn....",
    "....nnnaCCCn....",
    "......nnaCn.....",
    ".......nnnn.....",
), (
    "............nnn.",
    ".........nnnwwn.",
    ".....nnnnwwwwn..",
    ".nnnnwwwwwwwCn..",
    "nwwwwwwwwwsCn...",
    ".nnnwwwwssCCn...",
    "....nnnsaCCn....",
    ".....nnnaCCn....",
    "........nnnn....",
))


def recado(beat):
    image = canvas(*RECADO)
    stamp(image, DARTS[beat], 0, 10 - len(DARTS[beat]))
    return image


## The line between the two: strokes of a heel in the sand, each with the sand it threw up on its right. In strokes it
## is a line on the ground; whole, it is a rope or a pole.
RAYA = (6, 50)
STROKE, GAP = 6, 2


def raya():
    image = canvas(*RAYA)
    for y in range(RAYA[1]):
        stroke, along = divmod(y, STROKE + GAP)
        if along >= STROKE:
            continue
        x = 1 + stroke % 2
        end = along in (0, STROKE - 1)
        dot(image, x, y, "." if end else "6")
        dot(image, x + 1, y, "6" if end else "B")
        dot(image, x + 2, y, "6")
        dot(image, x + 3, y, "." if along == 0 else "W")
    return image


# ---- the briefcase -----------------------------------------------------------------------------------

## Its cell: it stands on the middle, column 12, and its line closes on row 28.
MALETIN = (24, 30)
CASE_FOOT = 28
CLOSED = (
    ".....nnnnnn.....",
    "....nbbbbbbn....",
    "....nbnnnnbn....",
    ".nnnnnnnnnnnnnn.",
    "n3ttttttttttt3bn",
    "nt33333333333bbn",
    "n33y3333333y3bbn",
    "nbbybbbbbbbybbbn",
    "n33y3333333y3bbn",
    "n333333333333bbn",
    "n33333333333bbbn",
    "nb3bbbbbbbbbbbpn",
    ".nnnnnnnnnnnnnn.",
)
## The lid off its catches by a finger, with nothing but dark in between.
AJAR = (
    ".....nnnnnn.....",
    "....nbbbbbbn....",
    "....nbnnnnbn....",
    ".nnnnnnnnnnnnnn.",
    "n3ttttttttttt3bn",
    "nt33333333333bbn",
    "nb3b3333333b3bbn",
    "nppppppppppppppn",
    "nnnnnnnnnnnnnnnn",
    "n33y3333333y3bbn",
    "n33y33333333ybbn",
    "n33333333333bbbn",
    "nb3bbbbbbbbbbbpn",
    ".nnnnnnnnnnnnnn.",
)
## Open: the lid thrown back with its lining, and the near half.
OPEN_LID = (
    ".nnnnnnnnnnnnnn.",
    "nt333333333333bn",
    "n3EEEEEEEEEEFFbn",
    "n3EEEEEEEEEFFFbn",
    "n3aaaaaaaaaaaabn",
    "n3FFFFFFFFFFFabn",
    "n3nnnnnnnnnnnnbn",
    "n3nnnnnnnnnnnnbn",
)
OPEN_NEAR = (
    "nnnnnnnnnnnnnnnn",
    "n33y3333333y3bbn",
    "n33y3333333y3bbn",
    "n333333333333bbn",
    "n33333333333bbbn",
    "nb3bbbbbbbbbbbpn",
    ".nnnnnnnnnnnnnn.",
)
## The lobster of the bag's icon, in its colours, from the front and with its eyes over the edge.
LOBSTER = (
    "nnn.nnn",
    "nwwnwwn",
    "nwnonwn",
    "nnoTonn",
    "noTToor",
    "noToorr",
    "nooorrr",
)
CLAW = (".n..n", "nonon", "nonon", "nooTn", "noron", ".non.")


def feeler(image, points):
    """One of its two aerials, orange with its own dark line."""
    wire = canvas(image.width, image.height)
    for start, end in zip(points, points[1:]):
        line(wire, *start, *end, "o")
    return over(image, outline(wire, LINE))


def maletin(which):
    """"closed", "jumps" (off the deck, the lid a finger open), "feelers" (somebody has begun to look) and "looks" with
    `looks_2` (the lobster, its feelers one way and the other); "empty", on the next beach, when she has been paid."""
    image = canvas(*MALETIN)
    if which == "closed":
        stamp(image, CLOSED, 4, CASE_FOOT + 1 - len(CLOSED))
    elif which == "jumps":
        stamp(image, AJAR, 4, CASE_FOOT - 2 - len(AJAR))
    elif which == "feelers":
        top = CASE_FOOT + 1 - len(AJAR)
        feeler(image, ((8, top + 7), (7, top - 3), (4, top - 7), (2, top - 6), (1, top - 3)))
        feeler(image, ((15, top + 7), (16, top - 3), (19, top - 7), (21, top - 6), (22, top - 3)))
        stamp(image, AJAR[7:], 4, top + 7)
        stamp(image, AJAR[:7], 4, top)
    else:
        near, beat = CASE_FOOT + 1 - len(OPEN_NEAR), which == "looks_2"
        stamp(image, OPEN_LID, 4, near - len(OPEN_LID))
        if which == "empty":
            stamp(image, OPEN_NEAR, 4, near)
            return image
        for side in (0, 1):
            points = ((10, 5), (8, 12), (5, 15)) + (((3, 15), (1, 11)) if beat == side else ((2, 17),))
            feeler(image, [(23 - x if side else x, near - up) for x, up in points])
        stamp(image, LOBSTER, 8, near - len(LOBSTER))
        for x, rows in ((3, CLAW), (15, tuple(row[::-1] for row in CLAW))):
            stamp(image, rows, x, near + 1 - len(CLAW))
        stamp(image, OPEN_NEAR, 4, near)
    return image


MALETINES = ("closed", "jumps", "feelers", "looks", "looks_2", "empty")

# ---- the sheets --------------------------------------------------------------------------------------

## The rows of bultos.png: straight, tied, and leaning west and east, two beats each; nine bundles at the left, one at
## the right.
ROWS = (("straight", 0, 0), ("tied", 0, 0), ("west", -1, 0), ("west", -1, 1), ("east", 1, 0), ("east", 1, 1))


def tonga(left=9, how="straight", beat=0):
    """The stack as one of its rows has it."""
    return tied(left) if how == "tied" else stack(left, {"straight": 0, "west": -1, "east": 1}[how], beat)


def sheet_of(rows):
    """Cells of one size, row by row, on one sheet."""
    wide, tall = rows[0][0].width, rows[0][0].height
    image = canvas(wide * max(map(len, rows)), tall * len(rows))
    for y, row in enumerate(rows):
        for x, picture in enumerate(row):
            over(image, picture, x * wide, y * tall)
    return image


def sheets():
    kit.write(sheet_of([[tonga(left, how, beat) for left in range(9, 0, -1)] for how, _side, beat in ROWS]), "bultos")
    kit.write(sheet_of([[afloat(name, beat) for name in FALL] for beat in (0, 1)]), "bultos_flota")
    kit.write(sheet_of([[maletin(which) for which in MALETINES]]), "maletin")
    kit.write(sheet_of([[recado(beat) for beat in (0, 1)]]), "recado")
    kit.write(raya(), "raya")


## What names and plays the five sheets in the game, for balsa.frames_file: one file for each of the three who bring
## something. The number in a name is how many bundles are left. A structure's animation has six frames at most
## (`ArtTuning.max_unique_frames`), so each number has its own.
CELLS = {"bultos": BULTOS, "bultos_flota": FLOTA, "maletin": MALETIN, "recado": RECADO, "raya": RAYA}


def look(name, sheet, cells, seconds=1.0):
    """An animation over these (column, row) of a sheet, each up for `seconds`."""
    wide, tall = CELLS[sheet]
    return name, sheet, tuple((column * wide, row * tall, wide, tall) for column, row in cells), 1 / seconds


def frame_files():
    stack_looks = [look(f"{how}_{left}", "bultos", [(9 - left, row) for row in rows], 0.4 if len(rows) > 1 else 1.0)
                   for how, rows in (("straight", (0,)), ("tied", (1,)), ("west", (2, 3)), ("east", (4, 5)))
                   for left in range(9, 0, -1)]
    gone = [look(f"afloat_{left}", "bultos_flota", ((8 - left, 0), (8 - left, 1)), felo.FLOAT_S)
            for left in range(8, -1, -1)]
    case = [look("closed", "maletin", ((0, 0),)), look("jumps", "maletin", ((1, 0), (0, 0)) * 2, 0.1),
            look("feelers", "maletin", ((2, 0),)), look("lobster", "maletin", ((3, 0), (4, 0)), 0.35),
            look("empty", "maletin", ((5, 0),))]
    for name, looks in (("bultos", stack_looks + gone), ("maletin", case),
                        ("los_ex", [look("recado", "recado", ((0, 0), (1, 0)), 0.5), look("raya", "raya", ((0, 0),))])):
        # It jumps twice, and there it stops: the one of more than one cell that does not go round.
        text = balsa.frames_file(looks).replace('"loop": true,\n"name": &"jumps"', '"loop": false,\n"name": &"jumps"')
        (DATA / f"{name}_frames.tres").write_text(text, encoding="utf-8", newline="\n")


# ---- aboard ------------------------------------------------------------------------------------------

SEATS, LAST_SEAT, BOAT_LAST_SEAT = pasajeros.SEATS, pasajeros.LAST_SEAT, pasajeros.BOAT_LAST_SEAT
## The north corners, west and east, for the exes with companions aboard: each stays on the side of his seat. A boat's
## are nearer, as its hull closes in.
CORNERS, BOAT_CORNERS = (LAST_SEAT, pasajeros.CORNER), ((-13, -18), pasajeros.BOAT_CORNER)
## The foot of what is in the middle and at the bow, from the deck's centre.
STACK_FOOT, CASE_AT = (0, -4), (0, -8)
## And with whoever brought it in a boat's bow, behind it: lower, or it hides his face.
STACK_FOOT_LOW, CASE_AT_LOW = (0, 8), (0, 0)
## With either aboard the riders start as with the pig, on both sides of what is there.
STARTS = animales.STARTS
## How far the message's lowest row ends over a point: over whoever sits, and over a rider on his feet, whose head is
## higher (2 px over its anchor, `BodyLook.head_anchor_y`).
OVER_SEAT, OVER_RIDER = 22, 28
## Where a rider's paper would lie on the hat of an ex who sits out at the north of the deck, it hangs beside it: on the
## raft no further out than this from the middle. A boat's bow brings the hats in over the riders: there it is between
## the two, a little to the side of whoever carries it, or beyond the hat for a rider out there, and it never comes
## lower than this over the middle of the deck.
CLEAR_RAFT, CLEAR_BOAT, LEAN_BOAT, OVER_BOW = 17, 28, 4, 36


def seats_of(name, companions, boat=False):
    """Where each of theirs sits, and to which side they look (0: to us)."""
    if name != "exes":
        last = BOAT_LAST_SEAT if boat else LAST_SEAT
        return ((name, SEATS[companions] if companions < 2 else last, 0),)
    if companions == 0:
        return (("la_ex", SEATS[0], -1), ("el_ex", SEATS[1], 1))
    west, east = BOAT_CORNERS if boat else CORNERS
    if companions == 1:
        return (("la_ex", SEATS[1], 1), ("el_ex", west, -1))
    return (("la_ex", west, -1), ("el_ex", east, 1))


def put_stack(image, x, y, picture):
    """The stack with its foot's middle at x, y."""
    return over(image, picture, x - STACK_AT[0], y - STACK_AT[1])


def put_case(image, x, y, which="closed"):
    return over(image, maletin(which), x - MALETIN[0] // 2, y - CASE_FOOT)


def put_paper(image, x, y, side, rise, beat=0):
    """The message with its lowest row `rise` px over x, y and its nose to the west (-1) or the east (1)."""
    picture = recado(beat)
    return over(image, mirrored(picture) if side > 0 else picture, x - 8, y - rise - 10)


def deck(image, centre, name, riders=1, companions=(), chair=False, load=None, case="closed", beat=0, fitted=True,
         boat="", hears="", crew=None, leaks=()):
    """The raft at sea (or the sheet `boat` of one) with `name` ("exes" for the two) and what they bring aboard, in the
    game's order: the deck and its things, they, what they bring, the companions, the open `leaks`, the riders. `hears`
    is who has just been told something kind."""
    cx, cy = centre
    if boat:
        over(image, felo._strip(f"structures/{boat}", 0, 96), cx - 48, cy - 40)
    else:
        animales.deck(image, cx, cy, None, (), (), "sillon" if chair else "", fitted)
    seats = seats_of(name, len(companions), bool(boat))
    low = seats[0][1] == BOAT_LAST_SEAT
    stack_foot, case_at = (STACK_FOOT_LOW, CASE_AT_LOW) if low else (STACK_FOOT, CASE_AT)
    for who, (x, y), side in sorted(seats, key=lambda seat: seat[1][1]):
        cell = kit.pose(somebody(who), "crouch") if not side else acting(who, "oye" if hears == who else "aparte",
                                                                          "side", beat)
        pasajeros.put_cell(image, mirrored(cell) if side < 0 else cell, cx + x, cy + y)
    if name == "paquete":
        put_stack(image, cx + stack_foot[0], cy + stack_foot[1], load or tonga())
    for who, (x, y) in sorted(zip(companions, SEATS), key=lambda pair: pair[1][1]):
        pasajeros.put_cell(image, kit.pose(kit.somebody(who), "crouch"), cx + x, cy + y)
    starts = STARTS if name in ("paquete", "civil") else pasajeros.STARTS
    crew = crew if crew is not None else [(kit.pose(who), at) for who, at in zip(animales.crew()[:riders], starts)]
    crew = sorted(crew, key=lambda pair: pair[1][1])
    # The briefcase goes over whoever stands behind it, and under everybody else.
    behind = [pair for pair in crew if name == "civil" and pair[1][1] <= case_at[1]]
    for cell, (x, y) in behind:
        pasajeros.put_cell(image, cell, cx + x, cy + y)
    if name == "civil":
        put_case(image, cx + case_at[0], cy + case_at[1], case)
    for x, y in leaks:
        over(image, felo._strip("fx/leak_spurt", 1, 9), cx + x - 4, cy + y - 12)
        felo._drop(image, cx + x, cy + y)
    for cell, (x, y) in crew[len(behind):]:
        pasajeros.put_cell(image, cell, cx + x, cy + y)
    return image


def over_a_rider(x, y, companions=0, boat=False):
    """Where the paper of a rider at x, y hangs, from the deck's middle, its lowest row the second: over them, or clear
    of the hat of an ex who sits out on their side."""
    side = -1 if x < 0 else 1
    corner = (BOAT_CORNERS if boat else CORNERS)[side > 0]
    if corner not in [seat for _who, seat, _side in seats_of("exes", companions, boat)]:
        return x, y - OVER_RIDER
    if boat:
        return side * (LEAN_BOAT if abs(x) <= CLEAR_BOAT // 2 else CLEAR_BOAT), min(y - OVER_RIDER, -OVER_BOW)
    return side * min(abs(x), CLEAR_RAFT), y - OVER_RIDER


def message(image, centre, paper, companions=0, at=(0, 0), beat=0, boat=False):
    """The message over whoever has it: "la_ex" or "el_ex" in their seats, or the rider `at` a place of the deck, who
    takes it "to_him" or "to_her". It is drawn with the HUD, so neither the night nor the fog dims it."""
    where = {who: seat for who, seat, _side in seats_of("exes", companions, boat)}
    goal = where["el_ex" if paper in ("la_ex", "to_him") else "la_ex"]
    if paper in where:
        x, low = where[paper][0], where[paper][1] - OVER_SEAT
    else:
        x, low = over_a_rider(*at, companions, boat)
    return put_paper(image, centre[0] + x, centre[1] + low, 1 if goal[0] > x else -1, 0, beat)


PANEL, MIDDLE = (124, 98), (62, 66)
## The two leaks (`CrossingLeaks.DECK_SPOTS`) whose jets and drops what they bring would hide, from the deck's centre.
LEAKS = ((-8, 8), (8, 8))


def panel(name, hour="day", paper="", at=pasajeros.STARTS[0], **how):
    image = deck(kit.ground("sea", *PANEL), MIDDLE, name, **how)
    if hour != "day":
        image = kit.at_hour(image, hour)
    if hour == "night":
        felo.dark(image, [(*MIDDLE, 96)])
    if paper:
        message(image, MIDDLE, paper, len(how.get("companions", ())), at, how.get("beat", 0), bool(how.get("boat")))
    return image


def board_aboard():
    """The deck with each of them: the stack with a player alone, straight, leaning and tied, and with everybody and
    Felo's chair; a message said, carried and heard, and the exes in every pair of seats; the same message with her and
    with each of two riders in a boat; the briefcase; the boats; each at night and in fog; and the leaks seen over all
    of it."""
    blue, rowing = pasajeros.player(), [(pasajeros.rower(animales.BLUE, -1), (-18, -4))]
    two = [(kit.pose(blue, "side"), (-12, 0)), (kit.pose(animales.crew()[1]), (14, 1))]
    rows = [
        [panel("paquete", crew=rowing, fitted=False),
         panel("paquete", load=stack(9, 1, 1), crew=rowing, fitted=False),
         panel("paquete", load=tied(9), crew=rowing, fitted=False)],
        [panel("paquete", riders=4, companions=("papo",), chair=True),
         panel("paquete", riders=4, companions=("papo", "dayana", "tito"), chair=True, load=stack(8, -1, 1)),
         panel("paquete", riders=4, companions=("papo",), chair=True, load=stack(5, 1, 1))],
        [panel("exes", crew=rowing, fitted=False, paper="la_ex"),
         panel("exes", crew=[(kit.pose(blue, "side", 2), (0, 0))], fitted=False, paper="to_him", at=(0, 0), beat=1),
         panel("exes", crew=[(kit.pose(blue, "side"), (12, 0))], fitted=False, hears="el_ex")],
        [panel("exes", riders=4, companions=("papo",), chair=True, paper="to_him"),
         panel("exes", riders=4, companions=("papo", "dayana"), chair=True, paper="el_ex"),
         panel("exes", companions=("papo", "dayana"), paper="to_her", at=(20, 0),
               crew=[(mirrored(kit.pose(blue, "side")), (20, 0))])],
        [panel("exes", companions=("papo", "dayana"), boat="bote_familia_deck", paper=paper, at=at, crew=two)
         for paper, at in (("la_ex", (0, 0)), ("to_him", two[0][1]), ("to_him", two[1][1]))],
        [panel("civil", crew=rowing, fitted=False),
         panel("civil", riders=4, companions=("papo",), chair=True, case="jumps"),
         panel("civil", riders=2, companions=("papo", "dayana"), chair=True, case="looks")],
        [panel("paquete", riders=2, boat="boat_deck"),
         panel("paquete", riders=2, companions=("papo", "dayana"), boat="bote_familia_deck", load=stack(9, -1, 1)),
         panel("civil", riders=1, boat="bote_remos_deck")],
        [panel("paquete", "night", riders=4, companions=("papo",), chair=True, load=stack(9, -1, 1)),
         panel("exes", "night", riders=2, chair=True, paper="to_him"),
         panel("civil", "night", riders=2, chair=True, case="looks")],
        [panel("paquete", "fog", riders=4, companions=("papo",), chair=True, load=stack(9, -1, 1)),
         panel("exes", "fog", riders=2, chair=True, paper="la_ex"),
         panel("civil", "fog", riders=2, chair=True, case="jumps")],
        [panel("paquete", crew=rowing, fitted=False, leaks=LEAKS),
         panel("paquete", companions=("papo", "dayana"), boat="bote_familia_deck", load=stack(9, 1, 1), crew=rowing,
               leaks=LEAKS),
         panel("civil", crew=rowing, fitted=False, leaks=LEAKS)],
    ]
    board = kit.stacked([kit.side_by_side(row, 2) for row in rows], 2)
    kit.write(kit.scaled(board, 4), "pasito_a_bordo", kit.BOARDS)


# ---- on the ground -----------------------------------------------------------------------------------

## From his point, with him at the right of what he sits by: the stack at his far side, the briefcase when he is up.
STACK_BESIDE, CASE_BESIDE = 18, 15
## The exes: how far each is drawn from the point of the first of their two cells, and the line between them, whose
## cell starts this far up from their row.
SHE_AT, HE_AT, RAYA_AT = -1, 17, (5, -34)


def put_line(image, x, y, side):
    """The line in the sand, half way between the two; it lies under everything."""
    left = x + (RAYA_AT[0] if side > 0 else -RAYA_AT[0] - RAYA[0])
    return over(image, raya(), left, y + RAYA_AT[1])


def waiting(image, x, y, side, name, up=False, beat=0, with_line=True):
    """One of them (or the two "exes") at x, y, at the right (1) or the left (-1) of what they sit by; `up` when the
    arrow points their way."""
    shade_at = pasajeros.ground_shade
    if name == "exes":
        if with_line:
            put_line(image, x, y, side)
        for who, dx, looks in (("la_ex", SHE_AT, -1), ("el_ex", HE_AT, 1)):
            shade_at(image, x + side * dx, y)
            cell = acting(who, "brazos" if up else "espalda", "side", beat)
            pasajeros.put_cell(image, cell if side * looks > 0 else mirrored(cell), x + side * dx, y)
        return image
    if name == "paquete":
        shade_at(image, x + side * STACK_BESIDE, y, (23, 5))
        put_stack(image, x + side * STACK_BESIDE, y, tonga())
    if name == "civil":
        shade_at(image, x + side * CASE_BESIDE, y)
        put_case(image, x + side * CASE_BESIDE, y, "jumps" if beat else "closed")
    shade_at(image, x, y)
    cell = kit.pose(somebody(name)) if up else acting(name, "aguanta" if name == "paquete" else "abraza", "down", beat)
    pasajeros.put_cell(image, cell if side > 0 else mirrored(cell), x, y)
    return image


def by_the_arrow(image, origin, side, name, up, spot="across", right=None, beat=0, with_line=True):
    """Everything there is at a fork, as pasajeros.by_the_arrow has it, with one of these."""
    x, y, away = pasajeros.place(origin, side, spot)
    right = (away > 0) == up if right is None else right
    if name == "exes" and with_line:
        put_line(image, x, y, away)
    if y < origin[1]:
        waiting(image, x, y, away, name, up, beat, False)
    amarillo.put_post(image, origin, right, 0)
    lata.hang(image, origin, right)
    amarillo.beside(image, origin, side, "down", kit.pose(amarillo.man(), "down"))
    if y >= origin[1]:
        waiting(image, x, y, away, name, up, beat, False)
    return image


def fork(name, side, up, spot="across", hour="day", beat=0, under="beach"):
    image = kit.ground(under, 150, 70)
    away = -side if spot == "across" else side
    origin = (75 - away * (17 if spot == "across" else 38), 46)
    by_the_arrow(image, origin, side, name, up, spot, None, beat)
    if hour == "night":
        image = amarillo.by_night(image, [pasajeros.circle_of(origin, side, spot)],
                                  [amarillo.lantern_circle(origin, side)])
        return amarillo.put_lantern(image, origin, side, "lit")
    return kit.at_hour(image, hour) if hour != "day" else image


NAMES = ("paquete", "exes", "civil")


def board_arrow():
    """The three at the fork: sitting and up across from El amarillo, on both sides; beyond him; at night; in fog; and
    the line on other grounds."""
    rows = [[fork(name, side, up, spot, hour, beat) for name in NAMES] for up, spot, hour, side, beat in (
        (False, "across", "day", -1, 0), (True, "across", "day", 1, 0), (False, "beyond", "day", 1, 1),
        (True, "beyond", "day", -1, 1), (False, "across", "night", -1, 0), (False, "across", "fog", 1, 1))]
    rows.append([fork("exes", -1, False, under=under) for under in ("mud", "shingle", "rock")])
    kit.write(kit.scaled(kit.stacked([kit.side_by_side(row, 1) for row in rows], 1), 3), "pasito_flecha", kit.BOARDS)


## What each one lays at the feet of whoever rode with him: a good trip, a fair one.
PAYS = {"paquete": (("coco",) * 3, ("coco",)), "exes": (("nevera_cerrada", "coco", "coco"), ("coco", "coco")),
        "civil": (("mango", "mango", "lobster"), ("mango", "lobster"))}


def landed(name, players, laid, left=9, missing=False, beat=0, hour="day"):
    """The next beach: `players` in a row, the first with the passenger in the next cell and what he owes at his feet.
    The tide has taken the line; with somebody missing nobody paints it, and everybody sits."""
    image = kit.ground("beach", 150, 66)
    x, y = 58, 40
    for index, sheet in reversed(list(enumerate(players))):
        at = (x, y) if not index else (x - 16 * index, y + (4 if index % 2 else 0))
        pasajeros.ground_shade(image, *at)
        pasajeros.put_cell(image, kit.pose(sheet), *at)
    if name == "exes":
        waiting(image, x + (25 if missing else 17), y, 1, name, not missing, 0 if missing else beat, False)
    elif name == "paquete":
        pasajeros.ground_shade(image, x + 16 + STACK_BESIDE, y, (23, 5))
        put_stack(image, x + 16 + STACK_BESIDE, y, tonga(left))
    if name != "exes":
        pasajeros.ground_shade(image, x + 16, y)
        still = "callao" if name == "paquete" else "sit"
        cell = acting(name, still, "down") if missing else kit.pose(somebody(name))
        pasajeros.put_cell(image, cell, x + 16, y)
    if name == "civil":
        pasajeros.ground_shade(image, x + 16 + CASE_BESIDE, y)
        put_case(image, x + 16 + CASE_BESIDE, y, "closed" if missing else "empty")
    for item, (dx, dy) in zip(laid, pasajeros.AT_FEET):
        pasajeros.laid(image, item, x + dx, y + dy)
    if hour == "night":
        return amarillo.by_night(image, [(x, y - 6, amarillo.SIGHT_PX)])
    return image


def board_beach():
    """The next beach: a good trip alone, a fair one with four, the first at night, and with somebody missing."""
    four = animales.crew()
    rows = [[landed(name, four[:1], PAYS[name][0]) for name in NAMES],
            [landed(name, four, PAYS[name][1], 7, beat=1) for name in NAMES],
            [landed(name, four[:1], PAYS[name][0], hour="night") for name in NAMES],
            [landed(name, four[:2], PAYS[name][0], missing=True) for name in NAMES]]
    kit.write(kit.scaled(kit.stacked([kit.side_by_side(row, 1) for row in rows], 1), 3), "pasito_playa", kit.BOARDS)


# ---- who they are ------------------------------------------------------------------------------------

def in_water(cell):
    """A swimmer's cell down to the water line, with the head at the height of whoever stands beside it."""
    return over(canvas(32, 32), kit.cut(cell, 0, 0, 32, 20), 0, 8)


def board_who():
    """Each one's poses and gestures; then the four by day, at night and in fog with those they could be taken for."""
    rows = []
    for name in WHO:
        sheet = somebody(name)
        cells = [kit.pose(pasajeros.player()), kit.pose(sheet), kit.pose(sheet, "side"), kit.pose(sheet, "up"),
                 kit.pose(sheet, "side", 2), kit.pose(sheet, "crouch"), kit.pose(sheet, "swim")]
        cells[-1] = in_water(cells[-1])
        for gesture in GESTURES_OF[name][:1 if name == "civil" else 4]:
            facing = "down" if name in ("paquete", "civil") else "side"
            frames = (0, 1) if gesture in ("aguanta", "abraza", "espalda") else (0,)
            cells += [acting(name, gesture, facing, index) for index in frames]
        if name == "paquete":
            cells[-1] = in_water(cells[-1])
        row = kit.ground("beach", 12 * 32, 36)
        for index, cell in enumerate(cells):
            if name == "civil" and index > 6:
                put_case(row, index * 32 + 16 + CASE_BESIDE, 29, "jumps" if index > 7 else "closed")
            over(row, cell, index * 32, 2)
        rows.append(row)
    likely = [kit.pose(somebody(name)) for name in WHO] + [kit.pose(pasajeros.somebody("puerco")),
                                                          kit.pose(pasajeros.somebody("sabe"))]
    likely += [kit.pose(kit.somebody(name)) for name in ("ramon", "garrido", "turista")]
    likely += [kit.pose(amarillo.man()), kit.pose(pasajeros.player("yellow", "hair_0")),
               kit.pose(kit.somebody("papo"))]
    for under, hour in (("beach", "day"), ("rock", "night"), ("beach", "fog")):
        row = kit.ground(under, 12 * 32, 36)
        for index, cell in enumerate(likely):
            over(row, cell, index * 32, 2)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    kit.write(kit.scaled(kit.stacked(rows, 1), 4), "pasito_quien", kit.BOARDS)


def board_from_the_sea():
    """The courier and the inspector beside their own cells of vecinos.png: at sea, on the sand and on the deck."""
    cells = png.read_png(kit.SHEETS / "vecinos.png")
    rows = []
    for hour in ("day", "night", "fog"):
        row = kit.ground("sea", 260, 52)
        for index, (name, top) in enumerate((("paquete", 48), ("civil", 144))):
            left = index * 130
            over(row, kit.cut(cells, 0, top, 64, 48), left, 2)
            over(row, kit.pose(somebody(name)), left + 62, 14)
            over(row, kit.pose(somebody(name), "crouch"), left + 92, 14)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    kit.write(kit.scaled(kit.stacked(rows, 1), 5), "pasito_del_mar", kit.BOARDS)


# ---- what they bring, large --------------------------------------------------------------------------

def board_stack():
    """Every cell of bultos.png on the sea, four times its size."""
    rows = []
    for how, _side, beat in ROWS:
        row = kit.ground("sea", 9 * 41, 41)
        for index, left in enumerate(range(9, 0, -1)):
            over(row, tonga(left, how, beat), index * 41 - 4, 0)
        rows.append(row)
    kit.write(kit.scaled(kit.stacked(rows, 1), 4), "pasito_tonga", kit.BOARDS)


def fallen(image, name, x, y, seconds):
    """A bundle `seconds` after it went over at x, y: the splash first, and then it falls astern with the sea."""
    if seconds < 0.2:
        return over(image, felo._strip("sea/salpicon", 2, 48), x - 24, y - 31)
    top = y + round(felo.ASTERN * seconds) - FLOTA_AT[1]
    return over(image, afloat(name, int(seconds / felo.FLOAT_S) % 2), x - FLOTA_AT[0], top)


def board_overboard():
    """The nine afloat, by day, at night and in fog; the news going over, the splash first; and who swims."""
    rows = []
    for hour in ("day", "night", "fog"):
        row = kit.ground("sea", 9 * 26, 42)
        for index, name in enumerate(FALL):
            for beat in (0, 1):
                over(row, afloat(name, beat), index * 26 + 1, beat * 21)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    strip = kit.scaled(kit.stacked(rows, 1), 5)
    panels = []
    for side, seconds, left in ((1, 0.1, 8), (1, 0.5, 8), (-1, 0.7, 7)):
        image = kit.ground("sea", 194, 98)
        centre = (90 - 14 * (side < 0) * -1, 60)
        deck(image, centre, "paquete", 2, ("papo",), True, tonga(left))
        fallen(image, FALL[8 - left], centre[0] + side * felo.OVERBOARD[0], centre[1] + felo.OVERBOARD[1], seconds)
        panels.append(image)
    # And when the raft breaks: who swims after the riders and the companions, with nothing of what they brought.
    broken = []
    for names, companions in ((("paquete",), ()), (("la_ex", "el_ex"), ("papo",)), (("civil",), ())):
        image, (cx, cy) = kit.ground("sea", 194, 70), (66, 40)
        over(image, felo._strip("structures/raft", 2, 96), cx - 48, cy - 32)
        for sheet, (x, _y) in zip(animales.crew()[:2], pasajeros.STARTS):
            animales.swimmer(image, sheet, cx + x, cy)
        swimmers = [kit.somebody(who) for who in companions] + [somebody(name) for name in names]
        for index, sheet in enumerate(swimmers):
            animales.swimmer(image, sheet, cx + pasajeros.SWIM_AT + pasajeros.SWIM_STEP * index, cy)
        broken.append(image)
    rows = [strip] + [kit.scaled(kit.side_by_side(row, 1), 2) for row in (panels, broken)]
    kit.write(kit.stacked(rows, 4), "pasito_al_agua", kit.BOARDS)


def board_paper():
    """The message over a seat, over heads with and without a hat, on both sides; the game's other papers; by day,
    at night and in fog; and large."""
    hats = ("hair_1", "hair_4", "hair_cap", "hair_yarey", "hair_espendru")
    others = [png.read_png(kit.ART / "items" / f"{name}.png") for name in ("carta_de_caridad", "bottle_note")]
    rows = []
    for hour in ("day", "night", "fog"):
        row = kit.ground("sea", 292, 46)
        over(row, kit.cut(png.read_png(kit.SHEETS / "vecinos.png"), 40, 157, 12, 15), 252, 25)
        for index, (name, side) in enumerate((("la_ex", -1), ("el_ex", 1))):
            cell = acting(name, "aparte", "side")
            pasajeros.put_cell(row, mirrored(cell) if side < 0 else cell, 20 + index * 34, 40)
        for index, hair in enumerate(hats):
            pasajeros.put_cell(row, kit.pose(kit.person(hair=hair)), 90 + index * 32, 40)
        over(row, kit.cut(png.read_png(kit.SHEETS / "rumbo_papel.png"), 0, 0, 30, 32), 228, 8)
        for index, picture in enumerate(others):
            over(row, picture, 268, 6 + index * 19)
        row = kit.at_hour(row, hour) if hour != "day" else row
        for index in (0, 1):
            put_paper(row, 20 + index * 34, 40, -1 if index else 1, OVER_SEAT, index)
        for index in range(len(hats)):
            put_paper(row, 90 + index * 32, 40, 1 if index % 2 else -1, OVER_RIDER, index % 2)
        rows.append(row)
    large = kit.ground("sea", 146, 16)
    for index in range(4):
        put_paper(large, 22 + index * 34, 13, 1 if index > 1 else -1, 0, index % 2)
    kit.write(kit.stacked([kit.scaled(large, 10), kit.scaled(kit.stacked(rows, 1), 5)], 4), "pasito_recado", kit.BOARDS)


def board_case():
    """The six cells of the briefcase, eight times their size and on three hours beside a person; the game's lobster."""
    large = kit.ground("planks", 6 * 27 + 20, 32)
    for index, which in enumerate(MALETINES):
        over(large, maletin(which), 2 + index * 27, 1)
    over(large, png.read_png(kit.ART / "items" / "lobster.png"), 164, 13)
    rows = []
    for hour in ("day", "night", "fog"):
        row = kit.ground("planks", 182, 32)
        over(row, kit.pose(pasajeros.player()), -4, 1)
        for index, which in enumerate(MALETINES):
            over(row, maletin(which), 26 + index * 26, 1)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    kit.write(kit.scaled(kit.stacked([large] + rows, 1), 8), "pasito_maletin", kit.BOARDS)


# ---- whole screens -----------------------------------------------------------------------------------

def shore(place_of, name, up, right, players, hour="day", beat=0, says=()):
    """A 640x360 screen of a fork, as pasajeros.shore makes one, with one of these waiting there."""
    island, post = place_of["island"].copy(), place_of["post"]
    if name == "exes":
        # The line lies on the ground, so the raft's site goes over it, as pasajeros.reef lays it.
        x, y, away = pasajeros.place(post, -1, place_of["spot"])
        put_line(island, x, y, away)
        over(island, felo._strip("structures/raft_site", 0, 96), 188, 877)
    by_the_arrow(island, post, -1, name, up, place_of["spot"], right, beat, with_line=False)
    for sheet, pose, x, y in sorted(players, key=lambda player: player[3]):
        pasajeros.ground_shade(island, x, y)
        pasajeros.put_cell(island, kit.pose(sheet, pose), x, y)
    left, top = place_of["corner"]
    view = kit.cut(island, left, top, 640, 360)
    captured = kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES
    if hour == "night":
        seen = [(x, y - 6, amarillo.SIGHT_PX) for _sheet, _pose, x, y in players[:1]]
        view = amarillo.by_night(view, seen + [pasajeros.circle_of(post, -1, place_of["spot"])],
                                 [amarillo.lantern_circle(post, -1)], (left, top))
        amarillo.put_lantern(view, (post[0] - left, post[1] - top), -1, "lit")
    shot = png.read_png(captured / f"{place_of['frame']}_frame.png")
    for x, y, w, h in place_of["hud"] + (place_of["night"] if hour == "night" else ()):
        over(view, kit.cut(shot, x, y, w, h), x, y)
    for draw, text, x, y in says:
        draw(view, text, x - left, y - top)
    return view


def at_sea(hour, name, row="", press="", at=(0, 0), words="", seat=None, sound="", paper="", **how):
    """A 640x360 screen in the middle of a crossing, on animales.py's capture. `row`: the notice under the bar.
    `press`: the prompt of the rider `at` this place of the deck. `words`: what whoever sits at `seat` says. `sound`:
    the row of the written sounds, in their window at the lower left. `paper`: who has the message."""
    shot = png.read_png(kit.CAPTURES / "sea_leak.png")
    view, (cx, cy) = shot.copy(), felo.RAFT_AT
    for x, y, width, height, by in animales.SEA_WIPED:
        over(view, kit.cut(shot, x + by, y, width, height), x, y)
    over(view, kit.cut(shot, 186, 192, 6, 12), 250, 192)
    deck(view, (cx, cy), name, **how)
    if hour != "day":
        view = kit.at_hour(view, hour)
    if hour == "night":
        felo.dark(view, [(cx, cy, 96)])
    for capture, pieces in felo.NIGHT_HUD if hour == "night" else animales.SEA_HUD:
        whole = png.read_png(kit.CAPTURES / f"{capture}.png")
        for x, y, width, height in pieces:
            over(view, kit.cut(whole, x, y, width, height), x, y)
    if row:
        lines = balsa.rows_of(row, 40 * 6)
        wide = max(map(balsa.width, lines)) + 8
        balsa.plate(view, 320 - wide // 2, animales.ROW_TOP, wide, len(lines) * balsa.ROW)
        for index, text in enumerate(lines):
            balsa.written(view, text, 320 - balsa.width(text) // 2, animales.ROW_TOP + index * balsa.ROW)
    if paper:
        message(view, (cx, cy), paper, len(how.get("companions", ())), at, how.get("beat", 0))
    if words and press:
        # CallWindows.place: the words stand clear of the prompt, on the side of the seat (here the east).
        after = cx + at[0] + (balsa.width(f"{balsa.KEY} {press}") + 18) // 2 + 1
        pasajeros.said_at_sea(view, words, (max(seat[0], after + 8 - cx), seat[1]))
    elif words:
        pasajeros.said_at_sea(view, words, seat)
    if press:
        balsa.prompt(view, f"{balsa.KEY} {press}", cx + at[0], cy + at[1] + animales.PROMPT_TOP)
    if sound:
        balsa.plate(view, 4, 346, balsa.width(sound) + 8, balsa.ROW)
        balsa.written(view, sound, 8, 346)
    return view


def screens():
    """The exes by the arrow; the stack in the middle of a crossing; the message at night; the briefcase."""
    isle, blue = pasajeros.reef(), pasajeros.player()
    post = isle["post"]
    x, y, _away = pasajeros.place(post, -1, "across")
    calls = shore(isle, "exes", False, False, [(blue, "up", 262, 952)], says=(
        (balsa.said, "¿Hay puesto? Dos. Y que no sean juntos.", x + SHE_AT, y - pasajeros.WORDS_OVER),))
    turned = shore(isle, "exes", True, True, [(blue, "up", 202, 910)], says=(
        (pasajeros.turning, "[E] Cambiar el rumbo", *post),
        (balsa.said, "¡Por ahí! ¡Dile que recoja lo de ella!", x + HE_AT, y - pasajeros.WORDS_OVER)))
    kit.write(kit.scaled(kit.stacked([calls, turned]), 2), "pasito_pantalla_ex", kit.BOARDS)

    busy = [(kit.pose(blue, "side"), (-13, -3))]
    leans = at_sea("day", "paquete", "La tonga se ladea si remas mucho pa' un lao. ¡Enderézala, que se cae!",
                   "Enderezar los bultos", busy[0][1], "¡Se ladeó la tonga! ¡Enderézala, que se me va la semana!",
                   SEATS[1], "Crujido", companions=("papo",), chair=True, load=stack(9, 1, 1), crew=busy)
    four = [(pasajeros.rower(animales.BLUE, -1), (-18, -4))]
    four += [(kit.pose(who), at) for who, at in zip(animales.crew()[1:], STARTS[1:])]
    held = at_sea("night", "paquete", words="¡Otra vez! ¡Esto era una novela, no una de acción!", seat=LAST_SEAT,
                  sound="Crujido", companions=("papo", "dayana"), chair=True, load=stack(8, -1, 1), crew=four)
    kit.write(kit.scaled(kit.stacked([leans, held]), 2), "pasito_pantalla_tonga", kit.BOARDS)

    hat = kit.person(hair="hair_yarey", cloth=kit.PLAYERS["blue"])
    waits = at_sea("night", "exes", "Párate al lao de quien habló y después al lao del otro: así llega el recao.",
                   words="Dile que ronca.", seat=SEATS[0], chair=True, paper="la_ex", crew=[(kit.pose(hat), (2, -2))])
    carried = at_sea("night", "exes", at=(2, -2), chair=True, paper="to_him", beat=1,
                     crew=[(kit.pose(hat, "side"), (2, -2))])
    kit.write(kit.scaled(kit.stacked([waits, carried]), 2), "pasito_pantalla_recado", kit.BOARDS)

    beside = [(kit.pose(blue, "side"), (-8, -13))]
    opens = at_sea("day", "civil", press="Mirar en el maletín", at=beside[0][1], sound="Arañazos",
                   companions=("papo",), chair=True, case="feelers", crew=beside)
    looks = at_sea("day", "civil", words="¡No es lo que parece! Es una prueba. La llevo al archivo.", seat=SEATS[1],
                   companions=("papo",), chair=True, case="looks", crew=beside)
    kit.write(kit.scaled(kit.stacked([opens, looks]), 2), "pasito_pantalla_maletin", kit.BOARDS)


def check():
    """What breaks the art rules in anything of this file."""
    found = []
    for how, _side, beat in ROWS:
        for left in range(1, 10):
            found += kit.problems(tonga(left, how, beat), (LINE,), f"bultos {how} {beat} {left}")
    # Afloat they are cut by the water; the furrow lies in the sand. Neither has a line there, on purpose.
    for name in FALL:
        for beat in (0, 1):
            dry = kit.cut(afloat(name, beat), 0, 0, FLOTA[0], FLOTA_AT[1] + 1)
            rect(dry, 0, FLOTA_AT[1], FLOTA[0], 1, LINE)
            found += kit.problems(dry, (LINE,), f"bultos_flota {name} {beat}")
    for which in MALETINES:
        found += kit.problems(maletin(which), (LINE,), f"maletin {which}")
    for beat in (0, 1):
        found += kit.problems(recado(beat), (LINE,), f"recado {beat}")
    for name in WHO:
        sheet = somebody(name)
        for row in range(sheet.height // kit.CELL):
            for column in range(sheet.width // kit.CELL):
                cell = kit.cut(sheet, column * 32, row * 32, 32, 32)
                found += kit.problems(cell, ("k",), f"{name} {column},{row}")
    for (gesture, facing), frames in pasajeros.acts(GESTURES).items():
        for name in (who for who, theirs in GESTURES_OF.items() if gesture in theirs):
            for index in range(len(frames)):
                found += kit.problems(acting(name, gesture, facing, index), ("k",), f"{name} {gesture} {index}")
    return found


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    files()
    sheets()
    frame_files()
    board_who()
    board_from_the_sea()
    board_arrow()
    board_stack()
    board_overboard()
    board_paper()
    board_case()
    board_aboard()
    board_beach()
    screens()
    found = check()
    for problem in found:
        print(problem, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
