"""Paints the people of the hotel's night (docs/v2/art/hotel-gente.md): the guard and his lantern, the chambermaid, the
man of the boats, the singer, the trio and the four guests who dance.

Run as `python3 -I docs/v2/art/painters/hotel_gente.py`; it writes

- docs/v2/art/sheets/people/: their heads and clothes, from people_hotel_gente.json; Zenaida's with their .tres;
- docs/v2/art/sheets/: hotel_evelio.png, hotel_evelio_luz.png and the others' sheets, cells of 48x40, and
  hotel_zenaida_retrato.png, her bust; docs/v2/art/data/zenaida.tres, her look;
- docs/v2/art/boards/hotel_gente_*.png.

Their arms are gestures_hotel_gente.txt, in the letters of tools/art/gestures.txt; here they are laid on the one person
who has them, and what they hold is painted over. The other painters of the hotel take `who(name)`, the sheet of
somebody as the game puts a person together. Letters are paint.KEYS.
"""
import functools
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import amarillo  # noqa: E402
import gestures  # noqa: E402
import hotel  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, mirrored, outline, over, rect, stamp  # noqa: E402

PEOPLE, DATA = kit.SHEETS / "people", kit.OUT / "data"
RECIPE = kit.HERE / "people_hotel_gente.json"
GESTURES = kit.HERE / "gestures_hotel_gente.txt"

# ---- who they are ------------------------------------------------------------------------------------

