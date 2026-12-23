"""Paints the animals of v2's second half: the pig who emigrates every December, and the booby with her egg and nest.

`hay-puesto` (docs/v2/art/hay-puesto-puerco.md) and `y-la-balsa-otra-vez` (docs/v2/art/boba.md) say what each picture
is for and where it stands. Run as `python3 -I docs/v2/art/painters/animales.py`.

Letters are paint.KEYS. An animal has one black line round it (docs/ART_RULES.md) and faces right, as every animal of
tools/art/beasts.py does; the game mirrors it.
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import beasts  # noqa: E402
import felo  # noqa: E402
import gestures  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, over, stamp  # noqa: E402

# ---- the pig -----------------------------------------------------------------------------------------

## His cell. The black line under his trotters closes on row FOOT; swimming, WATER is the last row that is dry.
PIG = (32, 24)
FOOT = 22
WATER = 16
LEFT = 3

# White, with a black rump, a black ear that falls over his cheek and a white one behind it: rump and head are told
# apart on planks, on sand and in the dark. The curl of his tail is a ring with a dark middle; his mouth goes up at the
# corner, except when he is nervous.
LIES = (
    "................nn..ww.....",
    "...............nnnnwwww....",
    "..............nnDnnwww11...",
    "......nnnwwwwwnnnnn1111.22.",
    ".22.nnnDDnwwwwnnnn1k1111322",
    "2..nnnDnnnn111nnn11k11113b2",
    "2..nnnnnnnn1111n111111b132b",
    ".221nnnnnn11111111111bb322.",
    "..11nnnn1222111111111112...",
    "..2111112111221111122222...",
    "...222nn2222222222111nn11nn",
)
# He breathes in: the back is a pixel higher and the tail has moved.
LIES_2 = (
    "................nn..ww.....",
    "...............nnnnwwww....",
    "......nnnwwwwwnnDnnwww11...",
    ".....nnDDnwwwwnnnnn1111.22.",
    "222nnnDnnnn111nnnn1k1111322",
    "2..nnnnnnnn111nnn11k11113b2",
    ".2.nnnnnnnn1111n111111b132b",
    "...1nnnnnn11111111111bb322.",
    "..11nnnn1222111111111112...",
    "..2111112111221111122222...",
    "...222nn2222222222111nn11nn",
)
STANDS = (
    "..............nn..ww.....",
    ".............nnnnwwww....",
    ".....nnnnwwwnnDnnwww11...",
    "22..nnDDnnwwnnnnn1111.22.",
    "2.2nnnDnnnn1nnnn1k1111322",
    ".2.nnnnnnn111nnn1k11113b2",
    "..2nnnnnn1111nn11111b132b",
    "...nnnnn111111111111bb322",
    "...1nnn1111111111111122..",
    "...21111111111111111122..",
    "....221111111111111122...",
    ".....2222222222222222....",
    ".....11222...112.22......",
    ".....112.22..112.22......",
    ".....nnn.nn..nnn.nn......",
)
STANDS_2 = (
    "..............nn..ww.....",
    ".............nnnnwwww....",
    ".....nnnnwwwnnDnnwww11...",
    "....nnDDnnwwnnnnn1111.22.",
    "22.nnnDnnnn1nnnn1k1111322",
    "2.2nnnnnnn111nnn1k11113b2",
    "..2nnnnnn1111nn11111b132b",
    "...nnnnn111111111111bb322",
    "...1nnn1111111111111122..",
    "...21111111111111111122..",
    "....22111111111111112....",
    ".....2222222222222222....",
    ".....11222...112.22......",
    ".....112.22..112.22......",
    ".....nnn.nn..nnn.nn......",
)
# Trotters together, the tail straight up with no curl, the ear laid back, the eye wide and the mouth open.
NERVOUS = (
    "2......................",
    "2.....n................",
    "22....nnnn.....ww......",
    ".2.....nnDnn..wwww.....",
    ".2......nnnnnwwwww1..22",
    ".2...wwwwnnnwwwkk111322",
    ".2.nnnnwwwnn1wkwwk113b2",
    ".2nnDDnnnn111wkwkk1132b",
    ".nnnDnnnnnn1111kk111322",
    ".nnnnnnnnn11111111111..",
    ".nnnnnnnn11111111bbb...",
    ".1nnnnn1111111111bRb...",
    ".21111111111111111b2...",
    "..211111111111111222...",
    "...2222222222222222....",
    "......21122112.........",
    "......2112.112.........",
    "......2112.112.........",
    "......2nnn.nnn.........",
)
# In the air: he runs and gets nowhere.
NERVOUS_2 = (
    "2....nn................",
    "2.....nnnn.............",
    "22....nnnDnn...ww......",
    ".2......nnnnn.wwww.....",
    ".2.........nnwwwww1..22",
    ".2...wwwwwwwwwwkk111322",
    ".2.nnnnwwwww1wkwwk113b2",
    ".2nnDDnnnn111wkwkk1132b",
    ".nnnDnnnnnn1111kk111322",
    ".nnnnnnnnn11111111111..",
    ".nnnnnnnn11111111bbb...",
    ".1nnnnn1111111111bRb...",
    ".21111111111111111b2...",
    ".221111111111111122211.",
    "2112222222222222222.112",
    ".112.22.......22.2..nnn",
    ".nnn..22......22.......",
    "......nnn....nnn.......",
)
# His head to us, one eye shut, the tip of his tongue out, and the back leg going like a dog's: up, and down.
SCRATCHED = (
    "...............nn...ww....",
    "..............nnnnwwwwww..",
    ".............nnnnwwwwwwww.",
    ".........nnwwnDnn1111111w.",
    ".......nnnnnwnn11kk11kk11.",
    "nn....nnDDnnnnn1k11k1kk11.",
    "nnn...nDnnnnnn111111111111",
    ".11..nnnnnnnn1111122222111",
    ".112.nnnnnnn1111122b2b2211",
    ".111.nnnnnn11111122b2b2211",
    ".1111111112111111122222211",
    "..211111111211111bbbbb1...",
    "....2221111211111111RR1...",
    "......11111211122222222...",
    "......211112222.2112.22...",
    ".......22222222.112.112...",
    "................nnn.nnn...",
)
SCRATCHED_2 = (
    "...............nn...ww....",
    "..............nnnnwwwwww..",
    ".............nnnnwwwwwwww.",
    ".........nnwwnDnn1111111w.",
    ".......nnnnnwnn11kk11kk11.",
    "......nnDDnnnnn1k11k1kk11.",
    "......nDnnnnnn111111111111",
    ".....nnnnnnnn1111122222111",
    ".....nnnnnnn1111122b2b2211",
    "...11nnnnnn11111122b2b2211",
    "..111111112111111122222221",
    ".11111111112111111bbbbb1..",
    ".112.2211112111111111RR1..",
    ".11...11111211122222222...",
    ".nn...211112222.2112.22...",
    ".nnn...22222222.112.112...",
    "................nnn.nnn...",
)
# In the sea: his snout well out of it, and the line of his back.
SWIMS = (
    ".....................22..",
    "............nn..ww..1322.",
    "...........nnnnwwww113b22",
    "..........nnDnnwww1111322",
    "..........nnnnn1k111b32b2",
    "..........nnnnn1k11b1322.",
    ".2.........nnn11111b12...",
    "2...nnnwwwwwn111111112...",
    "2.nnDDnnwwww1111111112...",
    ".2nnDnnnnn11111111112....",
    "..nnnnnnn11111111112.....",
)
# Two beats of foam along the water line, from his tail to his chest.
FOAM = (".CwwC.xwwCx.CwwwC.xCwwwwwC", "xCw.CwwwC.xCwwCx.CwwCwwwCx")
## What of him shows under the line, in the sea's own dark: his belly, and his trotters going.
BELLY = ("....JJJJJJJJJJJJJJJJ....", ".....JJJJJJJJJJJJJJ.....")
UNDER = (BELLY + ("......JJ......JJ........", ".......JJ......JJ......."),
         BELLY + (".......JJ.....JJ........", "......JJ.....JJ........."))


def pig(rows, up=0, left=LEFT):
    """One dry pose: its last row stands on the row over FOOT, or `up` px higher."""
    image = canvas(*PIG)
    stamp(image, rows, left, FOOT - len(rows) - up)
    return paint.outline(image, "k")


def swimming(beat):
    """Swimming: on the second beat he is a pixel lower and the water is not, and his trotters have changed."""
    dry = canvas(*PIG)
    stamp(dry, SWIMS, LEFT, WATER + 2 - len(SWIMS) + beat)
    paint.outline(dry, "k")
    image = canvas(*PIG)
    stamp(image, UNDER[beat], LEFT, WATER + 2)
    for y in range(WATER + 1):
        for x in range(PIG[0]):
            if dry.alpha(x, y):
                image.set(x, y, dry.get(x, y))
    stamp(image, (FOAM[beat].replace(".", "M"),), LEFT - 1, WATER + 1)
    return image


def pigs():
    """The sheet's cells, in order."""
    return [pig(LIES, left=2), pig(LIES_2, left=2), pig(STANDS), pig(STANDS_2),
            pig(NERVOUS, left=1), pig(NERVOUS_2, 3, 1),
            pig(SCRATCHED), pig(SCRATCHED_2), swimming(0), swimming(1)]


