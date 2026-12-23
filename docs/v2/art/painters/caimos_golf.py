"""Paints the golf course you can land on (openspec/changes/donde-caimos, docs/v2/art/donde-caimos-golf.md)."""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
from paint import canvas, dot, ellipse, line, noise, outline, over, polygon, rect, stamp  # noqa: E402

# --- the cart, in two halves: the man (a host of the picture, in his own look) sits between them --------------

CART = (52, 48)
## The rows of its far half.
BACK = 30


def bag(im):
    """The clubs, standing in the well behind the seat."""
    for x, y, key in ((2, 7, "s"), (5, 4, "s"), (8, 7, "s")):
        line(im, x, y, 5, 16, key)
    stamp(im, ["wC", "wC", "Cs"], 1, 4)
    stamp(im, ["BB.", "3Bb"], 4, 2)
    stamp(im, ["wCs"], 7, 6)
    rect(im, 2, 14, 7, 20, "R")
    rect(im, 2, 14, 2, 20, "m")
    rect(im, 7, 14, 2, 20, "r")
    rect(im, 1, 13, 9, 3, "w")
    rect(im, 7, 13, 3, 3, "C")
    rect(im, 3, 23, 5, 8, "r")
    rect(im, 3, 23, 5, 1, "P")


def cart_back():
    """What is behind the man: the bag, the far posts, the back of the seat and the roof over him."""
    im = canvas(*CART)
    bag(im)
    # the far posts, one tone down, and between the front ones the windshield, its upper half folded away
    rect(im, 13, 5, 1, 22, "a")
    polygon(im, [(40, 15), (44, 15), (47, 25), (43, 25)], "z")
    line(im, 40, 5, 47, 25, "a")
    # the back of the seat
    rect(im, 9, 20, 4, 12, "4")
    rect(im, 9, 20, 1, 12, "W")
    rect(im, 12, 21, 1, 11, "5")
    # the roof
    rect(im, 5, 2, 39, 4, "w")
    rect(im, 7, 1, 35, 1, "w")
    rect(im, 5, 4, 39, 1, "C")
    rect(im, 6, 5, 37, 1, "s")
    rect(im, 40, 2, 4, 2, "C")
    # the front half hides what is lower: cut there, so this half's foot lies north of the man's
    rect(im, 0, BACK - 1, CART[0], CART[1] - BACK + 1, ".")
    return kit.cut(outline(im, "n"), 0, 0, CART[0], BACK)


def wheel(im, cx, cy):
    ellipse(im, cx, cy, 6, 6, "n")
    ellipse(im, cx, cy, 5, 5, "D")
    ellipse(im, cx - 0.5, cy - 0.5, 4, 4, "d")
    ellipse(im, cx, cy, 3, 3, "n")
    ellipse(im, cx, cy, 2.4, 2.4, "s")
    rect(im, round(cx) - 1, round(cy) - 1, 1, 1, "w")