## The hotel's turquoise as its shirts are, light to dark.
TURQUOISE = ("#8be8e0", "#4fc7d1", "#2fa9c4", "#2670a8")
WHO = {
    "evelio": {"body": "body_man", "skin": 2, "outfit": "outfit_hotel", "hair": "hair_evelio", "cloth": TURQUOISE},
    "zenaida": {"body": "body_woman", "skin": 1, "outfit": "outfit_hotel_delantal", "hair": "hair_zenaida",
                "cloth": TURQUOISE},
    "cuco": {"body": "body_man", "skin": 1, "outfit": "outfit_hotel_barriga", "hair": "hair_cuco", "cloth": TURQUOISE},
    "cantante": {"body": "body_woman", "skin": 1, "outfit": "outfit_lentejuelas", "hair": "hair_cantante",
                 "cloth": ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")},
    # Three shirts of one cut that have been washed apart.
    "guitarra": {"body": "body_man", "skin": 0, "outfit": "outfit_trio", "hair": "hair_guitarrista",
                 "cloth": ("#3bb8cf", "#2b93bd", "#2670a8", "#2a5578")},
    "tres": {"body": "body_man", "skin": 2, "outfit": "outfit_trio", "hair": "hair_tresero",
             "cloth": ("#8be8e0", "#62d5d8", "#3bb8cf", "#2b93bd")},
    "bongo": {"body": "body_man", "skin": 1, "outfit": "outfit_trio", "hair": "hair_bongosero",
              "cloth": ("#ffffff", "#8be8e0", "#8fe0f0", "#45a9cf")},
    "ella": {"body": "body_woman", "skin": 2, "outfit": "outfit_kaftan", "hair": "hair_huesped_ella",
             "cloth": ("#d9a066", "#df7126", "#8f563b", "#663931")},
    "el": {"body": "body_man", "skin": 0, "outfit": "outfit_medias", "hair": "hair_huesped_el",
           "cloth": ("#cbdbfc", "#d77bba", "#76428a", "#45283c")},
    "toalla": {"body": "body_woman", "skin": 1, "outfit": "outfit_pareo", "hair": "hair_huesped_toalla",
               "cloth": ("#5b6ee1", "#3f3f74", "#222034", "#222034")},
    "quemado": {"body": "body_man", "skin": 0, "outfit": "", "hair": "hair_huesped_quemado", "item": "item_marcas",
                "cloth": ("#d95763", "#d95763", "#ac3232", "#663931")},
}
GUESTS = ("ella", "el", "toalla", "quemado")
## Whoever has something under the nose, or a mouth, has the eyes one row higher than the body's: their head's part
## paints them there, with a full row of skin under them. White eyes that touch a white moustache are one white grin.
EYES_UP = ("evelio", "cuco", "cantante", "tres", "bongo", "el", "toalla", "quemado")
## Sunburn: what the palest skin becomes, light to dark. No look of the game has it, so he is only ever a sheet.
BURNT = {"#ffedde": "#dca68d", "#eec39a": "#d95763", "#dca68d": "#ac3232", "#8f563b": "#663931"}


## How far a step raises the body: the walk's own.
BOB = (0, -1, -1, 0, -1, -1)


def _swapped(image, table):
    return kit._swap(image, {png.parse_colour(a)[:3]: png.parse_colour(b)[:3] for a, b in table.items()})


@functools.lru_cache(maxsize=None)
def _dressed(name):
    """Somebody's body in their clothes, and their head's part: two whole sheets."""
    given = WHO[name]
    cloth = given.get("cloth", kit.CLOTH)
    clothed = kit.person(given["body"], given["skin"], given["outfit"], cloth=cloth, folder=PEOPLE)
    if name == "quemado":
        clothed = _swapped(clothed, BURNT)
    if name == "cuco":
        # The four shades a gesture's arms would take from him: he has his own, and they are holes in his shirt.
        for step, lift in enumerate(BOB):
            for x, key in ((12, "X"), (13, "X"), (14, "X"), (15, "w")):
                clothed.set(step * kit.CELL + x, 22 + lift, RGBA[key])
    return over(clothed.copy(), kit.part(given["item"], PEOPLE)) if "item" in given else clothed


@functools.lru_cache(maxsize=None)
def _head(part):
    return kit.part(part, PEOPLE)


@functools.lru_cache(maxsize=None)
def who(name):
    """The whole 320x128 sheet of one of them, as LookComposer puts a person together."""
    return over(_dressed(name).copy(), _head(WHO[name]["hair"]))


# ---- one frame ---------------------------------------------------------------------------------------

## A cell of the sheets of this piece, where in it a person's 32x32 goes, and the pixel that is their point.
CELL, AT, FOOT = (48, 40), (8, 8), (24, 35)
FACINGS = ("down", "side", "up")


@functools.lru_cache(maxsize=None)
def _arms():
    made = gestures.settle(gestures.parse(GESTURES.read_text(encoding="utf-8")))
    return {(g.name, g.facing): g.frames[0].pixels for g in made}


@functools.lru_cache(maxsize=None)
def _inks(name):
    """The letters of the arms' drawings in somebody's own skin and cloth."""
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    skin = [ramps.get(x, WHO[name]["skin"])[:3] for x in range(4)]
    if name == "quemado":
        skin = [png.parse_colour(text)[:3] for text in BURNT.values()]
    inks = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    inks["x"] = RGBA["."]
    inks.update({key: colour + (255,) for key, colour in zip("WXYZ", skin)})
    inks.update({key: png.parse_colour(text)[:3] + (255,)
                 for key, text in zip("1234", WHO[name].get("cloth", kit.CLOTH))})
    return inks


def _arm(name, facing):
    """An arm's drawing; from behind, the one from the front if it has none of its own."""
    return _arms().get((name, facing)) or _arms()[name, "down"]


def _lay(out, sheet, cell, rows, by):
    ox, oy = cell[0] * kit.CELL, cell[1] * kit.CELL
    for y in rows:
        for x in range(kit.CELL):
            if sheet.alpha(ox + x, oy + y) and 0 <= x + by[0] < kit.CELL and 0 <= y + by[1] < kit.CELL:
                out.set(x + by[0], y + by[1], sheet.get(ox + x, oy + y))


def frame(name, facing, step=0, arms=(), things=(), head=(0, 0), torso=(0, 0), legs=None, hair=None, source=None,
          behind=(), eyes_shut=False):
    """Somebody in one of the cells above. `step` is the frame of their walk; `arms` names drawings of the recipe, "~"
    before one that is laid mirrored; `things` and `behind` are (picture, x, y) laid over and under them in the 32x32
    cell's own pixels, up with the body on a step; `legs` is another step's legs."""
    row = FACINGS.index(facing)
    cell, lift = source or (step, row), 0 if source else BOB[step]
    clothed, out = _dressed(name), png.blank(kit.CELL, kit.CELL)
    _lay(out, clothed, cell if legs is None else (legs, row), range(25, 32), (0, 0))
    _lay(out, clothed, cell, range(18, 25), torso)
    for gap in range(head[1], torso[1]):
        _lay(out, clothed, cell, range(18, 19), (torso[0], gap))
    _lay(out, clothed, cell, range(18), head)
    inks = _inks(name)
    _lay(out, _head(hair or WHO[name]["hair"]), cell, range(32), head)
    if eyes_shut and facing != "up":
        for x in (13, 14, 17, 18) if facing == "down" else (18, 19):
            for y, key in enumerate("X#X"):
                out.set(x + head[0], 14 - (name in EYES_UP) + y + head[1] + lift, inks[key])
    for arm in arms:
        flip = arm.startswith("~")
        for (x, y), key in _arm(arm.lstrip("~"), facing).items():
            x, y = (31 - x if flip else x) + torso[0], y + lift + torso[1]
            if 0 <= x < kit.CELL and 0 <= y < kit.CELL:
                out.set(x, y, inks[key])
    if WHO[name].get("wide"):
        _lay(out, clothed, cell, range(WHO[name]["wide"], 25), torso)
    whole = canvas(*CELL)
    for picture, x, y in behind:
        over(whole, picture, AT[0] + x, AT[1] + y + lift)
    over(whole, out, *AT)
    for picture, x, y in things:
        over(whole, picture, AT[0] + x, AT[1] + y + lift)
    return closed(whole)


def closed(image):
    """The black line round a figure, wherever a piece laid on another or a body cut and moved has left it open, or has
    left one of the dark tones for it."""
    missing, near = [], ((1, 0), (-1, 0), (0, 1), (0, -1))
    for y in range(image.height):
        for x in range(image.width):
            beside = [(x + dx, y + dy) for dx, dy in near if 0 <= x + dx < image.width and 0 <= y + dy < image.height]
            if image.alpha(x, y):
                if kit.KEY_OF.get(image.get(x, y)[:3]) in ("n", "p", "q") and any(not image.alpha(*at) for at in beside):
                    missing.append((x, y))
            elif any(image.alpha(*at) and kit.KEY_OF.get(image.get(*at)[:3]) not in ("k", "n", "p", "q")
                     for at in beside):
                missing.append((x, y))
    for x, y in missing:
        image.set(x, y, RGBA["k"])
    return image


# ---- the guard ---------------------------------------------------------------------------------------

## His lantern: the hotel's turquoise enamel, a globe between a cap and a base, and the wire it hangs by. "*" is glass.
LANTERN = (
    "..kkk..",
    ".k...k.",
    ".kYXNk.",
    "kk***kk",
    "k*****k",
    "k*****k",
    "kk***kk",
    ".kXNKk.",
    "kYXNNKk",
    "kkkkkkk",
)
GLASS = {"off": (".Css.", "CCssa", "Csssa", ".ssa."), "lit": (".1w1.", "1wwwy", "1wwyy", ".yyo.")}
GLASS_AT = (1, 3)
## His keys on their ring, swinging: hanging straight, and out to the left.
KEYS_HUNG = {0: (".C.", "yCs", "yts", "y.s"), -1: ("..C", ".yC", "yts", "yt."), 1: ("C..", "Cy.", "sty", ".ty")}
SWING = (-1, 0, 1, 1, 0, -1)
## His cap when it is off his head: flat on his chest, its crown to us and his fingers over it. Seen edge on it is a grey
## bar, and with a fist at its end a pistol. And the fingers that hold the edge of it when it goes up.
CAP_ON_CHEST = (
    "..kkkk..",
    ".kCCssk.",
    "kCsssssk",
    "bbbsssak",
    "bpbssaak",
    "kDDDDDDk",
    ".kkkkkk.",
)
EDGE_HELD = (
    ".kk.",
    "kbbk",
    "bbpk",
    "kbpk",
)


def lantern(look="off", metal=True):
    image = canvas(7, 10)
    if metal:
        stamp(image, [row.replace("*", ".") for row in LANTERN], 0, 0)
    if look:
        stamp(image, GLASS[look], *GLASS_AT)
    return image


def picture(rows, line):
    """Rows of keys as a picture, with a closed line of the key `line` round them."""
    image = canvas(max(len(row) for row in rows) + 2, len(rows) + 2)
    stamp(image, rows, 1, 1)
    return outline(image, line)


def picture_as(rows):
    """Rows of keys as they are."""
    image = canvas(max(len(row) for row in rows), len(rows))
    stamp(image, rows, 0, 0)
    return image


## Where the lantern hangs, low and lifted to see a face, and where the keys do, by the way he faces.
HANGS = {"down": (21, 21), "side": (21, 21), "up": (4, 21)}
LIFTED = {"down": (22, 11), "side": (23, 13), "up": (3, 11)}
BELT = {"down": (9, 23), "side": (12, 23), "up": (18, 23)}


def evelio(facing, step=0, night=False, act="", beat=0, only=""):
    """The guard. `act` is "" (walking or standing), "visera" (a hand to his cap), "alza" (up with it), "pide" (it lies
    on his chest while he asks, and the other hand is open, or lifts the lantern), "adios" 0 and 1 (he waves it), "show"
    0 and 1 (very straight, and one foot). With `only` "glass", the lantern's lit glass and nothing else."""
    things, arms, head, hair, lifted, legs = [], [], (0, 0), None, False, None
    swing = SWING[step] if not act else beat if act == "show" else 0
    things.append((picture(KEYS_HUNG[swing], "k"), *BELT[facing]))
    turned = "~" if facing == "up" else ""
    if act == "visera":
        arms.append(turned + "visera")
    elif act in ("alza", "adios"):
        waves = act == "adios" and beat
        arms.append(turned + ("saluda" if waves and facing == "side" else "alza"))
        hair, up = "hair_evelio_descubierto", -6 if act == "alza" else -7 + beat
        cap = kit.cut(_head("hair_evelio"), 0, FACINGS.index(facing) * 32, 32, 11 if facing == "side" else 10)
        if facing == "side":
            # Held by the tip of its peak, before his face and clear of it.
            across = 4 if waves else 2
            things += [(cap, across, up), (picture_as(EDGE_HELD), 23 + across, 7 + up)]
        else:
            fingers_at = {"down": (mirrored(picture_as(EDGE_HELD)), 5), "up": (picture_as(EDGE_HELD), 23)}[facing]
            things += [(cap, {"down": -3, "up": 3}[facing] if waves else 0, up), (*fingers_at, 7 + up)]
    elif act == "pide":
        arms.append("~pecho" if facing == "up" else "gorra")
        hair, head = "hair_evelio_descubierto", (0, 1)
        if facing != "up":
            things.append((picture_as(CAP_ON_CHEST), *{"down": (12, 19), "side": (13, 21)}[facing]))
        if night:
            lifted = beat == 1
        else:
            arms.append(turned + "palma")
    elif act == "show" and beat:
        legs = 1
    if night:
        if facing == "side" and act in ("visera", "alza", "adios"):
            # The arm of the lantern is the one that hung: he has two.
            arms.append("tronco")
        arms.append(turned + ("alumbra" if lifted else "farol"))
        x, y = (LIFTED if lifted else HANGS)[facing]
        things.append((lantern("lit"), x, y))
        if only == "glass":
            out = canvas(*CELL)
            return over(out, lantern("lit", metal=False), AT[0] + x, AT[1] + y + (BOB[step] if not act else 0))
    return frame("evelio", facing, step, arms, things, head=head, hair=hair, legs=legs)


# ---- the chambermaid ---------------------------------------------------------------------------------

## The swan she folds out of a towel, as wide as a hand of bananas: a long neck, two raised wings, the towel's own
## turquoise stripe across its breast.
SWAN = (
    "...kkk..........",
    "..kwwwk.........",
    ".kwkwwk.........",
    "koowwCk...kk....",
    ".kkkwCk.kkwwk...",
    "...kwCkkwwCwk...",
    "..kwwCkwwCwCk...",
    "..kwCkwwwCwCsk..",
    ".kwwCwwwCwCCsk..",
    ".kwwwwwwwwCCsk..",
    ".kXXXXXXXXNNKk..",
    ".kwwwwwwwCCssk..",
    "..kwCCCCCCssk...",
    "...kkkkkkkkk....",
)


def swan():
    image = canvas(16, 16)
    stamp(image, SWAN, 1, 1)
    return image


def cloth(width, height, stripe=True, folds=()):
    """A piece of the hotel's linen hanging straight: white, pale in its folds, its stripe near the foot."""
    image = canvas(width, height)
    rect(image, 0, 0, width, height, "w")
    for x in folds:
        rect(image, x, 1, 1, height - 1, "C")
    rect(image, width - 2, 0, 2, height, "C")
    rect(image, width - 1, 1, 1, height - 1, "s")
    if stripe:
        rect(image, 0, height - 5, width, 2, "X")
        rect(image, width - 2, height - 5, 2, 2, "N")
        rect(image, 0, height - 2, width, 1, "R")
    rect(image, 0, height - 1, width, 1, "C")
    return image


def lined(image, key="k"):
    whole = canvas(image.width + 2, image.height + 2)
    over(whole, image, 1, 1)
    return outline(whole, key)


def sheet_up():
    """The sheet at the full length of her arms: it hides all of her but her fingers, her feet and her hair."""
    piece = cloth(40, 23, folds=(5, 6, 13, 21, 22, 30, 35))
    # It hangs from two hands: the top edge sinks between them and the corners past them fall.
    for x in range(40):
        drop = {0: 5, 1: 4, 2: 3, 3: 2, 4: 1, 5: 1}.get(min(x, 39 - x), 0)
        sag = 0 if x < 9 or x > 30 else (1 if x < 12 or x > 27 else 2)
        for y in range(max(drop, sag)):
            piece.set(x, y, RGBA["."])
    return lined(piece)


def fingers(name, x, y):
    """Two knuckles over an edge."""
    image, inks = canvas(4, 3), _inks(name)
    for dx, dy, key in ((0, 1, "#"), (1, 0, "#"), (2, 0, "#"), (3, 1, "#"), (1, 1, "X"), (2, 1, "Y"), (1, 2, "Y"),
                        (2, 2, "Y")):
        image.set(dx, dy, inks[key])
    return image, x, y


def zenaida(act, beat=0):
    """"dobla" 0 to 4 (the sheet, bigger than she is, gets smaller), "cisne" 0 to 2, "llama" (to us) and "llama_side" 0
    and 1, "pulsera" 0 and 1 (on the wrist of whoever stands before her)."""
    def held(width, height, x, y, hands, folds=(), arms=("junta",), nod=0, **more):
        piece = lined(cloth(width, height, folds=folds))
        return frame("zenaida", "down", arms=arms, head=(0, nod), things=[(piece, x, y)] + [
            fingers("zenaida", hx, y - 1 if hy is None else hy) for hx, hy in hands], **more)
    if act == "dobla":
        if beat == 0:
            return frame("zenaida", "down", things=[(sheet_up(), -5, 4), fingers("zenaida", 4, 3),
                                                    fingers("zenaida", 24, 3)])
        if beat == 1:
            return held(26, 10, 2, 18, ((2, None), (26, None)), (6, 12, 13, 19))
        if beat == 2:
            return held(18, 10, 6, 18, ((6, None), (22, None)), (5, 11))
        if beat == 3:
            return held(13, 8, 8, 19, ((7, 21), (20, 21)), (6,), nod=1)
        return held(11, 5, 9, 19, ((8, 20), (19, 20)), nod=1, eyes_shut=True)
    if act == "cisne":
        if beat == 0:
            return held(15, 7, 7, 19, ((6, 19), (21, 19)), (7,))
        if beat == 1:
            return frame("zenaida", "down", arms=("junta",), head=(0, 1), things=[
                (picture(ROLLS, "k"), 8, 19), fingers("zenaida", 7, 21), fingers("zenaida", 20, 21)])
        # Beside her face and not before it.
        return frame("zenaida", "down", arms=("junta",), things=[(swan(), 3, 15)])
    if act.startswith("llama"):
        facing = "side" if act.endswith("side") else "down"
        return frame("zenaida", facing, arms=("bocina",), head=(0, -beat))
    # The band hotel_huesped has painted on every wrist, open and then shut.
    band = picture((("x..x", "N..N"), ("xx", "NN"))[beat], "k")
    return frame("zenaida", "side", arms=("pone",), head=(0, 1), things=[(band, 22 + beat, 15 + 2 * beat)])


## The towel rolled from both ends, which is how a swan begins.
ROLLS = (
    ".wwC....wwC.",
    "wCwCwwwwCwCs",
    "wwCCXXXXwCCs",
    ".wCwwwwwCCs.",
)

## Her bust for the talk, 32x32 as tools/art/portraits.json has them.
ZENAIDA = (
    "..........kkkkk..kkkkk..........",
    "........kkottokkkkottokkk.......",
    "......kkottoooosCCsoottookk.....",
    ".....kottoooBBosCCsoooooBoBk....",
    "....kottooBBooosCCsooBBoooBBk...",
    "...kottooBoootoBsssBooooBooBBk..",
    "...ktoooooottooB3tt3BottooBBBk..",
    "..kttoootxooBB3tttttt3BxootoBBk.",
    "..ktooBBoXXoB3tttttttt3XXoooBBk.",
    ".kttoBoooXXB33ttttttt33XXBBooBbk",
    ".ktooooooXXB3tttttttt33XXooBoBbk",
    ".kooottooNKB3bbb333bbb3NKoooBBbk",
    ".kootooooBBbttb333bttbBottoBBBbk",
    ".kooooBBooBB3kkk333kkk3BooooBBbk",
    ".kBooBoooB33kwpkw3kwpkw3BBooBBbk",
    "..kooooBBB3tt2pw33wp2233BooBBbk.",
    "..kBooBoBB3tttt3t33333333BoBBbk.",
    "...kBBoBkB3tttt3tt3333333kBBBbk.",
    "...kkBBBkB3tt333B3B333333kBBbk..",
    "....kkkkkkB33b3333333b33Bkkkkk..",
    ".......kykkB33bbbbbbb33Bkkyk....",
    "......kyyk.kB33BBBBB33Bk.kyyk...",
    ".......kk...kB333t333Bk...kk....",
    ".............kkB333Bkk..........",
    "..........kkkkB3BBBBpkkkk.......",
    ".......kkkxwwwB33333pwwXkkkk....",
    ".....kkxxXXwwwwB333pwwwXXXNNkk..",
    "....kxxXXXXCwwwwB3pwwwCXXXXNNNk.",
    "...kxXXXXwwXCwwwwwwwwCXXwwXXXNNk",
    "...kxXXXXwwXXCCwwwwCCXXXwwXXXNNk",
    "...kXXXXXwwRRRRRRRRRRRRRwwXXXNNk",
    "...kkkkkkkkkkkkkkkkkkkkkkkkkkkkk",
)


def bust():
    image = canvas(32, 32)
    stamp(image, ZENAIDA, 0, 0)
    return image


# ---- the man of the boats ----------------------------------------------------------------------------

## His chair: the white plastic one of every hotel in the world, one leg a little bent. From the front: a slatted back,
## and two arms that come down to the ground as its front legs, wide of whoever sits, so that a chair is seen round him.
CHAIR = (
    "....nnnnnnnnnnnnnn....",
    "...nwwwwwwwwwwwwwCn...",
    "...nwwnwwnwwnwwnwCn...",
    "...nwwnwwnwwnwwnwCn...",
    "...nwwnwwnwwnwwnwCn...",
    "...nwwnwwnwwnwwnwCn...",
    "...nwwnwwnwwnwwnwCn...",
    ".nnnwwwwwwwwwwwwwCnnn.",
    "nwwwnCCCCCCCCCCCCnwwCn",
    "nwCCnwwwwwwwwwwwwnwCsn",
    "nwnnwwwwwwwwwwwwwwnnCn",
    "nwnnwwwwwwwwwwwwwwnnCn",
    "nwnnCCCCCCCCCCCCCCnnCn",
    ".nwnnnnnnnnnnnnnnnnnCn",
    ".nwn...............nCn",
    ".nwn...............nCn",
    "nwn................nCn",
    "nCn................nsn",
    "nnn................nnn",
)
CHAIR_AT = (13, 20)
## What of him is below his chin when he sits: the shirt over the belly, his list against it, a hand at each side.
SAT = (
    "..kkkwwwwwwkkk..",
    ".kXXwwwwwwwwXNk.",
    "kXXXXwwwwwwXXXNk",
    "kXXXXXwwwwXXXXNk",
    "kRRXXXXwwXXXXRRk",
    "kB3kkkkkkkkkk3Bk",
    "k3kBwwwwwwwtk3Bk",
    "k3kBwsswrwwtk3Bk",
    "kkkBwsswrwwtkkkk",
    "kwwBBBBBBBBBkwCk",
    "kwwCkkkkkkkkwwCk",
    ".k33Bk....k33Bk.",
    "..kkk......kkk..",
)
SAT_AT = (16, 26)


def chair(board=False):
    """The chair with nobody in it: his list on the seat, face down on his lunch hour."""
    image = canvas(*CELL)
    stamp(image, CHAIR, *CHAIR_AT)
    if board:
        stamp(image, (".kkkkkkkk.", "kBwwwwwwtk", "kBwsssswtk", "kBBBBBBBtk", ".kkkkkkkk."), 19, 27)
    return image


def cuco(act="apunta", beat=0):
    """"apunta" 0 and 1 (he goes down his list with a finger), "mira" (up at whoever pressed), "mira_side" (over to
    whoever is on that side); on his feet he is his own look."""
    image = canvas(*CELL)
    # Its back is behind him, whole: a corner of it beside his face is a white ear.
    stamp(image, CHAIR[7:], CHAIR_AT[0], CHAIR_AT[1] + 7)
    stamp(image, SAT, *SAT_AT)
    looks = {"mira": (0, 2), "mira_side": (1, 3)}.get(act, (0, 3))
    head = frame("cuco", "down", head=looks)
    rect(head, 0, AT[1] + 18 + looks[1], CELL[0], CELL[1], ".")
    over(image, head)
    # The ballpoint stays in his hat: a finger goes down the list, a boat at a time.
    if act == "apunta":
        stamp(image, (".kkk", "k33B", ".kkk"), 25, 31 + 2 * beat)
    return image


## His arm from the side, from the shoulder to the belt: hanging, gone forward and gone back. No black but at its back and
## under the hand: a line all round it is a hole in his shirt.
ARM_SWUNG = {
    0: ("..XN.", ".LXXN", ".LXXN", ".LRRR", ".k33B", ".k33B", ".k33B", "..kk."),
    1: (".XN...", "LXXN..", "LXXXN.", ".LRRr.", ".k333B", "..k33B", "..k33B", "...kk."),
    -1: ("..XN.", ".LXXN", ".LXXN", "LRRRr", "k33B.", "k33B.", "k33B.", ".kk.."),
}
ARM_AT = {0: (12, 19), 1: (13, 19), -1: (12, 19)}


def strolls(facing, step):
    """Cuco on his feet."""
    if facing != "side":
        return frame("cuco", facing, step)
    swing = (0, 1, 1, 0, -1, -1)[step]
    return frame("cuco", facing, step, things=[(picture_as(ARM_SWUNG[swing]), *ARM_AT[swing])])


# ---- the show ----------------------------------------------------------------------------------------

## The son is 100 beats a minute (tools/audio/score/song_son.json): one frame is half a beat.
FRAME_S = 0.3
GUITAR = (
    ".......................kkk",
    "......................kBbk",
    ".....................kbBk.",
    "....................kBkk..",
    "...................kBk....",
    ".kkkk............kBBk.....",
    "kt333kk.kkk...kkBtkk......",
    "kt33333k333kkkBtkk........",
    "k333333nn33kBBBk..........",
    "k33333nnnnBBB33k..........",
    "k33333nnnnB3333k..........",
    "kB3333BnnB3333Bk..........",
    ".kB33BBk333BBBk...........",
    "..kkkkk.kkkkkk............",
)
TRES = (
    "...................kkk",
    "..................kbBk",
    ".................kBbk.",
    "................kBkk..",
    "...............kBk....",
    "...kkkkk.....kkBk.....",
    ".kkWSSSSkk.kkBtk......",
    "kWWSSSSSSSkBtkk.......",
    "kWSSSnnSSSBtk.........",
    "kSSSnnnnSBZZk.........",
    "kSSSnnnnSSZZk.........",
    "kSSBBnnSSZZk..........",
    ".kZZSSSZZZk...........",
    "..kkkkkkkk............",
)
BONGOS = (
    ".kkkkkk..kkkk.",
    "kWwwwWSkkwwwWk",
    "kSWWWSZkkSWWSk",
    "kRkkkkpkkRkkpk",
    "kRRrrrpkkRrrpk",
    "kaRrrrdkkaRrdk",
    ".kkkkkk..kkkk.",
)
## The knees of whoever sits with the drums between them.
KNEES = (
    ".kkkk............kkkk.",
    "kqnnnk..........kqnnnk",
    "kqnnnk..........kqnnnk",
    ".knnk............knnk.",
    ".knnk............knnk.",
    ".kkkkk..........kkkkk.",
)


def _hand(name, x, y):
    image, inks = canvas(4, 4), _inks(name)
    for dx, dy, key in ((1, 0, "#"), (2, 0, "#"), (0, 1, "#"), (1, 1, "X"), (2, 1, "X"), (3, 1, "#"), (0, 2, "#"),
                        (1, 2, "X"), (2, 2, "Y"), (3, 2, "#"), (1, 3, "#"), (2, 3, "#")):
        image.set(dx, dy, inks[key])
    return image, x, y


def strings(name, beat):
    """The guitar and the tres: the right hand goes over the strings, the left one up and down the neck, a foot beats
    time."""
    guitar, high = name == "guitarra", (0, 0, 1, 1)[beat]
    rows, x, y = (GUITAR, 4, 15) if guitar else (TRES, 6, 15)
    # The hand that plays has no line of its own, or the hole of the guitar would go with it.
    inks, playing = _inks(name), canvas(5, 5)
    for i, row in enumerate(("#XY..", "#XXY.", ".#XXY", "..#YZ")):
        for j, key in enumerate(row):
            if key != ".":
                playing.set(j, i, inks[key])
    things = [(picture_as(rows), x, y), _hand(name, 20 + high, 18 - high),
              (playing, x + 2 + beat % 2, y + 6 + 2 * (beat % 2))]
    return frame(name, "down", arms=("~bajo", "mastil"), things=things, head=(0, beat % 2),
                 legs=(0, 1, 0, 1)[beat])


def bongos(beat):
    """He sits with the drums between his knees: one hand, the other, and on the last beat his eyes shut, for the
    pleasure of it."""
    left, right = ((0, 3), (3, 0), (0, 3), (2, 2))[beat]
    image = frame("bongo", "down", arms=("bajo", "~bajo"), head=(0, 3 + (beat == 3)), torso=(0, 3), eyes_shut=beat == 3)
    rect(image, 0, AT[1] + 28, CELL[0], 12, ".")
    stamp(image, KNEES, AT[0] + 5, AT[1] + 25)
    stamp(image, BONGOS, AT[0] + 9, AT[1] + 25)
    over(image, *_hand("bongo", AT[0] + 10, AT[1] + 23 - left))
    return over(image, *_hand("bongo", AT[0] + 18, AT[1] + 23 - right))


def singer(beat):
    """The same evening for the four thousandth time, with the same joy: one hand on the microphone that stands at her
    side, the other goes out, goes up and comes home."""
    arm = ("pecho", "~palma", "alza", "alza", "~palma", "bajo")[beat]
    head = ((0, 0), (0, 0), (0, 0), (1, 0), (0, 0), (0, 1))[beat]
    mouth = picture_as(("pp", "bb") if beat in (1, 2, 4) else ("pppp", ".bb."))
    things = [(mouth, (14 if beat == 3 else 15) + head[0], 17)] if 0 < beat < 5 else []
    return frame("cantante", "down", arms=("mastil", arm), head=head, eyes_shut=beat == 3, things=things)


## The son in four half beats: weight on one foot, together, on the other, together.
STEPS = ({"torso": (-1, 0), "head": (-1, 0), "legs": 4}, {"head": (0, 1)}, {"torso": (1, 0), "head": (1, 0), "legs": 1},
         {"head": (0, 1)})
ARMS = {"down": (("alto", "~bajo"), ("bajo", "~bajo"), ("bajo", "~alto"), ("bajo", "~bajo")),
        "side": (("alto",), ("bajo",), ("bajo",), ("alto",))}


def dancing(name, facing, beat):
    """One of the four guests dancing alone, facing us, to the right or away."""
    beat %= 4
    arms = ARMS["side" if facing == "side" else "down"][beat]
    if name == "quemado" and facing == "side":
        arms = [f"{arm}piel" for arm in arms]
    return frame(name, facing, arms=arms, **STEPS[beat])


## The couple, in one cell: hers is the left half. Its point is half way between the two of them.
PAIR, PAIR_FOOT, APART = (64, 40), (32, 35), 17


def _grip(name):
    """The hand of somebody's far arm, come round the back of whoever they hold."""
    image, inks = canvas(3, 4), _inks(name)
    for dx, dy, key in ((1, 0, "#"), (2, 0, "#"), (0, 1, "#"), (1, 1, "X"), (2, 1, "X"), (0, 2, "#"), (1, 2, "X"),
                        (2, 2, "Y"), (1, 3, "#"), (2, 3, "#")):
        image.set(dx, dy, inks[key])
    return image


def couple(beat):
    """0 to 3 they sway in each other's arms; 4 and 5 she goes round under his hand."""
    image = canvas(*PAIR)
    left, right = PAIR_FOOT[0] - APART // 2 - 1 - FOOT[0], PAIR_FOOT[0] + APART // 2 + 1 - FOOT[0]
    if beat < 4:
        sway = ((-1, 0), (0, 1), (1, 0), (0, 1))[beat]
        legs = (4, 0, 1, 0)[beat]
        her = frame("ella", "side", arms=("pareja",), head=sway, torso=(sway[0], 0), legs=legs,
                    things=[(_grip("el"), 11 + sway[0], 20)])
        him = frame("el", "side", arms=("pareja",), head=(-sway[0], sway[1]), torso=(-sway[0], 0),
                    legs=(1, 0, 4, 0)[beat], things=[(_grip("ella"), 11 - sway[0], 18)])
        over(image, mirrored(him), right, 0)
        return over(image, her, left, 0)
    her = frame("ella", ("down", "up")[beat - 4], arms=("bajo", "~alza"), legs=(1, 4)[beat - 4])
    # He has taken a step back: between his face and the arm she goes round under there is a px of ground.
    him = frame("el", "side", arms=("vuelta",), head=(0, beat - 4))
    over(image, mirrored(him), right + 3, 0)
    return over(image, her, left, 0)


## The towel she dances with is behind her, a corner in each hand: where the hands are, up and low, in her cell, how far
## the edge sinks between them, and where its hem ends, its two lower corners a px under the rest.
CORNERS, SAG = {"sube": (4, 13), "baja": (5, 17)}, 5
HEM, HEM_AT = 27, (5, 26)


def dancing_towel(left, right, swing):
    """The towel hung from two hands ("sube" or "baja"), its hem gone to `swing`; the picture's 4, 0 is her cell's 0, 0."""
    image, (lx, ly) = canvas(40, 32), CORNERS[left]
    rx, ry = 31 - CORNERS[right][0], CORNERS[right][1]
    ends = tuple(x + swing for x in HEM_AT)
    for y in range(min(ly, ry), HEM + 1):
        first = lx + max(0, y - ly) * (ends[0] - lx) / (HEM - ly)
        last = rx + max(0, y - ry) * (ends[1] - rx) / (HEM - ry)
        for x in range(lx, rx + 1):
            along = (x - lx) / (rx - lx)
            edge = ly + (ry - ly) * along + SAG * (1 - (2 * along - 1) ** 2)
            hem = HEM if min(abs(x - end) for end in ends) < 2 else HEM - 1
            if not (first <= x <= last and edge <= y <= hem):
                continue
            shade, key = x >= last - 1, "s" if x >= last - 1 else "C" if x % 5 == 3 else "w"
            if HEM - y in (4, 5):
                key = "N" if shade else "X"
            if HEM - y == 2:
                key = "r" if shade else "R"
            dot(image, 4 + x, y, key)
    return outline(image, "k")


def with_towel(beat):
    """She dances with a towel stretched behind her, first one hand up and then the other: she began by drying her back."""
    beat %= 4
    left, right = (("baja", "sube"), ("baja", "baja"), ("sube", "baja"), ("baja", "baja"))[beat]
    side = (-1, 0, 1, 0)[beat]
    return frame("toalla", "down", arms=(left, "~" + right), head=(side, beat % 2), legs=(4, 0, 1, 0)[beat],
                 behind=[(dancing_towel(left, right, -2 * side), -4, 0)])


# ---- the sheets --------------------------------------------------------------------------------------

## What he does in each column of hotel_evelio.png after the six of the walk.
ACTS = (("visera", 0), ("alza", 0), ("pide", 0), ("pide", 1), ("adios", 0), ("adios", 1), ("show", 0), ("show", 1))


def grid(rows, cell=CELL):
    """Cells laid in rows, left to right."""
    out = png.blank(cell[0] * max(len(row) for row in rows), cell[1] * len(rows))
    for y, row in enumerate(rows):
        for x, image in enumerate(row):
            over(out, image, x * cell[0], y * cell[1])
    return out


def sheets():
    """Every sheet of this piece by its file's name."""
    guard = [[evelio(facing, step, night) for step in range(6)]
             + [evelio(facing, 0, night, act, beat=beat) for act, beat in ACTS]
             for night in (False, True) for facing in FACINGS]
    glass = [[evelio(facing, step, True, only="glass") for step in range(6)]
             + [evelio(facing, 0, True, act, beat=beat, only="glass") for act, beat in ACTS] for facing in FACINGS]
    maid = [[zenaida("dobla", beat) for beat in range(5)], [zenaida("cisne", beat) for beat in range(3)],
            [zenaida("llama", 0), zenaida("llama", 1), zenaida("llama_side", 0), zenaida("llama_side", 1)],
            [zenaida("pulsera", 0), zenaida("pulsera", 1)]]
    boats = [[cuco("apunta", 0), cuco("apunta", 1), cuco("mira"), cuco("mira_side")]]
    boats += [[strolls(facing, step) for step in range(6)] for facing in FACINGS]
    band = [[singer(beat) for beat in range(6)], [strings("guitarra", beat) for beat in range(4)],
            [strings("tres", beat) for beat in range(4)], [bongos(beat) for beat in range(4)]]
    guests = [[dancing(name, facing, beat) for beat in range(4)] for name in GUESTS for facing in FACINGS]
    return {"hotel_evelio": grid(guard), "hotel_evelio_luz": grid(glass), "hotel_zenaida": grid(maid),
            "hotel_cuco": grid(boats), "hotel_silla_cuco": grid([[chair(True), chair()]]), "hotel_musicos": grid(band),
            "hotel_pareja": grid([[couple(beat) for beat in range(6)]], PAIR),
            "hotel_baile_toalla": grid([[with_towel(beat) for beat in range(4)]]), "hotel_invitados": grid(guests),
            "hotel_cisne": swan(), "hotel_zenaida_retrato": bust()}


# ---- what the hotel's screens ask for ----------------------------------------------------------------

## How far he sees, which is how far his lantern lights: by night, and while he stands at the show.
REACH, REACH_SHOW = 64, 96


def reach_of(state):
    """He sees, and lights, farther while he stands at the show and the stage is lit."""
    standing = state.get("guard_act") == "show" or state.get("guard") is None
    return REACH_SHOW if state.get("show") and standing else REACH


def thing(image, x, y, lit=None, shade="12x7"):
    """Somebody in a cell of 48x40 with their point at x, y of the island, on the game's own shadow."""
    return hotel.Thing(image, x - FOOT[0], y - FOOT[1], y, lit=lit, shade=(shade, x, y + 1.5),
                       who=(x, y, hotel.SOMEBODY))


def guard_at(state):
    if "guard" in state:
        return state["guard"]
    return hotel.feet(19, 24) if state.get("show") else None


## Where everybody of the show has their point, in the island's pixels: the trio in a row at the back of the stage, the
## singer at its front behind the microphone, the guests on the sand between it and the paving, off the guard's road.
STAGE = {"guitarra": (377, 342), "tres": (426, 342), "bongo": (411, 355), "cantante": (390, 360)}
FLOOR = {"couple": (366, 382), "toalla": (414, 382), "quemado": (440, 380)}
## The magician's night (hotel_turno has him on the stage): the trio on the sand at both sides of it, and three guests
## with their backs to us, clear of him, of whoever is behind his cloth (415, 365) and of the stain on it, and lower than
## the trio. The burnt one goes on dancing.
BESIDE = {"guitarra": (354, 364), "tres": (444, 350), "bongo": (462, 352)}
WATCH = {"ella": (440, 382), "el": (456, 383), "toalla": (472, 382), "quemado": (374, 383)}
## Cuco sits this far west of his cell's middle: his hat is clear of the thatch at his right.
SITS_WEST = 9
## Where he stands by the boats. The boats' board is at his east, so his lantern is always at his west there: he looks
## west, and turned to us he is his own mirror.
BOATS = hotel.feet(19, 42)
## Her cell, by the clothesline.
ZENAIDA_AT = (20, 15)


def show(beat, magician=False):
    """Everybody of the show at `beat`, half beats of the son from any one of them. On the magician's night the stage is
    his (hotel_turno): there is no singer, and the trio plays from the sand at both sides."""
    where = BESIDE if magician else STAGE
    made = [thing(strings(name, beat % 4), *where[name]) for name in ("guitarra", "tres")]
    made.append(thing(bongos(beat % 4), *where["bongo"]))
    if magician:
        return made + [thing(dancing(name, "down" if name == "quemado" else "up", beat - 2 * (name == "quemado")), *at)
                       for name, at in WATCH.items()]
    made.append(thing(singer(beat % 6), *STAGE["cantante"]))
    x, y = FLOOR["couple"]
    made.append(hotel.Thing(couple(beat % 6), x - PAIR_FOOT[0], y - PAIR_FOOT[1], y, shade=("30x6", x, y + 3),
                            who=(x, y, hotel.SOMEBODY)))
    made.append(thing(with_towel(beat), *FLOOR["toalla"]))
    # He does what the others did a beat ago.
    made.append(thing(dancing("quemado", "down", beat - 2), *FLOOR["quemado"]))
    return made


def things(state):
    """`guard` feet px, `guard_facing`, `guard_step`, `guard_act`, `guard_beat`; `show` ("trio", "mago", "conga");
    `beat` (or `frame`), which half beat of the son; `zenaida` and `cuco`, (act, beat) of theirs, or False for
    nobody."""
    hour, made = state.get("hour", "day"), []
    playing = state.get("show") if hour != "day" else None
    beat = state.get("beat", state.get("frame", 0))
    at = guard_at(state)
    if at:
        facing = state.get("guard_facing", "side" if playing and "guard" not in state else
                           "left" if at == BOATS else "down")
        act = state.get("guard_act", "show" if playing and "guard" not in state else "")
        given = (facing.replace("left", "side"), state.get("guard_step", 0), hour != "day", act,
                 state.get("guard_beat", beat % 2 if act == "show" else 0))
        image, lit = evelio(*given), evelio(*given, only="glass") if hour != "day" else None
        if facing == "left" or facing == "down" and at == BOATS:
            image, lit = mirrored(image), mirrored(lit) if lit else None
        made.append(thing(image, *at, lit=lit))
    act = state.get("zenaida", ("dobla", 1))
    if act:
        made.append(thing(zenaida(*act), *hotel.feet(*state.get("zenaida_at", ZENAIDA_AT))))
    act = state.get("cuco", ("apunta", 0) if hour != "night" else None)
    x, y = hotel.feet(16, 43)
    seat = cuco(*act) if act else chair(hour == "day")
    made.append(thing(seat, x - SITS_WEST, y, shade="23x5"))
    if playing and state.get("conga") is None:
        made += show(beat, playing == "mago")
    return made


def lights(state):
    at = guard_at(state)
    return [hotel.Light(*at, reach_of(state), clear=True)] if at and state.get("hour", "day") != "day" else []


# ---- her look ----------------------------------------------------------------------------------------

## The parts that go into the game, as LookPart files: Zenaida is a body like everybody's. The others' heads and clothes
## are only what their sheets are painted from.
PARTS = (("outfit_hotel_delantal", "Uniforme de camarera", "Chambermaid's uniform", 1),
         ("hair_zenaida", "Rizos con palitos de tender", "Curls with clothespins", 2))


def look_file():
    """scenes/npc/looks/zenaida.tres, ready to copy."""
    given, ramp = WHO["zenaida"], []
    for text in given["cloth"]:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(text)[:3]] + ["1"]
    return "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        '[sub_resource type="Resource" id="Look_zenaida"]', 'script = ExtResource("2_player_look")', 'id = &"zenaida"',
        f'body_id = &"{given["body"]}"', f'skin_row = {given["skin"]}', f'outfit_id = &"{given["outfit"]}"',
        f'hair_id = &"{given["hair"]}"', "", "[resource]", 'script = ExtResource("1_look")',
        'look = SubResource("Look_zenaida")', f"clothing = PackedColorArray({', '.join(ramp)})", ""])


