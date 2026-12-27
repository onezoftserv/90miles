"""Paints the line outside the store, one of the second four places to land (otros-cuatro-sitios): the big closed store
and the one thing it sells in its lit window, the tents, the man in the sleeping bag, the two at their dominoes; its
data file and boards. The lady with the list is a look of the game (sitios_a.py).

Everything is seen from the front and a little from above, light from the top left. The sidewalk and the street are the
coffee window's own (a cell of its sheet, laid again); the store and its light on the slabs are flat pieces of this one.

Usage: python3 -I docs/v2/art/painters/caimos_cola.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_ventanita as window  # noqa: E402
import kit  # noqa: E402
import sitios_a  # noqa: E402
from paint import canvas, dot, ellipse, key_at, outline, over, polygon, rect, stamp  # noqa: E402

WIDE, FACADE_H = 320, window.FACADE_H
# The window: three panes, and the only thing the store has got in, in the first.
PANE_L, PANE_R, PANE_T, PANE_B = 96, 312, 15, 45
PANES = (96, 168, 240, 312)
PHONE_X = 132
SHUTTER = (12, 15, 72, 38)


# ---- the store

def store():
    """A store so big that it runs out of the picture both ways: dark panels, a neon line along the top and no name."""
    im = canvas(WIDE, FACADE_H)
    for y in range(FACADE_H):
        rect(im, 0, y, WIDE, 1, "i")
    rect(im, 0, 0, WIDE, 1, "s")
    rect(im, 0, 1, WIDE, 1, "a")
    rect(im, 0, 2, WIDE, 1, "n")
    # The neon, and the two rows of wall it colours.
    rect(im, 0, 5, WIDE, 1, "P")
    rect(im, 0, 6, WIDE, 1, "m")
    rect(im, 0, 7, WIDE, 1, "P")
    # The canopy.
    for y, key in zip(range(10, 14), "nadn"):
        rect(im, 0, y, WIDE, 1, key)
    shutter(im)
    panes(im)
    # The stone foot of the wall: pale, so that heads in front of it are told from it.
    for y, key in zip(range(FACADE_H - 8, FACADE_H), "nCssaadn"):
        rect(im, 0, y, WIDE, 1, key)
    for x in range(6, WIDE, 34):
        rect(im, x, FACADE_H - 7, 1, 6, "a")
    return im


def shutter(im):
    """The way in, rolled down to the ground, with its padlock."""
    x, y, width, height = SHUTTER
    rect(im, x - 3, y - 1, width + 6, height + 1, "n")
    rect(im, x - 2, y - 1, 2, height, "a")
    rect(im, x + width, y - 1, 2, height, "d")
    for row in range(height):
        rect(im, x, y + row, width, 1, "saad"[row % 4])
    rect(im, x, y, width, 3, "a")
    rect(im, x, y + 3, width, 1, "n")


def panes(im):
    """The window: a whole white room for one telephone on its stand, a lamp of its own over it."""
    left, right, top, foot = PANE_L, PANE_R, PANE_T, PANE_B
    rect(im, left - 2, top - 1, right - left + 4, foot - top + 3, "n")
    rect(im, left - 1, top - 1, right - left + 2, foot - top + 2, "s")
    rect(im, left, top, right - left, foot - top, "C")
    rect(im, left, top, right - left, 2, "s")
    rect(im, left, foot - 6, right - left, 6, "s")
    # Rays behind it, as round a saint: quiet, two tones that are nearly one, and only in its own pane.
    for y in range(top + 2, foot - 6):
        for x in range(left, PANES[1]):
            turn = math.atan2(y + 0.5 - (top + 14), x + 0.5 - PHONE_X) / math.tau * 28
            if math.floor(turn) % 2 == 0:
                dot(im, x, y, "w")
    ellipse(im, PHONE_X, foot - 3, 17, 2.6, "w")
    # What it shows through the glass, and the glass.
    stamp(im, PHONE, PHONE_X - 5, top + 9)
    stamp(im, STAND, PHONE_X - 8, foot - 10)
    for x in PANES[1:-1]:
        rect(im, x - 1, top - 1, 1, foot - top + 2, "s")
        rect(im, x, top - 1, 1, foot - top + 2, "a")
        rect(im, x + 1, top - 1, 1, foot - top + 2, "n")
    for x in (PANES[1] + 14, PANES[2] + 40):
        for i in range(14):
            for dx in (0, 1, 5):
                dot(im, x + i + dx, top + 19 - i, "w")


PHONE = (
    ".nnnnnnnn.",
    "nqqqnnqqqn",
    "nqYYYYxxqn",
    "nqYYYxxxqn",
    "nqXYYYxxqn",
    "nqXXYYYxqn",
    "nqQXXmmYqn",
    "nqQQmmmmqn",
    "nqLQQmmmqn",
    "nqLLQQmmqn",
    "nqqqqqqqqn",
    ".nnnnnnnn.",
)
STAND = (
    "...nnnnnnnnnn...",
    "..nRRRRRRRRrrn..",
    "..nrrrrrrrrrpn..",
    "...nnnnnnnnnn...",
    "...nwwwwCCCsn...",
    "...nwwwwCCCsn...",
    "...nwwwwCCCsn...",
    "...nCCCCCCssn...",
    "..nnnnnnnnnnnn..",
)


# ---- the light on the slabs

LIT = {"F": "E", "E": "W", "a": "F"}
HALF = {"F": "E", "E": "E", "a": "a"}
LIGHT_AT, LIGHT_SIZE = (78, 0), (242, 34)


def light():
    """What falls out of the window: the slabs a tone lighter, cooler, with a soft edge of 4 px."""
    source, im = window.street(), canvas(WIDE, window.STREET_H)
    for reach, table in ((4, HALF), (0, LIT)):
        shape = canvas(WIDE, 60)
        polygon(shape, [(PANE_L - reach, 0), (WIDE, 0), (WIDE, 27 + reach), (PANE_L - 8 - reach, 27 + reach)], "w")
        for y in range(34):
            for x in range(WIDE):
                if shape.alpha(x, y):
                    dot(im, x, y, table.get(key_at(source, x, y), "E"))
    return kit.cut(im, *LIGHT_AT, *LIGHT_SIZE)


# ---- the tents

TENT = (64, 46)
TENT_MIDDLE, TENT_FOOT, TENT_HALF, TENT_TALL = 31, 41, 26, 32
## The string of lights along its edge: seven bulbs, close together, which is what is seen from the sea (luces.py).
BULB_AT = (0.2, 0.55, 0.84, 1, 0.84, 0.55, 0.2)


def dome(t, power=1.7):
    """How wide the tent is at a height, 1 at the ground and 0 at the top."""
    return max(0, 1 - t ** 2.1) ** (1 / power)


def bulbs():
    """The middle of each of the seven, on the line round the tent."""
    side = [1 if i > 3 else -1 for i in range(7)]
    return tuple((TENT_MIDDLE + way * round(TENT_HALF * dome(t) + (t < 1)), TENT_FOOT - round(t * TENT_TALL) - (t == 1))
                 for way, t in zip(side, BULB_AT))


def tent(tones, lights=True):
    """A small dome tent, its door zipped open to one side; `tones` are light, body, shade and dark."""
    im = canvas(*TENT)
    lit, body, shade, dark = tones
    middle, foot = TENT_MIDDLE, TENT_FOOT
    for y in range(foot - TENT_TALL, foot + 1):
        t = (foot - y) / TENT_TALL
        wide = TENT_HALF * dome(t)
        for x in range(math.ceil(middle - wide), math.floor(middle + wide) + 1):
            at = (x - middle) / max(wide, 1)
            key = lit if at < -0.5 else body if at < 0.45 else shade
            if at > 0.88 or (at < 0.45 and y == foot):
                key = dark if at >= 0.45 else shade
            dot(im, x, y, key)
    # Its two poles, each a lit seam with its shade.
    for i in range(90):
        t = i / 89
        for side, key in ((-1, body), (1, dark)):
            x = middle + side * TENT_HALF * (0.5 if side < 0 else 0.45) * dome(t)
            dot(im, round(x), round(foot - t * TENT_TALL), key)
    door(im, shade, dark)
    outline(im, "n")
    for x, y in bulbs() if lights else ():
        stamp(im, [".nnn.", "nnWnn", "nWyon", "nnonn", ".nnn."], x - 2, y - 2)
    return im


def door(im, shade, dark):
    """The way in: dark, with a camping lamp and the end of a blanket inside, and its flap rolled and tied."""
    middle, foot, tall = TENT_MIDDLE, TENT_FOOT, 22
    for y in range(foot - tall, foot + 1):
        t = (foot - y) / tall
        wide = 11 * dome(t, 1.5)
        for x in range(math.ceil(middle - wide), math.floor(middle + wide) + 1):
            dot(im, x, y, "n" if y < foot - 7 else "p")
    # What the lamp reaches.
    for y, left, long in ((foot - 6, -4, 7), (foot - 5, -6, 11), (foot - 4, -8, 15), (foot - 3, -9, 17)):
        rect(im, middle + left, y, long, 1, "b")
    stamp(im, ["..s..", ".s.s.", "aaaaa", "oyWyo", "oWwyo", "oyWyo", "aaaaa"], middle - 5, foot - 10)
    stamp(im, ["...PPPP...", "PPPmPPPPPP", "mPPPPmPPPp", "PPPmPPPPpp"], middle, foot - 3)
    rect(im, middle - 10, foot, 21, 1, dark)
    # The flap, a roll with two ties down the right side of the door.
    for i in range(18):
        y = foot - 19 + i
        x = middle + 2 + round(9 * dome((foot - y) / tall, 1.5))
        for dx, key in enumerate((shade, "w" if i in (5, 12) else dark)):
            dot(im, x + dx - 1, y, key)


MAT = (26, 13)
SLIPPER = (
    "..kkk..",
    ".kmmmk.",
    ".kmmmk.",
    "kwmmmwk",
    "kwmmmwk",
    "kmwmwPk",
    "kmmwmPk",
    "kmmmmPk",
    "kmmmPPk",
    ".kkkkk.",
)


def mat():
    """The mat at the door of the tent, and on it a pair of rubber slippers, toes to the street: somebody is at home."""
    im = canvas(*MAT)
    for y in range(10):
        for x in range(22):
            edge = x in (0, 21) or y in (0, 9)
            dot(im, 2 + x + (9 - y) // 5, 1 + y, "6" if edge else "tZ"[(x + y) % 4 == 0])
    for x in (5, 13):
        stamp(im, SLIPPER, x, 1)
    return im


def plant():
    """A plant that has come along from somebody's kitchen, watered and in its good pot."""
    im = canvas(20, 27)
    stamp(im, [
        ".........G..........",
        "...G....gG....G.....",
        "...gG...gG...gG.....",
        "...gG..WgGW..gG.....",
        "....gG.WgGW.gGW.....",
        "..G.gGWWgeGWgGW.G...",
        "..gGWgGWgGeWgGWWgG..",
        "...gGgGegGegGeWgG...",
        "...WgGgGgGegGegGW...",
        "....gGgGgeGgGegGe...",
        "....WgGgGGeGegGe....",
        ".....gGgGGeGegG.....",
        ".....eGgGeeGeGe.....",
        "......eGgGeGee......",
    ], 0, 1)
    outline(im, "n")
    stamp(im, [
        "...nnnnnnnnnnnnn....",
        "...nWWWWWWWWEEFn....",
        "...nnnnnnnnnnnnn....",
        "....nLLLLLLLKJn.....",
        "....nLwLLwLLwJn.....",
        "....nwLwwLwwLwn.....",
        "....nLwLLwLLwJn.....",
        "....nLLLLLLLKJn.....",
        ".....nLLLLLKJn......",
        ".....nnnnnnnnn......",
    ], 0, 15)
    return im


