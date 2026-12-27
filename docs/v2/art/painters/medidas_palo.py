"""Paints what burns, or does not, in a hand and on the ground (ni-un-fosforo): docs/v2/art/ni-un-fosforo.md.

The people are the game's own: every body, hair and shirt is laid as LookComposer and GesturePainter lay them, with the
arms of gestures_medidas_palo.txt. Standard library only; the same run writes the same bytes.
"""
import math
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import venta  # noqa: E402
import gestures  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, key_at, line, mirrored, outline, over, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
CELL = kit.CELL

# ---- the bodies

## The four players as they come (characters/looks, by slot): body, skin row, clothes, hair and the slot's colour.
SLOTS = (("body_man", 2, "outfit_tee_shorts", "hair_0", kit.PLAYERS["blue"]),
         ("body_woman", 1, "outfit_tee_saya", "hair_6", kit.PLAYERS["red"]),
         ("body_man", 0, "outfit_tee_shorts", "hair_3", kit.PLAYERS["yellow"]),
         ("body_woman", 2, "outfit_tee_saya", "hair_2", kit.PLAYERS["green"]))
## The widest things a player may win for the head.
HATS = (("body_man", 1, "outfit_tee_shorts", "hair_yarey", kit.PLAYERS["blue"]),
        ("body_woman", 2, "outfit_tee_saya", "hair_espendru", kit.PLAYERS["yellow"]),
        ("body_man", 0, "outfit_tee_shorts", "hair_gorra_roja", kit.PLAYERS["green"]),
        ("body_woman", 0, "outfit_tee_saya", "hair_cinta_roja", kit.PLAYERS["red"]))
TOLD = {f"{g.name}_{g.facing}": g for g in gestures.settle(gestures.parse(
    (kit.ROOT / "tools" / "art" / "gestures.txt").read_text(encoding="utf-8")
    + (HERE / "gestures_medidas_palo.txt").read_text(encoding="utf-8")))}
ROWS = {"down": 0, "side": 1, "up": 2}
_kept = {}


def clothed(who):
    """The body in its clothes, with no hair."""
    if who not in _kept:
        body, skin, outfit, _hair, cloth = who
        _kept[who] = kit.person(body, skin, outfit, "", "", cloth)
    return _kept[who]


def _boy_row(y):
    """GesturePainter.boy_row: where the boy has a grown figure's row (-1: nowhere)."""
    return -1 if y in (19, 21, 23) else y + 3 - sum(1 for missing in (19, 21, 23) if y > missing)


def _boy_drawing(pixels, wet):
    """GesturePainter.boy_drawing."""
    body = {at: key for at, key in pixels.items() if key not in "xoOpfg"}
    top = min([y for _x, y in body] + [CELL])
    raised = any(y < 18 and not 10 <= x <= 21 for x, y in body)
    drop = 3 if top < 18 else 2
    rubbed, painted = {}, {}
    for (x, y), key in pixels.items():
        if wet:
            y += 3
        elif raised or key == "x":
            y = _boy_row(y)
        elif key in "oOpfg" or y < 25:
            y = y + drop if key in "oOpfg" or y + drop < 25 else -1
        if 0 <= y < CELL:
            (rubbed if key == "x" else painted)[(x, y)] = key
    return {**rubbed, **painted}


def moving(who, name, index=0):
    """A frame of a gesture on somebody, as GesturePainter._frame lays it."""
    frame = TOLD[name].frames[index % len(TOLD[name].frames)]
    body, skin, _outfit, hair, cloth = who
    boy, sheet, out = body == "body_boy", clothed(who), canvas(CELL, CELL)
    low = {6: (6, 4), 7: (5, 3)}.get(frame.source[0], (0, 0))[boy]
    torso, legs = (21 if boy else 18) + low, 25 + (3 if low else 0)

    def lay(source, cell, top, bottom, by):
        over(out, kit.cut(source, cell[0] * CELL, cell[1] * CELL + top, CELL, bottom - top), by[0], top + by[1])
    lay(sheet, frame.legs_from or frame.source, legs, CELL, frame.legs)
    for gap in range(frame.torso[1], frame.legs[1]):
        lay(sheet, frame.source, legs - 1, legs, (frame.torso[0], gap + 1))
    lay(sheet, frame.source, torso, legs, frame.torso)
    for gap in range(frame.head[1], frame.torso[1]):
        lay(sheet, frame.source, torso, torso + 1, (frame.torso[0], gap))
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    colours.update({key: ramps.get(at, skin)[:3] + (255,) for at, key in enumerate("WXYZ")})
    colours.update({key: png.parse_colour(text)[:3] + (255,) for key, text in zip("1234", cloth)})
    arms = _boy_drawing(frame.pixels, frame.wet) if boy else frame.pixels

    def draw():
        for (x, y), key in arms.items():
            out.set(x, y, colours[key])
    if frame.behind:
        draw()
    head = frame.head_from or frame.source
    lay(sheet, head, 0, torso, frame.head)
    if frame.eyes_shut and head[1] < 2:
        top = 14 + (3 if boy else 0) + low + frame.head[1]
        for x in ((13, 14, 17, 18), (18, 19))[head[1]]:
            for row, shade in enumerate((colours["X"], RGBA["k"], colours["X"])):
                out.set(x + frame.head[0], top + row, shade)
    if hair:
        lay(kit.part(hair), head, 0, CELL, frame.head)
    if not frame.behind:
        draw()
    if boy and frame.wet:
        out = kit.cut(out, 0, 2, CELL, CELL)
    if frame.wet:
        out = kit.cut(out, 0, 0, CELL, 19)
    return out


def walking(who, turn, frame=0, column=0):
    """A cell of the frame layout as it is: the walk (0 to 5), the crouch from `column` 6."""
    body, skin, outfit, hair, cloth = who
    key = ("whole", who)
    if key not in _kept:
        _kept[key] = kit.person(body, skin, outfit, hair, "", cloth)
    return kit.cut(_kept[key], (column + frame) * CELL, ROWS[turn] * CELL, CELL, CELL)


# ---- where the hand is