# ---- the mark over whoever he has called --------------------------------------------------------------

## The game's own (scripts/ui/body_marks.gd): the closed eye's pixels, by itself as it is over whoever hides.
CLOSED = ("nnnnnnn", "n1nnn1n", "nn111nn", "nn1n1nn", "nnnnnnn")


def eye(share, seen=True):
    """The mark, 11x9: `share` of the seconds are gone. Closed, the lid and its lashes are on the open eye's own plate, so
    that the outline of the mark never changes: on a plate of its own size it is a top hat on its brim."""
    image = canvas(11, 9)
    if seen:
        over(image, png.read_png(kit.ART / "ui" / "eye_open_plate.png"))
    else:
        rect(image, 0, 0, 11, 7, "n")
        stamp(image, CLOSED, 2, 1)
    rect(image, 0, 6, 11, 2, "n")
    rect(image, 1, 8, 9, 1, "n")
    full = "R" if share >= 0.75 else "o" if share >= 0.5 else "1"
    for i in range(9):
        dot(image, 1 + i, 7, full if i < round(share * 9) else "i")
    return image


def top_of(image, foot):
    """How many px over its point a drawing reaches."""
    return foot - next(y for y in range(image.height) if any(image.alpha(x, y) for x in range(image.width)))


def marked(image, figure, x, y, share, seen=True):
    """The mark over a 32x32 figure whose feet are at x, y of the picture: its foot 3 px over the drawn head."""
    head = top_of(figure, amarillo.FEET[1])
    over(image, eye(share, seen), x - 5, y - head - 3 - 9)