# ---- the booby ---------------------------------------------------------------------------------------

## Her cell is the game's own (pajaro_bobo, 38x28), and the body on the wing is beasts.py's, drawn by it.
BOBA = (38, 28)
WING = beasts.SEABIRDS["pajaro_bobo"]["wing"]
## The egg: taller than it is wide and pointed at the top, a pale cold white. It stands before her breast, past her
## outline, and nothing else of her under the bill is pale, or it is taken for her belly.
EGG = ("...ww...", "..wwCC..", ".wwwCCC.", ".wwwCCCs", "wwwCCCCs", "wwCCCCCs", "wCCCCCss", ".CCCCss.", "..Csss..")
# Her head and neck, awake: the game's own booby has the same long pale bill.
AWAKE = (
    "...BBp.........",
    "..BBBBpCC......",
    ".BBwkBpCCCCC...",
    ".BBBBbpssCCCCC.",
    ".BBBbbp..sssss.",
    ".BBBbp.........",
    "..BBbp.........",
    "..BBbp.........",
    "..BBbbp........",
    ".BBBbbp........",
    ".BBbbbpp.......",
    "BBBbbbbp.......",
)
# She tells somebody off.
HONKS = (
    "...BBp......CC.",
    "..BBBBp..CCCCC.",
    ".BBwkBpCCCCss..",
    ".BBBBbpCrr.....",
    ".BBBbbpsRRr....",
    ".BBBbp..sssss..",
    "..BBbp....sss..",
    "..BBbp.........",
    "..BBbbp........",
    ".BBBbbp........",
    ".BBbbbpp.......",
    "BBBbbbbp.......",
)
# Asleep: the neck laid over her back, the eye shut, the end of the bill in her feathers.
ASLEEP = (
    "....BBBBBp......",
    "..BBBBBBBBBp....",
    ".BBBBBBBBBBBp...",
    ".BkkBBbbpBBBbp..",
    "CBBBBbbp.pBBbbp.",
    "CCBBbbp..pBBbbp.",
    "sCCppp...pBbbbp.",
    ".sCCp....pBbbbp.",
    "..ss....pBbbbbp.",
)
# The egg on the wing: one yellow foot at each side of it, as somebody carries a pot.
CARRIED = (
    "y.......y",
    "y..CCC..y",
    "yyCwwCCyy",
    "yywwwCCyy",
    ".CwwCCCs.",
    ".CwCCCCs.",
    ".CCCCCss.",
    "..sCCss..",
)


def egg(cell, x, y):
    """The egg, with the black line of a thing of its own where it lies on her too."""
    part = cell.part()
    stamp(part, EGG, x, y)
    around = paint.outline(part.copy(), "k")
    for yy in range(cell.height):
        for xx in range(cell.width):
            if around.alpha(xx, yy) and not part.alpha(xx, yy) and cell.image.alpha(xx, yy):
                cell.dot(xx, yy, "k")
    cell.lay(part)


## What the egg throws back of the sun on the front of her breast, so that the black line between the two is seen: down
## columns 22 and 23 of the cell from row 18.
GLOW = ("bb", "bB", "bB", "bB", "bb", "bb")


