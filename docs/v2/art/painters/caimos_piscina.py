"""Paints the hotel pool, one of the second four places to land (otros-cuatro-sitios): the terrace with its pool full
to the edge in front of the real sea, the sunbeds, the trolley with its tower of towels, the class in the water and
its teacher; its data file and boards.

Everything is seen from the front and a little from above, light from the top left. The terrace and the pool are one
flat piece; the class is two rows of stills, cut where the water starts, and the teacher is one more.

Usage: python3 -I docs/v2/art/painters/caimos_piscina.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import kit  # noqa: E402
import sitios_a  # noqa: E402
from paint import canvas, dot, key_at, mirrored, outline, over, rect, soft_noise, stamp  # noqa: E402

WIDE = 320
# The flat piece starts at this row of the picture: what is over it is the game's own sea and sand.
TOP = 27
TERRACE_H = 180 - TOP
# The pool's water, in picture px: it runs out of the picture on the left.
WATER = (-20, 55, 186, 103)
ROUND = 11
# The four lamps of the terrace, as far apart as they can be: they are what is seen from the sea (luces.py).
LAMPS_X = (26, 90, 154, 218)
WALL_FOOT = 38
GAP = (228, 252)
SUNBEDS_X = (5, 47, 69, 111, 133, 175, 197)
# Where the pool runs over its near edge: (left, width).
SPILLS = ((24, 13), (92, 20), (141, 9))


# ---- the terrace

def in_pool(x, y, grow=0):
    """Whether a pixel of the picture is water; `grow` px round it is the coping."""
    left, top, right, foot = WATER
    left, top, right, foot = left - grow, top - grow, right + grow, foot + grow
    if not (left <= x < right and top <= y < foot):
        return False
    r = ROUND + grow
    dx, dy = x + 0.5 - (right - r), max(top + r - y - 0.5, y + 0.5 - (foot - r))
    return dx <= 0 or dy <= 0 or math.hypot(dx, dy) <= r


def pool_key(x, y):
    """Clean water: one turquoise, and over it the wide slow net of light that only a pool's floor has."""
    a = math.sin(x / 9.0 + 2.2 * soft_noise(x, y * 2, 16, 3)) + math.sin((y * 2 + x * 0.35) / 7.5 + 1.7)
    b = math.sin((x * 0.8 - y * 2) / 10.0 + 2.6 * soft_noise(x, y * 2, 22, 5))
    return "x" if abs(a * 0.6 + b) < 0.2 else "Y"