# ---- the boards --------------------------------------------------------------------------------------

def _row(images, width, under="beach", tall=44, hour="day", foot=39):
    """Cells of 48x40 (or wider) on a strip of ground, their bottoms level, spread over `width`."""
    out = kit.ground(under, width, tall)
    wide = sum(i.width for i in images)
    gap = (width - wide) / (len(images) + 1)
    x = gap
    for image in images:
        over(out, image, round(x), tall - 2 - image.height)
        x += image.width + gap
    return kit.at_hour(out, hour) if hour != "day" else out


def _trim(image, left=6, right=6):
    return kit.cut(image, left, 0, image.width - left - right, image.height)


def _wrist():
    """The wristband going on: she has the player before her, one cell away."""
    pair = canvas(56, 40)
    over(pair, _trim(zenaida("pulsera", 1)), 0, 0)
    return over(pair, mirrored(kit.pose(kit.person(hair="hair_1"), "side")), 24, 8)


def _in_cell(figure):
    """A 32x32 person in one of this piece's cells."""
    return over(canvas(*CELL), figure, *AT)


def board_things():
    """Everybody and what each of them does, beside a player."""
    player = _in_cell(kit.pose(kit.person(hair="hair_1")))
    wide = 400
    rows = [
        [player] + [evelio("down", step) for step in (0, 1, 2)] + [evelio("side", step) for step in (0, 1, 2)]
        + [evelio("up", 1), evelio("down", act="visera"), evelio("down", act="alza"), evelio("down", act="pide")],
        [evelio("down", 1, True), evelio("side", 1, True), evelio("up", 1, True)]
        + [evelio("down", 0, True, act, beat) for act, beat in (("visera", 0), ("alza", 0), ("pide", 0), ("pide", 1),
                                                                ("adios", 0), ("adios", 1))]
        + [evelio("side", 0, True, "show", beat) for beat in (0, 1)],
        [_trim(zenaida("dobla"), 2, 2)] + [zenaida("dobla", beat) for beat in range(1, 5)]
        + [zenaida("cisne", beat) for beat in range(3)] + [zenaida("llama", 1), zenaida("llama_side", 0)],
        [_wrist(), over(canvas(20, 40), swan(), 2, 23), over(canvas(36, 40), bust(), 2, 5)]
        + [cuco("apunta", 0), cuco("apunta", 1), cuco("mira"), chair(True), chair(), strolls("side", 1),
           strolls("side", 2), frame("cuco", "up", 1)],
        [singer(beat) for beat in range(6)] + [strings("guitarra", 0), strings("tres", 1), bongos(0), bongos(3)],
        [couple(beat) for beat in (0, 2, 4, 5)] + [with_towel(beat) for beat in (0, 1, 2)],
        [dancing(name, facing, beat) for name, facing, beat in (
            ("ella", "down", 0), ("ella", "up", 2), ("el", "down", 2), ("el", "side", 0), ("toalla", "down", 0),
            ("toalla", "up", 2), ("quemado", "down", 0), ("quemado", "down", 2), ("quemado", "side", 0),
            ("quemado", "up", 2))],
    ]
    strips = []
    for index, row in enumerate(rows):
        cells = [_trim(i, 5, 5) if i.width == 48 else i for i in row]
        strips.append(_row(cells, wide, ("beach", "beach", "dune", "beach", "dune", "dune", "dune")[index], 46))
    return kit.scaled(kit.stacked(strips, 1), 4)


