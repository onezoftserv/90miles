"""Paints the raft that is for sale and the raft that is lent, or lies up in the bushes (docs/v2/art/se-vende-balsa.md
and docs/v2/art/y-la-balsa-otra-vez.md): the raft on its side with its chain, the sign, the rod and its line, the two
rollers and the trail they leave; and in docs/v2/art/data/ what names each of those sheets in the game.

Usage: python3 -I docs/v2/art/painters/venta.py
"""
import math
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import gestures  # noqa: E402
import png  # noqa: E402
import rafts  # noqa: E402
from paint import RGBA, canvas, dot, key_at, mirrored, noise, outline, over, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent

# --- the raft on its side -------------------------------------------------------------------------
# A cell is 56x64. The raft stands on one of its short ends, leaning east on two sticks: what is under the deck when
# it floats faces us. Every part is the beached raft's own (tools/art/rafts.py), turned, a size down.

UP = (56, 64)
UP_FOOT = 61
# One px further east every LEAN rows up.
LEAN = 11


def turned(image):
    """A picture with its columns for rows: what was lit from the top is lit from the left."""
    out = png.blank(image.height, image.width)
    for y in range(image.height):
        for x in range(image.width):
            out.set(y, x, image.get(x, y))
    return out


def lean(y):
    return (UP_FOOT - y) // LEAN


def _part(image, draw, *args, key="n"):
    """One part of the raft with a line of its own, laid on the rest."""
    piece = canvas(*UP)
    draw(piece, *args)
    over(image, outline(piece, key))


