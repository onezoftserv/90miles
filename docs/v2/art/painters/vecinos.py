"""Paints the eight neighbours a raft meets at sea (vecinos-de-mar), each on its two rocking frames.

They never walk, so nobody here is a sheet of parts: each is the game's own body cut where the sea or the
seat hides it, with a head, a hat and arms of its own set by hand, as drift.py's castaway is.

A cell is 64x48. The middle of the thing is on column 32, and LINE is the last row of it that is dry: the row
under it is foam, and what is lower is drawn in the sea's own tones with no line round it. Frame 2 is the thing
one pixel lower behind a water line that stays where it was, with one or two small things moved.

    python3 -I docs/v2/art/painters/vecinos.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, mirrored, outline, over, polygon, recoloured, rect  # noqa: E402

WIDE, TALL = 64, 48
MIDDLE = 32
LINE = 42
# The four tones of a skin, light to dark, by the row of palette/skin_ramps.png; in the rows below they are ( ) [ ].
SKINS = ("1T2B", "t3Bp", "Bbpn", "3Bbp")
# Two frames of foam, laid along a water line from its left end: broken runs of uneven length.
FOAM = ("wwCxwwwCC.xCwwC.CwwwwCx.CCwwC.xwwwCC.CwwC", "CwwwC.xCwwwwC.CCwx.wwwCC.CwwwwCx.CCwwwC.x")


# ---- the box

def put(image, rows, x, y, skin=1, **swap):
    """Pastes rows of keys: ( ) [ ] are the skin's four tones, a keyword gives any other letter its key, "."
    skips and "_" rubs out."""
    table = dict(zip("()[]", SKINS[skin]), **swap)
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key == "_":
                if 0 <= x + dx < image.width and 0 <= y + dy < image.height:
                    image.set(x + dx, y + dy, (0, 0, 0, 0))
            elif key not in ". ":
                dot(image, x + dx, y + dy, table.get(key, key))


def body(skin, name="down", outfit="", rows=(0, 32), cloth=kit.CLOTH, frame=0, kind="body_man"):
    """The game's own body on one pose, only its `rows`."""
    cell = kit.pose(kit.person(kind, skin, outfit, "", "", cloth), name, frame)
    for y in range(cell.height):
        if not rows[0] <= y < rows[1]:
            rect(cell, 0, y, cell.width, 1, ".")
    return cell


def tube(image, cx, cy, rx, ry, hole, ramp="qDdas", half=""):
    """A truck's inner tube on the water, seen a little from above; `hole` is its (rx, ry, how far up it sits).
    `half` "near" paints only what lies in front of whoever sits in it."""
    hx, hy, up = hole
    for y in range(image.height):
        for x in range(image.width):
            dx, dy = x + 0.5 - cx, y + 0.5 - cy
            out = math.hypot(dx / rx, dy / ry)
            inn = math.hypot(dx / hx, (dy + up) / hy)
            if out > 1 or inn < 1 or (half == "near" and dy < -up):
                continue
            share = (inn - 1) / max(inn - 1 + (1 - out) * rx / hx, 0.001) * 2 - 1
            turn = math.atan2(dy / ry, dx / rx)
            light = -0.42 * math.cos(turn) * share - 0.62 * math.sin(turn) * share + 0.62 * math.sqrt(1 - share ** 2)
            light -= 0.16 * dx / rx + 0.12 * dy / ry
            dot(image, x, y, ramp[sum(1 for cut in (0.12, 0.42, 0.68, 0.86) if light > cut)])


def shore(hull, least=0):
    """The water line of a hull without its outline: the lowest drawn row of each column. A column that ends
    over row `least` hangs clear of the sea, as a bow does, and has none."""
    found = {}
    for x in range(hull.width):
        rows = [y for y in range(hull.height) if hull.alpha(x, y)]
        if rows and max(rows) >= least:
            found[x] = max(rows)
    return found


def afloat(dry, wet, water, beat, start=0):
    """One frame: what is under the water (`wet`), the thing as it stands on frame 1 (`dry`, its outline on), cut
    along its `water` line, and the foam. On the second beat the thing is a pixel lower and the line is not."""
    out = wet.copy()
    for y in range(dry.height):
        for x in range(dry.width):
            if dry.alpha(x, y) and y + beat < out.height and y + beat <= water.get(x, 99):
                out.set(x, y + beat, dry.get(x, y))
    ends = sorted(water)
    left, right = ends[0], ends[-1]
    for x in range(left - 1, right + 2):
        key = FOAM[beat][(x - left + 1 + start) % len(FOAM[beat])]
        y = water[min(max(x, left), right)] + 1
        # a gap shows the hull's own wet foot, so the line is never open to the sea
        dot(out, x, y, key if key != "." else "M")
    return out


def cell():
    return canvas(WIDE, TALL)


def murk(water, deep=3, inset=2, key="J"):
    """What shows of a hull under its line: its own shape in the sea's dark tone, narrower as it goes down."""
    wet = cell()
    ends = sorted(water)
    for x in ends:
        side = min(x - ends[0], ends[-1] - x)
        for down in range(1, deep + 2):
            if side >= inset * (down - 1) + (x * 7 % 3 == 0):
                dot(wet, x, water[x] + down, key)
    return wet


# ---- the neighbours, each beat a finished cell

HAT_CHEWED = (
    "..........kkkkk.........",
    "........kk4TTttk........",
    ".......k44TTttt6k.......",
    ".......k4TTttTt6hk......",
    "......k44TtTttt66k......",
    "......kbBBBBBBbbbk......",
    "...kkk4TTtTttTtt66kkkk..",
    ".kk44TTTttTtttTtt666hhk.",
    "k4TTTtttTtthhhhhhh6khkk.",
    "k6t6hhkhhhkkkkkkkhhkkk..",
    ".kkkkk.kkk.......kk.....",
)
SLEEPY = (
    "k(kk))kk(k",
    "k)))(()))k",
    ".ksa))ask.",
    "ksa.kk.as.",
)
LAP = (
    "...krrrrrrrrk...",
    "..kRRRrrrrRRrk..",
    ".kRRRrrkkRRRrrk.",
    ".kRRrrpkkRRrrpk.",
    ".k()))]kk()))]k.",
    ".k())]k..k())]k.",
    "..k)]k....k)]k..",
    "..k)]k....k)]k..",
    "..k)]k....k)]k..",
    "..k)]k....k)]k..",
    "..k)]k....k)]k..",
)
BOTTLE = (
    ".kkk.",
    ".kek.",
    ".kgk.",
    "kgeek",
    "kww1k",
    "k1wwk",
    "k()]k",
    "k))]k",
    ".kkk.",
)
CORK = (
    "..kk..",
    ".kRrk.",
    ".kwCk.",
    "wCwwCx",
    ".MwCM.",
)