def thermos():
    """The coffee, for as long as it takes: a steel flask with its lid for a cup, full, beside it."""
    im = canvas(20, 16)
    stamp(im, [
        "..nnnnn.............",
        "..nRRrn.............",
        ".nnnnnnn............",
        ".nwCssan............",
        ".nwCssan............",
        ".nRRRrrn............",
        ".nRRRrrn...nnnnnn...",
        ".nwCssan...nBppBnn..",
        ".nwCssan...nRRRrnRn.",
        ".nwCssan...nRRRrnrn.",
        ".nwCssan...nRRRrnn..",
        ".nssaadn....nRrn....",
        ".nnnnnnn....nnnn....",
    ], 0, 2)
    return im


def telephone():
    """The one the man in the bag has already, lit by his head: the window's telephone, a size smaller."""
    im = canvas(7, 11)
    stamp(im, [
        ".nnnnn.",
        "nqqnqqn",
        "nwYYxqn",
        "nYYxxqn",
        "nXYYxqn",
        "nXXYmqn",
        "nQXmmqn",
        "nQmmmqn",
        "nqqqqqn",
        ".nnnnn.",
    ], 0, 0)
    return im


# ---- who is there

def still_a():
    """The one about to win: a wool cap down to his eyebrows, a beard, and the last tile in the air."""
    im = canvas(32, 32)
    stamp(im, [
        "..........................knnnn.",
        "..........................nwwwwn",
        "...........kk.............nwpwwn",
        "..........kWWk............nwwwwn",
        "........kkkWEkkk..........nnpnnn",
        ".......kYYQYYQYQkk........nwwwCn",
        "......kYYYQYYQYQQQk......kTwpwCn",
        "......kYYQYYQYYQQuk.....kTTTwwCn",
        ".....kYYYQYYQYYQQuuk....kTT2nnn.",
        ".....kYYQYYQYYQQQuuk....kT22k...",
        ".....kWWEWWEWWEWWEEk....ksssk...",
        ".....kEEaEEaEEaEEaak...ksssak...",
        "......kpbbtttttttkk....ksssak...",
        "......kpb3tttwkttk....ksssak....",
        "......kppb3ttwkttTk...ksssak....",
        "......kppbb3ttt333k..ksssak.....",
        ".......kppbbbbbbbk...kssaak.....",
        ".......kpppbbppbbk..ksssak......",
        "........kpppbbbbkkkksssaak......",
        "........kCsssaakCssssssak.......",
        ".......kCssssssssssssaak........",
        ".......kCsssssssssaaakk.........",
        ".......kssssssssaakkk...........",
        ".......kassssssaa99uukk.........",
        ".......kkaaaaaaau999uu7k........",
        ".....nnnnnnnnnnnnkkku77k........",
        ".....nRRRRRRRRRRRrnku77k........",
        ".....nRpprpprpprprnkwwwkk.......",
        ".....nrrrrrrrrrrrpnkwwwwCk......",
        ".....nrpprpprpprppnkwwwCsk......",
        ".....nnnnnnnnnnnnnnkkkkkk.......",
    ], 0, 0)
    return im