## The top left pixel of the lifted fist in its 32x32 cell, by gesture and way, a frame each.
FIST = {
    "palo": {"down": ((23, 16), (23, 15), (23, 15), (23, 16), (23, 15), (23, 15)),
             "side": ((23, 17), (23, 16), (23, 16), (23, 17), (23, 16), (23, 16)),
             "up": ((23, 16), (23, 15), (23, 15), (23, 16), (23, 15), (23, 15))},
    "corre": {"down": ((23, 16), (23, 15), (23, 14), (23, 16), (23, 15), (23, 14)),
              "side": ((25, 17), (25, 16), (25, 15), (25, 17), (25, 16), (25, 15)),
              "up": ((23, 16), (23, 15), (23, 14), (23, 16), (23, 15), (23, 14))},
    "agacha": {"down": ((23, 22), (23, 21)), "side": ((23, 23), (23, 22)), "up": ((23, 22), (23, 21))},
    "cabo": {"down": ((27, 16), (27, 15), (27, 15), (27, 16), (27, 15), (27, 15)),
             "side": ((27, 17), (27, 16), (27, 16), (27, 17), (27, 16), (27, 16)),
             "up": ((27, 16), (27, 15), (27, 15), (27, 16), (27, 15), (27, 15))},
    "cabobajo": {"down": ((27, 22), (27, 21)), "side": ((27, 23), (27, 22)), "up": ((27, 22), (27, 21))},
}


def arm(thing, gesture):
    """The gesture that holds `thing`: the last half of the last stick is held farther from the head."""
    return {"agacha": "cabobajo"}.get(gesture, "cabo") if thing == "cabo" else gesture


## The top left pixel of the hanging hand that keeps what is not lit, in the cells of the walk (0 to 5) and of the
## crouch (6, 7). The thing is drawn over the body: its picture leaves the hand free.
LOW = {
    "down": ((20, 22), (19, 20), (19, 19), (20, 22), (20, 21), (20, 20), (20, 21), (20, 20)),
    "side": ((14, 22), (18, 20), (19, 19), (14, 22), (12, 21), (11, 21), (18, 21), (18, 20)),
    "up": ((20, 22), (19, 21), (20, 20), (20, 22), (20, 21), (20, 20), (20, 21), (20, 20)),
}


# ---- what is held up: a cell of 16x22 whose pixel (5, 17) is the top left of the fist; drawn before the body, so the
# fist closes round it

HELD = (16, 22)
GRIP = (5, 17)
## Rows of the cell, the first at `top`, and where the flame's middle goes: the row under it.
UP = {
    # A whole stick: whoever has it has another behind it.
    "entero": (1, (9, 3), (
        "........kk......",
        ".......knnk.....",
        ".......knbk.....",
        ".......kbnk.....",
        ".......krbk.....",
        ".......kBhk.....",
        "......kEhk......",
        "......kEhkkk....",
        "......kEhhhk....",
        "......kEhkk.....",
        "......kEhk......",
        ".....kEhk.......",
        ".....kWhk.......",
        ".....kEhk.......",
        ".....kEhk.......",
        "....kEhk........",
        "....kEhk........",
        "....kWhk........",
        "....kEhk........",
        "....kkkk........")),
    # The last one, and the last one half gone.
    "ultimo": (9, (8, 11), (
        "......kkk.......",
        ".....knbnk......",
        ".....kbnk.......",
        ".....krbk.......",
        ".....kBhk.......",
        ".....kEhk.......",
        "....kEhk........",
        "....kWhk........",
        "....kWhk........",
        "....kEhk........",
        "....kkkk........")),
    "cabo": (13, (7, 15), (
        "......kk........",
        ".....knbk.......",
        ".....kbrk.......",
        "....kBhk........",
        "....kWhk........",
        "....kEhk........",
        "....kkkk........")),
    "mechon": (2, (8, 6), (
        "......kkkkk.....",
        ".....knrbnbk....",
        ".....kbonrnk....",
        ".....knbrobk....",
        "......kCDsk.....",
        "......kDCksk....",
        "......khVksk....",
        ".....khVk.k.....",
        ".....khVk.......",
        ".....khVk.......",
        ".....khVk.......",
        "....khVk........",
        "....khVk........",
        "....khVk........",
        "....khVk........",
        "....khVk........",
        "....kkkk........")),
    # A tin wider than it is tall, its label in the middle of it, and the wire it hangs from closed over the flame: a
    # pale glass with the orange down to the bottom is a bottle of petrol.
    "chismosa": (1, (8, 10), (
        "......kkkkk.....",
        ".....k.....k....",
        "....k.......k...",
        "....k.......k...",
        "....k.......k...",
        "....k.......k...",
        "....k.......k...",
        "....k..kkk..k...",
        "....kkkdddkkk...",
        "....kCsssssak...",
        "....kCoooosak...",
        "....kCooohsak...",
        "....kCsssssak...",
        "....kddddddDk...",
        "....kkkkkkkkk...")),
}


def held(name):
    image = canvas(*HELD)
    top, _root, rows = UP[name]
    return _stamped(image, rows, 0, top)


def _stamped(image, rows, x, y):
    stamp(image, rows, x, y)
    return image


# ---- the same three things not lit, in the hanging hand: a cell of 20x22 whose hole is the hand, its top left at
# (4, 12). The stick and the torch have a second picture for a walk to the side, lower, clear of the face.

HANG = (20, 22)
HOLE = (4, 12)
## The rows (H: the hand), where the hand is in them, and the pixel over which what burns stands: its tip.
DOWN = {
    # A branch: long, thinner to its end, with a twig low down. Shorter or with no twig it is a pistol or a sword; the
    # twig as long as the rest makes a fork of it.
    "palo": ((3, 11), (14, 1), (
        "..............k...",
        ".............kEk..",
        ".............kEk..",
        "............kEk...",
        "...........kEhk...",
        "...........kEhk...",
        "..........kEhkkkk.",
        ".........kEhkkEEhk",
        ".........kEhEEhkk.",
        "........kEEhhkk...",
        ".......kEhhkk.....",
        "..kHHkkEhkk.......",
        ".kEHHEEhk.........",
        "kEhkkkkk..........",
        ".kk...............")),
    # To a side it goes out under the chin and turns up: the end looks at the sky and never ahead.
    "palo_side": ((3, 11), (15, 1), (
        "...............k..",
        "..............kEk.",
        "..............kEk.",
        ".............kEk..",
        ".............kEk..",
        "............kEk...",
        "............kEhk..",
        "...........kEhk...",
        "..........kEhk....",
        ".........kEhk.....",
        ".......kkEhhkkk...",
        "..kHHkkEEhEEEhhk..",
        ".kEHHEEhhkkkkkk...",
        ".kEhkkkkk.........",
        "..kk..............")),
    # A dirty white rag wound aslant round the wood, two dark turns of it, a thin end loose back along it, burnt flat
    # and ragged at the tip. In browns and creams it is a long bare arm with its hand; thick, and with its turns
    # straight across, a fist in a glove.
    "mechon": ((3, 11), (12, 2), (
        "............kk..",
        "..........kknnk.",
        ".........kCCbnnk",
        "........kCCCCnbk",
        ".......kCCDDDsk.",
        ".......kCCCCssk.",
        "......kDDDCssk..",
        "......khCCsDk...",
        ".....khhVskk....",
        "....khhVkCk.....",
        "...khhVkCk......",
        "..kHHVkCk.......",
        ".khHHk.k........",
        "khVVk...........",
        ".kVk............",
        "..k.............")),
    "mechon_side": ((3, 8), (15, 3), (
        "...............kk..",
        "............kkknnk.",
        "..........kkCCCbnk.",
        ".........kCCDCCnnnk",
        "........kDCCCDDsbk.",
        ".......kkCDCCssDk..",
        ".....kkhhCCDDskk...",
        "...kkhhVVkskkk.....",
        ".kkHHVVkkCk........",
        "khhHHkkCCk.........",
        "kVVkk..kk..........",
        ".kk................")),
    # The same lamp, held by the side of its tin: the wire stands over a wick that is black.
    "chismosa": ((0, 8), (5, 4), (
        "....kkkk..",
        "...k....k.",
        "..k......k",
        "..k......k",
        "..k..kk..k",
        "..k.kbbk.k",
        "..kkkkkkkk",
        "..kCssssak",
        "HHkCooosak",
        "HHkCoohsak",
        "..kCssssak",
        "..kkkkkkkk")),
}