def terrace():
    im = canvas(WIDE, TERRACE_H)

    def at(x, y, key):
        dot(im, x, y - TOP, key)
    # Clean square tiles, one tone, their joints a step darker.
    for y in range(WALL_FOOT, 180):
        for x in range(WIDE):
            key = "W"
            if (y - WALL_FOOT) % 13 == 12 or (x + 9) % 20 == 0:
                key = "E"
            at(x, y, key)
    # The low white wall between the terrace and the beach, open where the way up from the sand is.
    for x in range(WIDE):
        if GAP[0] <= x < GAP[1]:
            for y, key in zip(range(TOP + 4, WALL_FOOT), "ZWEEFEE"):
                at(x, y, key)
            continue
        for y, key in zip(range(TOP, WALL_FOOT + 1), "nwwCCCCCssnF"):
            at(x, y, key)
    for x in (GAP[0] - 1, GAP[1]):
        rect(im, x, 1, 1, WALL_FOOT - TOP - 1, "n")
    # The pool: a white edge all round it, then water with no wall to be seen, because it is full.
    for y in range(WATER[1] - 6, WATER[3] + 12):
        for x in range(WIDE):
            if in_pool(x, y):
                at(x, y, pool_key(x, y))
            elif in_pool(x, y, 4):
                at(x, y, "w")
            elif in_pool(x, y - 2, 4):
                at(x, y, "s")
            elif in_pool(x, y - 3, 4):
                at(x, y, "a")
    for y in range(WATER[1], WATER[3]):
        for x in range(WIDE):
            if in_pool(x, y) and not (in_pool(x, y - 1) and in_pool(x + 1, y)):
                at(x, y, "Q")
    # With eleven people jumping in it, what does not fit goes over the edge and lies on the tiles.
    for x, wide in SPILLS:
        for y in range(WATER[3], WATER[3] + 7):
            slack = (y - WATER[3]) // 3
            rect(im, x + slack, y - TOP, wide - 2 * slack, 1, "C" if y > WATER[3] + 3 else "x")
        for dy, (dx, long) in enumerate(((-3, 8), (-6, 15), (-4, 9))):
            rect(im, x + dx, WATER[3] + 7 + dy - TOP, wide + long, 1, "sCs"[dy])
        rect(im, x, WATER[3] + 8 - TOP, wide // 2, 1, "w")
        # two bright threads in each, so that it falls and is not a gap in the edge
        for at_x, long in ((wide // 4, 4), (wide * 2 // 3, 3)):
            rect(im, x + at_x, WATER[3] - TOP, 1, long, "w")
    # The shade under each sunbed.
    for x in SUNBEDS_X:
        rect(im, x - 6, 49 - TOP, 16, 2, "E")
    return im


# ---- what stands on it

# Its back raised toward the sea, its seat toward the pool: lit where it lies flat.
SUNBED = (
    "...nnnnnnnnnn...",
    "..nwwwwwwwwwwn..",
    "..nw11111111sn..",
    "..nw14444441sn..",
    "..nw11111111sn..",
    "..nwGGGGGGGesn..",
    "..nwGGGGGGGesn..",
    "..nweeeeeeeesn..",
    "..nwGGGGGGGesn..",
    "..nwGGGGGGGesn..",
    "..nwGGGGGGGesn..",
    "..nweeeeeeeesn..",
    ".nwggggggggggsn.",
    ".nwggggggggggsn.",
    ".nwggggggggggsn.",
    ".nwGGGGGGGGGGsn.",
    ".nwggggggggggsn.",
    ".nwggggggggggsn.",
    ".nwggggggggggsn.",
    ".nwGGGGGGGGGGsn.",
    "nwggggggggggggsn",
    "nwggggggggggggsn",
    "nwwwwwwwwwwwwwsn",
    "nssssssssssssssn",
    "nnnnnnnnnnnnnnnn",
    ".nan........nan.",
    ".nnn........nnn.",
)
# A towel rolled tight, seen from its end: as round as a cannon ball and as white as the next one.
ROLL = (
    "...nnn...",
    ".nnYYwnn.",
    ".nYwwwCn.",
    "nYwsssCCn",
    "nYswwwsCn",
    "nYwwswsCn",
    ".nCsssCn.",
    ".nnCCsnn.",
    "...nnn...",
)


def sunbed():
    im = canvas(16, 27)
    stamp(im, SUNBED, 0, 0)
    stamp(im, ROLL, 3, 9)
    return im


def lamp_post():
    """A white pillar of the wall with a lantern on it; the game's own light burns in it."""
    im = canvas(11, 28)
    stamp(im, [
        "....nnn....",
        "...nqqqn...",
        "..nqqqqqn..",
        "..nWyyyon..",
        "..nWywyon..",
        "..nWyyyon..",
        "..nnoyonn..",
        "..nqqqqqn..",
        ".nnnnnnnnn.",
        "nwwwwwwwwsn",
        "nwwwwwwwCsn",
        "nnsssssssnn",
        ".nwwCCCCsn.",
    ] + [".nwwCCCCsn."] * 11 + [
        "nnwwCCCCsnn",
        "nwwwwwwCssn",
        "nCCCCCCssan",
        "nnnnnnnnnnn",
    ], 0, 0)
    return im


# A towel folded in three: its loose edge to the left, its fold, round and in shade, to the right.
TOWEL = (".wwwwwwwwwwwwwwwwwC.", "wssssssssssssswwwCCs", "wwwwwwwwwwwwwwwwCCCs", ".aaaaaaaaaaaaaaaaaa.")


def trolley():
    """The trolley: more rolls on its shelf, and on top a tower of folded towels taller than its man."""
    im, tower = canvas(33, 46), canvas(33, 46)
    for i, shift in enumerate((0, 1, 0, 1, 1, 0, 1)):
        x, y = 5 + shift, 26 - 4 * i
        stamp(tower, TOWEL, x, y)
        # the band every towel of the house has
        stamp(tower, ("Y", "Y", "Q"), x + 4, y)
        stamp(tower, ("Y", "Y", "Q"), x + 5, y)
    outline(tower, "n")
    stamp(im, [
        "nnnnnnnnnnnnnnnnnnnnnnnnnnn...",
        "nwwwwwwwwwwwwwwwwwwwwwwwwsnnn.",
        "nssssssssssssssssssssssssannCn",
        "nCnnnnnnnnnnnnnnnnnnnnnnnsn.n.",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCnaaaaaaaaaaaaaaaaaaaaansn...",
        "nCwwwwwwwwwwwwwwwwwwwwwwssn...",
        "nssssssssssssssssssssssssan...",
        "nnnnnnnnnnnnnnnnnnnnnnnnnnn...",
        ".nqqn.................nqqn....",
        ".nqqn.................nqqn....",
        "..nn...................nn.....",
    ], 2, 30)
    over(im, tower)
    for i in range(3):
        stamp(im, ROLL, 3 + 8 * i, 32)
    return im


POT = (
    "nnnnnnnnnnnnnnn",
    "nwwwwwwwwwwwCsn",
    "nCCCCCCCCCCCssn",
    ".nnnnnnnnnnnnn.",
    ".nwwwwwwwCCCsn.",
    ".nwYYwYYwYYCsn.",
    ".nwwYYwYYwYQsn.",
    "..nwwwwwwCCsn..",
    "..nwwwwwwCCsn..",
    "..nCCCCCCCssn..",
    "...nsssssssn...",
    "...nnnnnnnnn...",
)
# The leaves of the palm: where each one bends and where it ends, from its foot, the ones behind first.
FRONDS = ((-3, -26, -9, -33, "e"), (5, -27, 11, -32, "e"), (-10, -22, -17, -16, "e"), (11, -21, 18, -14, "e"),
          (-7, -27, -15, -26, "G"), (8, -26, 17, -24, "G"), (1, -29, 1, -38, "G"), (-9, -15, -15, -7, "G"),
          (9, -14, 15, -6, "G"))


def palm():
    """A palm in a white pot, one at each lower corner: the only green on the terrace, and every leaf of it combed."""
    im, foot = canvas(40, 52), (20, 41)
    for bend_x, bend_y, end_x, end_y, tone in FRONDS:
        leaf = canvas(40, 52)
        shade, light = {"e": ("q", "v"), "G": ("e", "g")}[tone]
        spine = [(foot[0] + 2 * t * (1 - t) * bend_x + t * t * end_x,
                  foot[1] + 2 * t * (1 - t) * bend_y + t * t * end_y, t) for t in (i / 90 for i in range(91))]
        for x, y, t in spine:
            wide = 0 if t < 0.32 else 3.6 * math.sin(math.pi * min(1, (t - 0.32) / 0.7)) ** 0.8
            for yy in range(math.floor(y - wide), math.ceil(y + wide) + 1):
                for xx in range(math.floor(x - wide), math.ceil(x + wide) + 1):
                    if math.hypot(xx - x, yy - y) <= max(wide, 0.7):
                        dot(leaf, xx, yy, tone)
        # its lower half in shade, one light rib along the middle, and a few cuts toward the tip
        for yy in range(leaf.height - 1, -1, -1):
            for xx in range(leaf.width):
                if leaf.alpha(xx, yy) and not leaf.alpha(xx, yy + 1):
                    dot(leaf, xx, yy, shade)
        for x, y, t in spine[:80]:
            dot(leaf, round(x), round(y), light)
        over(im, outline(leaf, "n"))
    stamp(im, POT, 13, 40)
    return im


# ---- the class

HEAD = (
    "....kffkkkkk....",
    "..kkfgfaabbffk..",
    ".kaafffabbfgfbk.",
    ".kaabaabffbffck.",
    "kffaaabfgfbbbcck",
    "kgfaabbffbbbffck",
    "kfabbbbbbbbbfgck",
    ".kcccccccccccck.",
    ".k)))))))))))]k.",
    ".k)((((((((()]k.",
    ".kk((((((((((kk.",
    "..k((()))(((]k..",
    "..k)(((((((()k..",
    "...k)((((()]k...",
    "....k])))]]k....",
)
# What a face does, from row 9 of the head: laughing with her eyes shut, looking at us, dark glasses.
FACES = {
    "laughs": (".k(kk(())(kk)]k.", ".kk((k())k((kk..", "..k((()))(((]k..", "..k)(]ww](()]k..", "...k)(]])(]k...."),
    "looks": (".k(kk(((((kk)]k.", ".kkwk((((kw(kk..", "..kwU(())Uw(]k..", "..k)((]]((()]k..", "...k)(((())]k..."),
    "glasses": (".kRRRRRRRRRRRRk.", ".kkRnnnRRnnnRk..", "..kRnnR(RnnRk...", "..k)(]ww](()]k..", "...k)(]])(]k...."),
}
BUST = (
    "......)))]......",
    "....u(()))]U....",
    "...(uu(()]UU)...",
    "..((uuu(UUUU))..",
    "..(uuuuuuUUUU]..",
    "...uuuuuuuUUU...",
    "...uuuuuuuUUU...",
    "...uuuuuuuUUU...",
    "...uuuuuuuUUU...",
)
# The deepest shade of the darkest skin is nearly black, and along a jaw it is a beard: on these faces it goes a tone up.
JAW = {2: {"]": "p"}}
LADY = (32, 33)
# The row where the water starts on her, and what she stirs up: foam, then her own shape seen through clean water.
WET = 28
FOAM = (("..x.CwwwCwwwwwCwwwC.x..", "x...w.Cx.C...xwC.wx..x.", ".....x.....wx....x....."),
        (".x.CwwwwwxwwwwwCwwwwC.x", "x.wC.wx..Cw.xC..wwx.Cw.", "...x...wC.....x..C..x.."))


def limb(image, points, tones, wide=3):
    """An arm `wide` px across, lit on its left side."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        steps = max(abs(x1 - x0), abs(y1 - y0)) * 2
        for i in range(steps + 1):
            x, y = round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps)
            for dx in range(wide):
                dot(image, x + dx, y, tones[0] if dx == 0 else tones[2] if dx == wide - 1 else tones[1])


def closed(image):
    """The line put back where something without one sticks out of it: the petals of a cap."""
    bare = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if image.alpha(x, y):
                continue
            near = ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1))
            if any(key_at(bare, *at) not in ".k" for at in near):
                dot(image, x, y, "k")
    return image


def lady(skin, cap, flowers, suit, face, up=0, other_way=False):
    """One of the class, `up` px high on her bounce, both arms up and over to our left, flowers on her cap."""
    dry, im = canvas(LADY[0], LADY[1] + 4), canvas(*LADY)
    tones = sitios_a.SKINS[skin]
    a, b = tones[:2]
    # Arms that have done this for years: thick over the shoulder, and one line between them and the head.
    limb(dry, [(6, 25), (4, 19), (3, 17)], tones, 4)
    limb(dry, [(3, 17), (2, 13), (1, 9)], tones)
    limb(dry, [(21, 25), (24, 19), (24, 17)], tones, 4)
    limb(dry, [(24, 17), (24, 12), (22, 8), (18, 5), (13, 4)], tones)
    for x, y in ((1, 5), (10, 3)):
        stamp(dry, [f".{a}{a}.", f"{a}{a}{a}{b}", f"{a}{a}{b}{b}", f".{b}{b}."], x, y)
    dress = dict(zip("abc", cap), **dict(zip("fg", flowers)), **dict(zip("uU", suit)), **JAW.get(skin, {}))
    sitios_a.put(dry, BUST, 8, 22, skin, **dress)
    outline(dry, "k")
    sitios_a.put(dry, HEAD, 8, 8, skin, **dress)
    sitios_a.put(dry, FACES[face], 8, 17, skin, **JAW.get(skin, {}))
    closed(dry)
    over(im, kit.cut(dry, 0, up, LADY[0], WET))
    for y, wide, key in ((1, 13, "Q"), (2, 11, "Q"), (3, 9, "Q"), (4, 6, "X")):
        rect(im, 16 - wide // 2, WET + y, wide, 1, key)
    stamp(im, FOAM[up > 1], 4, WET)
    return mirrored(im) if other_way else im


CLASS = {
    "back": ((1, "wCs", "Ry", "iu", "laughs", 1), (2, "gGe", "my", "oB", "looks", 0),
             (0, "mmP", "wy", "eq", "laughs", 2), (4, "PPp", "4o", "Rr", "glasses", 1),
             (3, "RRr", "wy", "Ui", "laughs", 0)),
    "front": ((0, "RRr", "wy", "ue", "looks", 0), (3, "wCs", "my", "Pp", "laughs", 2),
              (1, "oo3", "1y", "eq", "glasses", 1), (0, "UUi", "wR", "rb", "laughs", 0),
              (2, "mmP", "1y", "Rr", "laughs", 2, True), (4, "GGe", "wy", "iu", "looks", 1)),
}
ROW = (180, LADY[1])
STEP = 29


def class_row(name):
    """A row of the class, each one cut along the water she is in."""
    im = canvas(*ROW)
    for index, who in enumerate(CLASS[name]):
        over(im, lady(*who), 2 + STEP * index + (14 if name == "back" else 0), 0)
    return im


TEACHER = (34, 42)
CURLS = (
    ".............kkkk......",
    "..........kkkpnpnkk....",
    ".....kkkkkpnnppnnpnk...",
    "...kkpnpnkgGpnnpnnnnk..",
    "..kpnnppnngGnpnnnpnnk..",
    ".kpnpnnnpggGnnnnpnnk...",
    ".knnpnnggGGknnnnnnk....",
    ".kpggggGG..knnkkkk.....",
    ".kgGGG.....kpnk........",
    "............kk.........",
)
LEOTARD = (
    "...mmPk..",
    "..mmmPPk.",
    ".mmmmmPk.",
    ".mmmmmPk.",
    ".1111115.",
    ".mmmmmPk.",
    ".mmmmPPk.",
    "..mmmPk..",
)


def teacher():
    """She faces her class, so whoever arrives gets her back: one knee as high as she asks of everybody, one arm over
    as theirs, the other on her hip, and wool on her ankles since the eighties."""
    im, skin = canvas(*TEACHER), 1
    a, b, c = sitios_a.SKINS[skin][:3]
    tones = a + b + c
    # the arm that shows them where to
    limb(im, [(15, 26), (9, 20)], tones, 4)
    limb(im, [(9, 20), (6, 9)], tones)
    stamp(im, [f".{a}{a}.", f"{a}{a}{a}{b}", f"{a}{a}{b}{b}", f".{b}{b}."], 5, 6)
    # the leg she stands on
    limb(im, [(18, 32), (18, 40)], tones, 4)
    stamp(im, ["gGGe", "GGee", "gGGe", "GGee", "wwwC", "CCCs"], 18, 35)
    dot(im, 17, 39, "w")
    dot(im, 17, 40, "C")
    # the knee
    for x in range(8, 20):
        top = 28 + (x - 8) // 4
        for y, key in enumerate(a + a + b + c):
            dot(im, x, top + y, key)
    limb(im, [(8, 29), (8, 36)], tones, 4)
    stamp(im, ["gGGe", "GGee", "gGGe", "GGee"], 8, 32)
    stamp(im, [".wwwC", "wwwCs"], 7, 36)
    stamp(im, [row.replace("k", ".") for row in LEOTARD], 14, 24)
    # the hand on her hip
    limb(im, [(20, 25), (24, 28), (21, 31)], b + b + c)
    outline(im, "k")
    head = mirrored(stage.rows_of(kit.pose(kit.person("body_woman", skin, "", "", ""), "side"), 4, 18))
    over(im, head, 2, 6)
    # what she is calling out, a row of skin under the white of her eye, and a hoop in her ear
    stamp(im, ["33", "bb"], 14, 22)
    dot(im, 20, 20, "y")
    stamp(im, CURLS, 11, 6)
    return im


# ---- the picture

PARTY = {"at": (262, 82), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"}
SHEET = "endings/landfall_piscina.png"
PALMS_X = (21, 299)


def props():
    laid = [("terrace", SHEET, "terrace", (160, 180)),
            ("shadow_teacher", "shadows/shadow_12x7.png", None, (199, 94)),
            ("shadow_trolley", "shadows/shadow_30x11.png", None, (283, 58))]
    laid += [(f"shadow_palm_{i}", "shadows/shadow_23x5.png", None, (x + 1, 167)) for i, x in enumerate(PALMS_X)]
    stands = [(f"sunbed_{i}", SHEET, "sunbed", (x, 50)) for i, x in enumerate(SUNBEDS_X)]
    stands += [(f"lamp_{i}", SHEET, "lamp_post", (x, 41)) for i, x in enumerate(LAMPS_X)]
    stands += [("trolley", SHEET, "trolley", (282, 55)),
               ("teacher", SHEET, "teacher", (195, 92)),
               ("class_back", SHEET, "class_back", (90, 82)), ("class_front", SHEET, "class_front", (90, 103))]
    stands += [(f"palm_{i}", SHEET, "palm", at) for i, at in enumerate((x, 166) for x in PALMS_X)]
    return [prop + (True, False) for prop in laid] + [prop + (False, False) for prop in stands]


PLACE = sitios_a.Place(
    "piscina", ["~" * 20] + ["." * 20] * 11, {"~": 0, ".": 3}, props(),
    {"class_back": "clase_atras", "class_front": "clase_alante", "teacher": "profe"}, PARTY,
    [(240, 20), (240, 40), (246, 60), (258, 80)],
    [(x, 41 - 28 + 4) for x in LAMPS_X], "el_de_las_toallas", (306, 52))
SAID = (
    "Todos.",
    "Detrás de la arena, una piscina llena hasta el borde. Tenían el mar ahí mismo y alguien dijo: «Falta agua».",
    "Sale uno con una torre de toallas: «¿Número de habitación?» «La que 'té vacía».")


def built():
    return stage.sheet_of({
        "terrace": (terrace(), 0, 0), "class_back": (class_row("back"), 0, TERRACE_H),
        "class_front": (class_row("front"), 0, TERRACE_H + 33), "sunbed": (sunbed(), 180, TERRACE_H),
        "lamp_post": (lamp_post(), 196, TERRACE_H), "trolley": (trolley(), 208, TERRACE_H),
        "teacher": (teacher(), 242, TERRACE_H),
        "palm": (palm(), 278, TERRACE_H)}, WIDE)


## What has no dark line round it on purpose: the terrace runs out of the picture, and water never has one.
OPEN = {"terrace": None, "class_back": "wxCQX", "class_front": "wxCQX"}


## What a board shows close beside a person, before the class in its water.
CLOSE = ("lamp_post", "sunbed", "teacher", "trolley", sitios_a.HOST, "palm")


def main():
    sitios_a.write_people(PLACE.npc)
    made = built()
    sitios_a.check(made, OPEN)
    kit.write(made[0], PLACE.name)
    sitios_a.write_data(PLACE, made[1])
    if (stage.DATA / f"{PLACE.name}_ground.png").is_file():
        sitios_a.boards(PLACE, made, SAID)
        water = kit.cut(sitios_a.picture(PLACE, made, 0, tint=(1, 1, 1)), 0, 44, 214, 66)
        tiles = kit.cut(made[0], 191, 129 - TOP, 80, 39)
        sitios_a.near(PLACE, made, tiles, (CLOSE,), (water, stage.tinted(water, stage.TINT)))
    return 0


if __name__ == "__main__":
    sys.exit(main())