def still_b():
    """The one who is letting him think so: white hair, an earring, big yellow glasses, her purple blanket over her
    head like a hood, and her tiles where only she and we can see them."""
    im = canvas(32, 32)
    stamp(im, [
        "................................",
        ".........kkkkkkkk...............",
        ".......kkPPpmPPPpkk.............",
        "......kPPPpmPPPPpmPk............",
        ".....kPPPpmPPPPpmPPpk...........",
        "....kmmmmmmmmmmmmmmmmk..........",
        "....kPwCwwCwwppmPPPpmpk.........",
        "....kwwCwwCwwCpmPPPpmpk.........",
        "....kwwswww3CwCmPPPpmpk.........",
        "....kCw3333wCwsPPPPpmpk.........",
        "....kk333333Cwspmmmmmmk.........",
        "....kyyyy3yyyywsPPPpmpk.........",
        "....kCkCyyCkCy3sPPPpmpk.........",
        "....kCkCy3CkCy3pPPPpmpk.........",
        "....kyyy33yyy33pPPPpmpk.........",
        "....k33333333Bypmmmmmmk.........",
        ".....k3b33b33BopPPPpmpk.........",
        "......k3bb33BBppPPPpmpk.........",
        ".....kPPPkkkkkPPpPPPkk..........",
        "....kPPpmPPPpmPPpmPPpPk.........",
        "nnn.kPpmPPPpmPPPpmPPppPk........",
        "nwnnnnmpPPPmpPPPPmpPPPmpk.......",
        "npnwnwkmmmmmmmmmmmmmmmmmk.......",
        "nwnpnpkPpmPPPpmPPPpmPPpmpk......",
        "nnnwnwkPpmPPPpmPPPpmPPpmpk......",
        ".k3nnnkPpmPPPpmPPPpmPPpmpk......",
        ".k333Bkmmmmmmmmmmmmmmmmmmk......",
        "..kkkkkppmppppmppppmpppmpk......",
        ".....nnkkkkkkkkkkkkkkkkkkn......",
        ".....nMMMMMMMMMMMMMMMMMMJn......",
        ".....nKuuKuKuuKuKuuKuKuuJn......",
        ".....nnnnnnnnnnnnnnnnnnnnn......",
    ], 0, 0)
    return im