def _others(names):
    """People of the game and of v2 from the front, in cells of this piece."""
    return [_in_cell(kit.pose(hotel.somebody(name))) for name in names]


def board_who():
    """Whoever could be taken for somebody else, side by side: by day, at night and in fog."""
    pairs = [
        [evelio("down", night=True)] + _others(("el_amarillo", "garrido", "el_funcionario", "yordan", "balsero_viejo")),
        [cuco("mira"), frame("cuco", "down")]
        + _others(("el_vendedor", "tomas", "el_de_las_toallas", "pasajero_puerco")),
        [frame("zenaida", "down")] + _others(("fefa", "caridad", "la_de_la_lista", "mirta", "rosita")),
        [frame(name, "down") for name in ("cantante", "guitarra", "bongo", "tres")] + _others(("tito", "ramon")),
        [frame(name, "down") for name in ("ella", "el", "toalla", "quemado")] + _others(("turista", "turista_toalla")),
    ]
    strips = [_row([_trim(i) for i in row], 262, "beach", 42) for row in pairs]
    day = kit.stacked(strips, 1)
    front = _row([_trim(i) for i in [evelio("down", night=True), cuco("mira"), frame("zenaida", "down"),
                                     frame("cantante", "down")] + _others(("el_amarillo", "yordan"))], 262, "beach", 42)
    return kit.scaled(kit.stacked([day, kit.at_hour(front, "night"), kit.at_hour(front, "fog")], 1), 4)