def _slab(hull):
    """A block of packing foam, seen a little from above: every edge sawn straight, one corner bitten off, the
    pressed place where a fridge stood, and a strip of the brown tape that held it."""
    polygon(hull, [(13, 30), (51, 30), (53, 38), (53, 43), (11, 43), (11, 38)], "C")
    polygon(hull, [(13, 30), (51, 30), (53, 38), (11, 38)], "1")
    rect(hull, 13, 30, 38, 1, "w")
    rect(hull, 11, 37, 42, 1, "w")
    # the pressed place: its far wall in shade, its floor lit
    polygon(hull, [(38, 32), (49, 32), (50, 36), (38, 36)], "E")
    rect(hull, 38, 32, 11, 1, "F")
    rect(hull, 38, 33, 1, 3, "F")
    # the front: a tone down, with the beads the saw left whole
    rect(hull, 11, 42, 42, 1, "s")
    for x, y in ((13, 40), (22, 41), (33, 40), (36, 39), (39, 41), (43, 39), (46, 41), (50, 39)):
        dot(hull, x, y, "w")
        dot(hull, x + 1, y + 1, "s")
    # the tape goes over the top and down the front
    polygon(hull, [(18, 30), (22, 30), (21, 38), (17, 38)], "t")
    rect(hull, 17, 38, 4, 5, "6")
    for y in range(30, 38):
        dot(hull, 18 - (y > 33), y, "T")
    rect(hull, 17, 38, 1, 5, "t")
    # the bite, all beads
    for x, y, wide in ((11, 30, 5), (11, 31, 5), (11, 32, 4), (11, 33, 3), (11, 34, 1)):
        rect(hull, x, y, wide, 1, ".")
    for x, y, key in ((16, 30, "C"), (16, 31, "s"), (15, 32, "C"), (16, 32, "s"), (14, 33, "C"), (15, 33, "s"),
                      (12, 34, "C"), (13, 34, "s"), (14, 34, "s")):
        dot(hull, x, y, key)


def corcho(beat):
    """A man fishing off a slab of foam with his eyes shut: chewed straw hat, the line wound on a bottle."""
    dry, hull = cell(), cell()
    _slab(hull)
    over(dry, hull)
    outline(dry, "k")
    water = shore(hull)
    over(dry, recoloured(body(2, rows=(0, 26)), dict(zip(SKINS[2], SKINS[3]))), 12, 7)
    put(dry, HAT_CHEWED, 15, 8)
    put(dry, SLEEPY, 22, 22, 3)
    put(dry, LAP, 20, 31, 3)
    put(dry, BOTTLE, 33, 23, 3)
    out = afloat(dry, murk(water), water, beat)
    # the line lies slack: over the foam it is a grey thread, over the sea a white one
    for x, y in ((38, 28), (39, 28), (40, 29), (41, 29), (42, 30), (43, 31), (44, 32), (45, 32), (46, 33), (47, 34),
                 (48, 34), (49, 35), (50, 35), (51, 36), (52, 36), (53, 37), (54, 37), (55, 37), (56, 36), (57, 36),
                 (58, 35)):
        dot(out, x, y + beat, "d" if key_at(out, x, y + beat) in "1wEFas4C" else "w")
    put(out, CORK, 57, 34 + (1 - beat))
    return out


BAG = (
    "......kk...kk........",
    ".....kwwk.kwCk.......",
    ".....kCwwkwCsk.......",
    "......kkCsCkk........",
    ".....kkwwCCsskk......",
    "...kkwwwwwCCCsskk....",
    "..kwwwwCwwwwCCCssk...",
    ".kwwwwCaaaaaaaCCssk..",
    ".kwwwwCadddddDCCssk..",
    ".kwwwwwadddgdDCsssk..",
    ".kCwwwwaDDDDDDCsssk..",
    ".kCCwwwCsssssssssk...",
    "..kCCCCsCCCCssssk....",
    "...kkkkkkkkkkkkkk....",
)
BAG_EARS = (
    "......_____.kk.......",
    ".....kkk_.kkwCk......",
    ".....kwwkkwwCsk......",
    "......kCCsCkkk.......",
)
ARM_UP = (
    "..kkk.......",
    ".k(()kk.....",
    ".k()())k....",
    ".k)(())]k...",
    "..kk]))]k...",
    "....k())]k..",
    ".....k())]k.",
    ".....k()))k.",
    "......k())]k",
    "......k()))k",
    ".....k()))]k",
    "....kk())]k.",
    "...kyyo]]k..",
    "..kyyoook...",
    ".kyyooobk...",
    "kyoooobk....",
    "kooobbk.....",
    ".kkkkk......",
)
HAIR_SIDES = (
    "kknnnnnnnnnnnnkk",
    ".kpnnnnnnnnnnpk.",
    ".knnp))))))pnnk.",
    ".knp))))))))pnk.",
    ".knp))))))))pnk.",
)
# From the row under the whites of his eyes: skin, two teeth with a cheek at each side, and a goatee. It is the face of
# hair_del_paquete (people_pasito.json): change both.
GRIN = (
    "..)))(()))..",
    "...)[ww[)...",
    "....nnnn....",
)


def paquete(beat):
    """The courier: up to the chest in a truck's tube, the week's shows on his head and one hand on the bag."""
    dry, near, hull = cell(), cell(), cell()
    hole = (10.5, 4.4, 1.6)
    tube(hull, 32, 34, 17.5, 9, hole)
    over(dry, hull)
    outline(dry, "k")
    ellipse(dry, 32, 32.4, 10.5, 4.4, "n")
    man = body(1, rows=(0, 25), outfit="outfit_tee_shorts", cloth=("#fbf236", "#df7126", "#8f563b", "#663931"))
    over(dry, man, 16, 9)
    put(dry, HAIR_SIDES, 24, 16)
    put(dry, GRIN, 26, 25)
    put(dry, BAG, 21, 3)
    if beat:
        # the little light of the disk blinks, and the wind lays the bag's ears over
        dot(dry, 32, 12, "v")
        put(dry, BAG_EARS, 21, 3)
    put(dry, ARM_UP, 36, 11)
    tube(near, 32, 34, 17.5, 9, hole, half="near")
    over(dry, near)
    water = shore(hull)
    return afloat(dry, murk(water), water, beat, 5)