def sitting(kind):
    """On her egg: "awake", "asleep" or "honk". Only the neck and the head change."""
    cell = beasts.Cell(*BOBA)
    x, y = 15, 20
    cell.poly([(x - 6, y - 1), (x - 14, y + 1.6), (x - 13, y + 3.6), (x - 4, y + 3)], WING[2])
    body = [(x - 7, y + 1.8, 2.6), (x - 1, y + 0.8, 4.8), (x + 4.8, y + 0.4, 5.0)]
    cell.lay(beasts.tube(cell.part(), beasts.smooth(body), "Bbp"), "p")
    paint.line(cell.image, x - 4, y + 5, x + 4, y + 5, "p")
    part = cell.part()
    paint.polygon(part, [(x + 4, y - 3), (x + 4, y + 2), (x - 3, y + 4), (x - 13, y + 3), (x - 6, y - 2.4)], WING[1])
    paint.polygon(part, [(x + 4, y - 3), (x - 6, y - 2.4), (x - 9, y + 0.4), (x + 1, y - 0.4)], WING[0])
    for i in range(3):
        paint.line(part, x - 9 + i * 4, y + 1, x - 7 + i * 4, y + 3, WING[2])
    cell.lay(part, WING[2])
    part = cell.part()
    if kind == "asleep":
        stamp(part, ASLEEP, x - 5, y - 10)
    else:
        stamp(part, HONKS if kind == "honk" else AWAKE, x + 3, y - 13)
    cell.lay(part, WING[2])
    stamp(cell.image, GLOW, 22, 18)
    egg(cell, 25, 17)
    return cell.done()


def carrying(wing, tilt=0):
    """On the wing, as beasts.seabird_fly draws her but 2 px higher in the cell, which leaves room for the egg."""
    cell = beasts.Cell(*BOBA)
    cell.rows(14, round(17 * 38 / 44 + tilt) + 2, *CARRIED)
    return over(cell.done(), beasts.seabird_fly("pajaro_bobo", wing, tilt), 0, -2)


def bobas():
    """The sheet's cells: awake, asleep, honking, and the four of her flight."""
    return [sitting("awake"), sitting("asleep"), sitting("honk"),
            carrying(0, 1), carrying(1), carrying(2, -1), carrying(3)]


# ---- her nest ----------------------------------------------------------------------------------------

## The nest's cell. The middle of the ring is NEST_AT, and OVAL how far it reaches from there.
NEST = (36, 24)
NEST_AT = (17.5, 13.5)
OVAL = (13.0, 5.6)
## Sticks: light, own colour, underside. In the sun, neither, in the shade; one in eight is old and grey.
LIT, OWN, DIM, OLD = ("t", "6", "B"), ("6", "B", "b"), ("B", "b", "p"), ("E", "F", "D")
## What an islander adds and no bird would: a white feather standing in it, and a corner of newspaper.
FEATHER = (".w....", "wsC...", "wwsC..", ".wsC..", ".wwsC.", "..wsC.", "....s.", ".....s")
PAPER = ("wwwwww.", "wssswwE", "wwwwwsw", "wsssswE", ".wwwwE.")
# Tufts of dry grass on the third step, each with its corner of the ring.
TUFTS = ((1, 9, ("t.....", "OO.t..", ".OtO..", "..OtOO", "...hOt", "....h.")),
         (22, 4, ("....t.", ".t.OO.", "OOtOht", ".hOOt.", "...h..")),
         (20, 17, (".O.....", "t.OtO..", ".OOtOOt", "..h.O..")))
# And blades laid inside it: from, to (turns of the ring), how far in, colour.
STRAWS = ((.52, .36, -3, "t"), (.55, .34, -4.6, "O"), (.48, .33, -1.6, "h"), (.60, .40, -6, "t"), (.57, .45, -2.4, "O"),
          (.93, .80, -2.4, "t"), (.97, .84, -3.6, "O"), (.90, .78, -1.2, "h"))


def on_oval(turn, out=0.0, lift=0):
    """A place on the ring; `turn` goes from 0 at the right, by the front, round to 1; `out` px outwards."""
    angle = turn * 2 * math.pi
    return (NEST_AT[0] + (OVAL[0] + out) * math.cos(angle),
            NEST_AT[1] - lift + (OVAL[1] + out * 0.7) * math.sin(angle))


def stick(image, start, end, wood, thick=True):
    """A stick, lit at its left end, dark below."""
    light, own, under = wood
    (x0, y0), (x1, y1) = sorted(((round(start[0]), round(start[1])), (round(end[0]), round(end[1]))))
    if thick:
        flat = abs(x1 - x0) >= abs(y1 - y0)
        paint.line(image, x0 + (not flat), y0 + flat, x1 + (not flat), y1 + flat, under)
    paint.line(image, x0, y0, x1, y1, own)
    dot(image, x0, y0, light)
    if x1 - x0 > 4:
        dot(image, x0 + 1, y0 + round((y1 - y0) / (x1 - x0)), light)


def ring(image, turns, salt, lift=0, out=0.0, wild=3.2):
    """Sticks laid along the ring, the far ones first, none of them quite straight; `wild` is how badly."""
    for i, turn in enumerate(sorted(turns, key=lambda t: math.sin(t * 2 * math.pi))):
        angle = turn * 2 * math.pi
        light = -0.5 * math.sin(angle) - 0.6 * math.cos(angle) + paint.noise(i, salt, 5) - 0.5
        wood = OLD if paint.noise(i, salt, 9) < 0.12 else LIT if light > 0.45 else OWN if light > -0.35 else DIM
        a, b = (on_oval(turn + 0.05 * way, out + wild * (paint.noise(i, salt, k) - 0.5), lift)
                for k, way in ((1, -1), (2, 1)))
        stick(image, a, b, wood)


def nest(step):
    """1: three twigs. 2: half a ring. 3: a ring with grass. 4: one she fits in, with a feather and a bit of paper."""
    image = canvas(*NEST)
    if step == 1:
        for start, end, wood, thick in (((4, 17), (14, 10), LIT, True), ((8, 14), (8, 10), LIT, False),
                                        ((20, 8), (31, 12), OWN, True), ((27, 10), (30, 7), OWN, False),
                                        ((13, 20), (25, 18), OLD, True), ((20, 19), (23, 22), OLD, False)):
            stick(image, start, end, wood, thick)
        stamp(image, ("eG", "e."), 14, 8)
    elif step == 2:
        ring(image, [0.35 + 0.031 * i for i in range(17)], 6, wild=1.6)
        for start, end, wood in (((9, 5), (12, 9), LIT), ((1, 11), (5, 13), OWN), ((22, 4), (24, 8), OWN),
                                 ((8, 21), (12, 19), DIM), ((29, 7), (33, 9), LIT)):
            stick(image, start, end, wood, False)
    elif step == 3:
        ring(image, [i / 17 for i in range(17)], 7, wild=2.4)
        ring(image, [i / 9 + 0.03 for i in range(9)], 12, lift=1, wild=2.4)
        for start, end, out, key in STRAWS:
            a, b = on_oval(start, out), on_oval(end, out)
            paint.line(image, round(a[0]), round(a[1]), round(b[0]), round(b[1]), key)
        for x, y, rows in TUFTS:
            stamp(image, rows, x, y)
    else:
        # Its wall, four sticks high, and the bowl sunk in it with grass on its floor.
        for low in (2, 1, 0, -1):
            ring(image, [i / 19 + 0.01 * low for i in range(19)], 20 + low, lift=-low, out=0.4, wild=2.0)
        paint.ellipse(image, NEST_AT[0], NEST_AT[1] - 1, OVAL[0] - 3.2, OVAL[1] - 2.0, "b")
        paint.ellipse(image, NEST_AT[0] + 0.4, NEST_AT[1] - 0.2, OVAL[0] - 3.8, OVAL[1] - 2.7, "h")
        for i in range(16):
            turn, out = paint.noise(i, 3), -5.2 - 6 * paint.noise(i, 3, 1)
            a, b = on_oval(turn, out), on_oval(turn + 0.06, out)
            paint.line(image, round(a[0]), round(a[1]), round(b[0]), round(b[1]), "5tO"[i % 3])
        for i in range(8):
            (x, y), tip = on_oval(i / 8 + 0.02, -0.5), on_oval(i / 8 + 0.02, 3.0)
            paint.line(image, round(x), round(y), round(tip[0] + 5 * (paint.noise(i, 13) - 0.5)),
                       round(tip[1] - 2 * paint.noise(i, 13, 1)), "OtO"[i % 3])
        stamp(image, FEATHER, 1, 3)
        stamp(image, PAPER, 5, 15)
    # the cell's last row is for the line under it
    paint.rect(image, 0, NEST[1] - 1, NEST[0], 1, ".")
    return paint.outline(image, "p")