def cart_front():
    """What is in front of him: the near side with its wheels, the steering wheel, his legs, and the arm he points
    with, which goes out in front of the front post, over the half of the windshield that is not folded away."""
    im = canvas(*CART)
    # the box under the seat and the tail
    polygon(im, [(1, 32), (4, 30), (24, 30), (24, 41), (3, 41), (1, 38)], "w")
    rect(im, 3, 37, 21, 4, "C")
    rect(im, 20, 32, 4, 9, "C")
    rect(im, 3, 34, 19, 1, "e")
    # the floor he puts his feet on
    rect(im, 22, 39, 14, 2, "s")
    rect(im, 22, 41, 14, 2, "d")
    # the nose, lit on top, in shade as it turns to the front
    polygon(im, [(34, 26), (37, 23), (41, 24), (46, 28), (50, 33), (50, 39), (47, 41), (34, 41)], "w")
    polygon(im, [(46, 28), (50, 33), (50, 39), (47, 41), (43, 41), (45, 34)], "C")
    line(im, 34, 27, 34, 40, "C")
    line(im, 37, 34, 49, 34, "e")
    rect(im, 47, 30, 2, 3, "y")
    rect(im, 49, 36, 2, 3, "s")
    # the cushion
    rect(im, 8, 28, 16, 3, "4")
    rect(im, 8, 28, 14, 1, "W")
    rect(im, 9, 31, 15, 1, "6")
    # the near posts
    rect(im, 8, 6, 2, 22, "s")
    rect(im, 8, 6, 1, 22, "C")
    outline(im, "n")
    for cx in (12, 41):
        wheel(im, cx, 41)
    # the steering wheel and its post
    for i in range(6):
        rect(im, 29 + i, 18 + i, 2, 1, "n")
    line(im, 33, 22, 36, 25, "n")
    line(im, 34, 22, 37, 25, "n")
    man = canvas(*CART)
    # his thighs along the seat, his shins down to the floor, a white shoe
    stamp(man, [
        "UUCCUUCCUUC.", "UUCCUUCCUUCC", "CCUUCCUUCCUU", ".iiiiiiiCCUU", "........UUCi", "........UUCi", "........CCUi",
        "........CCUi", "........UUCi", "........wwww..", "........wwwwww", "........CCCCCC"], 17, 27)
    outline(man, "k")
    over(im, man)
    over(im, pointing())
    return im


def pointing():
    """The arm he points with: the sleeve, low enough to leave his moustache in sight, the forearm, and in the glove
    his cap by the back of its band, so that its brim is the point of the arrow."""
    im = canvas(*CART)
    stamp(im, [
        ".............1TT",
        "............1TTT",
        "..........1TTT22",
        ".........1TTT2..",
        ".......1TTT2....",
        "......TTTT2.....",
        "..mmmmmTT2......",
        ".mmmmmmm2.......",
        ".mRRRR.........."], 16, 19)
    outline(im, "k")
    cap = canvas(18, 11)
    stamp(cap, [
        "....wwwmm.........",
        "..wwwwwCmmm.......",
        ".wwwwwwCmmmP......",
        ".wwwwwwCCmmP......",
        ".PPPPPPPPPPP......",
        ".Cwwwwwwwwwwwww...",
        ".sCCCCCCCwwwwwwwC.",
        ".........eeeeeee.."], 0, 1)
    over(im, outline(cap, "k"), 31, 11)
    stamp(im, [".kkk.", "kwwwk", "kwwCk", "kwCCk", ".kkk."], 29, 16)
    return im


# --- the course: laid flat over the sand, the lawn first; then how they came in ------------------------------

## 8 px wider than the picture on each side, so that its cut ends never show.
LAWN = (336, 147)
STRIPE = 40
TUFT = ("e.e...", ".e....", "......")


def lip(x):
    """The row where the grass ends over the beach: one clean sweep, cut with a machine."""
    return 143 + round(3 * math.sin((x + 40) / 74.0) - 2 * math.sin((x - 10) / 31.0) * 0.6)