HAT_FOUR = (
    "......kkkkkkk.....",
    "....kkkwwwwwkkk...",
    "...kRRkwkwkwkrrk..",
    "..kRRRkwkwkwkrrk..",
    "..kRRRkwkkkwkrpk..",
    "..kRRrkwwwkwkrpk..",
    "..kRrrkCCCkCkppk..",
    "..k4444444TTTTtk..",
    "..kTtttttttttt6k..",
    ".kRRRRRrrrrrrrrpk.",
    "kRRRRrrrrrrrrrrppk",
    "krrppppppppppppppk",
    ".kkkkkkkkkkkkkkkk.",
)
SHADES = (
    "k())))))))]k",
    "kkkkkkkkkkkk",
    "knsnnkknnnnk",
    ".kniikkniik.",
    ".k]()))()]k.",
    ".kk])]]])kk.",
)
# One arm over the other, the hand of the upper one on the other's sleeve.
FOLDED = (
    "....kkk3333kkk....",
    ".kkGGee]33]eevvkk.",
    "kGGeeeeeeeeeeeevvk",
    "kGGeeeeeeeeeeeevvk",
    "k(()eeeeeeeeb((bvk",
    "k()]pppppppb(()b]k",
    "k()]b((((((())b)]k",
    "k()))))))))]bb)))k",
    ".kb]]]]]bb)))))]k.",
    "..kkkkkkkkkkkkkk..",
)
FEET = (
    "...........kkk.....",
    "...........k(kkk...",
    "..........k((ck(k..",
    "..........k()ck(k..",
    ".........k())ck)k..",
    ".........k()kk()ck.",
    "..kkkkkkkk))k())ck.",
    "kk((((((((()k()ck..",
    "k((()))))))k())ck..",
    "k))kkkkkkkk())]k...",
    "kkk((((((((())k....",
    "k((())))))))]k.....",
    "k)))]]]]]]]kk......",
    ".kkkkkkkkkk........",
)


def camara(beat):
    """The one who waits for the ferry: sunk in his tube, arms folded, feet up, number 4 stuck in his hat."""
    dry, near, hull = cell(), cell(), cell()
    hole = (12.5, 4.2, 1.4)
    tube(hull, 32, 34, 20.3, 9, hole)
    over(dry, hull)
    outline(dry, "k")
    ellipse(dry, 32, 33, 12.5, 4.2, "n")
    over(dry, body(0, rows=(0, 20)), 11, 7)
    put(dry, SHADES, 21, 20, 0)
    put(dry, HAT_FOUR, 18, 6)
    put(dry, FOLDED, 18, 26, 0)
    tube(near, 32, 34, 20.3, 9, hole, half="near")
    over(dry, near)
    put(dry, FEET, 35, 19 - beat, 0)
    water = shore(hull)
    return afloat(dry, murk(water), water, beat, 9)


def camara_este(beat):
    """The same man east of the raft: turned round but for his number, which nobody could read backwards."""
    west = camara(beat)
    out = mirrored(west)
    return over(out, kit.cut(west, 24, 6 + beat, 7, 7), WIDE - 24 - 7, 6 + beat)


CAP = (
    "....kkkkkkkk.....",
    "..kkCCCCCssakk...",
    ".kCCwCCCssssaak..",
    ".kkCCCssssaaakk..",
    "..koooooooobbk...",
    "..knnnnnnnnnnkkk.",
    "...kkkkkkkkniinnk",
    "...........kkkkk.",
)
SHIRT = (
    "...kkwwRk..",
    "..kwwwCRrk.",
    ".kwwCCCRrk.",
    ".kwCCCCRsk.",
    ".kwCCCyRsk.",
    ".kCCCCyhsk.",
    ".kCCCCsssk.",
    ".kpbbbbbpk.",
)
# Shorts, a white sock and an office shoe on the one pedal that shows.
LEG = (
    ".kkkkkkkkkk.......",
    "kooooooo(()kk.....",
    "kooooooob())]k....",
    "kbbbbbbbb)))]k....",
    ".kkkkkkkkk())k....",
    "..........kwwkkk..",
    "..........kBBBTBk.",
    "..........kbbbbbbk",
    "..........kkkkkkkk",
    "..........kyyyyytk",
    "..........kkkkkkkk",
)
ARM_OUT = (
    ".kkk..........",
    "kwwCkkkkkkkk..",
    "kwCCs(((((()k.",
    "kCCss)))))())k",
    ".kkkkkkkkk)))k",
    "..........kkk.",
)
CLIPBOARD = (
    "....kkk....",
    ".kkkaCakkk.",
    "k6BkaaakB3k",
    "k6wwwwwwwbk",
    "k6wssssswbk",
    "k6wwwwwwCbk",
    "k6wsssswCbk",
    "k6wwwwwwCbk",
    "k6wsssssCbk",
    "k6wwwwCCCbk",
    "k6wwnnnnCbk",
    "k6wCCCCCCbk",
    "k3bbbbbbbpk",
    ".kkkkkkkkk.",
)
SEAT = (
    ".kkk..........",
    "kzcck.........",
    "kzcc9k........",
    "kzcc9k........",
    ".kzc9k........",
    ".kzcc9k.......",
    ".kzcc9k.......",
    ".kzcc9k.......",
    "..kzc9kkkkkkk.",
    "..kzcccccccc9k",
    "..kzcccccc998k",
    "...k99999888k.",
    "....kkkkkkkk..",
)
# The wheel's cover, and what turns under it: three blades, further round on the second beat.
WHEEL = (
    ".....kkkkkkk.....",
    "...kkRRRRRrrkk...",
    "..kRRRRRRRrrrrk..",
    ".kRR2RRRRrrrrrpk.",
    ".kR2RRRRRrrrrrpk.",
    "kRRRRRRRrrrrrrppk",
    "kRRRRRRrrrrrrpppk",
    "krrrrrrrrrrrppppk",
    "kkkkkkkkkkkkkkkkk",
    ".knCCnnnCCnnnCCk.",
    ".knsCCnnsCCnnsCk.",
    ".knnsCCnnsCCnnsk.",
    ".kkkkkkkkkkkkkkk.",
)
TURNED = (
    "nnnCCnnnCCnnn",
    "CnnnsCCnnsCCn",
    "sCnnnsCnnnsCn",
)