## The first row of the finished nest's near rim.
RIM = 16


def nest_front():
    """The near rim of the finished nest by itself, to be drawn over whoever sits in it."""
    whole, image = nest(4), canvas(*NEST)
    for y in range(RIM, NEST[1]):
        for x in range(NEST[0]):
            inside = ((x - NEST_AT[0]) / (OVAL[0] - 2.6)) ** 2 + ((y - NEST_AT[1] + 1) / (OVAL[1] - 1.6)) ** 2
            if inside > 1 and whole.alpha(x, y):
                image.set(x, y, whole.get(x, y))
    return image


def nests():
    return [nest(step) for step in (1, 2, 3, 4)] + [nest_front()]


# ---- the gulls who laugh ------------------------------------------------------------------------------

## Two beats of a laugh in the cell of the game's own gull (seagull.png, 16x16): the head up with the bill open, eyes
## shut; the head down, the bill half shut, the back shaken. None of the game's standing frames opens a bill.
LAUGHS = ((
    "...........kkk..",
    ".......kkkkkyyk.",
    "......kwwwwkyyk.",
    "......kwkkwyyk..",
    "......kwwwwrrkk.",
    ".......kCwwyyyyk",
    "........kCCkkkk.",
    ".......kCCCCCk..",
    ".....kkaaaCCCk..",
    "...kkCwaaawCCk..",
    "...kwwaaawwCCk..",
    "..kkkiiiwwCCk...",
    ".kiiiiCwyCCk....",
    ".kkkkkkykkk.....",
    "......kykkk.....",
    "......kkkkkk....",
), (
    "................",
    "................",
    "........kkkk....",
    ".......kwwwwkkk.",
    ".......kwkkwyyyk",
    ".......kwwwwrrk.",
    "........kCwwyyk.",
    "........kCCCkk..",
    "......kkaaCCCk..",
    "...kkkwaaawCCk..",
    "..kCwwaaawwCCk..",
    "..kwwaaawwCCk...",
    ".kkkiiCwyCCk....",
    "kiiiikkykkk.....",
    "kkkkk.kykkk.....",
    "......kkkkkk....",
))


def gulls():
    images = []
    for rows in LAUGHS:
        images.append(canvas(16, 16))
        stamp(images[-1], rows, 0, 0)
    return images


# ---- the deck, for the boards ------------------------------------------------------------------------

## From the deck's centre: the companions' seats, and where a rider starts with him aboard, by number: each nearer to a
## paddle than to the pig, the stove, the mast or Felo's thing, and no face behind another rider.
SEATS = ((-24, 3), (24, 3), (-18, -5), (18, -5))
STARTS = ((-14, -4), (14, 1), (29, -7), (-29, -7))
## Felo's thing: the top left corner of its 40x40 cell.
THING = (-2, -50)
## His cell's top left corner: 3 px east of the middle, so that the stove is seen, and his line 12 px under it.
AT_SEA = (-15, 12 - FOOT)


def strip(name, index, width):
    sheet = png.read_png(kit.ART / f"{name}.png")
    return kit.cut(sheet, index * width, 0, width, sheet.height)