def table():
    """What they play on: a box that something bigger came in, and the game so far on its lid."""
    im = canvas(28, 19)
    stamp(im, [
        ".nnnnnnnnnnnnnnnnnnnnnnnnnn.",
        "ntttttttttttttttttttttttttBn",
        "nttttttttttttttttwwwwttttt6n",
        "ntwwwawwwtwwwawwwwnnwttttt6n",
        "ntwnwawnwtwnwawnwaaaattttt6n",
        "nt3333333t3333333wnnwttttt6n",
        "nttttttttttttttttwwwwttttt6n",
        "ntttttttttttttttt3333ttttt6n",
        "n6666666666666666666666666Bn",
        "nnnnnnnnnnnnnnnnnnnnnnnnnnnn",
        ".nZZZZZZZZZWWEZZZZZZZZZZ66n.",
        ".nZZZZZZZZZWWEZZZZZZZZZZ66n.",
        ".nZZZZZZZZZWEEZZZZZZZZZZ66n.",
        ".nZZZZZZZZZZZZZZZZZZZZZZ66n.",
        ".nZZZZZZZZZZZZZZZZZZZZZZ66n.",
        ".nZZZZZZZZZZZZZZZZZZZZZZ66n.",
        ".nZZZZZZZZZZZZZZZZZZZZZ666n.",
        ".n666666666666666666666666n.",
        ".nnnnnnnnnnnnnnnnnnnnnnnnnn.",
    ], 0, 0)
    return im