def board_faces():
    """Everybody's face from the front and the side, at 8, 3 and 1 times, and three of the game's people after them."""
    names = [(name, WHO[name]["hair"]) for name in WHO]
    names.insert(1, ("evelio", "hair_evelio_descubierto"))
    whole = [over(_dressed(name).copy(), _head(hair)) for name, hair in names]
    whole += [kit.somebody(name) for name in ("garrido", "caridad", "mirta")]
    strips = []
    for facing in ("down", "side"):
        cells = [kit.cut(kit.pose(sheet, facing), 5, 1, 22, 21) for sheet in whole]
        for some in (cells[:8], cells[8:]):
            strips.append(over(kit.ground("beach", 8 * 23, 22), kit.side_by_side(some, 1)))
    small = kit.stacked(strips, 1)
    three = kit.side_by_side([kit.scaled(small, 3), small], 8)
    return kit.stacked([kit.scaled(small, 8), over(canvas(8 * 23 * 8, three.height), three)], 8)


def board_lantern():
    """His light by night and at dusk: on the paving; by the raft, turned to whoever is at its hook, with the lantern up;
    and among the lounge chairs."""
    hook = hotel.feet(18, 45)
    somebody = hotel.person(kit.pose(kit.person(hair="hair_1"), "up"), *hook)
    spots = ((hotel.feet(24, 24), "side", {}, ()),
             (BOATS, "down", {"guard_act": "pide", "guard_beat": 1, "player": hook}, (somebody,)),
             (hotel.feet(19, 38), "down", {}, ()))
    rows = []
    for hour in ("night", "dusk"):
        row = []
        for at, facing, more, extra in spots:
            state = dict({"hour": hour, "guard": at, "guard_facing": facing}, **more)
            row.append(hotel.screen((at[0] - 88, at[1] - 80), state, extra=extra, hud=False, size=(176, 160)))
        rows.append(kit.side_by_side(row, 2))
    return kit.scaled(kit.stacked(rows, 2), 3)