def inspector(beat):
    """The beach inspector, straight as a rule in a pedal boat with nobody on its other seat, holding out what
    is to be signed."""
    dry, hull, far = cell(), cell(), cell()
    # the far float and the floor between the two
    polygon(far, [(14, 30), (44, 30), (51, 27), (54, 27), (53, 31), (48, 36), (14, 36)], "t")
    rect(far, 14, 32, 34, 5, "d")
    rect(far, 14, 32, 34, 1, "a")
    outline(far, "k")
    over(dry, far)
    put(dry, SEAT, 18, 17)
    over(dry, body(0, "side", rows=(9, 18)), 12, 5)
    put(dry, CAP, 19, 8, 0)
    put(dry, SHIRT, 21, 22, 0)
    put(dry, LEG, 25, 26 - beat, 0)
    put(dry, CLIPBOARD, 40, 13)
    put(dry, ARM_OUT, 27, 22, 0)
    put(dry, WHEEL, 4, 25)
    if beat:
        put(dry, TURNED, 6, 34)
    put(dry, SEAT, 17, 24)
    # the near float: lit along its top, a white stripe, its bow turned up clear of the sea
    polygon(hull, [(8, 37), (45, 37), (49, 35), (53, 32), (57, 31), (57, 34), (55, 38), (51, 43), (11, 43), (8, 41)],
            "t")
    for x in range(WIDE):
        rows = [y for y in range(TALL) if hull.alpha(x, y)]
        for i, y in enumerate(rows):
            tone = "yyytttttttt"[i] if x < 48 else "yyttttttttt"[i]
            if y == 40 and x < 53:
                tone = "w" if x < 34 else "C"
            elif y > 40 or x > 54:
                tone = "h" if x > 30 or x > 54 else "t"
            dot(hull, x, y, tone)
    near = hull.copy()
    outline(near, "k")
    over(dry, near)
    water = shore(hull, 40)
    out = afloat(dry, murk(water), water, beat, 3)
    # what the wheel throws up behind
    put(out, ("....w.", "w.C...", ".wwCw.", "CwwwwC") if beat else ("..C...", "....w.", "w.wCw.", "wCwwwC"), 1, 39)
    return out


# The dry part of the manatee, half its width on each row from its back's first one to its lip: a wide back that
# runs into the neck, and round cheeks.
MANATI = (4, 6, 8, 9, 10, 11, 11, 11, 11, 11, 11, 11, 11, 11, 10, 10, 10, 9, 9, 8, 8, 8, 9, 9, 9, 9, 9, 9, 9, 9, 8, 6)
# Its face, from the brow down: eyes far apart, small nostrils, and the wide soft lip that hangs at both sides.
FACE = (
    "..FFFFFFFFFFFFFa..",
    ".FFwkFFFFFFFwkFaa.",
    ".EFkkFFFFFFFkkFaa.",
    ".EEFFEEEEEEEEFFFa.",
    ".EEE1EEdEEdEEEEFa.",
    ".EE1EEEEEEEEEEEFa.",
    ".E1EaEEEEEEEEaEFa.",
    ".EEEEaEEddEEaEEFa.",
    ".EEEEEEEddEEEEEFa.",
    "..EEEEEdDDdEEEFa..",
    "...EEEaFFFFaEFa...",
)


def limb(image, points, wide, keys):
    """An arm: a run of discs along `points`, lit on its left side."""
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        steps = max(abs(x1 - x0), abs(y1 - y0)) * 2
        for i in range(steps + 1):
            cx, cy = round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps)
            for dx in range(wide):
                dot(image, cx + dx, cy, keys[0] if dx == 0 else keys[2] if dx == wide - 1 else keys[1])


def manati(beat):
    """The manatee from above, coming head first down the screen: a grey potato with a round tail, nose out."""
    wet, dry = cell(), cell()
    # under water: the tail that beats, the paddles that steer and the flanks
    ellipse(wet, 32, 6.5, 7.5 - beat, 6 - beat, "8")
    ellipse(wet, 32, 13, 4.5, 5, "8")
    ellipse(wet, 32, 25, 13, 12.5, "8")
    for side in (-1, 1):
        for i in range(9):
            ellipse(wet, 32 + side * (9 + i), 33 - i * (0.3 if beat else 0.8), 2.4, 3, "8")
    flat = wet.copy()
    for y in range(TALL):
        for x in range(WIDE):
            if flat.alpha(x, y):
                low = not (flat.alpha(x + 1, y) and flat.alpha(x + 2, y) and flat.alpha(x, y + 1))
                high = not (flat.alpha(x - 1, y) and flat.alpha(x, y - 1))
                dot(wet, x, y, "7" if low else "9" if high else "8")
    # dry: the back, the neck and the head in one piece, one light along all of it
    top = 13 + beat
    for i, half in enumerate(MANATI):
        for x in range(MIDDLE - half, MIDDLE + half):
            nx = (x + 0.5 - MIDDLE) / half
            light = 0.62 * math.sqrt(max(0, 1 - nx * nx)) - 0.5 * nx + 0.25 * (1 - i / 9 if i < 18 else (i - 27) / 9)
            dot(dry, x, top + i, "DdaFE"[sum(1 for cut in (-0.2, 0.12, 0.42, 0.86) if light > cut)])
    # the folds of a short neck, each from its own side and neither all the way across
    for x, y, key in ((25, 19, "a"), (26, 20, "a"), (27, 20, "a"), (37, 20, "d"), (36, 21, "d"), (35, 21, "d")):
        dot(dry, x, top + y, key)
    # a wet gleam, and the green that grows on whoever is never in a hurry
    for x, y, key in ((27, 5, "C"), (28, 5, "C"), (26, 6, "C"), (25, 7, "C"), (25, 8, "C"), (36, 9, "O"), (37, 9, "V"),
                      (36, 10, "V"), (33, 14, "V"), (32, 14, "O"), (29, 17, "V"), (38, 14, "V"), (34, 5, "O"),
                      (35, 5, "V")):
        dot(dry, x, top + y, key)
    put(dry, FACE, MIDDLE - 9, top + 21)
    outline(dry, "k")
    over(wet, dry)
    # the water parts at its lip and slides back along its sides, wider as it goes
    for i in range(9, 31):
        for side in (-1, 1):
            key = "wC.wwC..CwwC.wwx..wC.."[(i + (side > 0) * 9 + beat * 5) % 22]
            away = MANATI[i] + 1 + max(0, 28 - i) // 5
            x = MIDDLE - away - 1 if side < 0 else MIDDLE + away
            if key != "." and not dry.alpha(x, top + i):
                dot(wet, x, top + i, key)
    return wet