def _boards(image):
    """The deck's boards from underneath, one over another, and the door between them."""
    y = 4
    for tall, ramp, salt, x, wide in ((6, rafts.DRIFT, 11, 8, 34), (6, rafts.PINE, 12, 6, 37),
                                      (5, rafts.GREY, 13, 9, 32), (5, rafts.BROWN, 14, 7, 36), (16, None, 3, 7, 35),
                                      (5, rafts.PINE, 15, 8, 34),
                                      (5, rafts.SEA_BLUE, 16, 6, 38), (6, rafts.DRIFT, 18, 9, 33)):
        board = canvas(64, 64)
        if ramp is None:
            rafts.door(board, 0, 0, tall, wide, rafts.TURQUOISE, 0)
            rafts.chips(board, 0, 0, tall, wide, salt, 0.10)
        else:
            rafts.plank(board, 0, 0, tall, wide, ramp, salt, 0, (3, wide - 4))
        over(image, turned(board), x + lean(y + tall // 2), y)
        y += tall


def _barrel(image, x, y, ramp, salt=0, rust=0.0):
    barrel = canvas(64, 64)
    rafts.drum(barrel, 0, 0, 21, 11, ramp, salt, rust)
    over(image, turned(barrel), x, y)


def _spar(image, x):
    """One of the two poles, its lashings round it."""
    pole = canvas(64, 64)
    rafts.pole(pole, 0, 0, 60, rafts.BROWN)
    pole = turned(pole)
    piece = canvas(*UP)
    for y in range(60):
        for column in range(4):
            if pole.alpha(column, y):
                piece.set(x + column + lean(y + 1), y + 1, pole.get(column, y))
    over(image, outline(piece, "n"))
    for y in (4, 14, 28, 44, 54):
        tie = canvas(64, 64)
        rafts.lashing(tie, 0, 0)
        over(image, turned(tie), x - 1 + lean(y + 2), y)


def _prop(image, x0, y0, x1, y1, wood="t6B"):
    for step in range(y1 - y0 + 1):
        x = round(x0 + (x1 - x0) * step / (y1 - y0))
        for wide, key in enumerate(wood):
            dot(image, x + wide, y0 + step, key)


# The forked end that holds it.
FORK = (
    "t....6.",
    "t6..t6.",
    ".t6t6B.",
    "..t66B.",
)
BARNACLES = (
    "...1..",
    ".E.EF.",
    "1EF..1",
    ".F1E.F",
    "..EF..",
)
# A strand of weed that came up with the tube.
WEED = ("e..", "Ge.", ".e.", ".Ge", "ev.", "e..", "ve.", ".e.", ".v.")
PATCH = (
    "3o3o3",
    "ooooo",
    "3ooo3",
    "ooooo",
    "3o3o3",
)


def _on(image, rows, x, y, under):
    """Rows of keys laid only on what is painted in one of the keys `under`."""
    piece = canvas(image.width, image.height)
    stamp(piece, rows, x, y)
    for yy in range(image.height):
        for xx in range(image.width):
            if piece.alpha(xx, yy) and key_at(image, xx, yy) in under:
                image.set(xx, yy, piece.get(xx, yy))


def raft_up():
    image = canvas(*UP)
    _part(image, _prop, 42, 28, 46, 57, "6Bb")
    _part(image, _boards)
    _part(image, _barrel, 1 + lean(18), 8, rafts.BLUE_DRUM)
    _part(image, _barrel, 1 + lean(42), 31, rafts.RUST_DRUM, 6, 0.12)
    for y in (17, 40):
        # The rope that holds each drum to the deck: it goes round, so its end has the drum's line.
        for row, key in enumerate("T6b"):
            rect(image, 1 + lean(y), y + row, 11, 1, key)
        dot(image, lean(y), y, "n")
        dot(image, lean(y), y + 1, "n")
        dot(image, lean(y), y + 2, "n")
    for x, y in ((18.5, 11), (36.5, 11), (18.5, 51), (36.5, 51)):
        _part(image, rafts.tube, x + lean(y), y, 9, 9.5)
    for x in (17, 35):
        _spar(image, x)
    prop = canvas(*UP)
    _prop(prop, 45, 25, 52, 60)
    stamp(prop, FORK, 41, 22)
    over(image, outline(prop, "n"))
    _details(image)
    return image


def _details(image):
    """What the sea and the mending left on it."""
    # Through the two low tubes there is only shade: a blue board's two lit pixels there are a pair of eyes.
    for x, y in ((18, 51), (36, 51)):
        for yy in range(y - 4, y + 5):
            for xx in range(x + lean(y) - 4, x + lean(y) + 5):
                if key_at(image, xx, yy) in "zC9875":
                    dot(image, xx, yy, "p")
    _on(image, PATCH, 44, 11, "Dqdsa")
    _on(image, BARNACLES, 1, 45, "pb3ot")
    _on(image, BARNACLES, 37, 54, "Dqdsa")
    _on(image, WEED, 11, 49, "Dqdsa")


# The clerk's chain round it, in the same cell: links, lock and seal are those of `cadena.png`.
def chain_up():
    image = canvas(*UP)

    def hang(x):
        return round(23 + 13 * (1 - ((x - 24) / 23) ** 2))
    for shift, rows, most, up in ((4, balsa.EDGE_ON, 6, 1), (0, balsa.RING, 7, 2)):
        for index in range(most):
            x = 1 + shift + index * 7
            piece = canvas(*UP)
            stamp(piece, rows, x, hang(x + 2) - up)
            over(image, outline(piece, "n"))
    for rows, x, y in ((balsa.PADLOCK, 19, 37), (balsa.SEAL, 19, 27)):
        piece = canvas(*UP)
        stamp(piece, rows, x, y)
        over(image, outline(piece, "n"))
    return image


# --- the sign -------------------------------------------------------------------------------------
# A cell is 26x39, its foot the bottom of the stick between columns 12 and 13.

SIGN = (26, 39)
TAG = (
    ".......pppppppp.......",
    ".....ppwwwwwwwwpp.....",
    "...ppwwwwppppwwwCpp...",
    ".ppwwwwwwpnnpwwwwCCpp.",
    "pwwwmmmmmppppmmmmmwwCp",
    "pwwmwwwwwwbowwwwwwmwCp",
    "pwwmwwwwwwboowwwwwmwCp",
    "pwwmwwwwwwbooowwwwmwCp",
    "pwwmwwwwwwboooowwwmwCp",
    "pwwmwwwwwwb33333wwmwCp",
    "pwwmwwwwwwbwwwwwwwmwCp",
    "pwwmwttttttttttttwmwCp",
    "pwwmDDDDBBBBBBDDDDmwCp",
    "pwwmlDDlllBBlllDDlmwCp",
    "pwwmwwllwwllwwllwwmwCp",
    "pwwmwwwwwwwppppwwwmwCp",
    "pwwmwwwppppyyyypwwmwCp",
    "pwwmwwpyyyypytyypwmwCp",
    "pwwmwpywyyyyptyypwmwCp",
    "pwwmwpwyttyypttypwmwCp",
    "pwwmwpyyttyypttypwmwCp",
    "pwwmwpyyttyypyypwwmwCp",
    "pwwmwpyyyyytpppwwwmwCp",
    "pwwmwwptytthpwwwwwmwCp",
    "pwwmmmmppppmmmmmmmmwCp",
    "pwwwwwwwwwwwwwwwwwwwCp",
    "pCCCCCCCCCCCCCCCCCCCCp",
    ".pppppppppppppppppppp.",
)
# The cord it hangs by, out of its hole and over the head of the stick.
CORD = (
    ".n.",
    ".1.",
    "1.1",
    "1.1",
    "1.1",
    "111",
)
# The same shut: the tag folded in two over its stick, for his hands. A clear row on top makes it an even 12 tall, so
# that drawn from its middle it lies on whole pixels.
SHUT = (
    "..........................",
    "...pppppppppppppppppppp...",
    "...pwwwwwwwwwwwwwwwwwCp...",
    "ppppwwwwwwwwwwwwwwwwwCpppp",
    "pttttttttttttttttttttttttp",
    "p666666666666666666666666p",
    "ppppwwwwwwwwwwwwwwwwwCpppp",
    "...pwwmmmmmmmmmmmmmwwCp...",
    "...pwwmwwwwwwppppwmwwCp...",
    "...pwwmbBBbwpyythpmwwCp...",
    "...pCCCCCCCCCCCCCCCCCsp...",
    "...pppppppppppppppppppp...",
)


def sign():
    image = canvas(*SIGN)
    post = canvas(*SIGN)
    _prop(post, 11, 1, 11, 37, "t6B")
    over(image, outline(post, "p"))
    stamp(image, TAG, 2, 5)
    stamp(image, CORD, 11, 2)
    return image


def sign_shut():
    image = canvas(*SIGN)
    stamp(image, SHUT, 0, SIGN[1] - len(SHUT))
    return image


# --- the loan -------------------------------------------------------------------------------------
# Two of the other balseros sit on the raft, out at sea: a woman with a rod and a man with the bait. Any look of
# BalserosData.mate_looks may be either, so what they do is a gesture and what they hold is a sheet of its own.

GESTURES = {f"{one.name}_{one.facing}": one for one in gestures.settle(gestures.parse(
    (kit.ROOT / "tools" / "art" / "gestures.txt").read_text(encoding="utf-8")
    + (HERE / "gestures_venta.txt").read_text(encoding="utf-8")))}


def _worn(npc):
    """What a look file of the game says somebody wears: body, skin row, outfit, hair, and the clothes' four colours."""
    text = (kit.LOOKS / f"{npc}.tres").read_text(encoding="utf-8")

    def field(name, default):
        found = re.search(rf'^{name} = &?"?([^"\n]*)"?$', text, re.M)
        return found.group(1) if found else default
    body, outfit, hair = field("body_id", "body_man"), field("outfit_id", ""), field("hair_id", "")
    skin = int(field("skin_row", "0"))
    values = [float(v) for v in re.search(r"^clothing = PackedColorArray\(([^)]*)\)", text, re.M).group(1).split(",")]
    cloth = ["#%02x%02x%02x" % tuple(round(v * 255) for v in values[at:at + 3]) for at in range(0, 16, 4)]
    return body, skin, outfit, hair, cloth


# How the two players of the boards are made: body, skin row, outfit, hair and the clothes' four colours.
BLUE = ("body_man", 1, "outfit_tee_shorts", "hair_1", kit.PLAYERS["blue"])
YELLOW = ("body_man", 2, "outfit_tee_shorts", "hair_0", kit.PLAYERS["yellow"])
RED = ("body_woman", 0, "outfit_tee_saya", "hair_2", kit.PLAYERS["red"])
GREEN = ("body_man", 0, "outfit_tee_shorts", "hair_4", kit.PLAYERS["green"])


def moving(who, name, index=0, folder=None, item=""):
    """A frame of a gesture on somebody, as GesturePainter lays it: legs, torso, head, hair, what is held, and the arms
    drawn anew. `who` is a look of the game or five things as `BLUE` has them."""
    body, skin, outfit, hair, cloth = _worn(who) if isinstance(who, str) else who
    clothed = kit.person(body, skin, outfit, "", "", cloth, folder)
    frame = GESTURES[name].frames[index]
    low = 6 if frame.source[0] == balsa.SIT[0] else 0
    out = canvas(32, 32)

    def lay(sheet, cell, top, bottom, by):
        over(out, kit.cut(sheet, cell[0] * 32, cell[1] * 32 + top, 32, bottom - top), by[0], top + by[1])
    lay(clothed, frame.legs_from or frame.source, 25 + (3 if low else 0), 32, frame.legs)
    lay(clothed, frame.source, 18 + low, 25 + (3 if low else 0), frame.torso)
    for gap in range(frame.head[1], frame.torso[1]):
        lay(clothed, frame.source, 18 + low, 19 + low, (frame.torso[0], gap))
    head = frame.head_from or frame.source
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    if frame.eyes_shut and head[1] < 2:  # a blink, as the game draws it: the lids under the hair
        lid = ramps.get(1, skin)[:3] + (255,)
        for x in ((13, 14, 17, 18), (18, 19))[head[1]]:
            for row, colour in enumerate((lid, RGBA["k"], lid)):
                clothed.set(head[0] * 32 + x, head[1] * 32 + 14 + low + row, colour)
    lay(clothed, head, 0, 18 + low, frame.head)
    lay(kit.part(hair, folder), head, 0, 32, frame.head)
    if item:
        lay(kit.part(item, folder), frame.source, 0, 32, frame.torso)
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update({key: ramps.get(at, skin)[:3] + (255,) for at, key in enumerate("WXYZ")})
    colours.update({key: png.parse_colour(text)[:3] + (255,) for key, text in zip("1234", cloth)})
    for (x, y), key in frame.pixels.items():
        out.set(x, y, colours[key])
    return out


# The rod past her hands, with its line: a cell is 40x48, its left edge 16 px towards the site from her place and its
# top 30 px over it. The cork is up, the cork goes under, and what bites half way: a flip-flop.
VARA = (40, 48)
CORK = (
    ".nn..",
    "nRrn.",
    "nRrrn",
    "nwwCn",
    ".nnn.",
)
# Rows of the sea's own light round what floats.
RING = ((4, 0), (3, 1), (5, 1))
SLIPPER = (
    "..nnnn...",
    ".nwwwCn..",
    "nwwRwwCn.",
    "nwRrRwCn.",
    "nRRwRRCn.",
    "nRwwwRCn.",
    "nRwwwRCn.",
    ".nwwwCn..",
    ".nwwwCn..",
    ".nwwwwCn.",
    ".nwwwwCn.",
    ".nCwwCCn.",
    "..nCCCn..",
    "...nnn...",
)


def _thread(image, start, end, sag):
    """The line, from the tip down to what hangs on it."""
    (x0, y0), (x1, y1) = start, end
    steps = max(abs(x1 - x0), abs(y1 - y0))
    for step in range(1, steps + 1):
        share = step / steps
        x = x0 + (x1 - x0) * share + sag * math.sin(share * math.pi)
        dot(image, round(x), round(y0 + (y1 - y0) * share), "w" if step % 6 else "C")


def _rings(image, x, y, wide):
    """The sea's light round what floats at x, y: two arcs, open where it stands."""
    for shift in range(-wide, wide + 1):
        deep = round(2.2 * math.sqrt(max(0, 1 - (shift / (wide + 0.5)) ** 2)))
        dot(image, x + shift, y + deep, "w" if abs(shift) < wide - 1 else "z")
        if abs(shift) > 2:
            dot(image, x + shift, y - deep, "z")


def rod(state):
    """The rod and its line: 0 the cork lies still, 1 it goes under and the tip gives, 2 a flip-flop comes up."""
    image = canvas(*VARA)
    # her cell's right edge, where the gesture's rod ends, is column -1 here and row 23 (20 of hers)
    tip, give = (((34, 2), 0), ((33, 5), 2), ((32, 6), 3))[state]
    spots = []
    for x in range(tip[0] + 1):
        share = x / tip[0]
        spots.append((x, round(22 + (tip[1] - 22) * share - give * math.sin(share * math.pi))))
    for key_low, key_high in (("p", "W"),):
        for x, y in spots:
            dot(image, x, y, key_low if x > 22 else "b")
        for x, y in spots:
            dot(image, x, y - 1, key_high if x > 22 else "t")
    if state == 2:
        _thread(image, tip, (32, 18), 0)
        stamp(image, SLIPPER, 29, 18)
        for x, y in ((30, 31), (33, 33), (31, 37)):
            dot(image, x, y, "z")
        _rings(image, 32, 43, 4)
        return image
    if state:
        _rings(image, 34, 43, 5)
        _thread(image, tip, (34, 40), 0)
        stamp(image, CORK[:3], 32, 40)
        rect(image, 32, 43, 5, 1, "w")
    else:
        _rings(image, 34, 43, 4)
        _thread(image, tip, (34, 38), 2)
        stamp(image, CORK, 32, 39)
    return image


# What he keeps by him: the bait in its tin, and yesterday's flip-flop. A cell is 24x12, its foot the bottom middle.
BAIT = (
    "........................",
    "....nn.nn...............",
    "..nnRmnmRnn.............",
    ".nsmRmRmmRsn............",
    ".nCsssssssan...nnnnnn...",
    ".nCwCssssadn.nnwwRRwwnn.",
    ".nWWWWSS6adnnwwRRwwwwwCn",
    ".nOOOOOvvadnnwRRwwwwwwCn",
    ".nWWWWSS6adnnwwRRwwwwCCn",
    ".nCCsssssadn.nnCCRRCCnn.",
    "..naaaaaann....nnnnnn...",
    "...nnnnnn...............",
)


def bait():
    image = canvas(24, 12)
    stamp(image, BAIT, 0, 0)
    return image


# --- the raft out there, as the game lays it ------------------------------------------------------
# Everything is counted from the middle of the raft's own picture (96x64), with the site to the east; for a site to the
# west the places, the people and the rod are mirrored, and the raft is not.

WATER_ROW = 59
FOAM = png.parse_colour("#8fe0f0")[:3]
HER, HIM, TIN, LAMP, BOX = (22, 9), (-3, 10), (8, 20), (-14, 21), (-26, 8)


def in_water(picture, row, sea=True):
    """BoatAfloat.put: the picture cut at `row`, the ripple on it and four rows fading under it."""
    out = picture.copy()
    for y in range(row, picture.height):
        for x in range(picture.width):
            r, g, b, a = picture.get(x, y)
            if not a:
                continue
            deep = y - row
            if deep == 0:
                r, g, b = FOAM
            share = 0 if deep >= 4 else 1 + (0.25 - 1) * (deep + 1) / 4
            out.set(x, y, (r, g, b, round(a * share)))
    return out


def blend(image, piece, x, y):
    """`piece` laid on a finished ground with what it lets through."""
    for yy in range(piece.height):
        for xx in range(piece.width):
            r, g, b, a = piece.get(xx, yy)
            if a and 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                under = image.get(x + xx, y + yy)
                mixed = [round(v * a / 255 + u * (255 - a) / 255) for v, u in zip((r, g, b), under)]
                image.set(x + xx, y + yy, tuple(mixed) + (255,))


def boat(image, x, y, state=0, fittings=(), water=True):
    """The raft alone, the middle of its picture at x, y, as a crossing draws it."""
    sheet = png.read_png(balsa.STRUCTURES / "raft_fittings.png")

    def fit(index, dx, dy, flip=False):
        piece = kit.cut(sheet, index * 80, 0, 80, 48)
        piece = mirrored(piece) if flip else piece
        blend(image, in_water(piece, WATER_ROW - 32 - dy + 24) if water else piece, x + dx - 40, y + dy - 24)
    if "toldo" in fittings:
        fit(0, 0, -37)
    if "relleno" in fittings:
        fit(4, 0, -24)
    hull = kit.cut(png.read_png(balsa.STRUCTURES / "raft.png"), state * 96, 0, 96, 64)
    blend(image, in_water(hull, WATER_ROW) if water else hull, x - 48, y - 32)
    if "defensas" in fittings:
        fit(1, -40, -5)
        fit(1, 40, -5, True)
    if "clavazon" in fittings:
        fit(2, -26, 13)
        fit(2, 26, 13)
    if "tanque" in fittings:
        fit(3, 0, 20)


# While they row it in: each at an end, an oar out over the tube. Whoever climbed on sits behind, up to four.
ROW_HER, ROW_HIM = (36, 6), (-36, 6)
GUESTS = ((7, -8), (-9, -9), (22, -9), (-25, -10))


def lent(image, x, y, side=1, her="balsera_trenza", him="balsero_viejo", state=0, fittings=(), beat=0, lit=False,
         guests=(), rowing=False):
    """The whole of it: the raft with the two on it and what they have by them, the rod out towards the site; or
    `rowing` it in. `beat` is the frame of the rod or of the oars, `guests` who sits with them."""
    boat(image, x, y, state, fittings)

    def cell(figure, place, foot=27, turned_too=True):
        figure = mirrored(figure) if side < 0 and turned_too else figure
        over(image, figure, x + side * place[0] - figure.width // 2, y + place[1] - foot)
    if "cajon" in fittings:
        cell(kit.cut(png.read_png(balsa.STRUCTURES / "raft_locker.png"), 0, 0, 24, 24), BOX, 24, False)
    lamp = kit.cut(png.read_png(kit.SHEETS / "farol.png"), 8 if lit else 0, 0, 8, 12)
    things = [(TIN, bait(), 12, True), (LAMP, lamp, 12, False)]
    if rowing:
        things += [(ROW_HER, moving(her, "row_side", beat), 27, True),
                   (ROW_HIM, mirrored(moving(him, "row_side", (beat + 2) % 4)), 27, True)]
    else:
        things += [(HER, moving(her, "vara_side"), 27, True), (HIM, moving(him, "sit_down"), 27, True)]
    things += [(place, moving(who, "sit_down"), 27, True) for who, place in zip(guests, GUESTS)]
    for place, figure, foot, turns in sorted(things, key=lambda thing: thing[0][1]):
        cell(figure, place, foot, turns)
    if rowing:
        return
    out = rod(beat)
    out = out if side > 0 else mirrored(out)
    left = x + side * HER[0] + (16 if side > 0 else -16 - VARA[0])
    blend(image, out, left, y + HER[1] - 30)


# --- up in the bushes -----------------------------------------------------------------------------
# Two logs under the raft and the trail it leaves. The logs' cell is the raft's with 4 columns more at each side and 8
# rows more under it: its corner is 4 px left of the raft's own. They are drawn before the raft, which hides all of
# them but what sticks out: across the way it goes, so there are two pictures, each with TURNS frames.

LOGS = (104, 72)
TURNS = 4
# One frame every so many px of the way: four of them are half a turn of a log 8 px thick.
TURN_PX = 3
LOG_FRONT, LOG_BACK = (12, 60, 80), (1, 27, 100)
# Where the two lie when the way is to a side: the middles of their near ends, and the row of the far ones.
LOG_ENDS, LOG_NEAR, LOG_FAR = (27, 75), 66, 16


def log_lying(image, x, y, width, salt, turn):
    """A log seen from its side, its bark going round by two rows a frame, and its cut end to the right."""
    for col in range(width):
        for row, key in enumerate("t666BBbb"):
            around = (row - 2 * turn) % 8
            tone = noise((x + col) // 7, around, salt)
            if tone < 0.16:
                key = {"t": "6", "6": "B", "B": "b"}.get(key, key)
            elif tone > 0.84:
                key = {"t": "T", "6": "t", "B": "6"}.get(key, key)
            dot(image, x + col, y + row, key)
    # one knot a third of the way, that comes over the top and goes under
    knot = (2 * turn + 1) % 8
    rect(image, x + width // 3, y + knot, 3, 1, "b")
    log_end(image, x + width, y + 4, turn, 3)


def log_end(image, x, y, turn, wide=4):
    """A log's cut end with its middle at x, y, `wide` px to each side: its rings and the crack that turns with it."""
    for yy in range(-4, 4):
        for xx in range(-wide, wide):
            far = math.hypot((xx + 0.5) / wide, (yy + 0.5) / 4)
            if far <= 1.02:
                dot(image, x + xx, y + yy, "6" if far > 0.86 else "T" if far > 0.58 else "t" if far > 0.3 else "T")
    angle = math.pi * turn / TURNS
    for step in (-2.6, -1.8, -1, 0, 1, 1.8, 2.6):
        dot(image, math.floor(x + step * math.cos(angle) * wide / 4), math.floor(y + step * math.sin(angle)), "B")


def logs(aside, turn):
    """The two under the raft: lying across a way that goes up or down the screen, or, `aside`, to a side."""
    image = canvas(*LOGS)
    if not aside:
        for (x, y, width), salt in ((LOG_BACK, 95), (LOG_FRONT, 97)):
            log = canvas(*LOGS)
            log_lying(log, x, y, width - 3, salt, turn)
            over(image, outline(log, "n"))
        return image
    for x, salt in zip(LOG_ENDS, (95, 97)):
        log = canvas(*LOGS)
        for row in range(LOG_FAR, LOG_NEAR):
            for col, key in enumerate("t666BBbb"):
                tone = noise(row // 7, (col - 2 * turn) % 8, salt)
                key = {"t": "6", "6": "B", "B": "b"}.get(key, key) if tone < 0.16 else key
                dot(log, x - 4 + col, row, key)
        log_end(log, x, LOG_NEAR, turn)
        over(image, outline(log, "n"))
    return image


def rollers():
    """The whole sheet: the four frames across the way, and after them the four for a way to a side."""
    return kit.side_by_side([logs(aside, turn) for aside in (False, True) for turn in range(TURNS)])


# The trail: one piece a tile for each of its two grooves, that joins with the next. Rows of the sheet: sand, scrub,
# rock, shingle, mud, needles. Columns: down the screen twice, its north end, its south end, and the same four across.
TILE = 16
SOILS = ("sand", "scrub", "rock", "shingle", "mud", "needles")
PIECES = ("a", "b", "first", "last")


def _wander(at, salt):
    """How far a groove strays at a row: nothing at a piece's two edges, so that any two join."""
    return 0 if at in (0, 1, 14, 15) else round(noise(at // 4, salt) * 2 - 1)


def _streak(x, y, salt, long=5):
    """A number that stays the same for a few px along the way: what is dragged leaves long marks, not dots."""
    return noise(x, (y + int(noise(x, salt, 3) * long)) // long, salt)


def groove(soil, piece):
    """A piece of the trail for a way that goes down the screen: the wall on the light's side is in shade."""
    image = canvas(TILE, TILE)
    salt = 40 + SOILS.index(soil) * 7 + PIECES.index(piece) * 3
    for y in range(TILE):
        # its end thins out in the last rows
        keep = y if piece == "first" else TILE - 1 - y if piece == "last" else TILE
        shift = _wander(y, salt)
        for x in range(3, 13):
            tone = _streak(x, y, salt)
            if keep < 7 and tone * 7 > keep:
                continue
            if soil == "sand":
                key = "WttZZZZZWW"[x - 3]
                key = "t" if key == "Z" and tone < 0.22 else "." if x in (3, 12) and tone < 0.4 else key
            elif soil == "scrub":
                blade = _streak(x // 2, y, salt, 7)
                key = "v" if x == 3 or blade < 0.34 else "h" if blade < 0.42 else "O"
                key = "4" if tone > 0.93 and x % 2 else "." if x == 12 and blade > 0.5 else key
            elif soil == "rock":
                key = {4: "E", 5: "a", 8: "E", 9: "E", 10: "a"}.get(x, ".")
                key = "." if tone > 0.72 else "W" if key == "E" and tone < 0.18 else key
            elif soil == "shingle":
                key = "D" if x in (3, 4) else "dDdDDd"[x - 5] if x < 11 else "."
                key = "a" if key == "d" and tone < 0.3 else "E" if x == 11 and tone < 0.45 else key
            elif soil == "needles":
                key = "." if x in (3, 12) and tone < 0.5 else "V" if x < 5 or tone < 0.6 else "b" if tone < 0.7 else "h"
                key = "6" if x == 11 and tone < 0.4 else key
            else:
                key = "nqqqqqqqhh"[x - 3]
                key = "7" if x in (6, 8) and tone < 0.22 else "." if x == 12 and tone < 0.5 else key
            if key != ".":
                dot(image, x + shift, y, key)
    if soil == "rock" and piece in "ab":
        # paint of the drums: a little of one on a piece, of the other on the next
        for x, y, tall in ((6, 3, 5), (7, 5, 4), (9, 11, 3)):
            rect(image, x, y, 1, tall, "l" if piece == "a" else "3")
    return image


def trail():
    """The whole sheet."""
    rows = []
    for soil in SOILS:
        down = [groove(soil, piece) for piece in PIECES]
        rows.append(kit.side_by_side(down + [turned(one) for one in down]))
    sheet = canvas(TILE * 2 * len(PIECES), TILE * len(SOILS))
    for index, row in enumerate(rows):
        over(sheet, row, 0, index * TILE)
    return sheet


# --- who looks for his dog ------------------------------------------------------------------------
# He has been through every bush of the key: three leaves in his hair, and a leash with nobody in its collar.

RECIPE = HERE / "people_venta.json"
PEOPLE = kit.SHEETS / "people"
SEEKER_CLOTH = ("#ffffff", "#fae8c4", "#cdc5b3", "#a8a091")
SEEKER = ("body_man", 1, "outfit_jean", "hair_perro", SEEKER_CLOTH)


def seeker():
    return kit.person(*SEEKER[:4], "item_correa", SEEKER_CLOTH, PEOPLE)


# --- putting them on the ground -------------------------------------------------------------------
# A place is the middle of a cell. What stands has its foot 5 px under it, people as balsa.stand has them.

UP_AT, UP_LOW, SIGN_AT, LAMP_AT = -40, 16, 32, 16
# Its shadow this much further up than under other things, so that the raft stands on it.
UP_SHADE_LIFT = 3
LIGHT_AT, LIGHT_PX, POOL_PX = (-8, -8), 72, 60
WORDS_OVER, PROMPT_UNDER, WORK_UNDER, PROMPT_PX = 30, 30, 14, 234


def standing(image, picture, x, y, shadow="", lift=0):
    """A thing whose foot is 5 px under its place, with one of the game's shadows under it, `lift` px higher."""
    if shadow:
        dark = png.read_png(kit.ART / "shadows" / f"shadow_{shadow}.png")
        balsa.dim(image, dark, x - dark.width // 2 + 1, y + 4 - dark.height // 2 - lift)
    over(image, picture, x - picture.width // 2, y + 5 - picture.height)


def lamp(lit=False):
    return kit.cut(png.read_png(kit.SHEETS / "farol.png"), 8 if lit else 0, 0, 8, 12)


def raft_place(x, y, side=1, low=UP_LOW):
    """Where the raft for sale stands for a man at x, y: west of him with `side` 1, a row lower than he."""
    return x + side * UP_AT, y + low


def stall(image, x, y, side=1, chained=False, night=False, low=UP_LOW):
    """The man at x, y with his sign on one side and the raft on the other: `side` 1 has the raft to the west."""
    standing(image, sign(), x + side * SIGN_AT, y, "12x7")
    balsa.stand(image, kit.pose(balsa.seller()), x, y)
    if night:
        standing(image, lamp(), x + side * LAMP_AT, y + 4)
    raft_x, raft_y = raft_place(x, y, side, low)
    standing(image, raft_up(), raft_x, raft_y, "64x12", UP_SHADE_LIFT)
    if chained:
        standing(image, chain_up(), raft_x, raft_y)


def beached(image, x, y, side=1, fittings=(), state=0, under=None):
    """The raft ashore on its place, on the frame `under` (aside, turn) of its two logs when it has them."""
    left, top = x + side * 36 - 48, y + 5 - 64
    balsa.dim(image, png.read_png(kit.ART / "shadows" / "shadow_84x22.png"), left + 7, top + 45)
    if under is not None:
        over(image, logs(*under), left - 4, top)
    boat(image, left + 48, top + 32, state, fittings, False)


GREENS = {RGBA[key][:3]: "scrub" for key in "gGevOVu"}
GREENS.update({RGBA[key][:3]: "sand" for key in "SZWT4"})
GREENS.update({RGBA[key][:3]: "rock" for key in "FEa"})


def soil_of(image, x, y):
    """What the ground of the cell round x, y is made of, told by its colours."""
    count = {}
    for yy in range(y - 8, y + 8):
        for xx in range(x - 8, x + 8):
            soil = GREENS.get(image.get(xx, yy)[:3]) if 0 <= xx < image.width and 0 <= yy < image.height else None
            count[soil] = count.get(soil, 0) + 1
    count.pop(None, 0)
    return max(sorted(count), key=lambda soil: count[soil])


def dragged(image, x, y, side, cells, soil=""):
    """The trail that goes `cells` tiles inland to `side` from the site at x, y: its two grooves on the site's row and
    two rows behind it, each piece of the ground it lies on. It thins out at both ends and where the ground changes."""
    sheet = trail()
    bare = image.copy()
    for row in (0, -2):
        places = [(x + side * index * TILE, y + row * TILE) for index in range(cells)]
        places.sort()
        grounds = [soil or soil_of(bare, *at) for at in places]
        for index, (at, ground) in enumerate(zip(places, grounds)):
            west = index == 0 or grounds[index - 1] != ground
            east = index == cells - 1 or grounds[index + 1] != ground
            piece = 6 if west else 7 if east else 4 + (at[0] // TILE) % 2
            over(image, kit.cut(sheet, piece * TILE, SOILS.index(ground) * TILE, TILE, TILE), at[0] - 8, at[1] - 8)


# --- what the game writes over it -----------------------------------------------------------------

def call(image, text, x, y):
    """A call window (CallWindows): its bottom 3 px over the point, inside the view by 2 px, with its tail."""
    rows = balsa.rows_of(text, balsa.WORDS_PX)
    wide, tall = max(map(balsa.width, rows)) + 8, len(rows) * balsa.ROW
    left, top = max(2, min(image.width - 2 - wide, x - wide // 2)), max(2, y - balsa.TAIL - tall)
    balsa.plate(image, left, top, wide, tall)
    for index, row in enumerate(rows):
        balsa.written(image, row, left + 4 + (wide - 8 - balsa.width(row)) // 2, top + index * balsa.ROW)
    for step in range(balsa.TAIL):
        rect(image, x - 2 + step, top + tall + step, 5 - 2 * step, 1, "n")


def asks(image, lines, x, bottom=None, top=None):
    """A prompt whose first line is a press that is held, wrapped as InteractPrompt wraps it (240 px at most)."""
    rows = []
    for index, line in enumerate(lines):
        rows += balsa.rows_of(line, PROMPT_PX - (12 if index == 0 else 0))
    wide = max([balsa.width(rows[0]) + 18] + [balsa.width(row) + 6 for row in rows[1:]])
    left, tall = max(4, min(image.width - 4 - wide, x - wide // 2)), balsa.ROW * len(rows)
    top = bottom - tall if top is None else top
    balsa.plate(image, left, top, wide, tall)
    first = left + (wide - balsa.width(rows[0]) - 12) // 2
    for yy in range(10):
        for xx in range(10):
            if 3 <= math.hypot(xx - 4.5, yy - 4.5) <= 5:
                dot(image, first + xx, top + yy, "i")
    balsa.written(image, rows[0], first + 12, top)
    for index, row in enumerate(rows[1:], 1):
        balsa.written(image, row, left + (wide - balsa.width(row)) // 2, top + index * balsa.ROW)


def screen(world, corner, hour="day", circles=(), pools=(), lamps=()):
    """The 640x360 screen whose top left is `corner`: the hour, at night what the `circles` clear and the `pools` light,
    the lit `lamps` (x, y of their top left) over it, and the HUD of a captured screen."""
    view = kit.cut(world, *corner, 640, 360)
    if hour == "night":
        view = amarillo.by_night(view, circles, pools, corner)
        for x, y in lamps:
            over(view, lamp(True), x - corner[0], y - corner[1])
    elif hour != "day":
        view = kit.at_hour(view, hour)
    folder = kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES
    shot = png.read_png(folder / f"{balsa.ISLAND}_frame.png")
    for x, y, w, h in balsa.HUD:
        over(view, kit.cut(shot, x, y, w, h), x, y)
    return view


def painted(world, name, *rects):
    """Plain ground of the game over what stood in the `rects` (x, y, w, h) of a captured island."""
    fill = kit.ground(name, 64, 64)
    for x, y, width, height in rects:
        for yy in range(y, y + height):
            for xx in range(x, x + width):
                world.set(xx, yy, fill.get(xx % 64, yy % 64))
    return world


def island(name):
    return png.read_png(kit.CAPTURES / f"{name}.png")


def ropes(image, x, y, side):
    """An island's own place for a raft, marked and empty."""
    over(image, kit.cut(png.read_png(balsa.STRUCTURES / "raft_site.png"), 0, 0, 96, 64), x + side * 36 - 48, y - 59)


def players(count):
    return (BLUE, YELLOW, RED, GREEN)[:count]


def dressed(who, turn="down", frame=0):
    return kit.pose(kit.person(who[0], who[1], who[2], who[3], "", who[4]), turn, frame)


# The reef's north beach, with its own place for a raft and nobody of the camp on it.
SALE_AT, SALE_VIEW = (1096, 696), (776, 532)


def reef_beach():
    world = painted(island("reef_traps_plain_3"), "beach", (1136, 510, 18, 34), (1136, 542, 18, 34),
                    (1096, 518, 32, 28), (1086, 508, 18, 20), (1066, 664, 28, 24), (1038, 684, 20, 18),
                    (1102, 668, 20, 20))
    painted(world, "canopy", (1231, 637, 18, 16))
    # the flowers at the corner of the shore: the shore goes on from above them and from beside them
    over(world, kit.cut(world, 1112, 610, 26, 26), 1112, 630)
    over(world, kit.cut(world, 1088, 638, 32, 18), 1106, 638)
    painted(world, "beach", (1124, 638, 14, 18))
    return world


def boards_sale():
    who, man = kit.pose(kit.person(hair="hair_1")), kit.pose(balsa.seller())
    things = kit.ground("beach", 264, 78)
    balsa.stand(things, who, 16, 66)
    standing(things, raft_up(), 58, 66, "64x12", UP_SHADE_LIFT)
    standing(things, raft_up(), 126, 66, "64x12", UP_SHADE_LIFT)
    standing(things, chain_up(), 126, 66)
    standing(things, sign(), 178, 66, "12x7")
    balsa.stand(things, man, 206, 66)
    balsa.stand(things, kit.pose(balsa.seller(), "side", 2), 238, 66)
    over(things, kit.cut(sign_shut(), 0, 27, 26, 12), 238 - 13, 66 - 12)
    lying = kit.cut(png.read_png(balsa.STRUCTURES / "raft.png"), 0, 0, 96, 64)
    kit.write(kit.scaled(things, 5), "venta_cosas", kit.BOARDS)
    row = kit.ground("beach", 280, 92)
    balsa.stand(row, who, 16, 62)
    balsa.dim(row, png.read_png(kit.ART / "shadows" / "shadow_84x22.png"), 40, 47)
    over(row, lying, 32, 3)
    stall(row, 210, 62)
    strips = [row] + [kit.at_hour(row, hour) for hour in ("night", "fog")]
    kit.write(kit.scaled(kit.stacked(strips, 1), 4), "venta_horas", kit.BOARDS)


# The reef's west beach, whose raft is out: the same place as the clerk's office (balsa.py).
LOAN_SITE, LOAN_AT, LOAN_SHADE, LOAN_VIEW = balsa.RAFT_AT, (56, 1064), (264, 968), (0, 766)
# How far over the boat's point the words hang with the awning on; with none it is 40.
AWNING_WORDS = 62
LAMP_LIGHT, LAMP_CIRCLE, LAMP_POOL = (16, 0), 80, 64


def boards_loan():
    """What is new on it at 5x, and then the raft: rowed in, and lying there with one and with four who climbed on."""
    things = kit.ground("sea", 316, 66)
    for index, x in enumerate((26, 100, 174)):
        balsa.stand(things, moving("balsera_trenza", "vara_side", index % 2), x, 44, False)
        blend(things, rod(index), x + 16, 44 - 30)
    over(things, bait(), 238, 40)
    over(things, lamp(), 278, 40)
    over(things, lamp(True), 294, 40)
    kit.write(kit.scaled(things, 5), "prestada_cosas", kit.BOARDS)
    friends = players(4)
    sea = kit.ground("sea", 456, 210)
    everything = balsa.ALL_FITTINGS + ("cajon",)
    lent(sea, 100, 62, -1, guests=friends[:2], state=1, beat=2, him="balsero_flaco")
    lent(sea, 204, 62, guests=friends[:1], beat=1, her="balsera_rubia", him="balsero_gorra")
    lent(sea, 356, 62, guests=friends, fittings=everything)
    lent(sea, 100, 168, -1, rowing=True, beat=3, guests=friends[:2], state=2)
    lent(sea, 228, 168, rowing=True, beat=1, guests=friends, fittings=everything)
    lent(sea, 356, 168, rowing=True, beat=0)
    kit.write(kit.scaled(sea, 3), "prestada_balsas", kit.BOARDS)


def cove(fittings=("toldo",), beat=0):
    """The west beach with the raft's place empty and marked, the raft out there, and the umbrella they left."""
    world = balsa.cleared(island("reef_traps_plain_3"))
    ropes(world, *LOAN_SITE, 1)
    lent(world, *LOAN_AT, beat=beat, fittings=fittings)
    return world


def boards_loan_screens():
    (x, y), (px, py) = LOAN_AT, (216, 944)
    light = (x + LAMP_LIGHT[0], y + LAMP_LIGHT[1])
    for hour in ("day", "night"):
        world = cove()
        balsa.umbrella(world, *LOAN_SHADE)
        balsa.stand(world, dressed(BLUE, "down"), px, py)
        view = screen(world, LOAN_VIEW, hour, [(px, py - 6, amarillo.SIGHT_PX), light + (LAMP_CIRCLE,)],
                      [light + (LAMP_POOL,)] if hour == "night" else [], [(x + LAMP[0] - 4, y + LAMP[1] - 12)])
        kit.write(kit.scaled(view, 2), f"prestada_pantalla_{'dia' if hour == 'day' else 'noche'}", kit.BOARDS)
    world = cove(beat=2)
    balsa.umbrella(world, *LOAN_SHADE, ((balsa.asleep(kit.person(*RED[:4], "", RED[4])), 280, 976),))
    balsa.stand(world, dressed(BLUE, "down"), px, py)
    balsa.stand(world, dressed(YELLOW, "side"), 308, 944)
    balsa.stand(world, mirrored(dressed(GREEN, "side")), 340, 936)
    view = screen(world, LOAN_VIEW)
    balsa.goal(view, "Balsa prestada: la traen en 4 h")
    call(view, "¡Picó! ¡No, es una chancleta! ¡Con la de ayer hacemos el par!", x - LOAN_VIEW[0],
         y - LOAN_VIEW[1] - AWNING_WORDS)
    asks(view, (f"{balsa.KEY} Gritarles que la traigan (con el apuro la raspan)",
                "Prestada. La traen en 4 h. A nado también se llega."), px, py - LOAN_VIEW[1] - 31)
    kit.write(kit.scaled(view, 2), "prestada_pantalla_palabras", kit.BOARDS)


# The reef's north beach again: the raft lies 8 tiles inland from its place, and the way is to a side.
DRY_SITE, DRY_STEPS, DRY_VIEW, DRY_SEEN = (1128, 656), 8, (880, 484), (880, 420)
DRY_CIRCLE = 56


def trailed(world, x, y, steps, side, left, turn=0, rolling=True, fittings=()):
    """The raft `left` tiles from its site at x, y, with the whole of its trail, `steps` tiles long."""
    dragged(world, x, y, side, steps)
    ropes(world, x, y, side)
    beached(world, x + side * left * TILE, y, side, fittings, 0, (True, turn) if rolling else None)


# Where whoever pushes is drawn, so that the hands are on it: x from the middle of the raft's picture (36 px to the side
# it leans to from its place), y from its place. The right and the left are the picture's own; whoever is behind it is
# drawn before it, and it hides their feet.
PUSH = {"right": ((49, -8), (49, -28)), "left": ((-49, -8), (-49, -28)), "front": ((-24, 12), (0, 12), (24, 12)),
        "behind": ((-24, -46), (0, -46))}
PUSH_POSE = {"right": "side", "left": "side", "front": "up", "behind": "down"}
# A raft about to break has lost the tube of its right lower corner: the hands go this much further in.
PUSH_BROKEN = 15


def pushing(image, x, y, side, end, who, spot=0, moves=True, index=0, folder=None, item="", state=0):
    """Somebody with both hands on the raft at x, y, at one of the places of its `end`, as they walk or get nowhere."""
    figure = moving(who, f"{'carry' if moves else 'work'}_{PUSH_POSE[end]}", index, folder, item)
    dx, dy = PUSH[end][spot]
    if state == 2 and (end, spot) == ("right", 0):
        dx -= PUSH_BROKEN
    balsa.stand(image, mirrored(figure) if end == "right" else figure, x + side * 36 + dx, y + dy)


def boards_dry():
    """The raft on its two logs, both ways and their four frames; then who pushes, one alone, four, and the man who lost
    his dog; and under them the man, beside a person."""
    rows = []
    for aside in (False, True):
        row = kit.ground("beach", 448, 76)
        for turn in range(TURNS):
            beached(row, 20 + turn * 112, 64, 1, (), 0, (aside, turn))
        rows.append(row)
    work = kit.ground("beach", 448, 104)
    beached(work, 28, 80, 1, (), 0, (True, 1))
    pushing(work, 28, 80, 1, "right", BLUE)
    pushing(work, 186, 80, 1, "behind", RED, 1, index=2)
    beached(work, 186, 80, 1, (), 1, (False, 2))
    for end, who, index in (("left", YELLOW, 1), ("right", BLUE, 3), ("front", GREEN, 0)):
        pushing(work, 186, 80, 1, end, who, 1 if end == "front" else 0, index=index)
    beached(work, 328, 80, 1, (), 0, (True, 3))
    pushing(work, 328, 80, 1, "right", SEEKER, index=1, folder=PEOPLE, item="item_correa")
    man, line = seeker(), kit.ground("beach", 448, 40)
    balsa.stand(line, dressed(BLUE), 148, 32)
    for x, turn, step in ((188, "down", 0), (228, "side", 0), (268, "side", 1), (308, "up", 0)):
        balsa.stand(line, kit.pose(man, turn, step), x, 32)
    rows += [work, line]
    kit.write(kit.scaled(kit.stacked(rows, 1), 3), "en_seco_cosas", kit.BOARDS)


def boards_trail():
    """The trail on every ground it may cross, down the screen and across it, with somebody for size."""
    fills = (("beach", "sand"), ("canopy", "scrub"), ("meadow", "scrub"), ("rock", "rock"), ("shingle", "shingle"),
             ("mud", "mud"))
    who, sheet, panes = dressed(BLUE), trail(), []
    for name, soil in fills:
        pane = kit.ground(name, 128, 82)
        row = SOILS.index(soil) * TILE
        for index, piece in enumerate((2, 0, 1, 0, 3)):
            for x in (4, 36):
                over(pane, kit.cut(sheet, piece * TILE, row, TILE, TILE), x, 1 + index * TILE)
        for index, piece in enumerate((2, 0, 1, 3)):
            for y in (14, 46):
                over(pane, kit.cut(sheet, (piece + 4) * TILE, row, TILE, TILE), 60 + index * TILE, y)
        balsa.stand(pane, who, 92, 40)
        panes.append(pane)
    rows = [kit.side_by_side(panes[at:at + 3], 2) for at in (0, 3)]
    kit.write(kit.scaled(kit.stacked(rows, 2), 4), "en_seco_rastro", kit.BOARDS)


def boards_dry_way():
    """The same place three times: as they land, half way with one who pushes, and back on its site."""
    (x, y), views = DRY_SITE, []
    for left in (DRY_STEPS, 3, 0):
        world = reef_beach()
        turn = (DRY_STEPS - left) * TILE // TURN_PX % TURNS
        trailed(world, x, y, DRY_STEPS, 1, left, turn, left != DRY_STEPS)
        raft_x = x + left * TILE
        if left == DRY_STEPS:
            balsa.stand(world, dressed(BLUE, "side"), raft_x - 40, y + 6)
        else:
            pushing(world, raft_x, y, 1, "right", BLUE, moves=left > 0)
        views.append(kit.cut(world, 1076, 566, 280, 112))
    kit.write(kit.scaled(kit.stacked(views, 2), 4), "en_seco_bajando", kit.BOARDS)


def boards_dry_screens():
    (x, y), (px, py) = DRY_SITE, (DRY_SEEN[0] + 320, DRY_SEEN[1] + 180)
    raft_x = x + DRY_STEPS * TILE
    for hour in ("day", "night"):
        world = reef_beach()
        trailed(world, x, y, DRY_STEPS, 1, DRY_STEPS, 0, False, ("toldo",))
        balsa.stand(world, dressed(BLUE, "down"), px, py)
        circles = [(px, py - 6, amarillo.SIGHT_PX), (raft_x + 36, y - 27, DRY_CIRCLE)]
        view = screen(world, DRY_SEEN, hour, circles)
        call(view, "¿Quién parqueó esto aquí? ¡Si hace un minuto 'taba en la orilla!", 320, 180 - WORDS_OVER)
        kit.write(kit.scaled(view, 2), f"en_seco_pantalla_{'dia' if hour == 'day' else 'noche'}", kit.BOARDS)
    world = reef_beach()
    trailed(world, x, y, DRY_STEPS, 1, 5, 1, True, ("toldo",))
    raft_x = x + 5 * TILE
    pushing(world, raft_x, y, 1, "right", BLUE)
    man, man_x = seeker(), raft_x + 182
    balsa.stand(world, mirrored(kit.pose(man, "side", 0)), man_x, y + 2)
    view = screen(world, DRY_VIEW)
    balsa.goal(view, "Balsa en seco: faltan 5 pasos")
    call(view, "¿Eso es una balsa en el monte? Espérate, que te doy una mano.", man_x - DRY_VIEW[0],
         y + 2 - DRY_VIEW[1] - WORDS_OVER)
    asks(view, (f"{balsa.KEY} Empujar", "En seco, a 5 pasos."), raft_x + 16 - DRY_VIEW[0],
         top=y - DRY_VIEW[1] + WORK_UNDER)
    kit.write(kit.scaled(view, 2), "en_seco_pantalla_palabras", kit.BOARDS)


# Whoever goes with the party and comes along to look: five looks of the game.
FRIENDS = ("yunior", "mirta", "tito", "dayana", "eusebio")


def boards_sale_places():
    """The four of them on three islands more, for one alone, for four and for nine; on the rock, with the chain, the
    raft is on his other side."""
    mangrove = painted(island("mangrove_maze_plain_3"), "beach", (574, 910, 20, 34), (574, 942, 20, 34),
                       (600, 948, 34, 32), (544, 924, 16, 18), (596, 930, 8, 8), (654, 956, 20, 20))
    rock, light = island("rock_colony_plain_4"), painted(island("lighthouse_caridad_plain_4"), "beach",
                                                         (384, 732, 18, 20))
    around = (((0, 16), "up"), ((-22, 32), "up"), ((24, 30), "up"), ((50, 18), "left"), ((6, 46), "up"),
              ((30, 60), "up"), ((44, 44), "up"), ((72, 8), "left"), ((-8, 66), "up"))
    everybody = [dressed(who, "up") for who in players(4)] + [kit.pose(kit.somebody(who), "up") for who in FRIENDS]
    aside = [mirrored(dressed(who, "side")) for who in players(4)] + [
        mirrored(kit.pose(kit.somebody(who), "side")) for who in FRIENDS]
    views = []
    for world, at, side, count in ((mangrove, (672, 960), 1, 1), (rock, (416, 836), -1, 4), (light, (376, 708), 1, 9)):
        stall(world, *at, side, count == 4)
        crowd = [(dy, dx * side, aside[index] if turn == "left" else everybody[index], turn)
                 for index, ((dx, dy), turn) in enumerate(around[:count])]
        for dy, dx, figure, turn in sorted(crowd, key=lambda one: one[0]):
            balsa.stand(world, mirrored(figure) if side < 0 and turn == "left" else figure, at[0] + dx, at[1] + dy)
        views.append(kit.cut(world, at[0] - 132, at[1] - 104, 264, 190))
    kit.write(kit.scaled(kit.side_by_side(views, 2), 2), "venta_islas", kit.BOARDS)


def boards_sale_screens():
    (x, y), corner = SALE_AT, SALE_VIEW
    for hour in ("day", "night"):
        world = reef_beach()
        stall(world, x, y, 1, hour == "night", hour == "night")
        balsa.stand(world, dressed(BLUE, "up"), x, y + 16)
        balsa.stand(world, mirrored(dressed(YELLOW, "side")), x + 64, y + 4)
        light = (x + LIGHT_AT[0], y + LIGHT_AT[1])
        view = screen(world, corner, hour, [(x, y + 10, amarillo.SIGHT_PX), light + (LIGHT_PX,)],
                      [light + (POOL_PX,)] if hour == "night" else [], [(x + LAMP_AT - 4, y - 3)])
        words = ("¡Mira quién llegó! Te la guardé. Nadie la quiso, pero eso no baja el precio."
                 if hour == "day" else
                 "¡Balsa con papeles! ¡Tres ventanillas ha pasado! La cadena va de regalo.")
        call(view, words, x - corner[0], y - corner[1] - WORDS_OVER)
        balsa.prompt(view, f"{balsa.KEY} Hablar de la balsa", x - corner[0], y - corner[1] + PROMPT_UNDER)
        kit.write(kit.scaled(view, 2), f"venta_pantalla_{'dia' if hour == 'day' else 'noche'}", kit.BOARDS)


# --- the files ------------------------------------------------------------------------------------

PARTS = (
    ("hair_perro", "Pelo con hojas del monte", "Hair with leaves in it", 2),
    ("item_correa", "Correa sin perro", "Leash with no dog", 3),
)
SEEKER_LOOK = "el_que_busca_al_perro"
SITTERS = ("balsera_trenza", "balsera_rubia", "balsero_gorra", "balsero_flaco", "balsero_viejo")


# What names the sheets in the game, for balsa.frames_file: an animation a look. The cork lies still six times as long as
# it is under, 2.4 s and 0.4. The logs' frame goes by the way and not by a clock, so their pace says nothing.
HELD = {
    "balsa_en_venta": (("raft", "balsa_en_venta", ((0, 0, *UP),), 1.0), ("chain", "balsa_en_venta", ((UP[0], 0, *UP),), 1.0),
                       ("folded", "cartel_venta", ((26, 27, 26, 12),), 1.0)),
    "vara": (("cork", "vara", ((0, 0, 40, 48),) * 6 + ((40, 0, 40, 48),), 2.5), ("bite", "vara", ((80, 0, 40, 48),), 1.0),
             ("bait", "carnada", ((0, 0, 24, 12),), 1.0)),
    "rolos": tuple((name, "rolos", tuple(((first + turn) * LOGS[0], 0, *LOGS) for turn in range(TURNS)), 1.0)
                   for name, first in (("down", 0), ("side", TURNS))),
}


def tiles_file():
    """The trail's TileSet, ready to copy: one source, a tile for each cell of its sheet."""
    cells = [f"{x}:{y}/0 = 0" for y in range(len(SOILS)) for x in range(2 * len(PIECES))]
    return "\n".join([
        '[gd_resource type="TileSet" format=3]', "",
        '[ext_resource type="Texture2D" path="res://assets/art/decals/rastro.png" id="1_sheet"]', "",
        '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_rastro"]', 'texture = ExtResource("1_sheet")']
        + cells + ["", "[resource]", 'sources/0 = SubResource("TileSetAtlasSource_rastro")', ""])


def check():
    """What breaks the rules in anything of this file. Open on purpose: the rod, thin as a line, and what lies on the
    sea; the ends of the logs under the raft; the trail, which is ground."""
    found = kit.problems(raft_up(), ("n",), "raft_up") + kit.problems(sign(), ("n", "p"), "sign")
    found += kit.problems(chain_up(), ("n",), "chain_up") + kit.problems(sign_shut(), ("n", "p"), "sign_shut")
    found += kit.problems(bait(), ("n",), "bait") + kit.problems(trail(), (), "trail")
    for state in range(3):
        found += kit.problems(rod(state), (), f"rod {state}")
    for turn in range(TURNS):
        found += kit.problems(logs(False, turn), ("n",), f"log across {turn}")
        found += [one for one in kit.problems(logs(True, turn), ("n",), f"log aside {turn}")
                  if f",{LOG_FAR})" not in one]
    for name in ("hair_perro", "item_correa"):
        found += kit.problems(png.read_png(PEOPLE / f"{name}.png"), (), name)
    # the leash has the dark red line of its own colour
    found += kit.problems(seeker(), ("k", "p"), "seeker")
    for who in SITTERS:
        for index in (0, 1):
            found += kit.problems(moving(who, "vara_side", index), ("k",), f"{who} with the rod", ("b", "3", "T"))
            found += kit.problems(moving(who, "sit_down", index), ("k",), f"{who} sitting")
    return found


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    whole, chained = raft_up(), chain_up()
    kit.write(kit.side_by_side([whole, chained]), "balsa_en_venta")
    kit.write(kit.side_by_side([sign(), sign_shut()]), "cartel_venta")
    kit.write(kit.side_by_side([rod(0), rod(1), rod(2)]), "vara")
    kit.write(bait(), "carnada")
    kit.write(rollers(), "rolos")
    kit.write(trail(), "rastro")
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(balsa.part_file(*entry), encoding="utf-8", newline="\n")
    look = balsa.look_file(SEEKER_LOOK, SEEKER[1], SEEKER[2], SEEKER[3], "item_correa", SEEKER_CLOTH, "carry")
    look = look.replace('&"carry"', '&"carry", &"work"')
    texts = {f"{SEEKER_LOOK}.tres": look, "rastro_tiles.tres": tiles_file(),
             "cartel_venta.txt": balsa.signs_text("cartel_venta", (26, 39), ("cartel_venta",),
                                                  "The seller's sign as it stands, for se-vende-balsa.")}
    texts.update({f"{name}_frames.tres": balsa.frames_file(looks) for name, looks in HELD.items()})
    for name, text in texts.items():
        (balsa.DATA / name).write_text(text, encoding="utf-8", newline="\n")
    only = sys.argv[1:]
    for name, paint in list(globals().items()):
        if name.startswith("boards_") and (not only or name[7:] in only):
            paint()
    found = check()
    for problem in found:
        print(problem)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
