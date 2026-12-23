"""Paints the three passengers of `hay-puesto`, the bride who laughs and the party box, and where each one stands.

docs/v2/art/hay-puesto.md says what each picture is for. Run as `python3 -I docs/v2/art/painters/pasajeros.py`;
it writes

- docs/v2/art/sheets/people/: three heads, three sets of clothes and a rope, from people_pasajeros.json, each with
  its .tres;
- docs/v2/art/sheets/cajita.png: the box's icon, 16x16;
- docs/v2/art/data/: the three look files, and the bride's own with the one line she gains;
- docs/v2/art/boards/pasajeros_*.png.

What they do with their hands is no sheet: gestures_pasajeros.txt is written as tools/art/gestures.txt is, and the
boards put it together as the game's GesturePainter does. The pig is another painter's (animales.py).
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
import png  # noqa: E402
import things  # noqa: E402
from paint import RGBA, mirrored, over, rect  # noqa: E402

PEOPLE = kit.SHEETS / "people"
DATA = kit.OUT / "data"
RECIPE = kit.HERE / "people_pasajeros.json"
GESTURES = kit.HERE / "gestures_pasajeros.txt"

# ---- who they are ------------------------------------------------------------------------------------

## What each one is put together from. The groom has the body, the skin and the four cloth tones of `balsero_novio`:
## he is that man, some hours later. The bride is the game's own, whole.
WHO = {
    "puerco": {"body": "body_man", "skin": 1, "outfit": "outfit_del_puerco", "hair": "hair_del_puerco",
               "item": "item_soga_puerco", "cloth": ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")},
    "sabe": {"body": "body_man", "skin": 0, "outfit": "outfit_que_sabe", "hair": "hair_que_sabe",
             "cloth": ("#5b6ee1", "#3f3f74", "#222034", "#000000")},
    "novio": {"body": "body_man", "skin": 2, "outfit": "outfit_traje_fugao", "hair": "hair_novio_fugao",
              "cloth": ("#595652", "#323c39", "#222034", "#000000")},
    "novia": {"body": "body_woman", "skin": 1, "outfit": "outfit_novia", "hair": "hair_novia",
              "cloth": ("#ffffff", "#cbdbfc", "#9badb7", "#595652")},
}
MEN = ("puerco", "sabe", "novio")
## The gestures each one's look file keeps: his own first, then the game's. `crouch` is the frame between sitting and
## standing, `sit` how he waits when somebody is missing, and the groom's `run` and `row` take him to the oar.
GESTURES_OF = {"puerco": ("arrima", "crouch"), "sabe": ("catedra", "crouch", "sit"),
               "novio": ("disimula", "crouch", "sit", "look", "run", "row"), "novia": ("rie",)}
## Each man's way of sitting on the ground: his gesture and the way it faces.
SITS = {"puerco": ("arrima", "down"), "sabe": ("catedra", "side"), "novio": ("disimula", "up")}


def somebody(name):
    return kit.person(folder=PEOPLE, **WHO[name])


def _lay(out, sheet, cell, rows, by):
    source = kit.cut(sheet, cell[0] * kit.CELL, cell[1] * kit.CELL, kit.CELL, kit.CELL)
    for y in rows:
        for x in range(kit.CELL):
            if source.alpha(x, y) and 0 <= x + by[0] < kit.CELL and 0 <= y + by[1] < kit.CELL:
                out.set(x + by[0], y + by[1], source.get(x, y))


def _top(sheet, column, row):
    cell = kit.cut(sheet, column * kit.CELL, row * kit.CELL, kit.CELL, kit.CELL)
    return min(y for y in range(kit.CELL) for x in range(kit.CELL) if cell.alpha(x, y))


def frame_on(name, frame):
    """A frame of a gesture on one of them, as GesturePainter lays it on a grown figure: legs, torso, what he carries,
    head and hair, and the arms drawn anew. In a crouched cell the head is lower, and so is where it is cut."""
    who = WHO[name]
    clothed = kit.person(who["body"], who["skin"], who["outfit"], cloth=kit.CLOTH, folder=PEOPLE)
    column, row = frame.source
    low = max(_top(clothed, column, row) - _top(clothed, 0, row), 0) if column >= 6 else 0
    torso, legs = 18 + low, 25 + (3 if low else 0)
    head = frame.head_from or frame.source
    out = png.blank(kit.CELL, kit.CELL)
    _lay(out, clothed, frame.legs_from or frame.source, range(legs, 32), frame.legs)
    for gap in range(frame.torso[1], frame.legs[1]):
        _lay(out, clothed, frame.source, range(legs - 1, legs), (frame.torso[0], gap + 1))
    _lay(out, clothed, frame.source, range(torso, legs), frame.torso)
    for gap in range(frame.head[1], frame.torso[1]):
        _lay(out, clothed, frame.source, range(torso, torso + 1), (frame.torso[0], gap))
    if who.get("item"):
        _lay(out, kit.part(who["item"], PEOPLE), frame.source, range(32), frame.torso)
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    skin = [ramps.get(x, who["skin"])[:3] + (255,) for x in range(4)]
    face = png.blank(kit.CELL, kit.CELL)
    _lay(face, clothed, head, range(torso), (0, 0))
    if frame.eyes_shut and head[1] < 2:
        for x in ((13, 14, 17, 18), (18, 19))[head[1]]:
            for y, colour in enumerate((skin[1], RGBA["k"], skin[1])):
                face.set(x, 14 + low + y, colour)
    _lay(face, kit.part(who["hair"], PEOPLE), head, range(32), (0, 0))
    if frame.head_flip:
        face = mirrored(face)
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update(zip("WXYZ", skin))
    for key, at in zip("1234", ((13, 22), (15, 22), (14, 22), (12, 22))):
        colours[key] = clothed.get(*at)
    if not frame.behind:
        _lay(out, face, (0, 0), range(32), frame.head)
    for (x, y), key in frame.pixels.items():
        out.set(x, y, colours[key])
    if frame.behind:
        _lay(out, face, (0, 0), range(32), frame.head)
    return kit._swap(out, {png.parse_colour(a)[:3]: png.parse_colour(b)[:3] for a, b in zip(kit.CLOTH, who["cloth"])})


def acts(path=GESTURES):
    """(gesture, facing) -> its frames' recipe."""
    made = gestures.settle(gestures.parse(pathlib.Path(path).read_text(encoding="utf-8")))
    return {(g.name, g.facing): g.frames for g in made}