BAG = (
    "..............................kkkkkkkkk.......",
    "............................kk999999998kk.....",
    "...........................k99888888888u7k....",
    "..........kkkkkkkkkkkkkkkkk998oooooooo88u7k...",
    "....kkkkkk9999989999999899998oooooooooo88u7k..",
    "..kk999998898888889888888988oooooooooooo8u7k..",
    ".k99888888898888889888888988oooooooooooo8uuk..",
    ".k98888888898888889888888988oooooooooooo8uuk..",
    ".k98888888898888889888888988oooooooooooo8uuk..",
    ".kwwwwwwwwwwwwwwwwwwwwwwwww8oooooooooooo8uuk..",
    ".k98888888898888889888888988oooooooooooo8uuk..",
    ".k88888u888888u888888u888888oooooooooooo8u7k..",
    ".ku888uuu8888uuu8888uuu8888uoooooooooooouu7k..",
    "..ku8uuu7uuuuu7uuuuuu7uuuuuuuoooooooooouu7k...",
    "...k77uu7uuuuu7uuuuuu7uuuuuuuuuooooooouu77k...",
    "....kkkk777777777777777777777uuuuuuuuuu777k...",
    "........kkkkkkkkkkkkkkkkkkkkk777777777777k....",
    ".............................kkkkkkkkkkkk.....",
)
# His face, in the opening of the hood: awake, answering, and in no hurry to get up.
BAG_FACE = (
    "..pbbpbp..",
    ".bbbbbbbb.",
    "bbTTbbTTbb",
    "bTTTTTTT2b",
    "TTkkTTkkT2",
    "1TwkTTkwT2",
    "TTTT23TTT2",
    "T2bbbbbb2B",
    ".2TBBBB23.",
    "..333333..",
)


def bag_man():
    """The last in line: a quilted bag and nothing out of it but his face, happy as anybody in his own bed."""
    im = canvas(46, 18)
    stamp(im, BAG, 0, 0)
    stamp(im, BAG_FACE, 29, 4)
    return im


