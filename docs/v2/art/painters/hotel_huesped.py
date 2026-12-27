"""Paints what a guest of the hotel wears, and who is there by day: Yordan, Migdalia, Doreen, the four of the pool.

docs/v2/art/hotel-huesped.md says what each picture is for. Run as `python3 -I docs/v2/art/painters/hotel_huesped.py`;
it writes

- docs/v2/art/sheets/people/: the wristband and the towel as look parts for each figure, the heads and the clothes of
  people_hotel_huesped.json, each with its .tres; docs/v2/art/data/: the look files;
- docs/v2/art/sheets/: the three icons, the row's picture, and the sheets of whoever sits, lies or serves;
- docs/v2/art/boards/hotel_huesped_*.png.

Letters are paint.KEYS. `things(state)` is what hotel.py asks for.
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import amarillo  # noqa: E402
import check  # noqa: E402
import hotel  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402
import rim  # noqa: E402
import things as icons  # noqa: E402
from paint import KEY_OF, RGBA, canvas, dot, key_at, mirrored, outline, over, rect, stamp  # noqa: E402

PEOPLE, DATA = kit.SHEETS / "people", kit.OUT / "data"
RECIPE = kit.HERE / "people_hotel_huesped.json"
_kept = {}


def once(paint):
    """Painted once a run: the boards of six painters ask for it many times."""
    def kept(*args):
        key = (paint.__name__,) + args
        if key not in _kept:
            _kept[key] = paint(*args)
        return _kept[key]
    kept.__name__ = paint.__name__
    return kept


# ---- the wristband -----------------------------------------------------------------------------------

## Where the wrist is in each walk frame of the game's body, all outfits alike, because every outfit is laid on the
## same arms: first the last pixels of the sleeve, then the first of the hand, across the arm. It is the hand on our
## left from the front, the near one from the side and the same one again from behind. The other poses come from these
## by poses.py.
WRISTS = {
    "down": (((10, 21), (11, 21), (10, 22), (11, 22)), ((11, 20), (12, 20), (11, 21)), ((11, 20), (12, 20), (11, 21)),
             ((10, 21), (11, 21), (10, 22), (11, 22)), ((11, 19), (12, 19), (11, 20), (12, 20)),
             ((11, 18), (12, 18), (11, 19), (12, 19))),
    "side": (((14, 21), (15, 21), (14, 22), (15, 22)), ((17, 20), (17, 21), (18, 20), (18, 21)),
             ((18, 19), (18, 20), (19, 19), (19, 20)), ((14, 21), (15, 21), (14, 22), (15, 22)),
             ((14, 20), (15, 21), (13, 21), (14, 22)), ((13, 21), (13, 22), (12, 21), (12, 22))),
    "up": (((20, 21), (21, 21), (20, 22), (21, 22)), ((19, 20), (20, 20), (19, 21), (20, 21)), ((19, 20), (20, 20)),
           ((20, 21), (21, 21), (20, 22), (21, 22)), ((20, 20), (20, 21)), ()),
}
## Turquoise paper, light on the sleeve and darker on the hand, so that one of the two is told on every shirt and skin.
BAND = "xN"


def body_sheet(figure=""):
    return png.read_png(kit.PARTS / ("body_boy.png" if figure == "boy" else "body_man.png"))


def off_the_line(sheet, figure=""):
    """The part without what would lie on the black line of the dressed body, or on nothing at all."""
    dressed = body_sheet(figure)
    over(dressed, kit.part("outfit_tee_shorts_boy" if figure == "boy" else "outfit_tee_shorts"))
    for y in range(sheet.height):
        for x in range(sheet.width):
            if sheet.alpha(x, y) and (not dressed.alpha(x, y) or dressed.get(x, y) == RGBA["k"]):
                sheet.set(x, y, RGBA["."])
    return sheet


@once
def wristband(figure=""):
    """The band on the wrist as a look part of a figure ("" a grown body, "boy" the boy's)."""
    walk = {}
    for facing, frames in WRISTS.items():
        walk[facing] = []
        for index, pixels in enumerate(frames):
            frame = png.blank(kit.CELL, kit.CELL)
            for place, (x, y) in enumerate(pixels):
                dot(frame, x, y, BAND[place * 2 // len(pixels)])
            walk[facing].append(frame)
    if figure == "boy":
        walk = poses.shrink_walk(walk, "item_pulsera_boy")
    return off_the_line(poses.build_sheet(walk, "item_pulsera", figure), figure)


SKIN_KEYS, CLOTH_KEYS = "WXYZ", "1234"


def band_in(drawing, facing):
    """The same rule for a gesture, whose arms are drawn anew (tools/art/gestures.txt): the band is where the skin of
    the arm of that side begins, two pixels of it, and the two of the sleeve that touch them. `drawing` is a frame's
    pixels, (x, y) -> letter; the answer (x, y) -> colour key, empty for a frame that draws no such wrist."""
    side = {"down": -1, "side": 1, "up": 1}[facing]
    near = ((0, -1), (0, 1), (-1, 0), (1, 0))
    wrist = [(x, y) for (x, y), key in drawing.items() if key in SKIN_KEYS
             and any(drawing.get((x + dx, y + dy), ".") in CLOTH_KEYS for dx, dy in near)]
    if not wrist:
        return {}
    first = max(wrist, key=lambda at: (at[0] * side, at[1]))
    hand = sorted(wrist, key=lambda at: (abs(at[0] - first[0]) + abs(at[1] - first[1]), at))[:2]
    hand = [at for at in hand if abs(at[0] - first[0]) + abs(at[1] - first[1]) < 3]
    found = {at: BAND[1] for at in hand}
    for x, y in hand:
        for dx, dy in near:
            if drawing.get((x + dx, y + dy), ".") in CLOTH_KEYS and len(found) < 2 * len(hand):
                found[x + dx, y + dy] = BAND[0]
                break
    return found


# ---- the towel ---------------------------------------------------------------------------------------

## The hotel's towel over a shoulder, on the frame the body stands in: an end hangs before and the other behind, with
## two stripes of the hotel's turquoise over the hem. Each is laid with its left top corner at the place given. From the
## side the shoulder is covered and the end behind hangs, so the arm and the shirt are seen.
TOWEL = {
    "down": ((15, 17), (
        "....sw.",
        "..wwwwC",
        ".swwwCC",
        ".swwCC.",
        ".swwCC.",
        ".swwCC.",
        ".LNNNN.",
        ".swwCC.",
        ".LNNNN.",
        ".swwCC.",
        "..ss...",
    )),
    "side": ((8, 17), (
        ".....wwwww.",
        "..wwwwwwwwC",
        "wwwwwCssCC.",
        "wwwwCs.....",
        "wwwCCs.....",
        "wwwCCs.....",
        "LNNNN......",
        "wwwCC......",
        "LNNNN......",
        "wwwCC......",
        "wwwCC......",
    )),
    "up": ((10, 17), (
        ".ws....",
        "wwwww..",
        "wwwwCs.",
        ".wwCCs.",
        ".wwCCs.",
        ".wwCCs.",
        ".NNNNL.",
        ".wwCCs.",
        ".NNNNL.",
        ".wwCCs.",
        "..ss...",
    )),
}


def standing(walk, part, figure=""):
    """The sheet of poses.build_sheet without the lying cells, for what is too wide to be laid down by its rule."""
    sheet = png.blank(poses.SHEET_WIDTH, poses.SHEET_HEIGHT)
    for row, facing in enumerate(poses.FACINGS):
        for column, frame in enumerate(walk[facing]):
            sheet.paste(frame, column * kit.CELL, row * kit.CELL)
    for made in poses.made_cells(figure):
        if made.row != poses.DOWNED_ROW:
            source, at = walk[poses.FACINGS[made.source_row]][made.source_column], (made.column, made.row)
            sheet.paste(poses.apply_rules(made.rules, source, part, at), at[0] * kit.CELL, at[1] * kit.CELL)
    return sheet


def worn(layers, part, figure="", lies=True):
    """A look part from what is drawn, layer over layer, on the standing frame of each facing, raised with the walk's
    bob, as the companions' heads and the flask are (tools/art/companions.py). What reaches the top of the cell stays
    where it is: a plank from the ground to over the head does not bob. `lies` False leaves the lying cells empty."""
    walk = {}
    for facing in poses.FACINGS:
        frames = [png.blank(kit.CELL, kit.CELL) for _ in poses.WALK_BOBS]
        for layer in layers:
            at, drawing = layer[facing]
            alone = png.blank(kit.CELL, kit.CELL)
            stamp(alone, drawing, *at)
            for frame, dy in zip(frames, poses.WALK_BOBS):
                over(frame, kit.companions.bobbed(alone, dy) if at[1] else alone)
        walk[facing] = frames
    if figure == "boy":
        walk = poses.shrink_walk(walk, part)
    sheet = (poses.build_sheet if lies else standing)(walk, part, figure)
    return rim.rim(sheet, palette.outline_set(), cell=kit.CELL, over=body_sheet(figure), outline=RGBA["k"][:3])


## The same towel with the one big thing it hides, stood on end under the arm: what is hidden is longer than the towel.
## First the thing (its left top corner and its rows, by what it is), and over its middle the towel, pushed out by it.
## A plank is five pixels wide inside its edge, from over the head to the ground: grey as wood that has been at sea,
## which is nobody's skin, sawn square, with its end grain at the top, a dark vein from end to end and a knot.
PLANK = ("kkkkkkk", "khtbthk", "kbbbbbk") + ("kEFbFhk",) * 6 + ("kEbpbhk", "kEFbbhk") + ("kEFFbhk",) * 5 + (
    "kEFbFhk",) * 14 + ("kkkkkkk",)
## An inner tube or a tyre: the round of it beside the head and again under the hem, black and thick.
ROUND = (".....kkk..", "....kqdqk.", "....kqqdqk", ".....kqqdk") + ("......kqqk",) * 4 + ("..........",) * 10 + (
    "kqdddqqqnk", "kqqqqqqqnk", ".kqqqqqnk.", "..kkkkkk..")
UNDER = {
    "madera": {"down": ((20, 0), PLANK), "side": ((4, 0), PLANK), "up": ((5, 0), PLANK)},
    "goma": {"down": ((14, 9), ROUND), "side": ((4, 9), [row[::-1] for row in ROUND]),
             "up": ((7, 9), [row[::-1] for row in ROUND])},
}
TOWEL_OVER = {
    "down": ((16, 17), (
        "...wwwwwwww",
        ".wwwwwwwwCC",
        "swwwwCwwwCC",
        "swwwCwwwwCC",
        "swwwCwwwwCC",
        "swwwCwwwwCC",
        "LNNNLNNNNLL",
        "swwwCwwwwCC",
        "LNNNLNNNNLL",
        "swwwCwwwwCC",
        ".ssssssssss",
    )),
    "side": ((4, 17), (
        ".wwwwwwwwww...",
        "wwwwwwwwwwwwC.",
        "wwwwwwCwwwCCC.",
        "wwwwwwCCCsss..",
        "wwwwwwCCs.....",
        "wwwwwwCCs.....",
        "LNNNNNNLL.....",
        "wwwwwwCCs.....",
        "LNNNNNNLL.....",
        "wwwwwwCCs.....",
        "ssssssssss....",
    )),
    "up": ((5, 17), (
        ".wwwwwwww..",
        "wwwwwwwwww.",
        "wwwwwCCwwCs",
        "wwwwwwCwwCs",
        "wwwwwwCwwCs",
        "wwwwwwCwwCs",
        "LNNNNNLNNLL",
        "wwwwwwCwwCs",
        "LNNNNNLNNLL",
        "wwwwwwCwwCs",
        "ssssssssss.",
    )),
}


@once
def towel(figure="", hides=""):
    """The towel on the shoulder and, with `hides` ("madera", "goma" or "bulto"), the one thing under it."""
    flat = worn((TOWEL,), "item_toalla", figure)
    if not hides:
        return flat
    layers = (UNDER[hides], TOWEL_OVER) if hides in UNDER else (TOWEL_OVER,)
    sheet = worn(layers, "item_toalla_" + hides, figure, False)
    # Whoever falls has nothing under it: the thing is in the bag.
    down = poses.DOWNED_ROW * kit.CELL
    sheet.paste(kit.cut(flat, 0, down, flat.width, kit.CELL), 0, down)
    return sheet


# ---- the three icons and the row's picture ------------------------------------------------------------

## The icons keep a pixel free all round, so that with their black line they are inside 14x14 (tools/art/items.py).
## A paper band closed on itself, with the tail of its tab sticking out and the hotel's coral on its seal.
ICON_PULSERA = """
..............
..............
....xxxxxx....
..xxXXXXXXNN..
.xX##....##NN.
.xX#......#NN.
.xXX##..##XNN.
.wwwwXXXXXNNL.
.wRRwxXXXNNNL.
.wRRwXXXXNNL..
.wwwwXXXNNL...
....NNLLL.....
....LL........
..............
"""
## The hotel's towel rolled up, as it lies on the sand and in the bag: its end is a snail.
ICON_TOALLA = """
..............
..............
....wwwwwwww..
...wwwwXwXwwC.
..CCCCwXwXwwC.
.Cw##wCXwXwCC.
.C#ww#CNwNwCs.
.C#w##CNwNCCs.
.Cw#wwCNwNCCs.
.CCw##CLCLCs..
..CCCCsLsLs...
..............
..............
..............
"""
## A bread with something, wrapped in a napkin. The something is a dark edge with two paler spots: nobody can tell.
ICON_PAN = """
..............
..............
....TTTTTT....
..TTttTtttt6..
.TttTtttTttt6.
.tttttttttt66.
.66666666666B.
.pPpmpPppPpmp.
.wttTttTtt66C.
.wwttTttt6wwC.
.wNwwt66wwNCC.
..wNwwwwwNCs..
...CCCCCCCs...
..............
"""
## The seven pixels a side the row "De huesped" has for its picture: the same band, by day and once it is shut.
ROW_PULSERA = (
    "..nnn..",
    ".nxxxn.",
    "nXn.nNn",
    "nXnnnNn",
    "nwwwNNn",
    "nwRwNLn",
    ".nnnnn.",
)


@once
def item(which):
    rows = {"pulsera": ICON_PULSERA, "toalla": ICON_TOALLA, "pan_con_algo": ICON_PAN}[which]
    return icons.icon(icons.grid(rows, 14, 14))


def row_icon(shut=False):
    grey = str.maketrans("xXNLR", "Csaaa") if shut else {}
    return laid(canvas(7, 7), [row.translate(grey) for row in ROW_PULSERA], 0, 0)


## Gary's towel as it waits at Doreen's feet: the hotel's, folded, its two bands at one end and down over the fold, with a
## little red man sewn on it, in sunglasses and blue trunks. No band crosses him, or it is a box with a red bow.
GARY_TOWEL = (
    "..kkkkkkkkkkk...",
    ".kwwwwwwwwNwkkk.",
    "kwwwRRRwwwNwNwCk",
    "kwwwkkkwwwNwNwCk",
    "kwwwRRRwwwNwNwCk",
    "kwwRRRRRwwNwNwCk",
    "kCwRUUURwwNwNCsk",
    ".kCwRwRwwwNwNsk.",
    ".kksssssssssskk.",
    "kwwwwwwwwwNwNwCk",
    "kCCCCCCCCCLCLCsk",
    ".kkkkkkkkkkkkkk.",
)


@once
def gary_towel():
    return laid(canvas(16, 12), GARY_TOWEL, 0, 0)


# ---- people painted where they are -------------------------------------------------------------------

## The game's three skins (palette/skin_ramps.png), light to dark, and one that has been in the sun since Tuesday. A
## drawing here says "@", "%", "&" and "+" for whoever's skin it is laid on.
SKINS = ("1T2B", "t3Bp", "Bbpn", "TRrb")
## What the hotel's people wear: white, in the four tones of the clothing ramp.
STAFF = ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")
def flesh(rows, skin):
    return [row.translate(str.maketrans("@%&+", SKINS[skin])) for row in rows]


def laid(image, rows, x, y, skin=1):
    """Rows on the picture, in somebody's skin."""
    stamp(image, flesh(rows, skin), x, y)
    return image


def closed(image):
    """The picture with its black line whole: a clear pixel beside one that is not black becomes the line."""
    gaps = [(x + dx, y + dy) for y in range(image.height) for x in range(image.width)
            if image.alpha(x, y) and image.get(x, y) != RGBA["k"]
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
            if 0 <= x + dx < image.width and 0 <= y + dy < image.height and not image.alpha(x + dx, y + dy)]
    for x, y in gaps:
        dot(image, x, y, "k")
    return image


def head_of(body, skin, facing="down", top=0):
    """A bare head of the game's, its neck and all, in a 32x32 cell."""
    sheet = kit.person(body, min(skin, 2), "", "")
    cell = kit.cut(kit.pose(sheet, facing), 0, top, kit.CELL, 18 - top)
    if skin > 2:
        cell = kit._swap(cell, {RGBA[a][:3]: RGBA[b][:3] for a, b in zip(SKINS[2], SKINS[skin])})
    return cell


# ---- Yordan ------------------------------------------------------------------------------------------

def yordan():
    return kit.person("body_man", 2, "outfit_yordan", "hair_yordan", cloth=STAFF, folder=PEOPLE)


## His cell on the chair and the point of the chair in it (hotel_playa's is 26x48 with its point at 13, 43).
YORDAN = (48, 52)
YORDAN_AT = (24, 47)
## His legs over the edge of the seat, from the belt down: the shorts, the knees, and the feet on the second rung.
YORDAN_LEGS = (
    "kXXXXNkkXXXNNk",
    "kXXXXNLLXXXNNk",
    "kNNNNLLLNNNNLk",
    "kLLLLLkkLLLLLk",
    "k%%%&kkkk%%&&k",
    ".k%%&k..k%%&k.",
    ".k%%&k..k%&&k.",
    ".k%&&k..k%&&k.",
    ".k%&&k..k%&&k.",
    ".k@%%&kk@%%&k.",
    ".k%%%&kk%%%&k.",
    "..kkkk..kkkk..",
)


## Blowing: the whistle between his lips and an arm out at whoever it is.
YORDAN_POINTS = (
    ".........kkkk.....",
    "kkkkkkkkk@%%%kkkk.",
    "CwwC@%%%%%%%%%%%%k",
    "sCCs&&&&&&&&%%kkk.",
    "kkkkkkkkkkkkk&k...",
    "............kk....",
)
## Its mouthpiece, its round body with the hole on top, and the cord from under it over the sleeve to the neck: a stick
## with something red near its end is a cigarette, and coral against the lips is a tongue.
YORDAN_WHISTLE = (
    "..kkkkk.",
    ".CCkkCCk",
    ".kkCCCsk",
    "...CCssk",
    "...kRkk.",
    "RRRR....",
)


## Climbing down with his back to us, a hand on each post.
YORDAN_HOLDS = (".kkk.", "k@%%k", "k%%&k", ".k%&k", ".k%&k", ".kC&k", ".kCsk", "..kk.")


@once
def yordan_down(frame=0):
    """Two steps of the way down, the second lower; his foot is on a rung each time and after it on the sand."""
    image = canvas(*YORDAN)
    body = kit.pose(yordan(), "up", (1, 4)[frame])
    for y in range(18, 25):
        for x in (*range(0, 11), *range(21, 32)):
            body.set(x, y, RGBA["."])
        for x in (11, 20):
            dot(body, x, y, "k")
    dx, dy = YORDAN_AT[0] - 16, (6, 13)[frame]
    over(image, body, dx, dy)
    for side, low in (("left", frame), ("right", 1 - frame)):
        rows = YORDAN_HOLDS if side == "left" else [row[::-1] for row in YORDAN_HOLDS]
        laid(image, rows, dx + (7 if side == "left" else 20), dy + 12 + 2 * low, 2)
    return closed(image)


@once
def yordan_up(moment="east", frame=0):
    """Yordan on his chair: "east", "west" and "front" where he looks, "pito" as he blows and points to the east."""
    image = canvas(*YORDAN)
    sheet = yordan()
    dx, dy = YORDAN_AT[0] - 16, 0
    body = kit.pose(sheet, "down")
    if moment == "pito":
        for y in range(19, 25):
            for x in (21, 22, 23):
                body.set(x, y, RGBA["."])
            dot(body, 20, y, "k")
    over(image, kit.cut(body, 0, 18, 32, 7), dx, dy + 18)
    laid(image, YORDAN_LEGS, dx + 9, dy + 25, 2)
    if moment == "front":
        return closed(over(image, kit.cut(body, 0, 0, 32, 18), dx, dy))
    head = kit.cut(kit.pose(sheet, "side"), 0, 0, 32, 18)
    over(image, mirrored(head) if moment == "west" else head, dx, dy)
    if moment == "pito":
        laid(image, YORDAN_POINTS, dx + 19, dy + 18 - frame, 2)
        laid(image, YORDAN_WHISTLE, dx + 20, dy + 14, 2)
    return closed(image)


# ---- Migdalia ----------------------------------------------------------------------------------------

## Her cell and her feet in it. She is two pictures a frame: her body, which the counter hides from the chest down, and
## what is drawn after it: her head, which no steam of the rice may cross, her hands, the ladle, a plate, the bag.
MIGDALIA = (48, 40)
MIGDALIA_AT = (24, 34)
SHIRT = ("#8be8e0", "#4fc7d1", "#2fa9c4", "#2670a8")
MIGDALIA_HEAD = (
    "......kkkkkkkk......",
    "...kkkwwwkwwwCkkk...",
    "..kwwwwwCwwwwCwwCk..",
    ".kwwwwwCwwwwwCwwCsk.",
    ".kwwwwwCwwwwwCwwCsk.",
    ".kCwwwCwwwwwCwwCCsk.",
    "..kCCwCwwwwwCwCCsk..",
    "...kssCCCCCCCCsak...",
    "...kXxXXXXXXXXNLk...",
    "...kNNNNNNNNNNLLk...",
    "..knnppppppppppnnk..",
    "..knsn3pp33pp3nank..",
    "..knan33333333nsnk..",
    "..knnk3kk33kk3knnk..",
    "...kykkwk33kwkkyk...",
    "...kyk3wDttDw3kyk...",
    ".....kB33tt33Bk.....",
    "......kB3pp3Bk......",
)
## The same head when she knows: chin down, one eyebrow up and the mouth to one side.
MIGDALIA_KNOWS = MIGDALIA_HEAD[:11] + (
    "..knsn33333pp3nank..",
    "..knan3pp33333nsnk..",
) + MIGDALIA_HEAD[13:17] + ("......kB33ppBk......",)
MIGDALIA_APRON = (
    "..www....www..",
    "..CwwCCCCwwC..",
    "..wwwwwwwwwC..",
    "..wwwwwwwwwC..",
    "..wwwwwwwwCC..",
    "..wwwwwwwwCC..",
    "..CwwwwwwwCC..",
    ".wwwwwwwwwCCs.",
    "wwwwwwwwwwCCss",
)
## Her arms from the shoulder, on our left (the other side is the mirror): the sleeve, its white edge, the forearm and
## the hand, one piece with no black line between. The hand flat on the counter, the ladle's, the plate's and the bag's.
MIGDALIA_ARMS = {
    "posa": (
        "......kkkk",
        "....kkXXXX",
        "...kNXXXXk",
        "..k%wNNNk.",
        ".k%%&wwk..",
        ".k@%&kk...",
        "k@%%&k....",
        "kB%B%k....",
        ".kkkkk....",
    ),
    "hunde": (
        "......kkkk",
        "....kkXXXX",
        "...kNXXXXk",
        "..k%wNNNk.",
        ".k%%&wwk..",
        "k@%%&kk...",
        "k%&%skk...",
        ".kkkskk...",
        "....ksk...",
        "...kwwCk..",
        "...kCssk..",
        "....kkk...",
    ),
    "brinda": (
        "......kkkk",
        "....kkXXXX",
        "...kNXXXXk",
        "...kNXXNk.",
        "...kwwwwk.",
        "...k@%&k..",
        "...k@%&k..",
        "...k@%&kk.",
        "...k@%%%&k",
        "....k%%&Bk",
        ".....kkkk.",
    ),
    "jaba": (
        "......kkkk",
        "....kkXXXX",
        "...kNXXXXk",
        "...kwwNNk.",
        "...k@%wk..",
        "...k@%%kk.",
        "....k%%%&k",
        ".....kkkk.",
    ),
}
MIGDALIA_ARM_AT = (10, 21)
MIGDALIA_LADLE = (
    ".kkkk......",
    "kwwCsk.....",
    "kCCsak.....",
    ".ksak......",
    "..ksk......",
    "..ksk......",
    "..ksk......",
    "..ksk......",
    ".k@@%k..kkkk",
    "k@%s&k.kXXXX",
    "k%%%&kkNXXXX",
    ".k%%%%wNXXXk",
    "..k%%%&wNNk.",
    "...kk&&wkk..",
    ".....kkk....",
)
## The ladle over the plate, and the arm that holds it from her shoulder.
MIGDALIA_POURS = (
    "....kkkk.....",
    "...kwwCsk....",
    "...kCwwssk...",
    "....kwkkssk..",
    "....kw..kssk.",
    ".....w...k%k.",
    "kkkk....k@%&k",
    "XXXXkkkkk%%&k",
    "XXXXNw@%%%&k.",
    "NXXXNw%%&&k..",
    "kNNNLwkkkk...",
)
MIGDALIA_PLATE = (
    "....kkk....",
    "...kwwwk...",
    "..kwwCwwkk.",
    ".kwwwwCw4rk",
    "kwCCCCCCCCk",
    ".kssssssssk",
    "..kkkkkkkk.",
)
MIGDALIA_PLATE_EMPTY = (
    "...........",
    "...........",
    "..kkkkkkkk.",
    ".kwwCCCwwwk",
    "kwCCssCCCCk",
    ".kssssssssk",
    "..kkkkkkkk.",
)
## The hotel's two bands go round it: two marks side by side under the handles are a ghost's eyes.
MIGDALIA_BAG = (
    "...kk..kk...",
    "..kwwkkwCk..",
    "..kwwwwCCk..",
    "..kwwCCCCk..",
    "..kwwCwCsk..",
    ".kwwCwwCCsk.",
    "kXNNNNNNNNLk",
    "kwCwwwwwCCsk",
    "kNNNNNNNLLLk",
    "kCwwwwCwCCsk",
    ".kCCCCCCssk.",
    "..kkkkkkkk..",
)
## Her shirt from under the chin, drawn before the counter while she holds the bag up: the dark line of the counter there,
## between the two handles, is a mouth wide open.
MIGDALIA_CHEST = (
    "..NNNNNNNN..",
    "kCwNNNNNNwCk",
    "xwwNNNNNNwwC",
    ".wwNNNNNNww.",
    ".wwwwwwwwCC.",
)
MIGDALIA_FRAMES = ("espera", "espera", "sirve", "sirve", "sirve", "sabe", "sabe", "jaba", "jaba")


@once
def migdalia(index=0):
    """One frame of the cook: (her body, what of her is before the counter)."""
    what = MIGDALIA_FRAMES[index]
    beat = index - MIGDALIA_FRAMES.index(what)
    she, over_it = canvas(*MIGDALIA), canvas(*MIGDALIA)
    body = kit.pose(kit.person("body_woman", 1, "outfit_tee_saya", "", cloth=SHIRT), "down")
    stamp(body, MIGDALIA_APRON, 9, 19)
    lean = 1 if what == "sabe" else 0
    over(she, kit.cut(body, 0, 18, 32, 14), 8, 22)
    head = kit.cut(body, 0, 0, 32, 18)
    stamp(head, MIGDALIA_KNOWS if what == "sabe" else MIGDALIA_HEAD, 6, 0)
    if (what, beat) in (("espera", 1), ("sabe", 1)):
        # She blinks.
        for x in (12, 13, 14, 17, 18, 19):
            for y, key in ((13, "3"), (14, "3"), (15, "k" if x not in (12, 19) else "3")):
                dot(head, x, y, key)
    over(over_it, head, 8, 4 + lean)
    def arm(name, right=False, up=0):
        rows = [row[::-1] for row in MIGDALIA_ARMS[name]] if right else MIGDALIA_ARMS[name]
        x, y = MIGDALIA_ARM_AT
        laid(over_it, rows, MIGDALIA[0] - x - len(rows[0]) if right else x, y - up)
    if what == "espera":
        laid(over_it, MIGDALIA_LADLE, 8, 13 + beat)
        arm("posa", True)
    elif what == "sirve":
        if beat == 0:
            arm("hunde")
            laid(over_it, MIGDALIA_PLATE_EMPTY, 28, 21)
        elif beat == 1:
            arm("posa")
            laid(over_it, MIGDALIA_POURS, 28, 13)
            laid(over_it, MIGDALIA_PLATE, 28, 21)
        else:
            laid(over_it, MIGDALIA_PLATE, 19, 27)
            arm("brinda")
            arm("brinda", True)
    elif what == "sabe":
        arm("posa", up=-1)
        arm("posa", True, -1)
    else:
        stamp(over_it, MIGDALIA_CHEST, 18, 23)
        laid(over_it, MIGDALIA_BAG, 18, 25 - beat)
        arm("jaba", up=beat)
        arm("jaba", True, beat)
    return closed(she), closed(over_it)


# ---- Doreen ------------------------------------------------------------------------------------------

## Her cell and the place of her chair in it (the chair's own corner is 2, 14 of the cell: hotel_playa's 42x34 with its
## place at 15, 28). She is laid over the chair and its towel, on the same row.
DOREEN = (48, 48)
DOREEN_AT = (17, 42)
## By day, from her toes at the west to the hat; the rows begin at 8, 4.
DOREEN_DAY = (
    "....................kkkkkkkk............",
    "..................kkWWWWSSSSkk..........",
    ".................kWWWWWWSSSSZZk.........",
    ".................kWWWWWSSSSSZZk.........",
    ".................kWWWWWSSSSZZZk.........",
    ".................kmmmmmmmPPPPPk.........",
    ".............kkkkkmmmmmmPPPPPPkkkkk.....",
    "...........kkWWWWWWWWWWWSSSSSSSSSZZkk...",
    "..........kWWWWWWWWWWWSSSSSSSSSSZZZZZk..",
    "..........kkSSSSSSSSSZZZZZZZZZZZZZZkk...",
    "............kkkkkkkkkkkkkkkkkkkkkkk.....",
    ".................kTTTTTTT2CsCsk.........",
    ".................kTssTTTT2sCsCk.........",
    ".................kTkk1TTT2CsCsk.........",
    "................kTTwk1TT22sCsCk.........",
    "................k222222222sCsk..........",
    ".................kTT22TT2TkCk...........",
    ".................kTBBTTT2kkk............",
    "..................kTTT22Tkmkk...........",
    "..................kkkkTTTmmmPk..........",
    "...............k11TTTRTmmmmmPPk.........",
    "..............kTTTTTTkmmmmmPPk..........",
    "..k.k..........kkkkkkmmwmmmPPk..........",
    ".kRkRk.........kmmmmmmmmmwPPk...........",
    ".k1T1kkkkkkkkkkmmwmmmwmmmPPk............",
    ".kTT1k1111111111mmmmmmmwPPk.............",
    ".k2TkT111111T1111mwmmmmPPk..............",
    ".k2TkTTT111TTTTTTmmmwmPPk...............",
    "..kkkTTTTTTTTT2222TmmPPk................",
    "...kkkkkkkkkkkkkkkkkkkk.................",
)
## Her face for the talk: a bust of 32x32, rimmed in black, as the game's portraits are. The sun has got her in one
## band from cheek to cheek, and the skin is pale round her eyes, where her glasses were.
DOREEN_FACE = (
    "..........kkkkkkkkkkkk..........",
    "........kkWWWWWWSSSSSSkk........",
    ".......kWWWWWWWSSSSSSSZZk.......",
    "......kWWWWWWWSSSSSSSSZZZk......",
    "......kmmmmmmmmmmmPPPPPPPk......",
    "...kkkkmmmwwmmmmmPPPPPPPPkkkk...",
    ".kkWWWWmwwwwwmmmPPPPPPPPPSSZZkk.",
    "kWWWWWWWWwyywSSSSSSSSSSSSSSSZZZk",
    "kWWWSSSSSwwSSSSSSSSSSSSZZZZZZZ6k",
    ".kkk666666666666666666666666kkk.",
    "...kCwCkkkkkkkkkkkkkkkkkkCwCkk..",
    "...kwwCswwwCsCwwsswCwwwCsCwwsk..",
    "...kCwwCswCCsswCCTsCwCssTCwCCk..",
    "...ksCwCsTTTTTTTTTTTTTTTkCsCsk..",
    "....kwCsTTsssT1111TsssTTkCwCk...",
    "....kCsk1kkkk1T11T1kkkk2kssCk...",
    "....kwCk1TwUl1T11TTwUl12kCwsk...",
    ".....ksk1Twll1T11TTwll12kskk....",
    "......kk51T1122522TT1152kk......",
    ".......k2222222552222223k.......",
    ".......k2255222552255223k.......",
    ".......kT222226226222225k.......",
    "........kT2B2T2662T2B22k........",
    "........kTTTBTTTTTTBT22k........",
    ".........kTTTBBBBBBT22k.........",
    ".........k2TTT2222TT22k.........",
    "..........k22TTTTTT22k..........",
    "...........kk222222kk...........",
    ".....kkkkkkk5T2222T2kkkkkkk.....",
    "...kkmmmmmwmkTTTTTTkmmmmPPPkk...",
    "..kmmmwmmmmmmkTTTTkmmmwmmPPPPk..",
    "..kkkkkkkkkkkkkkkkkkkkkkkkkkkk..",
)
DOREEN_BOOK = ((
    ".kkkk.kkkk.",
    "kwwwwkwwwwk",
    "kwsswkwsswk",
    "kwwwwkwwwwk",
    "kwsswkwsswk",
    "kCwwwkwwwCk",
    "kRRRRrRRRRk",
    ".kkkkkkkkk.",
), (
    "....kkk....",
    ".kkkwwwkkk.",
    "kwwwkwwkwwk",
    "kwsswkwkswk",
    "kwwwwkwwwwk",
    "kwsswkwsswk",
    "kCwwwkwwwCk",
    "kRRRRrRRRRk",
    ".kkkkkkkkk.",
))
DOREEN_HAND = ("kk..", "1Tk.", "T1Tk", "kTTk", ".kk.")
## Smiling for her picture: her face to us under the same hat, from its brim down, and the book on her lap, open and
## face down so as not to lose the page, with her hand on it.
DOREEN_SMILES = (
    "kCwTTTTTTwCk",
    "kwCssTTssCwk",
    "kCTkkTTkkTCk",
    "ksTwkTTkwTsk",
    ".k2wU22Uw2k.",
    ".k22222222k.",
    ".kTBTTTTBTk.",
    "..kTBBBBTkmk",
    "..mk2TT2kmmk",
)
DOREEN_LAP = (
    "...kkkkk....",
    "..kRRrRRkkk.",
    ".kRRrRRkT1Tk",
    "kRRRrRRRkTTk",
    "kwwwkwwwwkk.",
)
## By night, without the hat, under the blanket she knitted: squares of four wools, "#" here. Her eyes are on the stars.
DOREEN_NIGHT = (
    "....................kkkkkk..............",
    "..................kkCwCsCCkk............",
    ".................kCwCsCCsCsCk...........",
    "................kTTTTwCsCwCsak..........",
    "...............k1TTTsCCsCsCsak..........",
    "..............k1TTssT1TsCwCsCsk.........",
    "..............kTTTkwT1T2sCsCsak.........",
    "...............k2222222TsCsCak..........",
    "...............kTT2BTT2T2Cssk...........",
    "...............kTBBTTT22kkkk............",
    "................kkkkT22##k##k...........",
    "...............kk########PPk............",
    "..............k##########PPk............",
    ".............k##########PPk.............",
    "...kkk......k###########PPk.............",
    "..k###kkkkkk###########PPk..............",
    "..k###################PPk...............",
    "..k##################PPk................",
    "..k##################PPk................",
    "..kPPPPPPPPPPPPPPPPPPPPk................",
    "..kWPWPWPWPWPWPWPWPWPWk.................",
    "...k.k.k.k.k.k.k.k.k.k..................",
)
## The frame of the day in which she waits for her picture.
SMILES = 2
WOOLS = "mWRx"
## Now and then she points one out: an arm from under the blanket, its pink cuff, a fist and one finger, all of it clear
## of her face.
DOREEN_POINTS = (
    "..k.........",
    ".k1k........",
    ".k1k........",
    ".k1kkk......",
    ".kT1TTk.....",
    ".k1T1Tk.....",
    ".kTTT2k.....",
    "..kTT2k.....",
    "..k1TTk.....",
    "..k1TTk.....",
    "...k1TTk....",
    "...kmmPk....",
    "...kmmmPk...",
    "....kmmPk...",
    "....kmmPPk..",
    ".....kmmPk..",
)


def wool(rows):
    """Rows with their "#" knitted: squares of four by three, each with its darker seam."""
    out = []
    for y, row in enumerate(rows):
        line = ""
        for x, key in enumerate(row):
            if key == "#":
                square = WOOLS[(x // 4 + y // 4) % 4]
                key = {"m": "P", "W": "E", "R": "r", "x": "X"}[square] if x % 4 == 3 or y % 4 == 3 else square
            line += key
        out.append(line)
    return out


@once
def portrait():
    return laid(canvas(32, 32), DOREEN_FACE, 0, 0, 0)


@once
def doreen(night=False, frame=0):
    image = canvas(*DOREEN)
    if night:
        if frame:
            laid(image, DOREEN_POINTS, 11, 11, 0)
        laid(image, wool(DOREEN_NIGHT), 8, 13, 0)
        return closed(image)
    laid(image, DOREEN_DAY, 8, 4, 0)
    if frame == SMILES:
        rect(image, 24, 15, 12, 7, ".")
        laid(image, DOREEN_SMILES, 24, 15, 0)
        laid(image, DOREEN_LAP, 12, 23, 0)
        return closed(image)
    book = DOREEN_BOOK[frame]
    laid(image, book, 12, 25 - len(book), 0)
    laid(image, DOREEN_HAND, 20, 23, 0)
    return closed(image)


# ---- the four of the pool ----------------------------------------------------------------------------

## The cell of each and the pixel that is their place: a point of the water for who floats, the middle of the rim's cell
## for who sits on it. Everybody has the head and the shoulders of the game's bodies: the head 14 px wide, 15 tall.
GUEST = (48, 56)
GUEST_AT = (24, 32)
GUESTS = ("primo", "trenzas", "quejas", "camiseta")

## The Cuban whose cousin pays, lying back on the hotel's air mattress: his body from the toes to the shoulder, his face
## to the west, the plate that stands on his belly and the arm that keeps it there.
PRIMO_BODY = (
    "..........kkkkkk.....................",
    "........kk@@@@%%kk...................",
    ".kk....k@@@@%%%%%%kk..kkkkkkk........",
    "k@@k.kkP@@@%%%%%%%%%kk@@@%%%%k.......",
    "k@@@@%PPm@%%%%%%%%%%%@@%%%%%%&k......",
    "k%%%%%PPPPw%%%%%%&%%%%%%%%%%&&k......",
    ".k&&&&PPPPPw&&&&&&&&&&&&&&&&&Bk......",
    "..kkkkkkkkkkkkkkkkkkkkkkkkkkkk.......",
)
PRIMO_ARM = (
    ".kk......",
    "k@%k.....",
    "k%@%kk...",
    ".kk@%%k..",
    "...k%%%k.",
    "....k&%%k",
    ".....kkk.",
)
## Rice in a mound, beans all round it and a slice of plantain on top: the same from either end, or it is a bird.
PRIMO_PLATE = (
    ".....kkkkk.....",
    "...kkwwwwwkk...",
    "..kwwyyyywwwk..",
    ".kpwwwttyywwpk.",
    "kXppbwwwwwbppNk",
    "kNXpppbppbppNLk",
    ".kNNXXXXXXNNLk.",
    "..kkkkkkkkkkk..",
)
PRIMO_HEAD = (
    "....kkkkkk....",
    "..kknnninnkk..",
    ".knnninnnnnnk.",
    ".knninnnnnnnnk",
    "knnnnnnnnnnnnk",
    "k%nnnnnnnnnnnk",
    "k%%nnnnnnnnnnk",
    "k%%%%&n&&nnnnk",
    "k%@%%&&&B&nnnk",
    ".kkkkkkkk&nnk.",
    ".knUnk%&%&nk..",
    "k%%kk%%%&&Bk..",
    ".knnnn%&&Bk...",
    "..k%%%&&&Bk...",
    "...kkk&&&Bk...",
)
## The mattress: its tubes of air, one row a key, and the pillow at its head, the first and the last column of each row.
PRIMO_BED = "XNwwCXNwL"
PRIMO_PILLOW = ((33, 38),) + ((31, 40),) * 10 + ((32, 39),)
## The one with the braids, in a swimming ring: they are tied back with a coral band and fall over one shoulder.
TRENZAS_HEAD = (
    "....kkkkkkk.........",
    "..kknpnnpnnkk.......",
    ".kpnnpnnpnnpnk......",
    ".kpnnpnnpnnpnkk.....",
    "kpnnpnnpnnpnnpnk....",
    "kRRRRRRRRRRRRpnnk...",
    "krRRRRRRRRRRrnpnpk..",
    "knbBBBBBBBBbnkpnnk..",
    "knBBBBBBBBBBnknpnpk.",
    "knBBBBBBBBBBpkpnnpk.",
    "kpbBBBBBBBBbpknpnnk.",
    ".kBBkkBBkkBBkkpnpnk.",
    "..kkBBBBBBkbkknpnk..",
    "..kbBBppBBbbkkpnpk..",
    "...kbBBBBbkk.knnk...",
)
TRENZAS_BODY = (
    "....kbppbk....",
    "..kkBbBBbBkk..",
    ".kBBBbbbbBBbk.",
    "kBBbmBBBBPkbbk",
    "kBbkmmmmmPkkbbk",
    "kBbkmmmmPPk.kbk",
    ".kk.kmmmPPk..kk.",
)
## Her legs over the ring; the water's line where they go in; and her feet under it, in her skin's darker tones, with no
## line round them.
TRENZAS_LEGS = (
    ".kk......kk.",
    "kBBBbkkBBBbk",
    "kBBbpkkBBbpk",
    ".kBbk..kBbk.",
    ".kBbk..kBbk.",
    ".kBbk..kBbk.",
)
TRENZAS_FEET = (
    (".wwww..wwww.", "..bp....bp..", "..pb....pb..", ".bpp....bpp."),
    (".wwww..wwww.", "..bp....bp..", "..pb...bpp..", ".bpp........"),
)
## On the north rim, with the third book of complaints in her lap and the two that are full beside her.
QUEJAS_HAIR = (
    "......kkkk......",
    ".....kotoBk.....",
    ".....koooBk.....",
    "...kkkBBBBkkk...",
    "..kootoooooBBk..",
    ".kootooooooooBk.",
    ".kotooooooooBBk.",
    ".kotooooooooBBk.",
    ".kooooooooooBBk.",
    ".koooo...oooBBk.",
    ".koo........oBk.",
    ".ko..........Bk.",
    ".ko..........Bk.",
    ".kk..........kk.",
)
## Her eyes and her mouth, from the brow down: on the page, and on whoever is next.
QUEJAS_FACE = ((
    "DDDTTDDD",
    "DTTDDTTD",
    "DkkTTkkD",
    ".2T33T2.",
), (
    "DDDTTDDD",
    "DwkDDwkD",
    "TwDTTwDT",
    ".2T33T2.",
))
QUEJAS_BODY = (
    "...kTeTTTTeTk...",
    "..k1TeeTTeeT2k..",
    "..k1TeeeeeGT2k..",
    ".k1T2kkkkkkT22k.",
    ".kTTkwwwCwwkT2k.",
    ".kTTkwsswsskT2k.",
    "..kTTwwwCwwT2k..",
    "...kkwsswsskk...",
    "..k11kRRRRk1Tk..",
    "..k1TTkkkkTT2k..",
    "...k1Tk..kT2k...",
    "...k1Tk..kT2k...",
    "...k1Tk..kT2k...",
)
QUEJAS_BOOKS = ("kkkkkkk.", "kRRRRRrk", "kwwwwwCk", "kkkkkkkk", "kXXXXXNk", "kwwwwwCk", ".kkkkkkk")
QUEJAS_PEN = (("..k", ".yk", "yk."), (".k.", ".yk", ".yk"))
## On the south rim with his back to us: a checked handkerchief with a knot at each corner, and the undershirt he took
## off today, which is still there.
CAMISETA = (
    "..................",
    "..................",
    ".....kkkkkkkk.....",
    "...kkwlwwwwlwkk...",
    "..kwwwlwwwwlwwCk..",
    "..klllllllllllCk..",
    "..kwwwlwwwwlwCCk..",
    "kkkwwwlwwwwlwCCkkk",
    "kwwkllllllllluukwk",
    "kCCksaCaaaaCaakCsk",
    ".kk.kaaaaaaaddk.kk",
    "...kT2aaaaadd2k...",
    "....kRdaaaadrk....",
    "....kkRRRRRRrk....",
    ".....kRRRRRrk.....",
    "....kR1RRRR1rk....",
    "...kTR1TRRT1Rrk...",
    "...kRR1TTTT1Rrk...",
    "..kTRk111111kRrk..",
    "..kRRk11111TkRrk..",
    "..kRrk1111TTkRrk..",
    "..kRrk111TTTkrrk..",
    "..krkUUUUUUUikrk..",
    "...kkUUiUUiUikk...",
    ".....kkkkkkkk.....",
)


def swimming_ring():
    """A ring of eight gores, white and turquoise by turns, lit from the top left; its hole is a little to the north."""
    image = canvas(*GUEST)
    cx, cy = GUEST_AT
    for y in range(-8, 9):
        for x in range(-15, 16):
            across, down = (x + 0.5) / 12.6, (y + 0.5) / 6.4
            if math.hypot(across, down) <= 1 < math.hypot((x + 0.5) / 6.2, (y + 1.5) / 2.4):
                white = int((math.atan2(down, across) / math.pi + 1) * 4 + 0.5) % 2
                shade = down * 0.7 + across * 0.35
                dot(image, cx + x, cy + y, ("wCs" if white else "XNL")[(shade >= 0.15) + (shade >= 0.62)])
    return outline(image, "k")


@once
def guest(who, frame=0):
    image = canvas(*GUEST)
    cx, cy = GUEST_AT
    if who == "primo":
        bed = canvas(*GUEST)
        for row, key in enumerate(PRIMO_BED):
            in_a_little = row in (0, len(PRIMO_BED) - 1)
            rect(bed, 7 + in_a_little, cy - 2 + row, 24 - in_a_little, 1, key)
        for row, (left, right) in enumerate(PRIMO_PILLOW):
            rect(bed, left, cy - 5 + row, right - left, 1, "C" if row > 8 else "w")
            dot(bed, right, cy - 5 + row, "C")
            if row > 2:
                dot(bed, left, cy - 5 + row, "s")
        outline(bed, "k")
        over(image, bed, 0, frame)
        laid(image, PRIMO_BODY, 5, cy - 6 + frame, 1)
        laid(image, PRIMO_HEAD, 26, cy - 18 + frame, 1)
        laid(image, PRIMO_PLATE, 10, cy - 13 + frame, 1)
        laid(image, PRIMO_ARM, 21, cy - 8 + frame, 1)
        for x, wide in ((9 + frame, 5), (18 - frame, 7), (31 + frame, 6)):
            rect(image, x, cy + 8 + frame, wide, 1, "w" if wide > 5 else "C")
    elif who == "trenzas":
        over(image, swimming_ring(), 0, frame)
        stamp(image, TRENZAS_BODY, 17, cy - 6 + frame)
        over(image, head_of("body_woman", 2), 8, cy - 22 + frame)
        stamp(image, TRENZAS_HEAD, 16, cy - 19 + frame)
        stamp(image, TRENZAS_LEGS, 18, cy + frame)
        stamp(image, TRENZAS_FEET[frame], 18, cy + 6 + frame)
        for x, y, wide in ((9, 6, 4), (12, 8, 6), (30, 8, 6), (35, 6, 4)):
            rect(image, x + frame, cy + y + frame, wide - 2 * frame, 1, "w")
    elif who == "quejas":
        head = head_of("body_woman", 0)
        stamp(head, QUEJAS_HAIR, 8, 0)
        rect(head, 12, 14, 8, 3, "T")
        stamp(head, QUEJAS_FACE[frame], 12, 14)
        over(image, head, 8, cy - 21)
        laid(image, QUEJAS_BODY, 16, cy - 3, 0)
        laid(image, QUEJAS_PEN[frame], 26, cy + 1, 0)
        laid(image, QUEJAS_BOOKS, 33, cy - 3, 0)
        closed(image)
        for x in (19, 25):
            rect(image, x, cy + 10, 4, 1, "w" if frame else "C")
    else:
        laid(image, CAMISETA, 15, cy - 24, 0)
        for x in (9, 34):
            rect(image, x, cy - 13 - 2 * frame, 5, 1, "w")
            rect(image, x + 1, cy - 11 - 2 * frame, 3, 1, "C")
    return image


# ---- everything where it goes ------------------------------------------------------------------------

## Where Migdalia's feet are, behind her counter, and the row her counter is sorted by (hotel_casas).
MIGDALIA_FEET, COUNTER_FOOT = (440, 277), 279
## The point of the buffet's cell (27,17): a prompt of its counter goes under it, clear of her face.
COUNTER = (440, 280)
## How many px over her feet the tail of what she says ends: one clear px over her cap.
MIGDALIA_WORDS = 31
## The four of the pool: two points of its water, and the cells of its rim that the errands of doblando-turno say.
GUEST_PLACES = {"primo": (232, 338), "trenzas": (276, 334), "quejas": (216, 296), "camiseta": (296, 376)}
## Gary's towel, on the sand by the head of Doreen's chair, until she gives it away.
GARY_AT = (242, 479)
YORDAN_CELL, DOREEN_CELL = (10, 32), (13, 30)
## How far over the chair's own place he sits (hotel_playa.SEAT_AT): what is before him opens round his seat, and not
## round the ladder at his feet's height. The ranchon's roof opens 8 px higher than for anybody else, round the cook's
## cap, or one sees a face and no cook.
SEAT, CAP = 21, 8


def things(state):
    """Who is there at an hour. `state` may say "hour", "lifeguard" (a moment of yordan_up, or "baja 0", "baja 1" and
    "gone"), "cook" (a frame of Migdalia), "guests" and "doreen" (their frame), "gary_towel" (False once given)."""
    hour, found = state.get("hour", "day"), []

    def here(image, at, own, foot, up=0):
        found.append(hotel.Thing(image, at[0] - own[0], at[1] - own[1], foot, who=at + (hotel.SOMEBODY, up)))
    place = hotel.feet(*DOREEN_CELL)
    here(doreen(hour == "night", state.get("doreen", 0)), place, DOREEN_AT, place[1] + 0.5)
    if state.get("gary_towel", True):
        found.append(hotel.Thing(gary_towel(), *GARY_AT, shade=("12x7", GARY_AT[0] + 8, GARY_AT[1] + 10), find=True))
    if hour != "day":
        return found
    place, doing = hotel.feet(*YORDAN_CELL), state.get("lifeguard", "east")
    if doing != "gone":
        him = yordan_down(int(doing[-1])) if doing.startswith("baja") else yordan_up(
            doing if doing in ("east", "west", "front", "pito") else "east")
        here(him, place, YORDAN_AT, place[1] + 0.5, SEAT)
    for who, place in GUEST_PLACES.items():
        here(guest(who, state.get("guests", 0)), place, GUEST_AT, place[1])
    for image, foot in zip(migdalia(state.get("cook", 0)), (COUNTER_FOOT - 1, COUNTER_FOOT + 0.5)):
        here(image, MIGDALIA_FEET, MIGDALIA_AT, foot, CAP)
    return found


# ---- the files ---------------------------------------------------------------------------------------

## What each thing under the towel is called in a builder's list: "" for nothing, and the three that are drawn.
HIDES = ("", "madera", "goma", "bulto")
DOREEN_CELLS = ((False, 0), (False, 1), (True, 0), (True, 1), (False, SMILES))
YORDAN_MOMENTS = (("west", 0), ("front", 0), ("east", 0), ("pito", 0), ("pito", 1), ("baja", 0), ("baja", 1))


def sheet_of(cells):
    """Cells of one size side by side, in rows."""
    wide, tall = cells[0][0].width, cells[0][0].height
    out = canvas(wide * len(cells[0]), tall * len(cells))
    for y, row in enumerate(cells):
        for x, cell in enumerate(row):
            over(out, cell, x * wide, y * tall)
    return out


## What of a sheet has no black line round it, as its row says it: ripples, and legs under the water.
RIPPLE = ["#ffffff", "#cbdbfc"]
LOOSE = {"hotel_huespedes": [
    {"rows": [40, 41], "colours": RIPPLE}, {"rows": [94, 98], "colours": ["#ffffff", "#663931", "#45283c"]},
    {"rows": [154, 154], "colours": RIPPLE}, {"rows": [185, 189], "colours": RIPPLE}]}


@once
def sheets():
    """Every sheet of this piece that is not a look part, by its name."""
    him = [yordan_down(frame) if moment == "baja" else yordan_up(moment, frame) for moment, frame in YORDAN_MOMENTS]
    cook = [migdalia(index) for index in range(len(MIGDALIA_FRAMES))]
    return {
        "hotel_yordan": sheet_of([him]),
        "hotel_migdalia": sheet_of([[she for she, _ in cook], [hands for _, hands in cook]]),
        "hotel_doreen": sheet_of([[doreen(*cell) for cell in DOREEN_CELLS]]),
        "hotel_huespedes": sheet_of([[guest(who, 0), guest(who, 1)] for who in GUESTS]),
        "hotel_doreen_retrato": portrait(),
        "hotel_toalla_gary": gary_towel(),
        "pulsera": item("pulsera"), "toalla": item("toalla"), "pan_con_algo": item("pan_con_algo"),
        "status_huesped": sheet_of([[row_icon(), row_icon(True)]]),
    }


def look_file(name, body, skin, outfit, hair, cloth):
    """scenes/npc/looks/<name>.tres, ready to copy."""
    ramp = []
    for text in cloth:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(text)[:3]] + ["1"]
    return "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        f'[sub_resource type="Resource" id="Look_{name}"]', 'script = ExtResource("2_player_look")', f'id = &"{name}"',
        f'body_id = &"{body}"', f"skin_row = {skin}", f'outfit_id = &"{outfit}"', f'hair_id = &"{hair}"', "",
        "[resource]", 'script = ExtResource("1_look")', f'look = SubResource("Look_{name}")',
        f"clothing = PackedColorArray({', '.join(ramp)})", ""])


GARY_CLOTH = ("#d95763", "#ac3232", "#663931", "#45283c")


def worn_file(name, spanish, english, figure):
    """The .tres of something that is worn; a boy's says whose figure it is drawn on, as his clothes do."""
    text = amarillo.part_file(name, spanish, english, 3)
    return text.replace("layer = 3\n", f'layer = 3\nfigure = &"{figure}"\n') if figure else text


def files():
    kit.recipe_parts(RECIPE, PEOPLE)
    for figure in ("", "boy"):
        tail = f"_{figure}" if figure else ""
        given = {f"item_pulsera{tail}": (wristband(figure), "La pulsera del hotel", "The hotel's wristband")}
        for hides in HIDES:
            name = f"item_toalla{'_' + hides if hides else ''}{tail}"
            given[name] = (towel(figure, hides), "La toalla del hotel", "The hotel's towel")
        for name, (sheet, spanish, english) in given.items():
            kit.write(sheet, name, PEOPLE)
            (PEOPLE / f"{name}.tres").write_text(worn_file(name, spanish, english, figure), encoding="utf-8",
                                                 newline="\n")
    layers = {"hair_yordan": ("Yordan", "Yordan", 2), "outfit_yordan": ("Salvavidas", "Lifeguard", 1),
              "hair_turista_toalla": ("Gary con su toalla", "Gary with his towel", 2)}
    for name, (spanish, english, layer) in layers.items():
        (PEOPLE / f"{name}.tres").write_text(amarillo.part_file(name, spanish, english, layer), encoding="utf-8",
                                             newline="\n")
    DATA.mkdir(parents=True, exist_ok=True)
    looks = {"yordan": ("body_man", 2, "outfit_yordan", "hair_yordan", STAFF),
             "turista_toalla": ("body_man", 0, "outfit_hawaiana", "hair_turista_toalla", GARY_CLOTH)}
    for name, given in looks.items():
        (DATA / f"{name}.tres").write_text(look_file(name, *given), encoding="utf-8", newline="\n")
    found = []
    for name, image in sheets().items():
        kit.write(image, name)
        if name != "status_huesped":
            open_edge = {KEY_OF[png.parse_colour(text)[:3]] for part in LOOSE.get(name, ()) for text in part["colours"]}
            found += kit.problems(image, ("k",), name, open_edge)
            # the game's own check, with the rule of a folder of actors: characters/hotel and finds are two
            found += check.outline_problems(name, image, check.family_outline("characters", palette.outline_set()),
                                            (image.width, image.height), check.ACTOR_RULE, False,
                                            rim.loose_parts(LOOSE.get(name)))
    return found


# ---- the boards --------------------------------------------------------------------------------------

## Four players, one in each colour, as the lobby gives them, and the look of each: body, skin, clothes, head, colour.
LOOKS = (("body_man", 1, "outfit_tee_shorts", "hair_2", "blue"),
         ("body_woman", 0, "outfit_tee_saya", "hair_3", "red"),
         ("body_man", 2, "outfit_tee_shorts", "hair_5", "yellow"),
         ("body_woman", 1, "outfit_tee_saya", "hair_6", "green"))


def dressed(body, skin, outfit, hair, colour, band=True, hides=None):
    """Somebody's whole sheet with what a guest wears: `hides` None for no towel, "" for one with nothing under it."""
    figure = "boy" if body == "body_boy" else ""
    sheet = kit.person(body, skin, outfit, hair, cloth=kit.PLAYERS[colour])
    if hides is not None:
        over(sheet, towel(figure, hides))
    return over(sheet, wristband(figure)) if band else sheet


def on_ground(image, ground="beach", hour="day"):
    view = over(kit.ground(ground, image.width, image.height), image)
    return kit.at_hour(view, hour) if hour != "day" else view


def outfits():
    """Every outfit of the game, on the body that wears it."""
    women = ("bata", "delantal", "enfermera", "farera", "novia", "sayon", "tee_saya", "vestido")
    found = []
    for path in sorted(kit.PARTS.glob("outfit_*.png")):
        name = path.stem.removeprefix("outfit_")
        body = {"tee_shorts_boy": "body_boy", "tee_shorts_panza": "body_woman_panza"}.get(
            name, "body_woman" if name in women else "body_man")
        found.append((body, path.stem))
    return found


def board_worn():
    """The wristband and the towel on every body and outfit, from the front, the side and behind."""
    colours, cells = tuple(kit.PLAYERS), []
    for index, (body, outfit) in enumerate(outfits()):
        hair = "hair_yunior" if body == "body_boy" else f"hair_{index % 8}"
        sheet = dressed(body, index % 3, outfit, hair, colours[index % 4], True, "")
        cells.append(kit.side_by_side([kit.cut(kit.pose(sheet, facing), 4, 0, 24, 32) for facing in poses.FACINGS], 1))
    across = 6
    rows = [kit.side_by_side(cells[at:at + across], 8) for at in range(0, len(cells), across)]
    out = canvas(max(row.width for row in rows) + 8, len(rows) * 35 + 2)
    for index, row in enumerate(rows):
        over(out, row, 4, 1 + index * 35)
    return kit.scaled(on_ground(out), 3)


def board_poses():
    """The whole sheet of four players and of the boy: the band, the towel, and what is under it."""
    wear = [dressed(*look, True, hides) for look, hides in zip(LOOKS, HIDES)]
    wear += [dressed("body_boy", 2, "outfit_tee_shorts_boy", "hair_yunior", "blue", True, "madera"),
             dressed(*LOOKS[3], True, None)]
    rows = [kit.side_by_side([on_ground(wear[at]), on_ground(wear[at + 1])], 4) for at in (0, 2, 4)]
    return kit.scaled(kit.stacked(rows, 4), 2)


def in_gestures():
    """Two of the game's gestures from each side, and the band where `band_in` puts it."""
    import pasajeros
    acts = pasajeros.acts(kit.ROOT / "tools" / "art" / "gestures.txt")
    body, skin, outfit, hair, colour = LOOKS[0]
    pasajeros.WHO["huesped"] = {"body": body, "skin": skin, "outfit": outfit, "hair": hair, "item": "item_toalla",
                                "cloth": kit.PLAYERS[colour]}
    cells = []
    for gesture, facing, index in (("work", "down", 0), ("work", "side", 0), ("work", "side", 1), ("talk", "down", 0),
                                   ("talk", "side", 0), ("use", "down", 0), ("use", "side", 0), ("fish", "side", 0)):
        frame = acts[gesture, facing][index]
        cell = pasajeros.frame_on("huesped", frame)
        for (x, y), key in band_in(frame.pixels, facing).items():
            dot(cell, x, y, key)
        cells.append(cell)
    return cells


def on_chair(lady=None, sleeper=None):
    """Doreen on her chair and towel, or somebody asleep on the next one, whose towel is gone."""
    import hotel_playa
    which = hotel_playa.DOREEN if lady else 3
    image = canvas(*DOREEN)
    corner = DOREEN_AT[0] - hotel_playa.LOUNGER_AT[0], DOREEN_AT[1] - hotel_playa.LOUNGER_AT[1]
    over(image, hotel_playa.lounger(which), *corner)
    if lady:
        return over(over(image, hotel_playa.towel(which), *corner), lady)
    dx, dy = hotel_playa.LIE_AT
    return over(image, sleeper, DOREEN_AT[0] + dx - amarillo.FEET[0], DOREEN_AT[1] + dy - amarillo.FEET[1])


def asleep(look):
    """A player with their wristband on, asleep on a chair with the hotel's roll under the neck (hotel_playa)."""
    import hotel_playa
    return hotel_playa.asleep(dressed(*look))


def at_the_counter(index):
    import hotel_casas
    she, hands = migdalia(index)
    image = canvas(48, 50)
    over(image, she)
    at = hotel_casas.COUNTER_AT
    over(image, hotel_casas.counter(), at[0] - MIGDALIA_FEET[0] + MIGDALIA_AT[0],
         at[1] - MIGDALIA_FEET[1] + MIGDALIA_AT[1])
    return over(image, hands)


def on_tower(moment, frame=0):
    import hotel_playa
    image = canvas(*YORDAN)
    over(image, hotel_playa.lifeguard_chair(), YORDAN_AT[0] - hotel_playa.TOWER_AT[0],
         YORDAN_AT[1] - hotel_playa.TOWER_AT[1])
    him = yordan_down(frame) if moment == "baja" else yordan_up(moment, frame)
    return over(image, him)


def pool_piece(corner, wide, tall, frame=0, extra=()):
    return hotel.world(corner, wide, tall, {"guests": frame}, extra)[0]


def fog(image):
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = image.get(x, y)
            out.set(x, y, tuple(round((v + f) / 2) for v, f in zip((r, g, b), kit.FOG)) + (a,))
    return out


def shelf(things, hour="day", misty=False, wide=400):
    """Pictures on one ground of one width, a person first, their feet on one line and the room between them shared."""
    row = [kit.pose(kit.person(hair="hair_1"))] + list(things)
    tall = max(image.height for image in row) + 8
    out = kit.ground("beach", wide, tall)
    room, x = wide - 8 - sum(image.width for image in row), 4.0
    for image in row:
        foot = max(y for y in range(image.height) for xx in range(image.width) if image.alpha(xx, y))
        over(out, image, round(x), tall - 5 - foot)
        x += image.width + room / (len(row) - 1)
    out = kit.at_hour(out, hour) if hour != "day" else out
    return fog(out) if misty else out


def board_things():
    """Every drawing beside a person: by day, then the ones that are looked at at dusk, after dark and in fog."""
    him, three = yordan(), [item(name) for name in ("pulsera", "toalla", "pan_con_algo")]
    gary = [kit.person("body_man", 0, "outfit_hawaiana", hair, cloth=GARY_CLOTH, folder=PEOPLE)
            for hair in ("hair_turista", "hair_turista_toalla")]
    player = dressed(*LOOKS[0], True, "madera")
    chair = [kit.cut(on_tower(*moment), 7, 0, 40, YORDAN[1]) for moment in YORDAN_MOMENTS]
    rows = [
        shelf([kit.pose(player, facing) for facing in poses.FACINGS] + three + [row_icon(), row_icon(True),
              gary_towel(), portrait(), kit.pose(gary[0]), kit.pose(gary[1]), kit.pose(gary[1], "side")]),
        shelf(chair + [mirrored(kit.pose(him, "side", 1)), kit.pose(him, "side", 4)]),
        shelf([at_the_counter(index) for index in (0, 2, 3, 4, 5, 7)]),
        shelf([on_chair(doreen(False, 0)), on_chair(doreen(False, 1)), on_chair(doreen(False, SMILES)),
               on_chair(sleeper=asleep(LOOKS[0])), chair[1], kit.pose(player), kit.pose(player, "up")], "dawn"),
        shelf([on_chair(doreen(True, 0)), on_chair(doreen(True, 1)), kit.pose(player), kit.pose(player, "side"),
               gary_towel()] + three, "night"),
        shelf([chair[2], on_chair(doreen(False, 0)), kit.pose(player), kit.pose(player, "side")] + three, misty=True),
        shelf(in_gestures())]
    return kit.scaled(kit.stacked(rows, 2), 4)


def board_pool():
    """The pool by day, both frames of its guests, and three players among them: one swims, one asks the lady of the
    complaints and one looks at the back of the undershirt."""
    import hotel_piso
    asks = hotel.person(mirrored(kit.pose(dressed(*LOOKS[0]), "side")), 244, 299)
    looks = hotel.person(kit.pose(dressed(*LOOKS[1]), "down"), 268, 384)
    among = (hotel_piso.swimmer(312, 336, "green"), asks, looks)
    return kit.scaled(kit.stacked([pool_piece((184, 268), 200, 122, frame, among) for frame in (0, 1)], 2), 5)


def board_doreen():
    """Her chair by day; while she waits for her picture, with whoever takes it on their ring; by night with somebody
    who has come to talk; and the same with that one asleep on the next."""
    import hotel_playa
    import hotel_turno
    x, y = hotel.feet(17, 30)
    dx, dy = hotel_playa.LIE_AT
    sleeper = hotel.Thing(asleep(LOOKS[0]), x + dx - amarillo.FEET[0], y + dy - amarillo.FEET[1], y + 1)
    beside = 243, 493
    comes = hotel.person(mirrored(kit.pose(dressed(*LOOKS[0], True, ""), "side")), *beside)
    body, skin, outfit, hair, colour = LOOKS[2]
    worker = over(kit.person(body, skin, outfit, "", cloth=kit.PLAYERS[colour]), hotel_turno.capped(hair))
    takes = hotel.person(mirrored(kit.pose(worker, "side")), *hotel.feet(15, 28))
    corner, size = (184, 422), (126, 96)
    views = [hotel.screen(corner, {"hour": "day"}, None, (), False, size),
             hotel.screen(corner, {"hour": "day", "doreen": SMILES}, None, (takes,), False, size),
             hotel.screen(corner, {"hour": "night", "doreen": 1, "gary_towel": False}, beside, (comes,), False, size),
             hotel.screen(corner, {"hour": "night", "gary_towel": False, "taken": ((17, 30),)}, (x - 4, y + 2), (sleeper,),
                          False, size)]
    return kit.scaled(kit.stacked([kit.side_by_side(views[at:at + 2], 2) for at in (0, 2)], 2), 5)


## The row of the meters' window (StatusRow): the window grows by one row of ten.
METERS, ROW_PX = (4, 4, 132, 56), 10


def guest_row(view, says="huesped", ratio=1.0):
    """The row "De huesped" under the bars: "huesped", "cerrado" (it opens at six) or what shows."""
    x, y, wide, tall = METERS
    foot = kit.cut(view, x, y + tall - 3, wide, 3)
    under = kit.cut(view, x, y + tall - 3 - ROW_PX, wide, ROW_PX)
    for yy in range(ROW_PX):
        for xx in range(4, wide - 4):
            under.set(xx, yy, under.get(4, yy))
    over(view, under, x, y + tall - 3)
    over(view, foot, x, y + tall - 3 + ROW_PX)
    top = y + tall - 3
    if says in ("huesped", "cerrado"):
        over(view, row_icon(says == "cerrado"), x + 5, top + 1)
        word, ink = ("De huésped", "1") if says == "huesped" else ("Abre a las 6", "s")
    else:
        over(view, png.read_png(kit.ART / "ui" / "eye_open_plate.png"), x + 3, top + 1)
        word, ink = says, "R"
    hotel.venta.balsa.written(view, word, x + 15, top)
    if ink != "1":
        for yy in range(top, top + ROW_PX):
            for xx in range(x + 14, x + 90):
                if key_at(view, xx, yy) == "1":
                    dot(view, xx, yy, ink)
    left = x + wide - 5 - 32
    rect(view, left, top + 1, 32, 7, "n")
    rect(view, left + 1, top + 2, 30, 5, "i")
    if says != "cerrado":
        rect(view, left + 1, top + 2, round(30 * ratio), 5, "X" if says == "huesped" else "R")
    return view


def screen_yordan():
    """Past the lifeguard at ten in the morning, with a plank under the towel. The game's camera stops at x 0."""
    at = (190, 598)
    corner = (0, at[1] - 180)
    walker = hotel.person(kit.pose(dressed(*LOOKS[0], True, "madera"), "side", 1), *at)
    view = hotel.screen(corner, {"hour": "day", "lifeguard": "east"}, at, (walker,))
    guest_row(view, "huesped", 0.66)
    hotel.call(view, "Toalla al hombro y sin apuro. Ya camino como quien no debe na'.", at[0] - corner[0],
               at[1] - 34 - corner[1])
    return kit.scaled(view, 2)


def screen_buffet():
    """The third plate."""
    at = (420, 297)
    corner = (at[0] - 320, at[1] - 180)
    eater = hotel.person(kit.pose(dressed(*LOOKS[1], True, ""), "up"), *at)
    state = {"hour": "day", "cook": 5, "plates": 2}
    view = hotel.screen(corner, state, at, (eater,))
    guest_row(view, "huesped", 0.4)
    hotel.call(view, "¿Tercer plato? ¿De esto? Ay, mi vida: tú eres de mi barrio.", MIGDALIA_FEET[0] - corner[0],
               MIGDALIA_FEET[1] - MIGDALIA_WORDS - corner[1])
    hotel.asks(view, ["Pedir un plato"], COUNTER[0] - corner[0], top=COUNTER[1] + 8 - corner[1])
    return kit.scaled(view, 2)


BOARDS = {"cosas": board_things, "puesto": board_worn, "poses": board_poses, "piscina": board_pool,
          "doreen": board_doreen, "pantalla_playa": screen_yordan, "pantalla_bufe": screen_buffet}


def main(names=()):
    found = files()
    for name, paint in BOARDS.items():
        if not names or name in names:
            kit.write(paint(), f"hotel_huesped_{name}", kit.BOARDS)
    print("\n".join(found))
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