def low_cell(name, turn):
    """The picture of `name` for somebody turned `turn`."""
    return name + "_side" if turn == "side" and name + "_side" in DOWN else name


def low(cell):
    (hx, hy), _tip, rows = DOWN[cell]
    return _stamped(canvas(*HANG), [row.replace("H", ".") for row in rows], HOLE[0] - hx, HOLE[1] - hy)


def low_tip(cell):
    """Its tip, from the hand's top left."""
    (hx, hy), (x, y), _rows = DOWN[cell]
    return x - hx, y - hy


# ---- the flames and the smoke: today's (game/assets/art/fx/candela.png, tools/art/candela.py), cells of 40x40 whose
# middle is the row under the flame, or the middle of a puff

FX = kit.ART / "fx"


def _candela():
    text = (FX / "candela_frames.tres").read_text(encoding="utf-8")
    sheet = png.read_png(FX / "candela.png")
    cells = {name: tuple(int(float(v)) for v in box.split(","))
             for name, box in re.findall(r'id="(Frame_\d+)"\]\natlas = [^\n]*\nregion = Rect2\(([^)]*)\)', text)}
    return {name: [kit.cut(sheet, *cells[cell]) for cell in re.findall(r'SubResource\("(Frame_\d+)"\)', frames)]
            for frames, name in re.findall(r'\{\n?"frames": \[(.*?)\],\n?"loop".*?"name": &"(\w+)"', text, re.S)}


CANDELA = _candela()
## Which of today's flames each thing has.
BURNS = {"entero": "torch", "ultimo": "torch", "cabo": "wick", "mechon": "torch", "chismosa": "wick"}


def burn(image, name, index, x, y, flip=False):
    """A picture of today's sheet with its middle at x, y, as CandelaArt.draw lays it."""
    cell = CANDELA[name][index % len(CANDELA[name])]
    return over(image, mirrored(cell) if flip else cell, x - 20, y - 20)


# ---- icons and things on the ground: cells of 16x16

STICK_LIT = (
    "................",
    "........k.......",
    ".......kyk.k....",
    "......kyykkok...",
    "......kywokook..",
    ".....koywyyook..",
    ".....koywwyyok..",
    ".....krywwyork..",
    "..kk..knrrrkk...",
    ".kWEk.kEbnk.....",
    "..kEEkWEbk......",
    "...kkWEhk.......",
    "...kWEhk........",
    "..kWEhk.........",
    ".kTTTk..........",
    "..kkk...........")


def icon(name):
    return png.read_png(kit.ART / "items" / f"{name}.png")


def laid():
    """Wood and tinder that wait for a flame: the logs of structures/fire.png with nothing burning."""
    return _stamped(canvas(16, 16), LAID, 0, 0)


LAID = (
    "................",
    "................",
    "..........p.....",
    ".....p...pBp....",
    "....pBp.pBbp....",
    "....pBbpBbp.....",
    ".....pBBbp......",
    "......pBBp......",
    ".....pBbpBp.....",
    ".....pBppBbp....",
    "....pBbtWpBp....",
    "...ppBtTWTpBpp..",
    "..ppBbTWtTtpBpp.",
    ".p6BBbttbtbBB6p.",
    "..pbbBBbbBBbbp..",
    "...ppppppppppp..")


def torch_out():
    """As in the hand, with its wood where the hand was."""
    rows = [row.replace("kHHV", "khhV").replace("HH", "VV") for row in DOWN["mechon"][2]]
    return _stamped(canvas(16, 16), rows, 0, 0)


def stick_lit():
    return _stamped(canvas(16, 16), STICK_LIT, 0, 0)


WIRE = (".....kkkkkk.....", "....k......k....") + ("...k........k...",) * 5


def lamp_lit():
    """Today's lamp with the wire it is carried by."""
    return over(_stamped(canvas(16, 16), WIRE, 0, 0), icon("chismosa"))


def lamp_out():
    """The same with its wick black, where today's icon has the flame. Nothing else moves."""
    image = icon("chismosa")
    rect(image, 0, 0, 16, 7, ".")
    _stamped(image, WIRE, 0, 0)
    return _stamped(image, (".......kk.......", "......kbbk......", ".....kkb4kk....."), 0, 4)


def _held_up(who, thing, gesture, turn, index, beat=0, flip=False, blown=None):
    """Somebody with `thing` lit in the lifted hand in a cell of 64x64, theirs at (16, 24); and the flame alone, as far
    as nothing of them covers it: it is drawn before them and takes no shade of the night. `blown`: by the way they go
    (to a side, whenever they go at all)."""
    run, gesture = gesture == "corre", arm(thing, gesture)
    fist = FIST[gesture][turn][index % len(FIST[gesture][turn])]
    at = (16 + fist[0] - GRIP[0], 24 + fist[1] - GRIP[1])
    if blown is None:
        blown = run and turn == "side" and thing in ("entero", "mechon")
    root = UP[thing][1]
    whole, burning = canvas(64, 64), canvas(64, 64)
    body = over(canvas(64, 64), moving(who, f"{gesture}_{turn}", index), 16, 24)
    over(whole, held(thing), *at)
    burn(burning, BURNS[thing] + ("_blown" if blown else ""), beat, at[0] + root[0], at[1] + root[1])
    over(over(whole, burning), body)
    for y in range(64):
        for x in range(64):
            if body.alpha(x, y):
                dot(burning, x, y, ".")
    return (mirrored(whole), mirrored(burning)) if flip else (whole, burning)