# Lying in the water with the head away from us: the shoulders stand before the cap. The right arm is coming over,
# so that shoulder is up and the other one down in the water; the trunks or the suit begin at "M" and "H".
BACK = (
    "......kkkkkkkkk...",
    "...kkk(()))))((k..",
    ".kk((()))))))(()k.",
    "k((())))))))(()))k",
    "k(()))))[))))))]]k",
    "k()))))[]))))[]]k.",
    ".k)))))[]))))]]k..",
    ".k()))))]))))]]k..",
    "..k)))))])))]]k...",
    "..kMMMMMMMMMHHk...",
    "..kMMMMMMMMHHHk...",
    "..kMMMMMMMMHHHk...",
)
BACK_LEFT = (
    "...kkkkkkkkk......",
    "..k(((()))))kkk...",
    ".k((())))))))))kk.",
    "k((())))))))))))]k",
    "k(()))))))[)))))]k",
    ".k()[))))[]))))]]k",
    "..k())))))]))))]k.",
    "..k())))))]))))]k.",
    "...k()))))]))))k..",
    "...kMMMMMMMMMHHk..",
    "...kMMMMMMMMHHHk..",
    "...kMMMMMMMMHHHk..",
)
CAP_BACK = (
    "....kkkkkk....",
    "..kkMMMMMMkk..",
    ".kMLLMMMMMMMk.",
    ".kLLMMMMMMMHk.",
    "kMLMMMMMMMMMHk",
    "kMMMMMMMMMMHHk",
    "kMMMMMMMMMHHHk",
    "knnnnnnnnnnnnk",
    "kiinnnnnnnnnnk",
    "kMMMMMMMMHHHHk",
    ".kMMMMMMHHHHk.",
)
BUOY = (
    "..kkkkkkk..",
    ".k44oooook.",
    "k44oooooBBk",
    "k4ooooooBBk",
    "wooBBBBBBww",
    ".wwCwwwCww.",
)
# The back of the woman's suit, one column further right on the second back: its straps cross over the spine.
SUIT = (
    "..................",
    "....m.............",
    ".....m......P.....",
    ".....mm....PP.....",
    "......mm..PP......",
    ".......mPPP.......",
    "......mPPPPP......",
    ".....mPPPPPPP.....",
    "....mPPPPPPPPi....",
)
# The arm that comes over, the right one: the elbow is its highest point and the hand falls into the water ahead of
# the shoulder. An arm held up over the head is somebody calling for help. "x" is skin, lit row by row.
ARM_OVER = (
    ".........kkkk....",
    ".......kkxxxxk...",
    "......kxxxxxxxk..",
    ".....kxxxxxxxxk..",
    "....kxxxxxxkxxxk.",
    "...kxxxxxkkkxxxk.",
    "..kxxxxxk..kxxxk.",
    ".kxxxxxk...kxxxk.",
    ".kxxxxk.....kxxk.",
    "kxxxxk......kxxk.",
    "kxxxxk.....kxxxxk",
    "xxxxxk.....kxkxxk",
    "xxxxk......kkxxxk",
    "xxxk.........998.",
)