def lawn():
    """One green in slanted bands as wide as the mower, plain and tufted by turns: the tufts, all alike and in rows,
    make the second shade and leave the ground quiet. At the end, the turf's cut face over the sand."""
    im = canvas(*LAWN)
    for x in range(LAWN[0]):
        low = lip(x)
        for y in range(low):
            across = x + y * 0.42
            tuft = TUFT[y % 3][(x + y // 3 % 2 * 3) % 6]
            dot(im, x, y, "e" if int(across // STRIPE) % 2 and tuft == "e" else "G")
        for y, key in enumerate(("g" if noise(x // 3, 13) < 0.55 else "G") + "vVp"):
            dot(im, x, low + y, key)
    return im


def blob(cx, cy, rx, ry, salt, wave=0.10):
    """A smooth closed shape as a test of (x, y): below 1 is inside."""
    def at(x, y):
        dx, dy = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
        angle = math.atan2(dy, dx)
        round_by = 1 + wave * math.sin(2 * angle + salt) + wave * 0.6 * math.sin(3 * angle + salt * 1.7)
        return math.hypot(dx, dy) / round_by
    return at


GREEN = (124, 56)
## The cup, in the green's own cell.
HOLE = (62, 31)


def green():
    """The green: the shortest grass of all, one flat light tone in a plain dark ring, with its cup, the pin's shadow
    and a ball that stopped a hand short."""
    im = canvas(*GREEN)
    ring, body = blob(60, 28, 58, 25, 0.6, 0.05), blob(60, 27.5, 54, 22.5, 0.6, 0.05)
    for y in range(GREEN[1]):
        for x in range(GREEN[0]):
            if body(x, y) <= 1:
                dot(im, x, y, "g")
            elif ring(x, y) <= 1:
                dot(im, x, y, "v" if ring(x, y + 2) > 1 else "e")
    for i in range(22):
        dot(im, HOLE[0] + 1 + i, HOLE[1] + 1 + i // 4, "G")
    stamp(im, [".nn.", "nkkn", ".nn."], HOLE[0] - 2, HOLE[1] - 1)
    stamp(im, ["ww.", "wCe", ".ee"], HOLE[0] - 13, HOLE[1])
    return im


BUNKER = (100, 46)


def bunker():
    """A hollow of the beach's own sand: the far lip hangs over it in shade, the near one catches the light, and the
    rake has gone along it in lines that follow the near lip. The rake is where it should be."""
    im = canvas(*BUNKER)
    cx, cy = 48, 18
    shape = blob(cx, cy, 38, 13, 2.3, 0.2)
    for y in range(BUNKER[1]):
        for x in range(BUNKER[0]):
            v = shape(x, y)
            if v > 1:
                if shape(x, y - 1) <= 1 or shape(x - 1, y) <= 1:
                    dot(im, x, y, "g")
                continue
            key = "S" if v > 0.5 else "4"
            comb = y - (cy - 9) - 5 * (1 - ((x - cx) / 40.0) ** 2)
            if round(comb) % 4 == 0 and v < 0.86:
                key = "Z"
            if shape(x, y - 1) > 1 or shape(x, y - 2) > 1:
                key = "v"
            elif shape(x, y - 3) > 1 or shape(x, y - 4) > 1:
                key = "t"
            elif shape(x, y + 1) > 1 or shape(x + 1, y + 1) > 1:
                key = "W"
            dot(im, x, y, key)
    # the rake, laid down straight beside it, its teeth in the grass
    rect(im, cx - 14, cy + 17, 25, 1, "T")
    rect(im, cx - 14, cy + 18, 25, 1, "v")
    rect(im, cx + 11, cy + 13, 2, 10, "a")
    rect(im, cx + 11, cy + 13, 1, 10, "C")
    for y in range(5):
        rect(im, cx + 13, cy + 13 + y * 2, 2, 1, "s")
    return im


## The way they came in: up the beach, where the game's own footprints mark it (`trail`), then a stride over the
## turf's cut face and on over the grass and the green, the one thing here out of line, to whoever stands there.
BEACH_WALK = [(300, 169), (299, 148)]
LAWN_WALK = [(300, 137), (301, 130), (302, 108), (299, 88), (290, 72), (276, 61), (258, 55), (240, 54), (222, 58),
             (206, 66), (192, 72), (176, 74), (158, 73)]
## A bare left foot in the sand it carries, going north and going north-east; the right one is its mirror.
FOOT = (["WW", "WW", "W.", "S."], ["..WW", ".WWW", ".W..", "S..."])
## The same once most of the sand has stayed on the green: the ball and the heel.
WORN = (["WW", "S.", "..", "S."], ["..WS", "..WW", "....", "S..."])
STRIDE = 7
## Where the prints lie in the picture: left, top, width, height.
PRINTS = (161, 51, 144, 88)


def turned(rows):
    """Rows of keys a quarter turn to the right."""
    return ["".join(column) for column in zip(*rows[::-1])]


def prints():
    """Bare feet that come off a beach leave sand: light marks, one a stride, the feet in turn. The beach's own dark
    ones would be a red line of drops on so much green."""
    im = canvas(*PRINTS[2:])
    carried, side = 0.0, -1
    for (x0, y0), (x1, y1) in zip(LAWN_WALK, LAWN_WALK[1:]):
        length = math.hypot(x1 - x0, y1 - y0)
        dx, dy = (x1 - x0) / length, (y1 - y0) / length
        eighth = round(math.atan2(dx, -dy) / (math.pi / 4)) % 8
        while carried <= length:
            x, y = x0 + dx * carried, y0 + dy * carried
            rows = (FOOT if x > GREEN_AT[0] - GREEN[0] // 2 else WORN)[eighth % 2]
            if side > 0 and eighth % 2:
                rows = ["".join(row[::-1]) for row in zip(*rows)][::-1]
            elif side > 0:
                rows = [row[::-1] for row in rows]
            for _ in range(eighth // 2):
                rows = turned(rows)
            left = math.floor(x - dy * 2 * side - len(rows[0]) / 2 + 0.5) - PRINTS[0]
            top = math.floor(y + dx * 2 * side - len(rows) / 2 + 0.5) - PRINTS[1]
            stamp(im, rows, left, top)
            carried, side = carried + STRIDE, -side
        carried -= length
    return im


# --- what stands on it ---------------------------------------------------------------------------------------

def flag():
    """The pin: a white pole with a red triangle, the pole on the picture's middle column."""
    im = canvas(28, 42)
    rect(im, 14, 2, 1, 39, "w")
    rect(im, 14, 28, 1, 13, "C")
    rect(im, 14, 1, 1, 1, "y")
    stamp(im, ["RR..........", "RRRRR.......", "RRRRRRRR....", "RRRRRRRRRRR.", "RRRRRRRRRrrr", "RRRRRRrrrr..",
               "RRRrrrr.....", "Rrrr........", "r..........."], 15, 2)
    return outline(im, "n")


def sprinkler():
    """One small head and all the water it throws, both ways: whole near the head, drops where it falls."""
    im = canvas(76, 34)
    cx, foot = 38, 31
    for side in (-1, 1):
        for reach, high in ((35, 23), (27, 20), (18, 16), (9, 11)):
            last = None
            for i in range(reach * 4 + 1):
                t = i / (reach * 4)
                x, y = round(cx + side * (1 + t * (reach - 1))), round(foot - 5 - high * 4 * t * (1 - t) + 5 * t * t)
                if (x, y) == last:
                    continue
                last = (x, y)
                if t > 0.55 and (x * 2 + y) % 5 in (0, 1):
                    continue
                dot(im, x, y, "w" if t < 0.45 else ("C" if t < 0.8 else "z"))
            stamp(im, ["z.z", ".C."], round(cx + side * reach) - 1, foot)
    body = canvas(7, 7)
    stamp(body, ["..s..", ".sad.", ".sad.", "sadDD"], 1, 2)
    outline(body, "n")
    over(im, body, cx - 3, foot - 4)
    return im


# --- the sheet, the picture's data and the boards ------------------------------------------------------------

def built():
    """The finished sheet, and where each piece lies on it."""
    low = LAWN[1]
    return stage.sheet_of({
        "lawn": (lawn(), 0, 0), "green": (green(), 0, low), "bunker": (bunker(), 124, low),
        "cart_back": (cart_back(), 224, low), "cart_front": (cart_front(), 276, low),
        "sprinkler": (sprinkler(), 0, low + 56), "flag": (flag(), 76, low + 56),
        "prints": (prints(), 104, low + 56)}, LAWN[0])


## What has no dark line round it on purpose: the course is ground, and water never has one.
OPEN = {"lawn": "GegvV", "green": "ev", "bunker": "gvWTCsa", "sprinkler": "wCz", "prints": "WS"}
SHEET = "endings/landfall_golf.png"
CART_AT, GREEN_AT = (54, 90), (260, 70)
SPRINKLERS = ((22, 42), (238, 112))
## The pin stands in its cup.
FLAG_AT = (GREEN_AT[0] - GREEN[0] // 2 + HOLE[0], GREEN_AT[1] - GREEN[1] + HOLE[1] + 2)


def props():
    """(node, texture, region, at, flat, flip), in the order the flat ones are laid. The man sits between the two
    halves of his cart, so their feet and his go back, man, front."""
    laid = [("lawn", SHEET, "lawn", (160, LAWN[1])), ("bunker", SHEET, "bunker", (103, 48)),
            ("green", SHEET, "green", GREEN_AT),
            ("prints", SHEET, "prints", (PRINTS[0] + PRINTS[2] // 2, PRINTS[1] + PRINTS[3]))]
    laid += [("shadow_cart", "shadows/shadow_64x12.png", None, (CART_AT[0] + 4, CART_AT[1] + 2))]
    laid += [(f"shadow_{i}", "shadows/shadow_8x4.png", None, (x + 1, y + 1)) for i, (x, y) in enumerate(SPRINKLERS)]
    stands = [("sprinkler_0", SHEET, "sprinkler", SPRINKLERS[0]), ("flag", SHEET, "flag", FLAG_AT),
              ("cart_back", SHEET, "cart_back", (CART_AT[0], CART_AT[1] - CART[1] + BACK)),
              ("cart_front", SHEET, "cart_front", CART_AT), ("sprinkler_1", SHEET, "sprinkler", SPRINKLERS[1])]
    return [prop + (True, False) for prop in laid] + [prop + (False, False) for prop in stands]


PLACE = caimos_a.Place(
    "golf", ["...................."] * 10 + ["-----........-......", "--------------------"], props(),
    {"at": (152, 70), "step": (20, 0), "per_row": 5, "row_step": (0, 16), "pose": "idle_down"},
    trail=BEACH_WALK,
    # the headlamp, and the hole's own: the two lamps seen from the sea (luces.py)
    lights=[(CART_AT[0] + 22, CART_AT[1] - 17), (FLAG_AT[0], FLAG_AT[1] - 2)],
    npc="el_del_carrito", host_at=(CART_AT[0] - 8, 73), host_pose="idle_side")
## Its first two pages (lines.md).
SAID = (
    "Todos.",
    "Detrás de la arena, hierba cortá parejita hasta donde da la vista. Y ni una vaca. Qué desperdicio.",
    "Un hombre llega en un carrito, sin apuro, y señala con la gorra: «Por ahí no, por favor, que ese es el green».")


def board_of_pieces(made):
    """Each thing beside a person on the lawn it stands on, the man of the cart in it and out of it."""
    sheet, regions = made
    part = {name: kit.cut(sheet, *where) for name, where in regions.items()}
    me, him = kit.person(hair="hair_1"), caimos_a.host(PLACE.npc)
    ground = kit.cut(part["lawn"], 0, 20, 300, 62)
    over(ground, kit.pose(me), 0, 26)
    for index, view in enumerate(("down", "side", "up")):
        over(ground, kit.pose(him, view), 24 + index * 24, 26)
    # the cart in its three layers, as the picture sorts them
    over(ground, part["cart_back"], 98, 8)
    over(ground, kit.pose(him, "side"), 98 + 18 - 16, 8 + 31 - 27)
    over(ground, part["cart_front"], 98, 8)
    over(ground, part["flag"], 156, 14)
    over(ground, part["sprinkler"], 196, 22)
    kit.write(kit.scaled(kit.stacked([ground, stage.tinted(ground, stage.TINT)], 2), 5), "caimos_golf_piezas",
              kit.BOARDS)


def main():
    caimos_a.write_people(("hair_golfista", "outfit_polo"), PLACE.npc)
    made = built()
    caimos_a.check(made, OPEN)
    kit.write(made[0], PLACE.name)
    caimos_a.write_data(PLACE, made[1])
    if (stage.DATA / f"{PLACE.name}_ground.png").is_file():
        caimos_a.boards(PLACE, made, SAID[0], SAID[1:])
        board_of_pieces(made)
    return 0


if __name__ == "__main__":
    sys.exit(main())