def carrying(image, who, thing, gesture, turn, index, x, y, beat=0, flip=False, bright=None, blown=None):
    """Somebody with `thing` lit in the lifted hand, their cell's top left at x, y; `bright` takes the flame alone."""
    whole, burning = _held_up(who, thing, gesture, turn, index, beat, flip, blown)
    if bright is not None:
        over(bright, burning, x - 16, y - 24)
    return over(image, whole, x - 16, y - 24)


def with_low(image, who, thing, turn, index, x, y, flip=False):
    """Somebody with `thing` not lit in the hanging hand; `index` is a column of the frame layout."""
    wide = canvas(64, 64)
    hand = LOW[turn][index]
    over(wide, walking(who, turn, 0, index), 16, 24)
    over(wide, low(low_cell(thing, turn)), 16 + hand[0] - HOLE[0], 24 + hand[1] - HOLE[1])
    return over(image, mirrored(wide) if flip else wide, x - 16, y - 24)


def planted(image, thing, x, y, beat=0, bright=None):
    """What burns while no hand holds it: the same picture stuck upright in the ground, its foot at x, y."""
    top, root, rows = UP[thing]
    foot = top + len(rows) - 1
    amarillo.shade(image, x + 0.5, y, 4, 1.6, 0.6)
    picture = held(thing) if thing == "chismosa" else kit.cut(held(thing), 0, 0, HELD[0], foot)
    left, high = x - 5, y - (foot if thing == "chismosa" else foot - 1)
    over(image, picture, left, high)
    for sheet in (image,) if bright is None else (image, bright):
        burn(sheet, BURNS[thing], beat, left + root[0], high + root[1])
    return image


# ---- the sheets

HANDS = ("entero", "ultimo", "cabo", "mechon", "chismosa")


def sheets():
    """Each sheet is one row of cells, as tools/art/mood.py takes them."""
    return {
        "palo_mano": [held(name) for name in HANDS],
        "palo_bajo": [low(name) for name in DOWN],
        "palo_suelo": [torch_out(), lamp_out(), stick_lit(), lamp_lit()],
        "candela_puesta": [laid()],
    }


# ---- boards

WARM, PALE, RED = (1.0, 0.6, 0.25), (1.0, 0.82, 0.5), (0.8745, 0.4431, 0.149)
## How far each light reaches, in pixels, and its colour: the game's own, and the stick's as the change has it.
REACH = {"palo": (48, WARM), "mechon": (72, WARM), "chismosa": (56, PALE), "fuego": (80, RED)}


def by_night(image, lights, sights=(), corner=(0, 0), dark_share=amarillo.DARKNESS):
    """amarillo.by_night with a colour of its own for each light: (x, y, what of REACH) and what is seen with none,
    (x, y, radius)."""
    pools = [(x, y) + REACH[what] for x, y, what in lights]
    circles = [pool[:3] for pool in pools] + list(sights)
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            at = (x + corner[0] + 0.5, y + corner[1] + 0.5)
            light = list(kit.HOURS["night"])
            for px, py, reach, glow in pools:
                far = math.hypot(at[0] - px, at[1] - py)
                if far < reach:
                    ring = amarillo.GLOW_RINGS[int(far / reach * 4)]
                    light = [v + g * amarillo.GLOW_ENERGY * ring for v, g in zip(light, glow)]
            seen = max([0.0] + [min(1.0, (r - math.hypot(at[0] - cx, at[1] - cy)) / 24) for cx, cy, r in circles])
            dark = dark_share * (1 - math.ceil(seen * 3) / 3)
            pixel = image.get(x, y)
            lit = [min(255.0, v * level) * (1 - dark) for v, level in zip(pixel, light)]
            out.set(x, y, (round(lit[0]), round(lit[1]), round(lit[2] + 7.65 * dark), 255))
    return out


def _flame_of(picture):
    """The burning pixels of an icon alone, as FlameMask takes them."""
    out = png.blank(picture.width, picture.height)
    for y in range(9):
        for x in range(picture.width):
            if key_at(picture, x, y) in ("y", "o", "r", "w") and picture.alpha(x, y):
                out.set(x, y, picture.get(x, y))
    return out