def board_eye():
    """The game's own mark over somebody he has called: the seconds that run, open and closed."""
    sheet, out = kit.person(hair="hair_1"), []
    for hour in ("day", "night"):
        strip = kit.ground("beach", 266, 52)
        stand, low = kit.pose(sheet), kit.pose(sheet, "crouch")
        spots = [(20 + i * 38, stand, share, True) for i, share in enumerate((0, 1 / 3, 0.5, 0.8))]
        spots += [(172, stand, 0.6, False), (210, low, 0.7, False), (246, low, 1.0, False)]
        for x, figure, _share, _seen in spots:
            hotel.shadow(strip, "12x7", x, 45.5)
            over(strip, figure, x - 16, 44 - 27)
        strip = kit.at_hour(strip, hour) if hour != "day" else strip
        for x, figure, share, seen in spots:
            marked(strip, figure, x, 44, share, seen)
        out.append(strip)
    return kit.scaled(kit.stacked(out, 1), 5)


def board_show():
    """The show by night: three of its beats, and the magician's night; nobody on the paved rim."""
    corner, size = (284, 292), (200, 112)
    views = [hotel.screen(corner, {"hour": "night", "show": kind, "beat": beat, "frame": beat}, hud=False, size=size)
             for kind, beat in (("trio", 0), ("trio", 2), ("trio", 4), ("mago", 1))]
    return kit.scaled(kit.stacked([kit.side_by_side(views[:2], 2), kit.side_by_side(views[2:], 2)], 2), 3)