def acting(name, gesture, facing, frame=0):
    """A frame of one of theirs or, if they have no such gesture, of the game's."""
    own = acts()
    recipe = own if (gesture, facing) in own else acts(kit.ROOT / "tools" / "art" / "gestures.txt")
    return frame_on(name, recipe[gesture, facing][frame])


def sitting(name, frame=0):
    return acting(name, *SITS[name], frame)


# ---- their files -------------------------------------------------------------------------------------

## Every part's two names and its layer: clothes 1, head 2, what is held 3.
PARTS = (
    ("outfit_del_puerco", "Camiseta y pantalón de campo", "Undershirt and field trousers", 1),
    ("hair_del_puerco", "Sombrero del dueño del puerco", "The pig owner's straw hat", 2),
    ("item_soga_puerco", "Soga del puerco", "The pig's rope", 3),
    ("outfit_que_sabe", "Chaqueta azul con botones", "Blue jacket with buttons", 1),
    ("hair_que_sabe", "Gorra de capitán, dos tallas más", "Captain's cap, two sizes up", 2),
    ("outfit_traje_fugao", "Traje alquilado con flor", "Rented suit with a flower", 1),
    ("hair_novio_fugao", "Peinado de boda, ya sin gomina", "Wedding hair, gel all gone", 2),
)


def look_file(name):
    """scenes/npc/looks/pasajero_<name>.tres, ready to copy."""
    who, ramp = WHO[name], []
    for text in who["cloth"]:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(text)[:3]] + ["1"]
    names = ", ".join(f'&"{gesture}"' for gesture in GESTURES_OF[name])
    return "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        f'[sub_resource type="Resource" id="Look_pasajero_{name}"]', 'script = ExtResource("2_player_look")',
        f'id = &"pasajero_{name}"', f'body_id = &"{who["body"]}"', f"skin_row = {who['skin']}",
        f'outfit_id = &"{who["outfit"]}"', f'hair_id = &"{who["hair"]}"']
        + ([f'item_id = &"{who["item"]}"'] if who.get("item") else []) + [
        "", "[resource]", 'script = ExtResource("1_look")', f'look = SubResource("Look_pasajero_{name}")',
        f"clothing = PackedColorArray({', '.join(ramp)})", f"gestures = Array[StringName]([{names}])", ""])