class Place:
    """A ground with people on it: the day's picture, and the flames alone, which the night does not dim."""

    def __init__(self, picture):
        self.day, self.bright = picture, png.blank(picture.width, picture.height)
        self.lights, self.sights = [], []

    def lit(self, who, thing, gesture, turn, index, x, y, beat=0, flip=False, shaded=True, blown=None):
        if shaded:
            amarillo.shade(self.day, x, y + 3, 6.5, 2.5)
        carrying(self.day, who, thing, gesture, turn, index, x - 16, y - 27, beat, flip, self.bright, blown)
        self.lights.append((x, y, thing if thing in ("mechon", "chismosa") else "palo"))
        return self

    def out(self, who, thing, turn, index, x, y, flip=False):
        amarillo.shade(self.day, x, y + 3, 6.5, 2.5)
        with_low(self.day, who, thing, turn, index, x - 16, y - 27, flip)
        self.sights.append((x, y - 6, amarillo.SIGHT_PX))
        return self

    def body(self, figure, x, y):
        amarillo.stand(self.day, figure, x, y)
        return self

    def planted(self, thing, x, y, beat=0):
        planted(self.day, thing, x, y, beat, self.bright)
        self.lights.append((x, y, thing if thing in ("mechon", "chismosa") else "palo"))
        return self

    def wading(self, who, thing, turn, index, x, y, sink, beat=0, flip=False):
        """In the shallows, on their feet and `sink` px down (WaterPassage.sink_px): the arm keeps the flame dry."""
        whole, burning = _held_up(who, thing, "palo", turn, index, beat, flip)
        for sheet, picture in ((self.day, whole), (self.bright, burning)):
            over(sheet, kit.cut(picture, 0, 0, 64, 24 + 31 - sink), x - 32, y - 51 + sink)
        self.lights.append((x, y, "palo"))
        return self

    def hangs(self, who, thing, turn, index, x, y, burns="", beat=0, flip=False):
        """In the hanging hand: not lit, or as it catches (`burns`: today's flame), or the ember of the grace."""
        self.out(who, thing, turn, index, x, y, flip)
        if burns:
            hand, tip = LOW[turn][index], low_tip(low_cell(thing, turn))
            across = hand[0] + tip[0] - 16
            at = (x - across if flip else x + across, y - 27 + hand[1] + tip[1])
            if burns == "ember":
                self.ember(*at, beat)
            else:
                for sheet in (self.day, self.bright):
                    burn(sheet, burns, beat, at[0], at[1] + 1)
        return self

    def ember(self, x, y, beat=0):
        """Four pixels at the tip in the three colours of CandelaArt, and today's pale smoke straight up from it."""
        for rise, size in ((4, 0), (9, 1)) if beat % 2 else ((6, 0), (11, 1)):
            burn(self.day, "puff_pale", size, x, y - rise)
        for sheet in (self.day, self.bright):
            for dx, dy, key in ((-1, 0, "r"), (0, 0, "r"), (-1, -1, "o"), (0, -1, "y" if beat % 2 else "o")):
                dot(sheet, x + dx, y + dy, key)

    def dies(self, step, x, y):
        """FireOut where the flame stood, x and y the row under it: a tongue, then white smoke, then thin and pale."""
        if step == 0:
            for sheet in (self.day, self.bright):
                burn(sheet, "flame_dying", 0, x, y + 5)
        for tone, size, dx, rise in ((), (("white", 1, 0, 5), ("white", 0, 0, 1)),
                                     (("white", 2, 1, 11), ("white", 1, 0, 5), ("pale", 0, 0, 1)),
                                     (("white", 4, 2, 17), ("pale", 1, 1, 10), ("pale", 0, 0, 4)))[step]:
            burn(self.day, "puff_" + tone, size, x + dx, y - rise)
        return self

    def let_go(self, who, turn, step, x, y):
        """The last half burnt down to the fingers, their feet at x, y: the stub falls from a hand that stays up, two
        pixels of ember, and a little smoke climbs from the hand; then the arm is down and the smoke goes."""
        fist = FIST["cabo"][turn][0]
        at = (x - 16 + fist[0] + 1, y - 27 + fist[1])
        self.body(moving(who, f"cabo_{turn}") if step < 2 else walking(who, turn), x, y)
        if step < 2:
            for sheet in (self.day, self.bright):
                for dy, key in enumerate(("y", "o") if step == 0 else ("o", "r")):
                    dot(sheet, at[0], (at[1] + 6 if step == 0 else y + 3) + dy, key)
        for tone, size, dx, rise in ((("white", 0, 0, 3),), (("white", 1, 1, 9), ("white", 0, 0, 3)),
                                     (("white", 1, 2, 15), ("pale", 0, 1, 8)), (("pale", 1, 3, 20),))[step]:
            burn(self.day, "puff_" + tone, size, at[0] + dx, at[1] - rise)
        return self

    def swims(self, who, frame, x, y):
        """In deep water, to a side: the body cut at its water line, their feet at x, y, and the game's ring on it."""
        over(self.day, kit.cut(walking(who, "side", frame % 2, 8), 0, 0, 32, 19), x - 16, y - 18)
        ring = png.read_png(FX / "swim_ring.png")
        over(self.day, kit.cut(ring, frame * 20, 0, 20, 5), x - 10, y - 1)
        return self

    def squall(self):
        """The drops of a squall, as they fall in the game: thin and slanted, over everything."""
        for number in range(self.day.width * self.day.height // 90):
            x, y = number * 53 % self.day.width, number * 31 % self.day.height
            for step in range(3 + number % 3):
                dot(self.day, x - step, y + step, "s" if number % 3 else "C")
        return self

    def lying(self, thing, x, y, beat=0, flip=False):
        """What burns on the ground beside somebody who can't hold it, by the place of the body that dropped it."""
        picture = icon("torch") if thing == "mechon" else lamp_lit() if thing == "chismosa" else stick_lit()
        amarillo.shade(self.day, x + (-21 if flip else 21), y + 5, 4, 2)
        for sheet in (self.day, self.bright):
            shown = picture if sheet is self.day else _flame_of(picture)
            over(sheet, mirrored(shown) if flip else shown, x - 29 if flip else x + 13, y - 9)
            across, up, name = (21, 2, "wick") if thing == "chismosa" else (24, 5, "torch")
            burn(sheet, name, beat, x - across if flip else x + across, y - up)
        self.lights.append((x, y, thing if thing in ("mechon", "chismosa") else "palo"))
        return self

    def thing(self, picture, x, y, foot=0, wide=4):
        """Something that lies there, its middle at x and its foot at y."""
        amarillo.shade(self.day, x + 0.5, y, wide, 1.8)
        over(self.day, picture, x - picture.width // 2, y + foot - picture.height)
        return self

    def item(self, picture, x, y):
        """A pick-up at x, y, as WorldItemLook draws it: its icon 3 px up, over the small shadow."""
        amarillo.shade(self.day, x, y + 4, 4, 2)
        over(self.day, picture, x - 8, y - 11)
        return self

    def fire(self, index, x, y):
        self.thing(kit.cut(png.read_png(kit.ART / "structures" / "fire.png"), index * 16, 0, 16, 16), x, y, 1, 7)
        self.lights.append((x, y, "fuego"))
        return self

    def at(self, hour, corner=(0, 0), dark=amarillo.DARKNESS):
        if hour == "night":
            return over(by_night(self.day, self.lights, self.sights, corner, dark), self.bright)
        return kit.at_hour(self.day, hour) if hour != "day" else self.day


def beside(images):
    """Pictures side by side with a dark seam."""
    out = canvas(sum(i.width for i in images) + 2 * (len(images) - 1), max(i.height for i in images), "n")
    x = 0
    for image in images:
        over(out, image, x, 0)
        x += image.width + 2
    return out


def spot(ground, width, height):
    return Place(kit.ground(ground, width, height))


UNLIT = ("palo", "mechon", "chismosa")


def board_things():
    """Row 1: what burns in the hand, then what does not. Row 2: the same from the side, running and walking. Row 3: on
    the ground, each burning and not, and the fire that waits, today's lit and today's gone out."""
    first, second = spot("beach", 300, 50), spot("beach", 300, 50)
    for at, thing in enumerate(HANDS):
        first.lit(SLOTS[at % 4], thing, "palo", "down", 0, 18 + at * 35, 43, at)
        second.lit(SLOTS[(at + 1) % 4], thing, "corre", "side", at + 1, 18 + at * 35, 43, at,
                   blown=BURNS[thing] == "torch" and thing != "ultimo")
    for at, thing in enumerate(UNLIT):
        first.hangs(SLOTS[(at + 1) % 4], thing, "down", 0, 196 + at * 38, 43)
        second.hangs(SLOTS[(at + 2) % 4], thing, "side", (0, 1, 3)[at], 196 + at * 38, 43)
    third = spot("beach", 300, 34)
    fires = png.read_png(kit.ART / "structures" / "fire.png")
    for at, thing in enumerate(("mechon", None, "chismosa", None, "entero", None)):
        x = 14 + at * 23
        if thing:
            third.lying(thing, x - 21, 24, at)
        else:
            third.item((torch_out(), lamp_out(), icon("driftwood"))[at // 2], x, 26)
    for at, picture in enumerate((laid(), kit.cut(fires, 0, 0, 16, 16), kit.cut(fires, 64, 0, 16, 16))):
        third.thing(picture, 166 + at * 26, 30, 1, 7)
    third.body(kit.pose(kit.person("body_man", 2, "outfit_tee_shorts", "hair_0", "", kit.PLAYERS["blue"])), 252, 29)
    return kit.scaled(kit.stacked([first.day, second.day, third.day], 2), 5)


def board_walk(times=3):
    """What burns, by frame: walking, running and crouched, from the front, the side and behind; then the last half of
    the last stick, held away, walking and crouched from each side; then in the shallows, a step deeper each time, as
    the game sinks a figure on its feet."""
    rows = []
    for turn, walker, runner in (("down", 0, 1), ("side", 2, 3), ("up", 1, 2)):
        row = spot("beach", 34 * 14 + 4, 52)
        for index in range(6):
            row.lit(SLOTS[walker], "entero", "palo", turn, index, 16 + index * 34, 45, index, blown=turn == "side")
            row.lit(SLOTS[runner], "entero", "corre", turn, index, 16 + (index + 6) * 34, 45, index)
        for index in range(2):
            row.lit(SLOTS[(walker + 3) % 4], "ultimo", "agacha", turn, index, 16 + (index + 12) * 34, 45, index)
        rows.append(row.day)
    last = spot("beach", 34 * 14 + 4, 46)
    for at in range(14):
        turn, crouched = ("down", "side", "up")[at // 4 if at < 12 else at - 12], at in (3, 7, 11, 13)
        index = at % 2 if crouched else at % 4 + at // 4
        last.lit(SLOTS[at % 4], "cabo", "agacha" if crouched else "palo", turn, index, 16 + at * 34, 39, at)
    rows.append(last.day)
    water = spot("sea", 34 * 14 + 4, 46)
    for at in range(14):
        thing, turn = ("entero", "ultimo")[at // 7], ("side", "down", "up")[at % 3]
        water.wading(SLOTS[at % 4], thing, turn, at % 6, 16 + at * 34, 40, WADE[at % 7], at)
    rows.append(water.day)
    return kit.scaled(kit.stacked(rows, 2), times)


## How deep the game's shallows are, a step of 4 px each from the dry ground (resources/water_tuning.tres, `wade`).
WADE = (2, 3, 5, 6, 8, 9, 10)


def board_low(times=3):
    """What does not burn, by frame: the walk's six and the crouch's two, of each thing from each side."""
    rows = []
    for at, thing in enumerate(UNLIT):
        row = spot("beach", 40 * 12 + 4, 40)
        for index in range(4):
            for way, turn in enumerate(("down", "side", "up")):
                row.hangs(SLOTS[(at + way) % 4], thing, turn, (0, 1, 5, 6)[index], 16 + (way * 4 + index) * 40, 34)
        rows.append(row.day)
    return kit.scaled(kit.stacked(rows, 2), times)


def board_far():
    """The four players as they are met at a distance, at 2x: another stick behind this one, the last, its last half,
    not lit; on eight grounds by day, then in fog, then by night, each with nothing but its own light."""
    def four(ground, width=150):
        place = spot(ground, width, 48)
        for at, (thing, turn) in enumerate((("entero", "down"), ("ultimo", "side"), ("cabo", "up"))):
            place.lit(SLOTS[at], thing, "palo", turn, at, 20 + at * 36, 42, at)
        return place.hangs(SLOTS[3], "palo", "down", 1, 124, 42)
    days = [four(ground).day for ground in ("beach", "dune", "meadow", "rock", "mud", "planks", "litter", "reef")]
    rows = [beside(days[at:at + 4]) for at in (0, 4)]
    rows.append(beside([four(ground).at("fog") for ground in ("beach", "meadow", "rock", "sea")]))
    nights = []
    for thing in ("entero", "ultimo", "cabo", None):
        place = spot("beach", 150, 100)
        if thing:
            place.lit(SLOTS[0], thing, "palo", "down", 0, 75, 60)
        else:
            place.hangs(SLOTS[0], "palo", "down", 0, 75, 60)
        nights.append(place.at("night"))
    rows.append(beside(nights))
    return kit.scaled(kit.stacked(rows, 2), 2)


def root_of(gesture, turn, index, thing):
    """Where the flame of a lifted thing stands in the 32x32 cell: the row under it."""
    fist, root = FIST[arm(thing, gesture)][turn][index], UP[thing][1]
    return fist[0] - GRIP[0] + root[0], fist[1] - GRIP[1] + root[1]


def _steps(ground, count, wide=38, tall=50):
    place = spot(ground, wide * count, tall)
    return place, [(17 + wide * at, tall - 7) for at in range(count)]


def board_moments():
    """In time, from the left. It catches; it burns down; out of the hand, and back in it; rain. Then deep water, both
    hands at work, and the relay."""
    blue, red, yellow, green = SLOTS
    catch, at = _steps("beach", 6)
    for step, how in enumerate(("", "wick", "wick", "torch", "torch")):
        catch.hangs(blue, "palo", "down", 0, *at[step], burns=how, beat=step)
    catch.lit(blue, "entero", "palo", "down", 0, *at[5])
    burnt, at = _steps("beach", 6)
    burnt.lit(red, "cabo", "palo", "down", 0, *at[0])
    burnt.lit(red, "cabo", "palo", "down", 1, *at[1], 1)
    for step, place in enumerate(at[2:]):
        burnt.let_go(red, "down", step, *place)
    bag, at = _steps("beach", 6)
    bag.lit(yellow, "ultimo", "palo", "side", 0, *at[0], blown=False)
    for step in range(1, 5):
        bag.hangs(yellow, "palo", "side", 0, *at[step], burns="ember", beat=step)
    bag.lit(yellow, "ultimo", "palo", "side", 0, *at[5], 1, blown=False)
    rain, at = _steps("rock", 6)
    x, y = root_of("palo", "down", 0, "entero")
    for step, (left, foot) in enumerate(at):
        if step < 4:
            rain.lit(green, "entero", "palo", "down", 0, left, foot, step, blown=True)
        else:
            rain.body(walking(green, "down"), left, foot)
            rain.dies(step - 3, left - 16 + x, foot - 27 + y)
    rain.squall()
    deep, at = _steps("sea", 6)
    for step, (left, foot) in enumerate(at):
        if step < 3:
            deep.wading(blue, "entero", "side", (1, 2, 4)[step], left, foot - 3, (5, 8, 10)[step], step)
        else:
            deep.swims(blue, step - 3, left, foot)
            deep.dies(step - 2, left + SUNK_AT, foot - 1)
    hands, at = _steps("beach", 6)
    for step, (left, foot) in enumerate(at[:4]):
        thing = ("entero", "ultimo", "mechon", "chismosa")[step]
        hands.body(moving(SLOTS[step], "work_down", step), left - 5, foot)
        hands.planted(thing, left + 9, foot + 2, step)
    hands.lit(yellow, "cabo", "palo", "side", 0, at[4][0] - 3, at[4][1], blown=False)
    hands.lit(red, "entero", "palo", "side", 0, at[5][0] - 3, at[5][1], 1, flip=True, blown=False)
    columns = [kit.stacked([a.day, b.day], 2) for a, b in ((catch, burnt), (bag, rain), (deep, hands))]
    return kit.scaled(beside(columns[:2]), 3), kit.scaled(columns[2], 4)


## Where a hand goes under as its swimmer goes to a side, from the middle of the body, on the water line.
SUNK_AT = 15


def _tag(image, name, x, top, health):
    """NameTag: the name and the strip of who is hurt, over a head."""
    balsa.written(image, name, x - balsa.width(name) // 2, top)
    rect(image, x - 9, top + 10, 18, 4, "n")
    rect(image, x - 8, top + 11, round(16 * health), 2, "o")


def board_bodies():
    """Bodies that cannot hold it, by day and by night: asleep, with a stick and with a torch planted beside them; down,
    with it on the ground, its flame and then its ember. Last, a hurt friend whose name stands over the flame."""
    blue, red, yellow, green = SLOTS
    rows = []
    for hour in ("day", "night"):
        place = spot("beach", 300, 62)
        for who, thing, x in ((blue, "entero", 26), (yellow, "mechon", 76)):
            place.body(moving(who, "nap_down", 0), x, 48)
            place.planted(thing, x + 14, 50, x)
        for step, x in enumerate((116, 178)):
            place.body(kit.pose(kit.person(*red[:4], "", red[4]), "downed", step), x + 4, 48)
            if step == 0:
                place.lying("entero", x + 4, 48, 1)
            else:
                picture = kit.cut(stick_lit(), 0, 8, 16, 8)
                amarillo.shade(place.day, x + 25, 53, 4, 2)
                over(place.day, picture, x + 17, 47)
                place.ember(x + 25, 47, 1)
                place.sights.append((x + 12, 44, amarillo.SIGHT_PX))
        place.lit(green, "entero", "palo", "down", 0, 262, 52, 1)
        picture = place.at(hour)
        _tag(picture, "Mayra", 262, 0, 0.4)
        rows.append(picture)
    return kit.scaled(kit.stacked(rows, 2), 5)


## The first island as the game drew it on 2026-12-22, and the screens cut out of it.
CRESCENT = "sandbar_plain_1"
## What the captured screen has over the world, and by night (x, y, w, h).
HUD = ((4, 4, 132, 66), (189, 4, 15, 11), (206, 4, 228, 26), (491, 327, 46, 10), (491, 339, 63, 10))
SLOT_ROW = (151, 329, 338, 29)
## The small figures of the bag's slots.
DIGITS = {"1": ("11.", ".1.", ".1.", ".1.", "111"), "2": ("111", "..1", "111", "1..", "111"),
          "3": ("111", "..1", "111", "..1", "111")}


def hud(view, night, picture, name, count=0, says=""):
    """The captured panels with `picture` in the hand's slot, its name over the row, and what the screen `says`."""
    shot = png.read_png(kit.CAPTURES / f"{CRESCENT}_frame.png")
    late = png.read_png(kit.CAPTURES / "night" / f"{amarillo.ISLAND}_frame.png") if night else shot
    for box in HUD + (SLOT_ROW,):
        over(view, kit.cut(late if box[0] in (206, 189) else shot, *box), box[0], box[1])
    over(view, kit.cut(shot, 209, 17, 222, 11), 209, 17)
    rect(view, 158, 336, 17, 13, "9")
    stamp(view, ("99999999o",) * 5 + ("ooooooooy", "yyyyyyyyk"), 169, 349)
    over(view, picture, 158, 335)
    if count:
        rect(view, 173, 349, 5, 7, "n")
        stamp(view, DIGITS[str(count)], 174, 350)
    for text, top in ((name, 318),) + ((says, 78),) * bool(says):
        rows = balsa.rows_of(text, 392)
        wide = max(map(balsa.width, rows)) + 8
        balsa.plate(view, 320 - wide // 2, top, wide, balsa.ROW * len(rows))
        for index, row in enumerate(rows):
            balsa.written(view, row, 320 - balsa.width(row) // 2, top + index * balsa.ROW)
    return view


## The cups beside the neighbour's fire, from its point, in the order the players are counted.
CUPS_AT = ((17, 1), (-17, 1), (9, 11), (-9, 11))


def board_neighbour():
    """The neighbour's fire and its cups, all of today's drawings, with one player and with four; by day, by night with
    nothing but the fire's own light, and in fog."""
    pictures = []
    for hour in ("day", "night", "fog"):
        for cups in (1, 4):
            place = spot("beach", 62, 62)
            place.fire(cups % 4, 34, 32)
            for x, y in CUPS_AT[:cups]:
                place.item(icon("agua_hervida"), 34 + x, 32 + y)
            if cups == 1:
                place.hangs(SLOTS[1], "palo", "down", 0, 11, 34)
            pictures.append(place.at(hour))
    return kit.scaled(beside(pictures), 4)


def crescent(corner):
    return Place(kit.cut(png.read_png(kit.CAPTURES / f"{CRESCENT}.png"), *corner, 640, 360))


def screens():
    """The errand on the first island: by day at the neighbour's fire, by night home with the last piece."""
    blue, red, yellow, _green = SLOTS
    there = crescent((1010, 760))
    there.fire(1, 474, 214)
    for x, y in CUPS_AT[:2]:
        there.item(icon("agua_hervida"), 474 + x, 214 + y)
    there.lit(blue, "entero", "palo", "side", 0, 446, 212, 1)
    there.lit(red, "entero", "corre", "side", 2, 400, 276, 0, flip=True)
    day = hud(there.at("day"), False, stick_lit(), "Madera de la costa", 3,
              "Cogió candela el palo. Dura un suspiro, pero prende el que sigue. ¡Corre, y por el agua no!")
    home = crescent((180, 300))
    home.thing(laid(), 285, 214, 1, 7)
    home.body(mirrored(moving(yellow, "sit_side")), 316, 211)
    home.lit(blue, "cabo", "corre", "up", 1, 299, 239, 1)
    night = hud(home.at("night"), True, stick_lit(), "Madera de la costa", 1, "Es el último palo, y va por la mitad.")
    return {"medidas_palo_pantalla_dia": kit.scaled(day, 2), "medidas_palo_pantalla_noche": kit.scaled(night, 2)}


def lamp(place, x, y, beat=0):
    """The raft's lamp, today's picture and its small flame, hung at LAMP_AT from the raft's middle at x, y."""
    burn(place.day, "lamp", 0, x + LAMP_AT[0], y + LAMP_AT[1])
    for sheet in (place.day, place.bright):
        burn(sheet, "wick", beat, x + LAMP_AT[0], y + LAMP_AT[1] - 5)
    place.lights.append((x + LAMP_AT[0], y + LAMP_AT[1], "chismosa"))


def board_deck():
    """Aboard a raft with its stove, its drum, its planks and the hole plugged, at 4x: by day a torch that stands while
    its owner rows, and the raft's lamp; by night the same with the torch in another hand; in fog the last stick,
    crouched, beside one with nothing."""
    blue, red, yellow, green = SLOTS
    stove = kit.cut(png.read_png(kit.ART / "structures" / "raft_stove.png"), 0, 0, 16, 16)
    hole = kit.cut(png.read_png(kit.SHEETS / "hueco_balsa.png"), 3 * 48, 0, 48, 48)
    pictures = []
    for hour in ("day", "night", "fog"):
        place = spot("sea", 124, 96)
        x, y = 62, 52
        venta.boat(place.day, x, y, 0, ("defensas", "clavazon", "tanque"))
        over(place.day, hole, x - 54, y - 18)
        over(place.day, stove, x - 24, y - 2)
        lamp(place, x, y, len(pictures))
        if hour == "day":
            over(place.day, moving(blue, "row_side", 0), x + 22 - 16, y + 6 - 27)
            place.planted("mechon", x + 8, y + 8, 0)
        elif hour == "night":
            over(place.day, mirrored(moving(red, "row_side", 2)), x - 32 - 16, y + 7 - 27)
            place.lit(yellow, "mechon", "palo", "side", 0, x + 16, y + 6, 2, shaded=False, blown=False)
            place.sights.append((x, y, 96))
        else:
            place.lit(green, "ultimo", "agacha", "down", 0, x - 4, y + 2, 0, shaded=False)
            over(place.day, walking(blue, "side"), x + 22 - 16, y + 6 - 27)
        pictures.append(place.at(hour, dark=SEA_DARK) if hour == "night" else place.at(hour))
    return kit.scaled(beside(pictures), 4)


## Where the raft's lamp hangs, the row under it from the middle of the raft's picture, and how dark the sea's night is.
LAMP_AT, SEA_DARK = (-30, -17), 0.45


def boards():
    first, second = board_moments()
    return {"medidas_palo_cosas": board_things(), "medidas_palo_pasos": board_walk(), "medidas_palo_bajo": board_low(),
            "medidas_palo_lejos": board_far(), "medidas_palo_momentos": first, "medidas_palo_manos": second,
            "medidas_palo_cuerpos": board_bodies(), "medidas_palo_balsa": board_deck(),
            "medidas_palo_vecino": board_neighbour(), **screens()}


def problems():
    """Whatever breaks the art rules in a cell of a sheet or in a frame of somebody with something in the hand."""
    found = []
    for name in HANDS:
        found += kit.problems(held(name), ("k",), f"palo_mano {name}")
    for name in DOWN:
        found += [line for line in kit.problems(low(name), ("k",), f"palo_bajo {name}") if not _at_the_hand(name, line)]
    for name, picture, edge in (("candela_puesta", laid(), "p"), ("palo_suelo torch out", torch_out(), "k"),
                                ("palo_suelo lamp out", lamp_out(), "k"), ("palo_suelo lamp", lamp_lit(), "k"),
                                ("palo_suelo stick", stick_lit(), "k")):
        found += kit.problems(picture, (edge,), name)
    for number, who in enumerate(SLOTS + HATS):
        for gesture, ways in FIST.items():
            for turn, fists in ways.items():
                # what the game's own run leaves open (tall hair at the cell's top row, a neck) is not this page's
                for index in range(len(fists)):
                    lines = kit.problems(moving(who, f"{gesture}_{turn}", index), ("k",))
                    known = kit.problems(moving(who, f"run_{turn}", index), ("k",)) if gesture == "corre" else []
                    found += [f"{number} {gesture}_{turn} {index}{line}" for line in lines if line not in known]
                    if gesture.startswith("cabo") and _hair_near(who, gesture, turn, index):
                        found.append(f"{number} {gesture}_{turn} {index}: less than 2 px between flame and hair")
    return found


def _hair_near(who, gesture, turn, index):
    """Whether the flame of the last half comes within 2 px of the head it burns beside, or over it."""
    fist, root = FIST[gesture][turn][index], UP["cabo"][1]
    foot, head = fist[1] - GRIP[1] + root[1], moving(who, f"{gesture}_{turn}", index)
    flame = [(fist[0] - GRIP[0] + root[0] + x - 20, foot + y - 20) for cell in CANDELA[BURNS["cabo"]]
             for y in range(CELL) for x in range(40) if cell.alpha(x, y) and y < 18]
    return any(0 <= x - gap < CELL and 0 <= y < CELL and head.alpha(x - gap, y) for x, y in flame for gap in range(3))


def _at_the_hand(name, line):
    """Whether a pixel with no outline is one that touches the hand, which closes it."""
    x, y = map(int, re.search(r"\((\d+),(\d+)\)", line).groups())
    return HOLE[0] - 1 <= x <= HOLE[0] + 2 and HOLE[1] - 1 <= y <= HOLE[1] + 2


def main():
    for name, picture in sheets().items():
        kit.write(kit.side_by_side(picture), name)
    for name, picture in boards().items():
        kit.write(picture, name, kit.BOARDS)
    found = problems()
    for line in found:
        print(line, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