PARTY = {"at": (266, 80), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
SHEET, STREET = "endings/landfall_cola.png", window.SHEET
TENT_AT = (52, 85)
LAMPS = tuple((TENT_AT[0] - TENT[0] // 2 + x, TENT_AT[1] - TENT[1] + y) for x, y in bulbs())


def props():
    laid = [("store", SHEET, "store", (160, FACADE_H)),
            ("street", STREET, "street", (160, FACADE_H + window.STREET_H)),
            ("light", SHEET, "light", (LIGHT_AT[0] + LIGHT_SIZE[0] // 2, FACADE_H + LIGHT_SIZE[1])),
            ("shadow_tent", "shadows/shadow_64x12.png", None, (56, 87)),
            ("shadow_plant", "shadows/shadow_12x7.png", None, (89, 82)),
            ("shadow_a", "shadows/shadow_23x5.png", None, (110, 101)),
            ("shadow_table", "shadows/shadow_30x11.png", None, (134, 104)),
            ("shadow_b", "shadows/shadow_23x5.png", None, (164, 102)),
            ("shadow_bag", "shadows/shadow_23x5.png", None, (188, 104)),
            ("shadow_hood", "shadows/shadow_23x5.png", None, (211, 104)),
            ("mat", SHEET, "mat", (50, 96))]
    stands = [("tent_behind", SHEET, "tent_behind", (3, 81)), ("tent", SHEET, "tent", (52, 85)),
              ("domino_a", SHEET, "domino_a", (106, 100)), ("table", SHEET, "table", (132, 101)),
              ("domino_b", SHEET, "domino_b", (162, 101)), ("bag_man", SHEET, "bag_man", (199, 102)),
              ("plant", SHEET, "plant", (87, 80)), ("thermos", SHEET, "thermos", (86, 104)),
              ("telephone", SHEET, "telephone", (224, 105))]
    return [prop + (True, False) for prop in laid] + [prop + (False, False) for prop in stands]


PLACE = sitios_a.Place("cola", window.ROWS, window.GLYPHS, props(),
                       {"domino_a": "cola_gorro", "domino_b": "cola_manta", "bag_man": "cola_saco"},
                       PARTY, (), LAMPS, "la_de_la_lista", (190, 74))
SAID = (
    "Todos.",
    "Detrás de la playa hay una cola de cuadra y media, delante de una tienda cerrada. Con casas de campaña. "
    "Esto ya es de profesionales.",
    "«¿El último?» «Yo», dice uno desde un saco de dormir. «¿Y qué sacaron?» «Un teléfono».")


def sheets():
    """The street of the coffee window, under the name the data gives its sheet, where its own sheet has it."""
    laid = canvas(WIDE, FACADE_H + window.STREET_H)
    over(laid, window.street(), 0, FACADE_H)
    return {STREET: laid}


def built():
    low = FACADE_H + 34
    sheet, regions = stage.sheet_of({
        "store": (store(), 0, 0), "light": (light(), 0, FACADE_H),
        "tent": (tent("gGev"), 0, low), "tent_behind": (tent("ttoB", False), 64, low),
        "domino_a": (still_a(), 128, low), "domino_b": (still_b(), 160, low), "table": (table(), 192, low),
        "thermos": (thermos(), 192, low + 21), "bag_man": (bag_man(), 220, low),
        "telephone": (telephone(), 220, low + 21), "mat": (mat(), 266, low), "plant": (plant(), 292, low)}, WIDE)
    regions["street"] = (0, FACADE_H, WIDE, window.STREET_H)
    return sheet, regions


## What has no dark line round it on purpose: the store runs out of the picture, light is light, the mat lies flat.
OPEN = {"store": None, "light": None, "mat": "6"}


## What a board shows close, in this order, beside a person.
CLOSE = ("tent", "plant", "mat", "thermos", "domino_a", "table", "domino_b", sitios_a.HOST, "bag_man", "telephone")


def main():
    sitios_a.write_people(PLACE.npc)
    made = built()
    own = {name: where for name, where in made[1].items() if name != "street"}
    sitios_a.check((made[0], own), OPEN)
    kit.write(made[0], PLACE.name)
    sitios_a.write_data(PLACE, made[1])
    if (stage.DATA / f"{PLACE.name}_ground.png").is_file():
        sitios_a.boards(PLACE, made, SAID, sheets())
        sitios_a.near(PLACE, (made[0], own), kit.cut(window.street(), 206, 15, 104, 30), (CLOSE,))
    return 0


if __name__ == "__main__":
    sys.exit(main())