def files():
    DATA.mkdir(parents=True, exist_ok=True)
    for name in MEN:
        (DATA / f"pasajero_{name}.tres").write_text(look_file(name), encoding="utf-8", newline="\n")
    # The bride's file is the game's, whole, with one line more at its end.
    bride = (kit.LOOKS / "balsera_novia.tres").read_text(encoding="utf-8").rstrip("\n")
    if "\ngestures = " not in bride:
        bride += '\ngestures = Array[StringName]([&"rie"])'
    (DATA / "balsera_novia.tres").write_text(bride + "\n", encoding="utf-8", newline="\n")
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(amarillo.part_file(*entry), encoding="utf-8", newline="\n")


# ---- the party box -----------------------------------------------------------------------------------

## White cardboard with its lid thrown back: at the left the slice of cake, pink on top and between its layers, with a
## cherry that comes up over the lid; at the right one croquette with blunt ends, leaning on the lid; in front of both
## the macaroni salad, with bits of ham and pepper, and then the rim and the front of the box, where the grease has
## come through. The rows keep one free all round, as every icon's: the line round it stays inside 14x14
## (tools/art/items.py refuses more).
CAJITA = """
..............
...r..........
..mmm.wwwww...
.mmwmmwwwt66..
.mmmmmCwt666B.
.TTTTTCt666BC.
.mmmmmt666BCs.
.TTTTTs6BBSWs.
.SWSGSWSGSWRS.
.wwwwwwwwwwww.
.sCCCCCCCCCCs.
.wwSZwwwwwwCC.
.CSSZSCCCCCCs.
..............
"""


def cajita():
    return things.icon(things.grid(CAJITA))


# ---- beside the arrow --------------------------------------------------------------------------------

## His point from the post's, with El amarillo on the other side of it (cells of 16 px, out from the post, and up)...
ACROSS = (32, 0)
## ... and, where that side has no room, beyond El amarillo on his own: a row up, three cells out and 8 px more.
BEYOND = (56, -16)
## The pig's cell from his owner's point, with the owner at the right of the post; at the left all of it is mirrored.
## Lying it is drawn first, and the arm over it; standing it goes over him, and hides the end of the rope.
PIG_LIES, PIG_STANDS = (2, 8 - 27), (-1, 9 - 27)
## The night's circle of the lantern while somebody waits: its middle from the post towards him, and up; how far it
## reaches. Everything the lantern shows alone is in it too.
CIRCLE = {"across": (12, -10, 60), "beyond": (36, -12, 60)}


def ground_shade(image, x, y, size=(12, 7)):
    """The game's own shadow under what stands or lies at x, y."""
    felo.shade(image, x, y, size)


def seated(image, x, y, side, name, beat=0, pig=True):
    """One of the three on the ground at x, y, at the right (1) or the left (-1) of what he sits by."""
    him = sitting(name, beat)
    if name == "puerco" and pig:
        ground_shade(image, x + side * 18, y, (23, 5))
    ground_shade(image, x, y)
    if name == "puerco" and pig:
        lie_down(image, x, y, side, beat)
    return over(image, him if side > 0 else mirrored(him), x - 16, y - 27)


def pig_at(image, x, y, side, offset, picture):
    left = x + offset[0] if side > 0 else x - offset[0] - animales.PIG[0]
    return over(image, mirrored(picture) if side > 0 else picture, left, y + offset[1])


def lie_down(image, x, y, side, beat=0):
    return pig_at(image, x, y, side, PIG_LIES, PIGS[beat])


def standing(image, x, y, side, name, beat=0, figure=None):
    """One of the three on his feet at x, y; the pig up with him."""
    him = figure or kit.pose(somebody(name), "down")
    if name == "puerco":
        ground_shade(image, x + side * 15, y + 1, (23, 5))
    ground_shade(image, x, y)
    over(image, him if side > 0 else mirrored(him), x - 16, y - 27)
    if name == "puerco":
        pig_at(image, x, y, side, PIG_STANDS, PIGS[2 + beat])
    return image


PIGS = animales.pigs()


def place(origin, side, spot):
    """Where he is, with El amarillo on `side` of the post: "across" from him or "beyond" him; and which way his things
    lie, 1 to the right."""
    away = -side if spot == "across" else side
    dx, dy = ACROSS if spot == "across" else BEYOND
    return origin[0] + away * dx, origin[1] + dy, away


def by_the_arrow(image, origin, side, name, up, spot="across", right=None, beat=0, tin=True, sheet=0, yellow=None):
    """Everything there is at a fork: the post with its paper and the small tin, El amarillo on `side` with his lantern,
    and `name` where he waits, up when the arrow points his way."""
    x, y, away = place(origin, side, spot)
    if right is None:
        right = (away > 0) == up

    def him():
        (standing if up else seated)(image, x, y, away, name, beat)
    if y < origin[1]:
        him()
    amarillo.put_post(image, origin, right, sheet)
    if tin:
        lata.hang(image, origin, right)
    amarillo.beside(image, origin, side, "down", yellow or kit.pose(amarillo.man(), "down"))
    if y >= origin[1]:
        him()
    return image