def _lit(rows):
    """Rows of a limb with every run of "x" in the skin's keys: light on its left, shade on its right."""
    out = []
    for row in rows:
        for wide in range(9, 0, -1):
            tones = "(" * (1 + wide // 5) + ")" * wide
            row = row.replace("x" * wide, tones[:wide - 1] + "]" if wide > 2 else tones[:wide])
        out.append(row)
    return out


def _swimmer(beat, skin, cap, suit, straps):
    """Whoever is swimming across for the record, from behind: north, as the raft goes, one arm coming over and the
    other pulling under the water, a float on a cord behind them as those who train in open water have."""
    out, dry = cell(), cell()
    rect(out, 27, 38, 9, 3, "8")
    limb(out, [(26, 38), (27, 44)], 5, "9887")
    limb(out, [(32, 38), (33, 44)], 5, "9887")
    limb(out, [(39, 31), (45, 35), (44, 41)] if beat else [(22, 31), (16, 35), (17, 41)], 3, "987")
    put(dry, CAP_BACK, 25, 17 + beat, skin, **cap)
    put(dry, BACK_LEFT if beat else BACK, 23, 27, skin, **suit)
    put(dry, _lit([row[::-1] for row in ARM_OVER] if beat else ARM_OVER), 10 if beat else 37, 17, skin)
    if straps:
        put(dry, SUIT, 23 + beat, 27)
    over(out, dry)
    # foam where the back goes under, at the low shoulder, where the hand goes in and where the feet kick
    put(out, ("Cwwx......wCwwC", "..w........wCx.") if beat else ("wwCw......xCwwC", ".xwC........w.."),
        24, 39)
    put(out, ("C.......w", "wCw...wCw", "..CwwwC..") if beat else ("w.......C", "wCw...wCw", "..CwwwC.."),
        8 if beat else 47, 28)
    put(out, (".w..", "wCw.", ".wCw", "..w.") if beat else ("..w.", ".wCw", "wCw.", ".w.."), 40 if beat else 20, 29)
    put(out, ("..........w...", "..w..........C", "....C..ww.C...", ".C...wCwwww..", "...wCwwwwwCwC.")
        if beat else
        ("...w..........", ".C.........w..", "...C.ww..C....", "..wwwwCw...C.", ".CwCwwwwwCw..."),
        25, 43)
    line(out, 37, 37 + beat, 47, 39 + beat, "w")
    put(out, BUOY, 46, 37 + beat)
    return out


def nadadora(beat):
    """Who swims across for the record, as a woman: yellow cap, purple suit."""
    return _swimmer(beat, 3, {"L": "w", "M": "y", "H": "t"}, {"M": "P", "H": "i"}, True)


def nadador(beat):
    """And as a man, one or the other by the run's dice: red cap, green trunks."""
    return _swimmer(beat, 0, {"L": "2", "M": "R", "H": "r"}, {"M": "e", "H": "v"}, False)


BEANIE = (
    "......kkkk......",
    ".....kwwCCk.....",
    ".....kwCCsk.....",
    "....kkkkkkkk....",
    "...kmmPPPPPik...",
    "..kmmPPPPPPPik..",
    ".kwwCwwCwwCCsk..",
    ".kmmPPPPPPPPik..",
    ".kmPPPPPPPPiik..",
    "kwwCwwCwwCwCCsk.",
    "kCwCCwCCwCCsCsk.",
    ".kkkkkkkkkkkkk..",
)
ICE = (
    "..kkkkkkkkkk..",
    ".kwwwwwwwwCCk.",
    "kwwwwwwwwCCzzk",
    "kzzzzzzzzzzcck",
    "kzwzzzwwzzcc9k",
    "kzwzzwwzzzcc9k",
    "kzzzwwzzzzcc9k",
    "kzzzzzzzzccc9k",
    "kcccccccccc99k",
    ".kkkkkkkkkkkk.",
)
SCARF = (
    ".kPmPPmPPmPk.",
    "kPmPPmPPmPPik",
    ".kkkkkkkPmPk.",
    ".......kPmPk.",
    ".......kmPik.",
    "........kkk..",
)
PAT = (
    ".kkkkkkkkk..",
    "k(((((((()kk",
    "k)))))))))()",
    "k]]]]]]]]))]",
    ".kkkkkkkkkkk",
)
ON_THE_SHELF = (
    ".e...",
    ".g...",
    "gee..",
    "gee45",
    "gee45",
)
PLUG = (
    "..kkkk.",
    "wwksaak",
    "..kaaDk",
    "wwkaDDk",
    "..kkkk.",
    ".wCwwCw",
)


def hielo(beat):
    """The ice seller, sitting in a fridge that floats on its back, as in a bath, and dressed for his trade."""
    dry, hull = cell(), cell()
    rect(hull, 9, 32, 46, 11, "C")
    # its side, now its front: enamel, a seam where the freezer begins, rust at the corners
    rect(hull, 9, 39, 46, 4, "s")
    rect(hull, 53, 33, 2, 10, "s")
    rect(hull, 54, 37, 1, 6, "a")
    rect(hull, 40, 33, 1, 10, "a")
    rect(hull, 41, 33, 1, 6, "w")
    for x, y, key in ((9, 41, "o"), (10, 42, "o"), (9, 42, "B"), (11, 42, "B"), (53, 36, "o"), (54, 37, "B"),
                      (54, 36, "o"), (26, 42, "o"), (27, 42, "B"), (27, 41, "o"), (54, 32, "."), (9, 32, "."),
                      (54, 35, "o")):
        dot(hull, x, y, key)
    over(dry, hull)
    outline(dry, "k")
    # the door, open behind him: its inside, with two shelves and very little on them
    rect(dry, 11, 11, 30, 18, "k")
    rect(dry, 12, 10, 28, 1, "k")
    rect(dry, 12, 11, 28, 18, "C")
    rect(dry, 12, 11, 28, 1, "w")
    rect(dry, 14, 13, 24, 14, "s")
    rect(dry, 14, 13, 24, 1, "a")
    for y in (19, 26):
        rect(dry, 13, y, 26, 1, "w")
        rect(dry, 13, y + 1, 26, 1, "a")
    put(dry, ON_THE_SHELF, 32, 14)
    # the lip, the dark inside and the freezer's lid
    rect(dry, 9, 28, 46, 1, "k")
    rect(dry, 8, 29, 1, 3, "k")
    rect(dry, 55, 29, 1, 3, "k")
    rect(dry, 9, 29, 46, 4, "w")
    rect(dry, 11, 30, 28, 3, "i")
    rect(dry, 11, 30, 28, 1, "n")
    man = body(1, rows=(6, 25), outfit="outfit_tee_shorts", cloth=("#99e550", "#6abe30", "#37946e", "#4b692f"))
    over(dry, man, 9, 8)
    put(dry, (")))(()))",), 21, 24)  # skin between the whites of his eyes and the scarf
    put(dry, SCARF, 19, 25)
    put(dry, BEANIE, 17, 5)
    rect(dry, 9, 33, 46, 1, "w")
    put(dry, ICE, 41, 21)
    put(dry, PAT, 30, 27)
    # nobody has plugged it in for a while
    for x, y in ((9, 34), (8, 34), (7, 35), (7, 36), (8, 37), (8, 38), (7, 39)):
        dot(dry, x, y, "k")
    # it is melting while he sells it
    for x, y, tall in ((45, 31, 6 + beat), (50, 31, 3 + beat)):
        rect(dry, x, y, 1, tall, "z")
        dot(dry, x, y + tall, "c")
    water = shore(hull)
    out = afloat(dry, murk(water), water, beat, 3)
    put(out, PLUG, 0, 37 + (1 - beat))
    return out


PAPER = (
    "kkkkkkkkkkk.",
    "kwwwwwkwwCk.",
    "kwssssssswk.",
    "kwwwwwwwwCk.",
    "kwsssssswCk.",
    "kwwwwwwwwCk.",
    "kwssssssCCk.",
    "kwwwwwwwCsk.",
    "kwsssswCkkk.",
    "kwwwwwCksk..",
    "kwwwwCCkk...",
    ".kkkkkkk....",
)
PAPER_LIFTED = (
    "kwwwwwCkkkk.",
    "kwsswCkCsk..",
    "kwwwwCkkk...",
    "kwwwCCk.....",
    ".kkkkk......",
)


def _board(image, x, top, foot, wide, ramp):
    """One plank of the deck, running away from us: lit on its left, a grain line, its sawn end in shade."""
    rect(image, x - 1, top - 1, wide + 2, foot - top + 3, "p")
    rect(image, x, top, wide, foot - top + 1, ramp[1])
    rect(image, x, top, 1, foot - top + 1, ramp[0])
    rect(image, x + wide - 1, top, 1, foot - top + 1, ramp[2])
    rect(image, x, foot - 1, wide, 2, ramp[2])
    for y in range(top + 2, foot - 2):
        if (y + x) % 5 < 3:
            dot(image, x + 2 + (x + (y + x) // 5 * 3) % (wide - 4), y, ramp[2])


def balsa_nota(beat):
    """An empty raft, planks on one truck's tube, with a note nailed to its post."""
    dry, hull = cell(), cell()
    tube(hull, 32, 34, 24.2, 9, (15, 3.6, 1.4))
    over(dry, hull)
    outline(dry, "k")
    for x, top, foot, wide, ramp in ((14, 24, 37, 8, "Tt6"), (23, 22, 38, 8, "Csa"), (32, 23, 37, 8, "XN9"),
                                     (41, 21, 38, 8, "tBb")):
        _board(dry, x, top, foot, wide, ramp)
    for y in (25, 34):
        rect(dry, 11, y - 1, 42, 4, "p")
        rect(dry, 12, y, 40, 1, "t")
        rect(dry, 12, y + 1, 40, 1, "B")
        for x in (17, 35):
            rect(dry, x, y - 1, 1, 4, "4")
            rect(dry, x + 2, y - 1, 1, 4, "T")
    rect(dry, 45, 3, 5, 28, "p")
    rect(dry, 46, 4, 1, 26, "t")
    rect(dry, 47, 4, 1, 26, "B")
    rect(dry, 48, 4, 1, 26, "b")
    put(dry, PAPER, 41, 6)
    if beat:
        put(dry, PAPER_LIFTED, 41, 13)
    # its edge against the sea is black, as every boat's
    for y in range(TALL):
        for x in range(WIDE):
            if key_at(dry, x, y) == "p" and "." in (key_at(dry, x + 1, y), key_at(dry, x - 1, y), key_at(dry, x, y - 1),
                                                    key_at(dry, x, y + 1)):
                dot(dry, x, y, "k")
    water = shore(hull)
    return afloat(dry, murk(water), water, beat, 3)


PEOPLE = {"corcho": corcho, "paquete": paquete, "camara": camara, "inspector": inspector, "manati": manati,
          "nadadora": nadadora, "nadador": nadador, "hielo": hielo, "balsa_nota": balsa_nota,
          "camara_este": camara_este}
ROWS = tuple(PEOPLE)
SEEN = ROWS[:9]

# ---- where they stand on the screen, and the boards

# A neighbour's (32, LINE) from the raft's middle: west, and the same east. The raft's hull ends 42 px from that
# middle (raft_frames.tres, metadata/hull), so the widest of them still leaves the two tiles of water of the spec.
PLACE = (105, 2)
SCREEN = (320, 180)
# The free spot on the empty raft where the thing lies: the top left of its 16x16 icon in the cell.
THING = (19, 18)
THINGS = ("canned_food", "rope", "cloth", "plastic_jug")
# How long the rows of words of a board's bubble are, in px, as the game's font sets that opening line.
WORDS = {"inspector": (146, 117), "nadadora": (108, 114, 91), "manati": (133, 118)}
# The columns the riders' heads and hats are in, wherever on the deck they stand: the deck (Crossing.DECK_TILES) and
# half a body (InteractPrompt.BODY_HALF_WIDTH_PX) each side. A neighbour's bubble stays 2 px clear of them.
RIDERS = (SCREEN[0] - 39, SCREEN[0] + 39)


# What it must never be taken for, as the game draws it: a file of art/, and the cell of it (x, y, w, h).
NOT_A_MANATEE = (("creatures/reef_shark", (0, 0, 32, 28)), ("creatures/reef_shark", (0, 84, 32, 28)),
                 ("creatures/tiburon_toro", (0, 72, 40, 36)), ("creatures/tiburon_toro", (0, 108, 40, 36)),
                 ("sea/rock", (0, 0, 32, 28)), ("creatures/turtle", (64, 0, 32, 24)),
                 ("creatures/raya", (0, 0, 28, 26)))
# The column of each one's head; the manatee and the empty raft say nothing.
HEADS = {"corcho": 28, "paquete": 32, "camara": 27, "inspector": 28, "nadadora": 32, "nadador": 32, "hielo": 25}


def head_of(name):
    """What a neighbour's bubble hangs over: the column of the head, and the picture's highest row on frame 1."""
    picture = PEOPLE[name](0)
    return HEADS[name], min(y for y in range(TALL) for x in range(WIDE) if picture.alpha(x, y))


def bubble(screen, x, tip, words, clear=None):
    """An empty bubble of the game, its tail's last pixel on (x, tip): grey rules stand for the words. Its plate is
    centred over the tail, or moved aside, off the columns `clear`, with the tail left where it was."""
    label = max(words) + 5
    wide, high = label + 6, 10 * len(words) + 3
    left, top = x - (label + 1) // 2 - 3, tip - 3 - high + 1
    if clear and left < clear[1] and left + wide > clear[0]:
        left = clear[0] - 2 - wide if x < clear[0] else clear[1] + 2
    rect(screen, left + 1, top, wide - 2, high, "1")
    rect(screen, left, top + 1, wide, high - 2, "1")
    rect(screen, left + 1, top + 1, wide - 2, high - 2, "n")
    for i, length in enumerate(words):
        rect(screen, left + (wide - length) // 2, top + 5 + i * 10, length, 3, "s")
    for row in range(3):
        half = 2 - row
        rect(screen, x - half - 1, top + high - 1 + row, half * 2 + 3, 1, "1")
        rect(screen, x - half, top + high - 1 + row, half * 2 + 1, 1, "n")
    dot(screen, x, top + high + 2, "1")


def prompt(screen, x, top, words):
    """An empty prompt of the game: the hold's ring, the key and a grey rule for the words."""
    wide = words + 30
    left = x - wide // 2
    rect(screen, left, top, wide, 10, "n")
    ellipse(screen, left + 7.5, top + 5, 4, 4, "i")
    ellipse(screen, left + 7.5, top + 5, 2.4, 2.4, "n")
    rect(screen, left + 14, top + 1, 9, 8, "1")
    rect(screen, left + 27, top + 4, words, 3, "1")


def wake(screen, x, y, small=False):
    """The game's own wake (sea/wake_stern.png) behind what keeps up with the raft."""
    part = (8, 0, 16, 12) if small else (0, 0, 32, 24)
    vee = kit.cut(png.read_png(kit.ART / "sea" / "wake_stern.png"), *part)
    over(screen, vee, x - vee.width // 2, y)


def screens(capture):
    """Three whole screens on a picture of the game: the inspector on the west side, the swimmer on the east one,
    and the manatee going by."""
    sea = kit.ground("sea", 160, 16)
    # the capture's own prompt ("tie yourself down") goes; the raft's drums and the sea come back
    raft = kit.cut(png.read_png(kit.ART / "structures" / "raft.png"), 0, 0, 96, 60)
    shown = {name: capture.copy() for name in ("inspector", "nadadora", "manati")}
    for picture in shown.values():
        over(picture, kit.cut(sea, 0, 0, 136, 11), 241, 198)
        over(picture, kit.cut(raft, 0, 50, 96, 10), SCREEN[0] - 48, 198)
        wake(picture, SCREEN[0], 208)
    y = SCREEN[1] + PLACE[1] - LINE
    for name, x, answers in (("inspector", SCREEN[0] - PLACE[0], 1), ("nadadora", SCREEN[0] + PLACE[0], -1)):
        picture = shown[name]
        thing = PEOPLE[name](0)
        column, row = head_of(name)
        if answers < 0:
            wake(picture, x, y + LINE + 2, small=True)
            thing, column = mirrored(thing), WIDE - 1 - column
        over(picture, thing, x - MIDDLE, y)
        bubble(picture, x - MIDDLE + column, y + row - 2, WORDS[name], RIDERS)
        prompt(picture, 308, 198, 71)
    over(shown["manati"], manati(0), SCREEN[0] + 64 - MIDDLE, 164)
    bubble(shown["manati"], 308, 152, WORDS["manati"])
    return shown


def large_letters(capture):
    """The man with the 4 under the longest Spanish line of `lines.md` in large letters. The bubble and its words, the
    warning in the course's row and the prompt are the game's own: a copy of it with the numbers of the page."""
    picture = capture.copy()
    x, y = SCREEN[0] - PLACE[0], SCREEN[1] + PLACE[1] - LINE
    wake(picture, x, y + LINE + 2)
    return over(picture, camara(0), x - MIDDLE, y)


def board(names, per_row, hour="day", beat=0, who=True, times=5, paint=None):
    """Neighbours on the open sea, `per_row` to a row, with a person of the game first for size."""
    rows = []
    for at in range(0, len(names), per_row):
        left = 26 if who else 2
        row = kit.ground("sea", left + 66 * per_row, 52)
        if who:
            over(row, kit.pose(kit.person(hair="hair_1"), "down"), 0, 16)
        for i, name in enumerate(names[at:at + per_row]):
            over(row, paint(name) if paint else PEOPLE[name](beat), left + 66 * i, 2)
        rows.append(kit.at_hour(row, hour) if hour != "day" else row)
    return kit.scaled(kit.stacked(rows, 1), times)


def with_thing(item):
    raft = balsa_nota(0)
    return over(raft, png.read_png(kit.ART / "items" / f"{item}.png"), *THING)


def beside_the_rest(hour):
    """The manatee among the grey things of the game's sea."""
    row = kit.ground("sea", 64 + 40 * len(NOT_A_MANATEE), 52)
    over(row, manati(0), 0, 2)
    for i, (name, at) in enumerate(NOT_A_MANATEE):
        thing = kit.cut(png.read_png(kit.ART / f"{name}.png"), *at)
        over(row, thing, 64 + 40 * i + (40 - thing.width) // 2, 44 - thing.height)
    return kit.at_hour(row, hour) if hour != "day" else row


def boards(capture, large):
    kit.write(board(SEEN, 3), "vecinos_dia", kit.BOARDS)
    kit.write(board(SEEN, 3, "night"), "vecinos_noche", kit.BOARDS)
    kit.write(kit.stacked([board(SEEN, 9, hour, times=2) for hour in ("day", "dawn", "night", "fog")], 2),
              "vecinos_horas", kit.BOARDS)
    kit.write(kit.stacked([board(SEEN, 9, beat=beat, times=2) for beat in range(2)], 2), "vecinos_tiempos", kit.BOARDS)
    east = board(SEEN[:4] + ("nadadora", "hielo", "balsa_nota"), 7, times=3, who=False,
                 paint=lambda n: camara_este(0) if n == "camara" else mirrored(PEOPLE[n](0)))
    kit.write(east, "vecinos_este", kit.BOARDS)
    kit.write(board(THINGS, 4, paint=with_thing), "vecinos_nota", kit.BOARDS)
    kit.write(kit.scaled(kit.stacked([beside_the_rest(hour) for hour in ("day", "night")], 1), 4),
              "vecinos_manati", kit.BOARDS)
    for name, picture in screens(png.read_png(capture)).items():
        kit.write(kit.scaled(picture, 2), f"vecinos_pantalla_{name}", kit.BOARDS)
    kit.write(kit.scaled(large_letters(png.read_png(large)), 2), "vecinos_pantalla_letras", kit.BOARDS)


def sheet():
    out = canvas(WIDE * 2, TALL * len(ROWS))
    for row, name in enumerate(ROWS):
        for beat in range(2):
            over(out, PEOPLE[name](beat), WIDE * beat, TALL * row)
    return out


# What names the sheet in the game: a node of the crossing, as every sheet of sea/ is on one.
IN_THE_CROSSING = f"""; The neighbour's node, for game/scenes/crossing/crossing.tscn. The lines with a ; stay out.

; 1. After the last [ext_resource]:
[ext_resource type="Script" path="res://scenes/crossing/crossing_vecino_look.gd" id="39_vecino"]
[ext_resource type="Texture2D" path="res://assets/art/sea/vecinos.png" id="40_vecinos"]

; 2. After the last [node]:
[node name="Vecino" type="Sprite2D" parent="." groups=["art_view"]]
visible = false
z_index = -29
texture = ExtResource("40_vecinos")
centered = false
offset = Vector2({-MIDDLE}, {-LINE})
hframes = 2
vframes = {len(ROWS)}
script = ExtResource("39_vecino")
"""


def main():
    kit.write(sheet(), "vecinos")
    (kit.OUT / "data").mkdir(parents=True, exist_ok=True)
    (kit.OUT / "data" / "crossing_vecino.txt").write_text(IN_THE_CROSSING, encoding="utf-8", newline="\n")
    boards(kit.CAPTURES / "sea_crossing.png", kit.CAPTURES / "sea_large_letters.png")


if __name__ == "__main__":
    main()