def middle(image, picture, x, y):
    over(image, picture, x - picture.width // 2, y - picture.height // 2)


def stand(image, picture, x, y):
    """Somebody on their point: their cell starts 16 px to the left of it and 27 above."""
    over(image, picture, x - 16, y - 27)


def deck(image, cx, cy, him, riders=(), seated=(), thing="", fitted=True):
    """The raft at sea with its centre at cx, cy, in the order the game draws it: `him` is the pig's cell, `riders`
    pairs of a picture and a place, `seated` whoever sits as a companion does."""
    if fitted:
        middle(image, strip("structures/raft_fittings", 0, 80), cx, cy - 37)
        over(image, strip("structures/raft_sail", 4, 64), cx - 32, cy - 60)
        middle(image, strip("structures/raft_fittings", 4, 80), cx, cy - 24)
    middle(image, strip("structures/raft", 0, 96), cx, cy)
    if thing:
        for sheet in ("tareco", "tareco_soga"):
            over(image, kit.cut(png.read_png(kit.SHEETS / f"{sheet}.png"), 0, 0, 40, 40), cx + THING[0], cy + THING[1])
    if fitted:
        fitting = strip("structures/raft_fittings", 1, 80)
        middle(image, fitting, cx - 40, cy - 5)
        middle(image, paint.mirrored(fitting), cx + 40, cy - 5)
        for x in (-26, 26):
            middle(image, strip("structures/raft_fittings", 2, 80), cx + x, cy + 13)
        middle(image, strip("structures/raft_fittings", 3, 80), cx, cy + 20)
        over(image, strip("structures/raft_sail", 0, 64), cx - 32, cy - 60)
        over(image, strip("structures/raft_stove", 0, 16), cx - 24, cy - 2)
    for picture, (x, y) in zip(seated, SEATS):
        stand(image, picture, cx + x, cy + y)
    if him:
        over(image, him, cx + AT_SEA[0], cy + AT_SEA[1])
    for picture, (x, y) in sorted(riders, key=lambda pair: pair[1][1]):
        stand(image, picture, cx + x, cy + y)
    return image


def crew():
    """Four players nobody mistakes for one another."""
    colours = kit.PLAYERS
    return [kit.person(hair="hair_1", skin=1, cloth=colours["blue"]),
            kit.person("body_woman", 1, "outfit_tee_saya", hair="hair_4", cloth=colours["red"]),
            kit.person(hair="hair_2", skin=0, cloth=colours["yellow"]),
            kit.person("body_woman", 2, "outfit_tee_saya", hair="hair_6", cloth=colours["green"])]


# ---- people who do something ---------------------------------------------------------------------------

PEOPLE, DATA = kit.SHEETS / "people", kit.OUT / "data"
GAME_GESTURES = kit.ROOT / "tools" / "art" / "gestures.txt"
## Player one, who rows and scratches.
BLUE = {"body": "body_man", "skin": 1, "outfit": "outfit_tee_shorts", "hair": "hair_1", "cloth": kit.PLAYERS["blue"]}


def acting(who, name, facing, frame=0, recipe=GAME_GESTURES, folder=None):
    """A frame of a gesture on somebody, laid as GesturePainter lays it on a grown figure: legs, torso, what they
    carry, head and hair, and the arms drawn anew in their skin and their shirt."""
    made = gestures.settle(gestures.parse(recipe.read_text(encoding="utf-8")))
    at = next(g for g in made if (g.name, g.facing) == (name, facing)).frames[frame]
    naked = kit.person(who["body"], who["skin"], who["outfit"], cloth=kit.CLOTH, folder=folder)
    out = canvas(32, 32)

    def lay(sheet, cell, top, bottom, by):
        part = kit.cut(sheet, cell[0] * 32, cell[1] * 32 + top, 32, bottom - top)
        over(out, part, by[0], top + by[1])
    lay(naked, at.legs_from or at.source, 25, 32, at.legs)
    lay(naked, at.source, 18, 25, at.torso)
    for gap in range(at.head[1], at.torso[1]):
        lay(naked, at.source, 18, 19, (at.torso[0], gap))
    if who.get("item"):
        lay(kit.part(who["item"], folder), at.source, 0, 32, at.torso)
    head = at.head_from or at.source
    lay(naked, head, 0, 18, at.head)
    lay(kit.part(who["hair"], folder), head, 0, 32, at.head)
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    skin = [ramps.get(x, who["skin"])[:3] + (255,) for x in range(4)]
    if at.eyes_shut:
        for x in ((13, 14, 17, 18), (18, 19))[at.source[1]]:
            for row, colour in enumerate((skin[1], (0, 0, 0, 255), skin[1])):
                out.set(x + at.head[0], 14 + row + at.head[1], colour)
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours.update(zip("WXYZ", skin))
    colours["x"] = paint.RGBA["."]
    for (x, y), key in at.pixels.items():
        out.set(x, y, colours[key])
    return kit._swap(out, {png.parse_colour(a)[:3]: png.parse_colour(b)[:3] for a, b in zip(kit.CLOTH, who["cloth"])})


## The man with the pig, as pasajeros.py dresses him.
OWNER = {"body": "body_man", "skin": 1, "outfit": "outfit_del_puerco", "hair": "hair_del_puerco",
         "item": "item_soga_puerco", "cloth": ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")}


def owner():
    return kit.person(**OWNER, folder=PEOPLE)


# ---- the pig's boards ----------------------------------------------------------------------------------


def on_ground(images, under, width, tall=30, step=34, hour="day"):
    """Cells side by side on one ground, all at the same height, as a sheet has them."""
    ground = kit.ground(under, width, tall)
    x = 2
    for image in images:
        over(ground, image, x, tall - 2 - image.height)
        x += max(step, image.width + 2) if image.width > 32 else step
    return kit.at_hour(ground, hour) if hour != "day" else ground


## In the sea, his cell from his owner's point: his tail by the man's hand, and his first wet row (17) on the line the
## game cuts every swimmer at, 4 px under their point.
AFLOAT = (9, 4 - WATER - 1)


def swimmer(image, sheet, x, y):
    """A person swimming with their point at x, y, cut at the water line with its white ripple (waterline.gdshader)."""
    figure = kit.cut(kit.pose(sheet, "swim"), 0, 0, 32, 20)
    for column in range(32):
        if figure.alpha(column, 19):
            dot(figure, column, 19, "w")
    return over(image, figure, x - 16, y - 15)


def board_pig(row, man):
    """Every frame at six times its size beside a person: calm on sand, nervous and scratched on planks; and in the sea
    beside his owner."""
    who = kit.person(hair="hair_1")
    beach = on_ground([kit.pose(who)] + row[:4], "beach", 172, 36)
    planks = on_ground([kit.pose(who)] + row[4:8], "planks", 172, 36)
    sea = kit.ground("sea", 172, 34)
    swimmer(sea, who, 18, 18)
    for i, image in enumerate(row[8:]):
        swimmer(sea, man, 58 + 66 * i, 18 + i)
        over(sea, image, 58 + 66 * i + AFLOAT[0], 18 + AFLOAT[1])
    kit.write(kit.scaled(kit.stacked([beach, planks, sea], 1), 6), "puerco_poses", kit.BOARDS)


def aboard(him, riders, seated=(), thing="", fitted=False, hour="day"):
    image = deck(kit.ground("sea", 104, 90), 52, 58, him, riders, seated, thing, fitted)
    return kit.at_hour(image, hour) if hour != "day" else image


def board_deck(row, man):
    """On the deck: calm, nervous and scratched, with one rider and with four, by day, at night and in fog."""
    rows_west = paint.mirrored(acting(BLUE, "row", "side"))
    alone, both = [(rows_west, STARTS[0])], (kit.pose(kit.somebody("papo"), "crouch"), kit.pose(man, "crouch"))
    four = [(kit.pose(who), at) for who, at in zip(crew(), STARTS)]
    scratching = acting(BLUE, "work", "side", 1)
    from_west = [(scratching, (-13, -1))]
    from_east = [(paint.mirrored(scratching), (13, -1))] + [four[0]] + four[2:]
    rows = [
        [aboard(row[0], alone, both, "sillon"), aboard(row[4], alone, both, "sillon"), aboard(row[6], from_west, both)],
        [aboard(row[0], four, both, "", True), aboard(row[5], four, both, "", True),
         aboard(paint.mirrored(row[7]), from_east, both, "", True)],
    ] + [[aboard(row[0], alone, both, "sillon", True, hour), aboard(row[4], alone, both, "sillon", True, hour),
          aboard(row[5], alone, both, "sillon", True, hour)] for hour in ("night", "fog")]
    kit.write(kit.scaled(kit.stacked([kit.side_by_side(r, 2) for r in rows], 2), 4), "puerco_balsa", kit.BOARDS)


# ---- the files -----------------------------------------------------------------------------------------

## name: cell, how many, {animation: (frames a second, does it go round, cells)}, as beasts.FRAMES writes them.
PLAYS = {
    "puerco": (PIG, 10, {"lies": (1.25, True, [0, 1]), "stands": (1.4, True, [2, 3]), "nervous": (5.0, True, [4, 5]),
                         "scratched": (8.0, True, [6, 7]), "swims": (2.0, True, [8, 9])}),
    "boba": (BOBA, 7, {"idle": (1.0, True, [0]), "sleep": (1.0, True, [1]), "honk": (4.3, False, [2, 0, 2]),
                       "move": (8.0, True, [3, 4, 5, 6])}),
}
## What names the nest's sheet, for balsa.frames_file: a look for each number of things put in it, and the near rim.
NEST_LOOKS = tuple((name, "nido_boba", ((at * 36, 0, 36, 24),), 1.0)
                   for at, name in enumerate(("step_0", "step_1", "step_2", "step_3", "rim")))
## Edges with no dark line on purpose: the sea and its foam round a swimmer, and where the near rim is cut.
FOAMY, CUT = tuple("wCxMJ"), tuple("htO56BbEFDwCs")


def files():
    """Writes the sheets and what plays them; gives back what breaks the rules."""
    wrong = []
    sheets = {"puerco": pigs(), "boba": bobas(), "nido_boba": nests(), "seagull_laugh": gulls()}
    for name, images in sheets.items():
        for i, image in enumerate(images):
            loose = FOAMY if name == "puerco" and i > 7 else CUT if name == "nido_boba" and i == 4 else ()
            wrong += kit.problems(image, tuple("knp"), f"{name} {i}", loose)
        kit.write(kit.side_by_side(images), name)
    DATA.mkdir(parents=True, exist_ok=True)
    for name, play in PLAYS.items():
        beasts.FRAMES[name] = play
        (DATA / f"{name}_frames.tres").write_text(beasts.frames_text(name), encoding="utf-8", newline="\n")
    (DATA / "nido_boba_frames.tres").write_text(balsa.frames_file(NEST_LOOKS), encoding="utf-8", newline="\n")
    (DATA / "seagull_frames.tres").write_text(gull_file(), encoding="utf-8", newline="\n")
    return wrong


def gull_file():
    """The game's seagull_frames.tres, whole, with one animation more at its end: `laugh`, over the new sheet."""
    text = (kit.ART / "creatures" / "seagull_frames.tres").read_text(encoding="utf-8")
    if '&"laugh"' in text:
        return text
    sheet = '[ext_resource type="Texture2D" path="res://assets/art/creatures/seagull_laugh.png" id="3_laugh"]\n'
    after = text.rindex("[ext_resource")
    at = text.index("\n", after) + 1
    text = text[:at] + sheet + text[at:]
    cells = "".join(f'[sub_resource type="AtlasTexture" id="Laugh_{x}"]\natlas = ExtResource("3_laugh")\n'
                    f"region = Rect2({16 * x}, 0, 16, 16)\n\n" for x in (0, 1))
    text = text.replace("[resource]\n", cells + "[resource]\n")
    frames = ", ".join(f'{{\n"duration": 1.0,\n"texture": SubResource("Laugh_{x}")\n}}' for x in (0, 1))
    end = text.rindex("}]")
    return text[:end] + f'}}, {{\n"frames": [{frames}],\n"loop": true,\n"name": &"laugh",\n"speed": 6.0\n' + text[end:]


## Ashore, his cell's top left corner from his owner's point while the owner sits at the right of the post: he lies with
## his head in his owner's lap, or stands with his snout at his hand; on the left all of it is mirrored.
LYING, UPRIGHT = (2, -19), (-1, -18)
## How far his owner is from the post, two cells (docs/v2/art/hay-puesto.md).
OWNER_AT = 32


def beside_owner(image, x, y, side, row, up=False, beat=0):
    """The man and his pig on the ground at x, y, at the right (1) or the left (-1) of the post: seated and lying, or
    both up because the arrow points their way."""
    him, (dx, dy) = row[2 + beat if up else beat], UPRIGHT if up else LYING
    man = kit.pose(owner(), "down") if up else hugging(beat)
    him, man = (paint.mirrored(him), man) if side > 0 else (him, paint.mirrored(man))
    left = x + dx if side > 0 else x - dx - PIG[0]
    felo.shade(image, x + side * (15 if up else 18), y + up, (23, 5))
    felo.shade(image, x, y)
    for picture, at in ((man, (x - 16, y - 27)), (him, (left, y + dy)))[::1 if up else -1]:
        over(image, picture, *at)


def hugging(beat):
    """His owner on the ground with an arm round him (gesture `arrima`)."""
    return acting(OWNER, "arrima", "down", beat, kit.HERE / "gestures_pasajeros.txt", PEOPLE)


def by_the_arrow(right, side, up, row, hour):
    """The arrow with El amarillo and his lantern on one side, and the man with his pig on the other."""
    image = kit.ground("beach", 124, 60)
    origin = (62 - 10 * side, 40)
    amarillo.put_post(image, origin, right, 0)
    amarillo.beside(image, origin, -side, "down", kit.pose(amarillo.man(), "down"))
    beside_owner(image, origin[0] + side * OWNER_AT, origin[1], side, row, up)
    if hour == "night":
        # While somebody waits the night leaves more clear (docs/v2/art/hay-puesto.md): 12 px towards him, 10 up, 60
        # round. The lantern's own light stays where it is.
        circle = (origin[0] + side * 12, origin[1] - 10, 60)
        image = amarillo.by_night(image, [circle], [amarillo.lantern_circle(origin, -side)])
        return amarillo.put_lantern(image, origin, -side, "lit")
    return kit.at_hour(image, hour) if hour != "day" else image


def board_arrow(row):
    """Beside his owner: lying while they wait, up when the arrow points their way, on both sides of the post."""
    rows = [kit.side_by_side([by_the_arrow((side > 0) == up, side, up, row, hour) for side in (1, -1)], 2)
            for up, hour in ((False, "day"), (True, "day"), (False, "night"), (False, "fog"))]
    kit.write(kit.scaled(kit.stacked(rows, 2), 5), "puerco_flecha", kit.BOARDS)


## The whole screens at sea, on felo.py's own capture: what is wiped from its sea (x, y, w, h, how far to the side the
## same water is), and the HUD's pieces, by night with the hours of another capture.
SEA_WIPED = ((250, 192, 12, 12, -64), (256, 112, 160, 120, -192), (396, 212, 64, 44, 128), (268, 80, 104, 14, 128),
             (137, 66, 12, 16, 64))
SEA_HUD = (("sea_leak", ((5, 4, 131, 56), (4, 62, 132, 22), (189, 4, 15, 11), (206, 4, 228, 26), (260, 32, 120, 10),
                         (220, 68, 200, 12), (276, 318, 88, 10), (151, 329, 338, 29), (491, 327, 46, 10),
                         (491, 339, 63, 10))),)
## Where the row for a first time lies, how far under his feet a rider's prompt starts, and how far under the middle of
## the deck the words of whoever sits on it do (CallWindows.place_under: 8 px back towards the middle, 3 px of tail).
ROW_TOP, PROMPT_TOP, WORDS_TOP, REACH, TAIL = 82, 18, 16, 8, 3


def at_sea(hour, him, riders, seated, thing="sillon", row="", press="", words=""):
    """A 640x360 screen in the middle of a crossing. `row`: the row under the bar. `press`: the first rider's prompt.
    `words`: what the last of the seated says, under the vessel on the side he sits."""
    shot = png.read_png(kit.CAPTURES / "sea_leak.png")
    view, (cx, cy) = shot.copy(), felo.RAFT_AT
    for x, y, width, height, by in SEA_WIPED:
        over(view, kit.cut(shot, x + by, y, width, height), x, y)
    deck(view, cx, cy, him, riders, seated, thing)
    if hour != "day":
        view = kit.at_hour(view, hour)
    if hour == "night":
        felo.dark(view, [(cx, cy, 96)])
    for capture, pieces in felo.NIGHT_HUD if hour == "night" else SEA_HUD:
        whole = png.read_png(kit.CAPTURES / f"{capture}.png")
        for x, y, width, height in pieces:
            over(view, kit.cut(whole, x, y, width, height), x, y)
    if row:
        wide = balsa.width(row) + 8
        balsa.plate(view, 320 - wide // 2, ROW_TOP, wide, balsa.ROW)
        balsa.written(view, row, 324 - wide // 2, ROW_TOP)
    right = 0
    if press:
        x, y = riders[0][1]
        balsa.prompt(view, f"{balsa.KEY} {press}", cx + x, cy + y + PROMPT_TOP)
        right = cx + x + (balsa.width(f"{balsa.KEY} {press}") + 18) // 2
    if words:
        rows = balsa.rows_of(words, balsa.WORDS_PX)
        at, top = cx + SEATS[len(seated) - 1][0] + 1, cy + WORDS_TOP + TAIL
        wide = max(map(balsa.width, rows)) + 8
        left = max(at - REACH, right + 1)
        balsa.plate(view, left, top, wide, len(rows) * balsa.ROW)
        for i, text in enumerate(rows):
            balsa.written(view, text, left + 4 + (wide - 8 - balsa.width(text)) // 2, top + i * balsa.ROW)
        for step in range(TAIL):
            paint.rect(view, max(at, left + 3) - 2 + step, top - 1 - step, 5 - 2 * step, 1, "n")
    return view


def screens_at_sea(row, man):
    """Calm over nervous, by day, at night and in fog: one at the west paddle, somebody seated, the pig's owner
    opposite, Felo's chair behind him. By day the player has already come to scratch him."""
    rowing, coming = paint.mirrored(acting(BLUE, "row", "side")), kit.pose(kit.person(hair="hair_1"), "side")
    seated = (kit.pose(kit.somebody("papo"), "crouch"), kit.pose(man, "crouch"))
    for hour, name in (("day", "dia"), ("night", "noche"), ("fog", "niebla")):
        calm = at_sea(hour, row[0], [(rowing, STARTS[0])], seated)
        if hour == "day":
            upset = at_sea(hour, row[4], [(coming, (-13, -4))], seated, "sillon",
                           "El puerco 'tá nervioso. ¡Ráscalo, que va a chillar!", "Rascar al puerco",
                           "¡Se puso nervioso! ¡Detrás de la oreja, dale!")
        else:
            upset = at_sea(hour, row[4 + (hour == "fog")], [(rowing, STARTS[0])], seated)
        kit.write(kit.scaled(kit.stacked([calm, upset]), 2), f"puerco_pantalla_{name}", kit.BOARDS)


# ---- the booby's boards ---------------------------------------------------------------------------------

## From the raft's place: how far she is towards the side it leans to, and up. Her cell's foot is 6 px under her point,
## as it is for every booby (creature_art, `foot_px`), and she faces the way the raft leans.
ON_DECK = (40, -28)
FOOT_PX = 6
## The nest's cell from the middle of its tile; she sits in it with her point on that same middle.
NEST_CORNER = (-18, -14)
## What her egg clears of the night, from her point: up, and how far.
GLINT = (10, 40)


def bird(image, picture, x, y, flip=False):
    """Her, or any picture in her cell, with her point at x, y."""
    return over(image, paint.mirrored(picture) if flip else picture, x - BOBA[0] // 2, y + FOOT_PX - BOBA[1])


def nesting(image, x, y, step, her=None):
    """The nest in the tile whose middle is x, y, with her in it: the ring under her and its near rim over her."""
    left, top = x + NEST_CORNER[0], y + NEST_CORNER[1]
    over(image, nest(step), left, top)
    if her:
        bird(image, her, x, y)
        over(image, nest_front(), left, top)
    return image


def tenant(image, x, y, side, her, fittings=(), base=True):
    """The party's raft ashore, its place at x, y, leaning to `side`, and her on the middle of its deck."""
    balsa.raft(image, x, y, side, 0, fittings, base, False)
    bird(image, her, x + side * ON_DECK[0], y + ON_DECK[1], side < 0)
    if base:
        # The stove or the box that stands nearer than she does goes over her.
        name, width = ("raft_stove", 16) if side > 0 else ("raft_locker", 24)
        near = strip(f"structures/{name}", 0, width)
        over(image, near, x + side * 16 - width // 2, y - 16 - near.height)
    return image


def board_bird(cells):
    """Every frame at six times its size beside a person and the game's own booby and gull; then by night and in fog."""
    who = kit.pose(kit.person(hair="hair_1"))
    game, gull = strip("creatures/pajaro_bobo", 0, BOBA[0]), kit.cut(strip("creatures/seagull", 0, 16), 0, 0, 16, 16)
    sits, laughs = cells[:3], gulls()
    rows = [on_ground([who, game] + sits, "beach", 200, 36), on_ground([who] + cells[3:], "beach", 200, 38)]
    rows += [on_ground(sits + [gull] + laughs, "beach", 200, 34, 24, hour) for hour in ("day", "night", "fog")]
    kit.write(kit.scaled(kit.stacked(rows, 1), 6), "boba_poses", kit.BOARDS)


def board_nest(cells):
    """The four steps, and her awake and asleep in the last, on sand, scrub and rock, by night and in fog: at the
    game's own size, and at five times it."""
    who, rows = kit.pose(kit.person(hair="hair_1")), []
    for under, hour in (("beach", "day"), ("meadow", "day"), ("rock", "day"), ("beach", "night"), ("rock", "fog")):
        ground = kit.ground(under, 276, 40)
        over(ground, who, 2, 6)
        for i, (step, her) in enumerate(((1, None), (2, None), (3, None), (4, None), (4, cells[0]), (4, cells[1]))):
            nesting(ground, 56 + 40 * i, 26, step, her)
        rows.append(kit.at_hour(ground, hour))
    small = kit.side_by_side(rows)
    kit.write(kit.stacked([small, kit.scaled(kit.stacked(rows, 1), 5)]), "boba_nido", kit.BOARDS)


def board_tenant(cells):
    """On the raft, bare and with every fitting, leaning both ways, awake with somebody by her and asleep."""
    players = [kit.pose(who) for who in crew()]

    def scene(side, her, fittings, people, hour):
        ground = kit.ground("beach", 156, 116)
        x, y = 78 - side * 36, 88
        tenant(ground, x, y, side, her, fittings)
        for i in range(people):
            balsa.stand(ground, players[i], x + side * (-22 + 88 * (i % 2)), y + 4 - 26 * (i // 2))
        return kit.at_hour(ground, hour)
    everything = balsa.ALL_FITTINGS
    rows = [[scene(1, cells[0], (), 1, "day"), scene(-1, cells[1], (), 0, "day")],
            [scene(1, cells[1], everything, 0, "day"), scene(-1, cells[0], everything, 4, "day")],
            [scene(1, cells[0], everything, 1, "night"), scene(-1, cells[0], everything, 1, "fog")]]
    kit.write(kit.scaled(kit.stacked([kit.side_by_side(r, 1) for r in rows], 1), 4), "boba_balsa", kit.BOARDS)


## The two screens on the reef island of balsa.py: the raft's place, whoever lands, her nest, the first gull.
RAFT_AT, LANDING, NEST_PLACE, GULL_AT = balsa.RAFT_AT, (296, 968), (424, 936), (424, 850)
## With her on it, how far over the raft's place its prompt ends, clear of her bill.
PROMPT_RISE = 45


def reef(her, step, people=()):
    """The island with the raft, its tenant, her nest and a gull who thinks it is funny."""
    island = balsa.cleared(png.read_png(kit.CAPTURES / f"{balsa.ISLAND}.png"))
    nesting(island, *NEST_PLACE, step)
    tenant(island, *RAFT_AT, 1, her, balsa.ALL_FITTINGS)
    x, y = GULL_AT
    over(island, gulls()[0], x - 8, y - 11)
    for picture, (x, y) in people:
        balsa.stand(island, picture, x, y)
    return island


def seen(island, hour, corner, eyes=()):
    """The 640x360 screen of it. At night the dark of the game, away from what each of `eyes` sees and from her egg."""
    view = kit.cut(island, *corner, 640, 360)
    if hour == "night":
        x, y = RAFT_AT[0] + ON_DECK[0], RAFT_AT[1] + ON_DECK[1]
        circles = [(ex, ey - 6, amarillo.SIGHT_PX) for ex, ey in eyes] + [(x, y - GLINT[0], GLINT[1])]
        view = amarillo.by_night(view, circles, (), corner)
    shot = png.read_png((kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES) / f"{balsa.ISLAND}_frame.png")
    for x, y, width, height in balsa.HUD:
        over(view, kit.cut(shot, x, y, width, height), x, y)
    return view


def screens_ashore(cells):
    """The first sight of her from the landing, by day and at night; and the words, hers and the raft's."""
    who, corner = kit.person(hair="hair_1"), balsa.VIEW[:2]
    lands = [(paint.mirrored(kit.pose(who, "side")), LANDING)]
    kit.write(kit.scaled(seen(reef(cells[0], 1, lands), "day", corner), 2), "boba_pantalla_dia", kit.BOARDS)
    kit.write(kit.scaled(seen(reef(cells[0], 1, lands), "night", corner, [LANDING]), 2), "boba_pantalla_noche",
              kit.BOARDS)
    first = seen(reef(cells[0], 1, lands), "day", corner)
    balsa.goal(first, "Una boba en la balsa: se muda en 5 h")
    # The call window keeps clear of her cell, as it does of a prompt: it goes up until it ends a pixel over it.
    her_top = RAFT_AT[1] + ON_DECK[1] + FOOT_PX - BOBA[1]
    balsa.said(first, "¿Y esta quién es? ¡Me bajé hace un minuto y ya hay un huevo en mi balsa!",
               LANDING[0] - corner[0], her_top - 1 + balsa.TAIL - corner[1])
    presses = (RAFT_AT[0] + 8, RAFT_AT[1] + 20)
    second = seen(reef(cells[2], 2, [(kit.pose(who, "up"), presses)]), "day", corner)
    balsa.goal(second, "Una boba en la balsa: se muda en 4 h")
    rows = ("Balsa 95/100", "Ocupada: una boba con su huevo. Se muda en 4 h.", "Nido: 1 de 3, a 14 pasos pa'l este",
            "Gaviotas calladas: 2 de 3. La próxima se ríe pa'l este.")
    wide = max(map(balsa.width, rows)) + 8
    left, top = RAFT_AT[0] - corner[0] - wide // 2, RAFT_AT[1] - corner[1] - PROMPT_RISE - balsa.ROW * len(rows)
    balsa.plate(second, left, top, wide, balsa.ROW * len(rows))
    for i, text in enumerate(rows):
        balsa.written(second, text, left + 4, top + i * balsa.ROW)
    kit.write(kit.scaled(kit.stacked([first, second]), 2), "boba_pantalla_palabras", kit.BOARDS)


def boards():
    """Every board; the owner's own sheets come from pasajeros.py, which runs first."""
    row, man = pigs(), owner()
    board_pig(row, man)
    board_deck(row, man)
    board_arrow(row)
    screens_at_sea(row, man)
    cells = bobas()
    board_bird(cells)
    board_nest(cells)
    board_tenant(cells)
    screens_ashore(cells)


def main():
    wrong = files()
    boards()
    for line in wrong:
        print(line)
    return 1 if wrong else 0


if __name__ == "__main__":
    raise SystemExit(main())