def circle_of(origin, side, spot):
    dx, up, reach = CIRCLE[spot]
    towards = -side if spot == "across" else side
    return origin[0] + towards * dx, origin[1] + up, reach


def fork(name, side, up, spot="across", hour="day", beat=0, under="beach", right=None, size=(150, 66)):
    """A panel of the fork; by night the lantern is all the light there is."""
    image = kit.ground(under, *size)
    x, _y, away = place((0, 0), side, spot)
    middle = away * 11 if spot == "across" else away * 33
    origin = (size[0] // 2 - middle, 44)
    by_the_arrow(image, origin, side, name, up, spot, right, beat)
    if hour == "night":
        # The lantern's own pool of light stays where it is: only what the night leaves clear grows.
        image = amarillo.by_night(image, [circle_of(origin, side, spot)], [amarillo.lantern_circle(origin, side)])
        return amarillo.put_lantern(image, origin, side, "lit")
    return kit.at_hour(image, hour) if hour != "day" else image


# ---- aboard ------------------------------------------------------------------------------------------

## The deck's two north corners, east and west, from its centre: the groom rows there, on the side that is rowed. A
## boat's hull closes in towards its bow, so there they are nearer.
CORNER, BOAT_CORNER = (33, -12), (13, -18)
## The companions' seats from the deck's centre, in the order they fill. He takes the first or the second if one is
## free; with both taken he sits further out than the third and the fourth, where four riders hide a face: in the
## raft's north-west corner, or in a boat's bow.
SEATS = animales.SEATS
LAST_SEAT, BOAT_LAST_SEAT = (-33, -12), (0, -20)
## Where the riders stand as the crossing opens, without the pig and with him.
STARTS, STARTS_WITH_PIG = ((-12, 0), (-4, 0), (4, 0), (12, 0)), animales.STARTS
## In the water: the first swimmer from the deck's centre, and how far apart.
SWIM_AT, SWIM_STEP = 44, 14


def rower(who, side):
    """Player `who` (a dict for animales.acting) rowing to the west (-1) or the east (1), first frame."""
    cell = animales.acting(who, "row", "side")
    return mirrored(cell) if side < 0 else cell


def deck(image, centre, name, riders=1, companions=(), chair=False, row=0, fitted=True, frame=0, pig=0, boat=""):
    """The raft at sea (or the sheet `boat` of one) with `name` aboard. `row` is the side the first rider rows on (0:
    nobody does); the groom is then at the oar and not in his seat."""
    cx, cy = centre
    corner = BOAT_CORNER if boat else CORNER
    starts = STARTS_WITH_PIG if name == "puerco" else STARTS
    seated_ones = [(kit.pose(kit.somebody(who), "crouch"), at) for who, at in zip(companions, SEATS)]
    rowing = row and name == "novio"
    if not rowing:
        last = BOAT_LAST_SEAT if boat else LAST_SEAT
        at = SEATS[len(companions)] if len(companions) < 2 else last
        seated_ones.append((kit.pose(somebody(name), "crouch"), at))
    crew = [(kit.pose(who), at) for who, at in zip(animales.crew()[:riders], starts)]
    if row:
        at = (-14 if name == "puerco" else -18) if row < 0 else (14 if name == "puerco" else 18), -4
        crew[0] = (rower(animales.BLUE, row), at)
    behind = [(mirrored(cell) if row < 0 else cell, (row * corner[0], corner[1]))
              for cell in ([acting(name, "row", "side", frame)] if rowing else [])]
    # What is drawn goes in the game's own order: the deck and its things, whoever sits, the groom, the pig, riders.
    if boat:
        over(image, felo._strip(f"structures/{boat}", 0, 96), cx - 48, cy - 40)
    else:
        animales.deck(image, cx, cy, None, (), (), "sillon" if chair else "", fitted)
    for cell, (x, y) in behind:
        put_cell(image, cell, cx + x, cy + y)
    for cell, (x, y) in sorted(seated_ones, key=lambda pair: pair[1][1]):
        put_cell(image, cell, cx + x, cy + y)
    if name == "puerco":
        over(image, PIGS[pig], cx + animales.AT_SEA[0], cy + animales.AT_SEA[1])
    for cell, (x, y) in sorted(crew, key=lambda pair: pair[1][1]):
        put_cell(image, cell, cx + x, cy + y)
    return image


def put_cell(image, cell, x, y):
    return over(image, cell, x - 16, y - 27)


def in_the_water(image, centre, name, riders=2, companions=()):
    """After the raft breaks: the riders where they stood, the companions beside them, and he after them."""
    cx, cy = centre
    kit_raft = felo._strip("structures/raft", 2, 96)
    over(image, kit_raft, cx - 48, cy - 32)
    for sheet, (x, _y) in zip(animales.crew()[:riders], STARTS):
        animales.swimmer(image, sheet, cx + x, cy)
    swimmers = [kit.somebody(who) for who in companions] + [somebody(name)]
    for index, sheet in enumerate(swimmers):
        animales.swimmer(image, sheet, cx + SWIM_AT + SWIM_STEP * index, cy)
    if name == "puerco":
        dx, dy = animales.AFLOAT
        over(image, PIGS[8], cx + SWIM_AT + SWIM_STEP * (len(swimmers) - 1) + dx, cy + dy)
    return image


# ---- the next beach ----------------------------------------------------------------------------------

def laid(image, item, x, y):
    """A thing on the sand, as the game lays one."""
    picture = cajita() if item == "cajita" else png.read_png(kit.ART / "items" / f"{item}.png")
    felo.shade(image, x, y - 3, (12, 7))
    return over(image, picture, x - 8, y - 15)


## What each one lays at the feet of whoever rode with him: a good trip, a fair one (`npcs-dialogue`).
PAYS = {"puerco": (("well_cup", "mango"), ("mango",)), "sabe": (("compass", "coco", "coco"), ("coco",)),
        "novio": (("cajita", "cajita"), ("cajita",))}
## Where the things lie from that player's point: in front, clear of everybody's feet.
AT_FEET = ((-10, 17), (5, 19), (20, 17))


def landed(name, players, things_laid, missing=False, frame=0, size=(150, 62), hour="day"):
    """The next beach, two and a half seconds after landing: `players` stand in a row and the first one, in the middle,
    has him in the next cell, and what he owes at his feet. With somebody `missing` he sits, and nobody laughs."""
    image = kit.ground("beach", *size)
    x, y = 58, 38
    for index, sheet in reversed(list(enumerate(players))):
        at = (x, y) if not index else (x - 16 * index, y + (4 if index % 2 else 0))
        ground_shade(image, *at)
        put_cell(image, kit.pose(sheet), *at)
    if not missing:
        standing(image, x + 16, y, 1, name, frame % 2)
    elif name == "puerco":
        seated(image, x + 16, y, 1, name, frame % 2)
    else:
        ground_shade(image, x + 16, y)
        put_cell(image, acting(name, "sit", "down"), x + 16, y)
    if name == "novio":
        ground_shade(image, x + 32, y)
        put_cell(image, kit.pose(somebody("novia")) if missing else acting("novia", "rie", "down", frame), x + 32, y)
    for item, (dx, dy) in zip(things_laid, AT_FEET):
        laid(image, item, x + dx, y + dy)
    if hour == "night":
        return amarillo.by_night(image, [(x, y - 6, amarillo.SIGHT_PX)])
    return kit.at_hour(image, hour) if hour != "day" else image


# ---- the boards --------------------------------------------------------------------------------------

def line_of(cells, under="beach", hour="day", width=28):
    return amarillo.row(cells, under, hour, width)


def player(colour="blue", hair="hair_1", skin=1, body="body_man"):
    return kit.person(body, skin, hair=hair, cloth=kit.PLAYERS[colour])


def board_who():
    """Each one's poses and gestures; then the four at night and in fog with those who could be taken for them."""
    rows = []
    for name in WHO:
        sheet, one = somebody(name), player()
        cells = [kit.pose(one), kit.pose(sheet), kit.pose(sheet, "side"), kit.pose(sheet, "up"),
                 kit.pose(sheet, "down", 1), kit.pose(sheet, "side", 2), kit.pose(sheet, "crouch")]
        for gesture, facing in ((*SITS[name],),) if name in SITS else (("rie", "down"),):
            cells += [acting(name, gesture, facing, i) for i in range(len(acts()[gesture, facing]))]
        if name == "novio":
            cells += [acting(name, "row", "side", i) for i in range(2)]
        # The hat is wider from the side than a cell of the other rows.
        wide = 32 if len(cells) < 10 else 28
        rows.append(kit.cut(over(kit.ground("beach", 316, 40), line_of(cells, width=wide)), 0, 0, 316, 40))
    likely = [kit.pose(somebody(name)) for name in WHO] + [
        kit.pose(kit.somebody(name)) for name in ("balsero_novio", "ramon", "garrido", "tito")] + [
        kit.pose(amarillo.man()), kit.pose(player("yellow", "hair_0")), kit.pose(player())]
    for under, hour in (("beach", "day"), ("rock", "night"), ("beach", "fog")):
        rows.append(line_of(likely, under, hour))
    kit.write(kit.scaled(kit.stacked(rows, 1), 5), "pasajeros_quien", kit.BOARDS)


def board_arrow():
    """The three at the fork: sitting and up across from El amarillo, on both sides; beyond him; at night; in fog."""
    rows = []
    for up, spot, hour, side in ((False, "across", "day", -1), (True, "across", "day", 1), (False, "beyond", "day", 1),
                                 (True, "beyond", "day", -1), (False, "across", "night", -1),
                                 (True, "beyond", "night", 1), (False, "across", "fog", -1)):
        rows.append(kit.side_by_side([fork(name, side, up, spot, hour) for name in MEN], 1))
    kit.write(kit.scaled(kit.stacked(rows, 1), 3), "pasajeros_flecha", kit.BOARDS)


def board_aboard():
    """At sea: one rider with each of the three; the groom rowing on both sides, and with everybody aboard; four riders,
    companions, the chair and every fitting; the three boats; and after the raft breaks."""
    def panel(name, broken=False, **how):
        image, centre = kit.ground("sea", 132, 100), (66, 66)
        if broken:
            return in_the_water(image, (48, 56), name, **how)
        return deck(image, centre, name, **how)
    rows = [
        [panel("puerco", row=-1, fitted=False), panel("sabe", row=-1, fitted=False),
         panel("novio", fitted=False)],
        [panel("novio", row=-1, fitted=False), panel("novio", row=1, frame=1, fitted=False),
         panel("novio", row=1, riders=4, companions=("papo", "dayana"), chair=True)],
        [panel("puerco", riders=4, companions=("papo",), chair=True),
         panel("sabe", riders=4, companions=("papo", "dayana"), chair=True),
         panel("novio", riders=4, companions=("papo", "dayana", "tito"), chair=True)],
        [panel("puerco", riders=2, companions=("papo",), boat="boat_deck"),
         panel("sabe", riders=2, companions=("papo", "dayana"), boat="bote_familia_deck"),
         panel("novio", row=-1, boat="bote_remos_deck")],
        [panel("puerco", True), panel("sabe", True, companions=("papo",)), panel("novio", True, riders=4)],
    ]
    board = kit.stacked([kit.side_by_side(row, 2) for row in rows], 2)
    kit.write(kit.scaled(board, 4), "pasajeros_a_bordo", kit.BOARDS)


# The whole screens are laid on the captures of amarillo.py and balsa.py: a coast cay and a reef island, each with its
# arrow where the game put it, its raft's site and nobody on it. A place: the island's picture, the camera's corner,
# the post's point, the pieces of the captured HUD, and what is drawn on the bare island.

def coast():
    return {"island": amarillo.bare_island(), "frame": "coast_cay_plain_2", "corner": (0, 500), "post": (312, 680),
            "spot": "beyond", "hud": amarillo.HUD, "night": amarillo.HUD_NIGHT}


def reef():
    island = balsa.cleared(png.read_png(kit.CAPTURES / "reef_traps_plain_3.png"))
    over(island, felo._strip("structures/raft_site", 0, 96), 188, 877)
    return {"island": island, "frame": "reef_traps_plain_3", "corner": (0, 708), "post": (200, 888), "spot": "across",
            "hud": balsa.HUD, "night": ()}


def shore(place_of, name, up, right, players, hour="day", beat=0, says=()):
    """A 640x360 screen of a fork, seen by the first of `players` ((sheet, pose, x, y) each): El amarillo is at the
    left of both posts. `says` draws over the finished view."""
    island, post = place_of["island"].copy(), place_of["post"]
    standing_by = [(y, sheet, pose_name, x) for sheet, pose_name, x, y in players]
    for y, sheet, pose_name, x in sorted(standing_by, key=lambda row: row[0]):
        if y < post[1]:
            ground_shade(island, x, y)
            put_cell(island, kit.pose(sheet, pose_name), x, y)
    by_the_arrow(island, post, -1, name, up, place_of["spot"], right, beat)
    for y, sheet, pose_name, x in sorted(standing_by, key=lambda row: row[0]):
        if y >= post[1]:
            ground_shade(island, x, y)
            put_cell(island, kit.pose(sheet, pose_name), x, y)
    left, top = place_of["corner"]
    view = kit.cut(island, left, top, 640, 360)
    if hour == "fog":
        view = kit.at_hour(view, "fog")
    if hour == "night":
        seen = [(x, y - 6, amarillo.SIGHT_PX) for _sheet, _pose, x, y in players[:1]]
        view = amarillo.by_night(view, seen + [circle_of(post, -1, place_of["spot"])],
                                 [amarillo.lantern_circle(post, -1)], (left, top))
        amarillo.put_lantern(view, (post[0] - left, post[1] - top), -1, "lit")
    captured = kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES
    shot = png.read_png(captured / f"{place_of['frame']}_frame.png")
    for x, y, w, h in place_of["hud"] + (place_of["night"] if hour == "night" else ()):
        over(view, kit.cut(shot, x, y, w, h), x, y)
    for draw, text, x, y in says:
        draw(view, text, x - left, y - top)
    return view


def screens():
    """From the raft: the pig's man sits on a reef island and the man who knows is up on a coast cay; at night the
    groom sits on the cay, and the pig's man is up on the reef."""
    reef_isle, cay = reef(), coast()
    blue, red = player(), animales.crew()[1]
    at_reef, at_cay = (blue, "up", 236, 944), (blue, "up", 268, 744)
    for hour, names in (("day", ("puerco", "sabe")), ("night", ("puerco", "novio"))):
        first = shore(reef_isle, names[0], hour == "night", hour == "night", [at_reef], hour)
        second = shore(cay, names[1], hour == "day", hour == "night", [at_cay], hour)
        board = "pasajeros_pantalla_dia" if hour == "day" else "pasajeros_pantalla_noche"
        kit.write(kit.scaled(kit.stacked([first, second]), 2), board, kit.BOARDS)
    # Words and a prompt together: he sits down again as the arrow is turned away, and somebody has come to him. The
    # words' plate is 1 px over the prompt's, as CallWindows.place leaves it, and the prompt covers their tail.
    post, beside_him = reef_isle["post"], (blue, "up", 244, 908)
    x, y, _away = place(post, -1, "across")
    turned = shore(reef_isle, "puerco", False, False, [beside_him, (red, "side", 150, 852)], "day", 0, (
        (balsa.said, LONGEST, x, y - WORDS_OVER - balsa.ROW - 1 + balsa.TAIL),
        (press, "[E] Hablar con el del puerco", x, y)))
    post = cay["post"]
    x, y, _away = place(post, -1, "beyond")
    calls = shore(cay, "sabe", True, False, [(blue, "up", 268, 744), (red, "down", 330, 686)], "day", 0, (
        (turning, "[E] Cambiar el rumbo", *post),
        (balsa.said, "¡Por ahí! ¡Al fin alguien me oye!", x, y - WORDS_OVER)))
    kit.write(kit.scaled(kit.stacked([turned, calls]), 2), "pasajeros_pantalla_palabras", kit.BOARDS)


## How far over his point his words end, and the prompt of a press on him: the tallest hat ends 26 px over it.
WORDS_OVER = 28
## The longest line anybody shouts at the arrow.
LONGEST = "Na', nos sentamos. Él no tiene apuro: enero 'tá lejos."


def press(image, text, x, y):
    """The prompt of a press that is not held (no ring by the key), with its bottom WORDS_OVER px over his point."""
    wide, top = balsa.width(text) + 8, y - WORDS_OVER - balsa.ROW
    balsa.plate(image, x - wide // 2, top, wide, balsa.ROW)
    balsa.written(image, text, x - wide // 2 + 4, top)


## The post's own prompt: its top this far under its point, for over it there are now the board and two faces.
POST_PROMPT = 18


def turning(image, text, x, y):
    """The prompt of the arrow, which is held to turn it."""
    balsa.prompt(image, text, x, y + POST_PROMPT)


def board_beach():
    """The next beach: a good trip alone, a fair one with four, the same at night, and with somebody missing."""
    four = animales.crew()
    rows = [[landed(name, four[:1], PAYS[name][0]) for name in MEN],
            [landed(name, four, PAYS[name][1], frame=1) for name in MEN],
            [landed(name, four[:1], PAYS[name][0], frame=2, hour="night") for name in MEN],
            [landed(name, four[:2], PAYS[name][0], True) for name in MEN]]
    kit.write(kit.scaled(kit.stacked([kit.side_by_side(row, 1) for row in rows], 1), 3), "pasajeros_playa", kit.BOARDS)


def said_at_sea(view, text, seat):
    """Words from a seat on the deck, where the game puts them: under the vessel and out to the side he is on, 8 px back
    towards the middle (CallWindows.place_under)."""
    (cx, cy), west = felo.RAFT_AT, seat[0] < 0
    at, top = cx + seat[0], cy + 16 + balsa.TAIL
    lines = balsa.rows_of(text, balsa.WORDS_PX)
    wide = max(map(balsa.width, lines)) + 8
    left = at + 8 - wide if west else at - 8
    balsa.plate(view, left, top, wide, len(lines) * balsa.ROW)
    for index, line in enumerate(lines):
        balsa.written(view, line, left + 4 + (wide - 8 - balsa.width(line)) // 2, top + index * balsa.ROW)
    for step in range(balsa.TAIL):
        rect(view, at - 2 + step, top - 1 - step, 5 - 2 * step, 1, "n")
    return view


def screens_at_sea():
    """The groom rows with a player who is alone, and says so; and at night the man who knows calls a rock to four."""
    # At sea_leak's 250, 192 there is a scrap of somebody that at_sea leaves: a bit of sea from a wave further west.
    clean = kit.cut(png.read_png(kit.CAPTURES / "sea_leak.png"), 186, 192, 6, 12)
    rowing = mirrored(acting("novio", "row", "side"))
    papo, tania = (kit.pose(kit.somebody(who), "crouch") for who in ("papo", "tania"))
    crew = ((rowing, (-CORNER[0], CORNER[1])), (rower(animales.BLUE, -1), (-18, -4)))
    day = over(animales.at_sea("day", None, crew, (papo,)), clean, 250, 192)
    waltz = "¡Uno, dos! ¡Uno, dos! ¡El vals tenía un tres, y ahí fue que me perdí!"
    said_at_sea(day, waltz, (-CORNER[0], CORNER[1]))
    four = [(kit.pose(somebody("sabe"), "crouch"), LAST_SEAT)]
    four += [(kit.pose(who), at) for who, at in zip(animales.crew(), STARTS)]
    night = over(animales.at_sea("night", None, four, (papo, tania)), kit.at_hour(clean, "night"), 250, 192)
    said_at_sea(night, "¡Piedra por babor, seguro!", LAST_SEAT)
    kit.write(kit.scaled(kit.stacked([day, night]), 2), "pasajeros_pantalla_mar", kit.BOARDS)


def board_box():
    """The box big and small, on every ground it may lie on, beside other food; by night and in fog."""
    box = cajita()
    food = [png.read_png(kit.ART / "items" / f"{name}.png") for name in ("canned_food", "bistec_toronja", "fish_cooked",
                                                                          "periodico", "ration_book")]
    big = kit.scaled(kit.line_up([box], "beach", gap=4, margin=4, who=""), 10)
    rows = []
    for under, hour in (("beach", "day"), ("shingle", "day"), ("rock", "night"), ("beach", "fog")):
        image = kit.ground(under, 150, 34)
        put_cell(image, kit.pose(player()), 14, 30)
        for index, item in enumerate([box] + food):
            felo.shade(image, 40 + index * 20, 27, (12, 7))
            over(image, item, 32 + index * 20, 15)
        rows.append(kit.at_hour(image, hour) if hour != "day" else image)
    small = kit.scaled(kit.stacked(rows, 1), 5)
    kit.write(kit.side_by_side([big, small], 4), "pasajeros_cajita", kit.BOARDS)


def check():
    """What breaks the art rules in anything of this file."""
    found = kit.problems(cajita(), ("k",), "cajita")
    for name in MEN:
        sheet = somebody(name)
        for row in range(4):
            for column in range(sheet.width // kit.CELL):
                found += kit.problems(kit.cut(sheet, column * 32, row * 32, 32, 32), ("k",), f"{name} {column},{row}")
    for (gesture, facing), frames in acts().items():
        name = next(who for who, his in GESTURES_OF.items() if gesture in his)
        for index in range(len(frames)):
            found += kit.problems(acting(name, gesture, facing, index), ("k",), f"{gesture}_{facing} {index}")
    return found


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    kit.write(cajita(), "cajita")
    files()
    board_who()
    board_arrow()
    board_aboard()
    board_box()
    board_beach()
    screens()
    screens_at_sea()
    found = check()
    for problem in found:
        print(problem, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