def written_sound(image, words, side=0):
    """The game's window of what is heard, for whoever has it on (scenes/ui/written_sounds.gd)."""
    import balsa
    wide = balsa.width(words) + 14
    balsa.plate(image, 4, 344, wide, 12)
    for column in range(4 if side else 0):
        rect(image, 7 + (column if side < 0 else 3 - column), 349 - column, 1, column * 2 + 1, "y")
    balsa.written(image, words, 14, 345)


## How many px over their point the tail of what each of them says ends: one clear px over their highest frame. At the
## stop Evelio's cap goes up and down in the air, so there it is more. The singer's hang over the string (hotel_piso).
WORDS = {"evelio": 27, "evelio adios": 33, "zenaida": 28, "cuco sentado": 25, "cuco": 28}


def screen_lantern():
    """Two in the morning: his light has come down to the raft, and whoever wants it is one bush away from its edge."""
    at, corner = hotel.feet(14, 43), (0, 516)
    figure = kit.pose(kit.person(hair="hair_1"), "crouch")
    state = {"hour": "night", "guard": BOATS, "player": at}
    view = hotel.screen(corner, state, at, [hotel.person(figure, *at)])
    x, y = at[0] - corner[0], at[1] - corner[1]
    stamp(view, CLOSED, x - 3, y - top_of(figure, amarillo.FEET[1]) - 3 - 5)
    written_sound(view, "Llaves", 1)
    return kit.scaled(view, 2)


def screen_called():
    """Noon at the foot of the lobby: called from six tiles away, two seconds gone. The prompt to tell him the truth is
    up only within the reach of a press."""
    at, his, corner = hotel.feet(34, 24), hotel.feet(28, 24), (232, 212)
    figure = mirrored(kit.pose(kit.person(hair="hair_1"), "side"))
    state = {"hour": "day", "guard": his, "guard_facing": "side", "guard_act": "pide", "player": at}
    view = hotel.screen(corner, state, at, [hotel.person(figure, *at)])
    x, y = at[0] - corner[0], at[1] - corner[1]
    marked(view, figure, x, y, 1 / 3)
    hotel.call(view, "Disculpe, ¿usted es huésped? Es que por este caminito nada más paso yo.", his[0] - corner[0],
               his[1] - corner[1] - WORDS["evelio"])
    return kit.scaled(view, 2)


BOARDS = {
    "hotel_gente_cosas": board_things,
    "hotel_gente_quien": board_who,
    "hotel_gente_caras": board_faces,
    "hotel_gente_farol": board_lantern,
    "hotel_gente_ojo": board_eye,
    "hotel_gente_show": board_show,
    "hotel_gente_pantalla_farol": screen_lantern,
    "hotel_gente_pantalla_llamado": screen_called,
}


## The sheets with faces, and which of their pixels are of the one pale face with bare eyes, the gentleman's of the couple
## (the guitar has his glasses). His own skin is light, so his eyes may touch it; everybody else's touch nothing light.
FACES = {"hotel_evelio": None, "hotel_zenaida": None, "hotel_cuco": None, "hotel_musicos": None,
         "hotel_pareja": lambda x, y: x % PAIR[0] >= PAIR_FOOT[0], "hotel_baile_toalla": None,
         "hotel_invitados": lambda x, y: y // CELL[1] // 3 == 1}
LIGHT, WHITE = "wCsxzXYy1WTS45EZ", "wCsxzXYy1WE"


def grins(name, image, pale=None):
    """Where the white of an open eye (two whites one over the other, the pupil's black and grey beside them) touches
    anything light: the two are one white grin."""
    def key(x, y):
        inside = 0 <= x < image.width and 0 <= y < image.height and image.alpha(x, y)
        return kit.KEY_OF.get(image.get(x, y)[:3]) if inside else ""
    for y in range(image.height):
        for x in range(image.width):
            if key(x, y) != "w" or key(x, y + 1) != "w":
                continue
            light = WHITE if pale and pale(x, y) else LIGHT
            for pupil in (x - 1, x + 1):
                if key(pupil, y) == "k" and key(pupil, y + 1) == "D":
                    round_it = [(xx, yy) for xx in (x - 1, x, x + 1) for yy in range(y - 1, y + 3)
                                if (xx, yy) not in ((x, y), (x, y + 1))]
                    yield from (f"{name} ({xx},{yy}) is light and touches the white of an eye" for xx, yy in round_it
                                if key(xx, yy) and key(xx, yy) in light)


def problems(made):
    """What breaks the art rules, or the page, in the finished sheets."""
    found = []
    for name in WHO:
        # Everybody's eyes are the game's: two whites and their pupil, in the front and the side. The guitar has glasses.
        for facing, wanted in (("down", 2), ("side", 1)):
            keys = [[kit.KEY_OF.get(kit.pose(who(name), facing).get(x, y)[:3]) for x in range(32)] for y in range(32)]
            there = [(x, y) for y in range(12, 18) for x in range(12, 20) if keys[y][x] == keys[y + 1][x] == "w"
                     and any(keys[y][x + side] == "k" and keys[y + 1][x + side] == "D" for side in (-1, 1))]
            if len(there) != wanted and name != "guitarra":
                found.append(f"{name} {facing} has {len(there)} eyes and not {wanted}")
    for name, pale in FACES.items():
        found += grins(name, made[name], pale)
    for name, image in made.items():
        # The lantern's glass alone is laid over the lantern: it has no line of its own. A chair is furniture: navy.
        lines = {"hotel_evelio_luz": (), "hotel_cuco": ("k", "n"), "hotel_silla_cuco": ("n",)}
        found += kit.problems(image, lines.get(name, ("k",)), name)
    for facing in FACINGS:
        for step in range(6):
            by_day, by_night = evelio(facing, step), evelio(facing, step, True)
            if top_of(by_day, FOOT[1]) != top_of(by_night, FOOT[1]):
                found.append(f"evelio {facing} {step} is not as tall by night")
    speaking = {
        "evelio": [evelio(facing, step) for facing in FACINGS for step in range(6)]
        + [evelio(facing, act=act) for facing in FACINGS for act in ("visera", "pide", "show")],
        "evelio adios": [evelio(facing, 0, True, "adios", beat) for facing in FACINGS for beat in (0, 1)],
        "zenaida": [zenaida(act, beat) for act in ("dobla", "cisne", "llama", "llama_side") for beat in (0, 1)],
        "cuco sentado": [cuco("apunta"), cuco("mira"), cuco("mira_side")],
        "cuco": [strolls(facing, step) for facing in FACINGS for step in range(6)]}
    for name, frames in speaking.items():
        if WORDS[name] != 1 + max(top_of(image, FOOT[1]) for image in frames):
            found.append(f"the words of {name} are not one px over the highest frame")
    for name, (x, y) in STAGE.items():
        if not (368 <= x < 432 and 336 <= y < 368):
            found.append(f"{name} is not on the stage")
    for name, (x, y) in FLOOR.items():
        for foot in (x - APART // 2 - 1, x + APART // 2 + 1) if name == "couple" else (x,):
            if hotel.glyph(foot // 16, y // 16) == "=":
                found.append(f"{name} dances on the paving")
    return found


def main(names=()):
    """Every sheet and every board; with names, those boards alone. Whatever breaks a rule is printed, and then 1."""
    found = []
    if not names:
        kit.recipe_parts(RECIPE, PEOPLE)
        made = sheets()
        for name, image in made.items():
            kit.write(image, name)
        for name, spanish, english, layer in PARTS:
            (PEOPLE / f"{name}.tres").write_text(amarillo.part_file(name, spanish, english, layer), encoding="utf-8",
                                                 newline="\n")
        DATA.mkdir(parents=True, exist_ok=True)
        (DATA / "zenaida.tres").write_text(look_file(), encoding="utf-8", newline="\n")
        found = problems(made)
    for name, paint in BOARDS.items():
        if not names or name in names:
            kit.write(paint(), name, kit.BOARDS)
    print("\n".join(found))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
