"""Paints Felo's six big useless things, the rope that ties one down, his sign and Felo himself.

`felo-y-el-tareco` (docs/v2/art/felo-y-el-tareco.md says what each picture is for and where it stands). Run as
`python3 -I docs/v2/art/painters/felo.py`; it writes

- docs/v2/art/sheets/tareco.png: 13 cells of 40x40, THINGS below;
- docs/v2/art/sheets/tareco_soga.png: the one rope, laid round each of the six, in their order;
- docs/v2/art/sheets/tareco_flota.png: each of the six in the sea after it goes over, two frames each, in their order;
- docs/v2/art/sheets/cartel_felo.png: his sign, one cell a business, in their order;
  (each of the four goes on with the cells of the fridge and the cake, which merengue.py paints)
- docs/v2/art/sheets/people/: his head and his clothes, from people_felo.json, each with its .tres;
- docs/v2/art/data/felo.tres: his look file;
- docs/v2/art/data/tareco_frames.tres and cartel_felo.txt: what names the four sheets in the game with the six; and
  tareco_frames_ocho.tres and cartel_felo_dos.txt: the first with the fridge and the cake too, and their two signs;
- docs/v2/art/boards/felo_*.png: what they look like where they will stand.

Every thing stands on one point, the bottom middle of its cell: its line closes on row 38, as a person's does on
row 30 of theirs. The line is #222034, a structure's, never black. Letters are paint.KEYS.
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import letters  # noqa: E402
import paint  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, line, over, rect, stamp  # noqa: E402

CELL = 40
## Where the 22x30 inside of a thing starts in its cell: the line round it takes one pixel more on each side.
LEFT, TOP = 9, 8
## The sheet's cells, in order.
THINGS = ("sillon", "bicicleta", "colchon", "taza", "telon", "busto", "telon_enrollado", "sillon_delante",
          "bicicleta_delante_1", "bicicleta_delante_2", "colchon_manta_1", "colchon_manta_2", "colchon_mojado")
## How long the front of the bike shows each half of a turn, and how fast whoever sleeps breathes (PlayerPose.NAP_FPS).
PEDAL_S, NAP_FPS = 0.3, 0.7


def cell():
    return canvas(CELL, CELL)


def put(image, rows, x=0, y=0):
    """Rows of keys laid from the inside's own corner."""
    stamp(image, rows, LEFT + x, TOP + y)


def pull(image, x0, y0, x1, y1, key):
    """A straight tube or strand, in the inside's own pixels."""
    line(image, LEFT + x0, TOP + y0, LEFT + x1, TOP + y1, key)


def closed(image, key="n"):
    return paint.outline(image, key)


def lay(image, rows, x, y):
    """A smaller thing before the rest, with a dark line of its own so that it stands off."""
    piece = cell()
    put(piece, rows, x, y)
    return over(image, closed(piece))


# ---- the barber's chair ------------------------------------------------------------------------------

# Two pads with nothing between them and the back read as a robot with a face: the back is pleated and not
# buttoned, the towel hangs on one arm only, and the foot is one column and not two legs.
ARMS = (
    "RRR................wwC",
    "Rrrb..............eeev",
    "Rrrb..............wwws",
    "Rrrb..............wwwa",
    "Rrrb..............eeev",
    "Rrrb..............wwws",
    "wCCs..............wwwa",
    "wCCs..............eeev",
    "wCCs..............wwCs",
    "sCCa..............CsCs",
    ".saa...............sa.",
)
SILLON = (
    ".......RRRRRRRR.......",
    "......RRRrrrrrrb......",
    "......Rrrrrrrrrb......",
    ".......bbbbbbbb.......",
    ".........CsCs.........",
    ".....wwwwwwwwwwwC.....",
    "....wCRRRRRRRRRRCs....",
    "....wRRrRrrRrRrrbs....",
    "....wRrrRrrRrrrrbs....",
    "....wRrrRrrRrrrrbs....",
    "....wRrrRrrRrrrrbs....",
    "....wRrrRrrRrrrbbs....",
    "....wRrrrrrrrrrbbs....",
    "....wbbbbbbbbbbbbp....",
    "....pRRRRRRRRRRRRp....",
    "....RRRRRRRRRRRRRR....",
    "....RRrrrrrrrrrrrr....",
    "....Rrrrrrrrrrrrrb....",
    "....rrrrrrrrrrrrrb....",
    "....bbbbbbbbbbbbbb....",
    "....wwwwwwwwwwwwCC....",
    "....saaaaaaaaaaaaa....",
    ".........wCsa.........",
    ".........wCsa.....Rr..",
    ".........wCsasssssrb..",
    ".....wwwwwwwwwwwC.....",
    "...wwadddddddddDss....",
    "..wCCDDDDDDDDDDDsssa..",
    "..CCsssssssssssssaaa..",
    "...saaaaaaaaaaaaaaa...",
)
# The barber's cloth over whoever sits: from under the chin to the shins, so that somebody standing behind it
# reads as sitting.
CLOTH = (
    "...wwwwwwCwwww...",
    "..wwwwCwwwwwwww..",
    ".wwwwwCwwwwCwwwC.",
    ".wwwwCwwwwwCwwwC.",
    ".wwwCCwwwwwwCwCC.",
    ".wwwCwwwCwwwCwwC.",
    ".wCwCwwwCwwwCCwCs",
    ".CCwwwwwCCwwwCwCs",
    "..sCCssCCCsCCCss.",
)


def sillon():
    image = cell()
    put(image, SILLON)
    put(image, ARMS, 0, 10)
    return closed(image)


def sillon_delante():
    """What goes over the one who sits: both arms and the cloth."""
    image = cell()
    put(image, ARMS, 0, 10)
    put(image, CLOTH, 2, 17)
    put(image, ARMS, 0, 10)
    return closed(image)


# ---- the bike with no wheels -------------------------------------------------------------------------

RING = (".CCs.", "CDDDs", "CDwDs", "sDDDa", ".saa.")


def bicicleta():
    """A frame and nothing that rolls: its back end on the pump its chain drives, its fork on a crate, and the
    pump's hose in a bucket."""
    image = cell()
    put(image, ("TTT5TT5", "6B6BB6b", "ppppppp", "666B66b", "bBBBBBb", "ppppppp", "6BB6BBb"), 15, 23)
    put(image, (".Rrrb.", "RRrrrb", ".Rrrb.", ".Rrrb.", ".Rrrb.", ".Rrrb.", ".Rrrb.", "RRrrrb", "rrrrbb"), 0, 21)
    closed(image)
    lay(image, ("sCCCCs", "zLLLKa", "CCssaD", "CCssaD", ".CsaD."), 7, 25)
    for x, y in ((4, 24), (5, 23), (6, 23), (7, 24), (8, 25), (8, 26)):
        put(image, ("n",), x, y)
    frame = cell()
    pull(frame, 8, 14, 16, 10, "G")
    pull(frame, 8, 15, 16, 11, "e")
    pull(frame, 16, 12, 10, 19, "e")
    pull(frame, 15, 12, 9, 19, "G")
    pull(frame, 3, 19, 9, 20, "e")
    pull(frame, 7, 14, 3, 18, "e")
    pull(frame, 7, 11, 8, 19, "G")
    pull(frame, 8, 11, 9, 19, "e")
    pull(frame, 15, 6, 18, 22, "G")
    pull(frame, 16, 6, 19, 22, "e")
    put(frame, ("..CCCs", "..C..sa", "..s..bb"), 13, 3)
    put(frame, ("5666666B", ".bBBBb.."), 3, 9)
    put(frame, ("wCs", "CDs", "sss"), 2, 18)
    over(image, closed(frame))
    lay(image, RING, 7, 17)
    _chain(image)
    return image


def _chain(image):
    put(image, ("snnn", "....", "....", "....", "nsnn"), 4, 17)


def bicicleta_delante(step):
    """The near crank with its pedal before the legs, and the water the pump throws at each half turn."""
    image = cell()
    crank = cell()
    put(crank, RING, 7, 17)
    if step == 0:
        pull(crank, 9, 19, 12, 18, "w")
        put(crank, ("ooo", "bbb"), 12, 16)
    else:
        pull(crank, 9, 19, 6, 19, "w")
        put(crank, ("ooo", "bbb"), 3, 17)
    over(image, closed(crank))
    put(image, (("c.", "cz", "wc") if step == 0 else ("..", "c.", "zw")), 8, 24)
    return image


# ---- the mattress ------------------------------------------------------------------------------------

COLCHON = (
    ".wwCwwwwCwwwwCwwwwCww.",
    "wWW9WWWW9WWWW9WWWW9WWW",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WSDW9WSDW9WSDW9WW4",
    "WWW9W4SW9W4SW9W4SW9WW4",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WWWW9WWWW9WWWW9WW4",
    "WWW9WSDW9WSDW9WSDW9WW4",
    "WWW9W4SW9W4SW9W4SW9W44",
    "WWW9WWWW9WWWW9WWWW9W44",
    "WWW9WWWW9WWWW9WWWW9W44",
    "wwwCwwwwCwwwwCwwwwCWWS",
    "SSS8SSSS8SSSS8SSSS8SSS",
    "SSS8SSSS8SSSS8SSSS8SSS",
    "ZZZ7ZZZZ7ZZZZ7ZZZZ7ZZZ",
    ".ZZ7ZZZZ7ZZZZ7ZZZZ7ZZ.",
)
SPRING = (".CCs.", "C...s", ".CCs.", "s...a", ".CCs.", "..a..")


def colchon():
    """A mattress seen from above, its near side in shade: ticking with faded stripes, six buttons, one spring
    out and a corner that leaks straw. Both faults are at its foot, where no head lies."""
    image = cell()
    put(image, COLCHON, 0, 11)
    closed(image)
    lay(image, ("..t.y....", "htyytyt..", "tyhtyyth.", "ythytyyty"), 0, 26)
    lay(image, SPRING, 0, 6)
    put(image, (".pp.",), 0, 12)
    return image


# Who lies on it: the lying cell with its eyes shut, and this blanket from the chin down, the sheet folded over it,
# so that nobody takes a nap for a fall. Their own feet stick out at the end: it is a short blanket.
MANTA = (
    ".....xxxxwC.",
    ".xxxxXXyXwwC",
    "xXXyXXyoywwC",
    "XXyoyXXyXwwC",
    "XXXyXXXXXwwC",
    "XXXXXmXXXwwC",
    "XmXXmRmXXwCC",
    "NRmXXmXNNwCs",
    ".NNNNNNNNCs.",
)
# A breath: only the chest goes up.
PECHO = (".....xxxxwC.", ".....xXXXwwC")


def manta(breath):
    """The blanket, and over it a strip of the bare mattress, which hides the arm that the lying cell holds up."""
    image, bed = cell(), colchon()
    for y in range(19, 24):
        for x in range(12 if y < 21 else 9, 17):
            image.set(x, y, bed.get(x, y))
    cloth = cell()
    put(cloth, MANTA, 1, 15)
    if breath:
        put(cloth, PECHO, 1, 14)
    return over(image, closed(cloth))


def colchon_mojado():
    """The same mattress after a squall: dark, its straw flat, and a puddle that runs out of it."""
    image = cell()
    wet = {"w": "s", "W": "F", "C": "a", "4": "F", "S": "a", "9": "7", "8": "7", "7": "i", "Z": "d", "D": "n"}
    over(image, paint.recoloured(colchon(), {**wet, "y": "h", "t": "h", "h": "V"}))
    return image


# ---- the toilet --------------------------------------------------------------------------------------

TAZA = (
    "..wwwwwwwwwwwww.......",
    ".wwwwwwwwwwwwwwC......",
    ".CCCCCCCCCCCCCss......",
    "..wwwwwwwwwCsaCs......",
    "..wwwwwwwwwsadCs......",
    "..wwwsssssswwwCs......",
    "..wssCCCCCsswwCs......",
    "..wsCwwwwwCswwCs......",
    "..sCwwwwwwwCswCs......",
    "..sCwwwwwwwCsCCs......",
    "..sCwwwwwwwCsCCs......",
    "..sCwwwwwwwCsCss......",
    "..sCwwwwwwwCsCss......",
    "...sCwwwwwCsCss.......",
    "...ssCCCCCssCss.......",
    "..wwwwwwwwwwwwC.......",
    ".wwwwwwwwwwwwwwC......",
    "wwwwCsssssssCwwCs.....",
    "wwwCsaaaaaaasCwCs.....",
    "wwwsaaddDDddasCCs.....",
    "wwwCsaaddddasCwCs.....",
    "wwwwCCsssssCCwwCs.....",
    "CwwwwwwwwwwwwwCss.....",
    ".CwwwwwwwwwwwCss......",
    "..CCwwwwwwwCCss.......",
    "...sCCCCCCCsss........",
    "....wwwwwwCCs.........",
    "....wwwwwwCCs.........",
    "...wwwwwwwCCCs........",
    "...CCCCCCCsssa........",
)


def taza():
    """The whitest thing in the game, dry as the day it was made, its price still on it."""
    image = cell()
    put(image, TAZA, 1)
    closed(image)
    lay(image, ("tyyyt", "yyyyy", "yy1yy", "yyyyt", "yyytt"), 17, 9)
    for x, y in ((16, 4), (17, 5), (18, 6), (19, 7), (19, 8)):
        put(image, ("n",), x, y)
    put(image, ("p",), 19, 9)
    return image


# ---- the backdrop ------------------------------------------------------------------------------------

# What is painted on it, by somebody who had seen one yacht, once.
PAINTED = (
    "UUUUUUUUUUUUUUUUUUUUUUUU",
    "lllllllllllylylyllllllll",
    "lllwwlllllllyyylllwwwlll",
    "llwwwwwlllyyyyyyylllwwww",
    "lwwwwwwwlllyyyyyllllllll",
    "cccccccccyyyyyyyyycccccc",
    "ccGGGccGGccyyyyycccwcccc",
    "cGeeGGGeGGccyyyccwwwwwcc",
    "ccceGGGeecccycyccwuuuwcc",
    "cGGGooGGGGcccccwwwwwwwcc",
    "GGeeotzeeGGzzzwuuwuuwuuw",
    "GezzztzzzeGzzzwwwwwwwwww",
    "ezzzztzzzzwwwwwwwwwwwwww",
    "LLLLL6LLLLLwwwwwwwwwwwww",
    "LLLLL6LLLLLwKKKKKKKKKKKK",
    "LLzLL6LLLLLLCCCCCCCCCCCC",
    "LLLLL66LLLzwwzzwwzzwzzww",
    "KKSSSS6SSKKKKKKKKKKKKKKK",
    "SSSZSSSSSSSKKKzzKKKKzKKK",
    "SSSSSSSSZSSSSKKKKKKKKKKK",
    "WWWWWWWWWWWWWWWWWWWWWWWW",
)
## A colour in the shade of a fold.
FOLD = {"U": "i", "l": "U", "c": "Q", "z": "c", "L": "K", "K": "J", "S": "Z", "W": "4", "w": "C", "C": "s", "u": "i"}


def _stick(image, x):
    rect(image, x, 8, 1, 30, "5")
    rect(image, x + 1, 8, 1, 30, "B")
    dot(image, x, 8, "T")
    dot(image, x, 20, "6")
    dot(image, x + 1, 28, "b")


def telon():
    """32 wide, on the beach: tied to two sticks by its corners, it sags between its ties, its hem frays and one
    corner has come loose and shows the bare back, so that it is a cloth and not a window."""
    image = cell()
    for x in (5, 33):
        _stick(image, x)
    closed(image)
    cloth = cell()
    for y, row in enumerate(PAINTED):
        for x, key in enumerate(row):
            if y == 0:
                if x % 8 in (3, 4, 5):
                    continue
                key = "W"
            if x in (7, 15) and 1 < y < 20:
                key = FOLD.get(key, key)
            if (x >= 22 and y >= 19) or (x == 23 and y >= 17):
                continue
            dot(cloth, 8 + x, 10 + y, key)
    # One torn strip and one loose thread: more of them, each in its dark line, read as teeth.
    stamp(cloth, ("WWW4", ".W45", ".W4.", "..5."), 12, 31)
    stamp(cloth, ("WW", "4."), 23, 31)
    over(image, closed(cloth))
    corner = cell()
    stamp(corner, ("..4", "W45", "W4.", "4.."), 28, 28)
    over(image, closed(corner))
    for x, y in ((7, 12), (7, 20), (7, 28), (32, 12), (32, 20)):
        dot(image, x, y, "T")
    return image


# What is left to see of it once it is rolled up, painted side out: some cloud, half the sun, the palm, the bow of
# the yacht. The rope goes round it under the yacht.
ROLLED = (
    "wlllllyylyyl",
    "wwlllyyyyyll",
    "lllccyyyyyyy",
    "ccccccyyyycc",
    "cGGcccccyccc",
    "GeeGGccccccw",
    "cGGGeGccwwww",
    "GoGGGeccwuwu",
    "etzeeGcwwwww",
    "ztzccwwwwwww",
    "ztzzwwwuwuwu",
    "ztwwwwwwwwww",
    "LtLwwwwwwwww",
    "L6LLKKKKKKKK",
    "L6LLLCCCCCCC",
    "L6LLLwzwwzwz",
    "L6zLKKKKKKKK",
    "K6KLKKzzKKKK",
    "KKSSKKKKKzzK",
    "SSSSSSKKKKKK",
    "SSZSSSSSSSKK",
    "WWWWWWWWWWWW",
)
ROLL_TOP = 15
MOUTH = (".WWWWWWWWW4.", "WppppppppppW", "4WWWWWWWWW45", "666666666666")
LOOSE = ("4", "W4", "WW4", "WW45", "4W445", "4445.", "5.54.", "...5.")


def _lean(y):
    """How far to the right the roll has gone at a row: a pixel every three."""
    return 9 + (37 - y) // 3


def telon_enrollado(loose=True):
    """24 wide, on the deck: one fat roll round its two sticks, which stand out of its top, leaning a little; the
    last of the cloth has come `loose` at the foot and shows its bare back."""
    image, feet = cell(), cell()
    for x in (3, 7):
        dot(feet, _lean(37) + x, 37, "5")
        dot(feet, _lean(37) + x + 1, 37, "B")
    over(image, closed(feet))
    if loose:
        flap = cell()
        for y, row in enumerate(LOOSE, 30):
            stamp(flap, (row,), _lean(y) + 11, y)
        over(image, closed(flap))
    roll = cell()
    for y, row in enumerate(ROLLED, ROLL_TOP):
        for x, key in enumerate(row):
            if row == ROLLED[-1] and x in (0, 11):
                continue
            for _turn in range((x > 8) + (x == 11)):
                key = FOLD.get(key, key)
            dot(roll, _lean(y) + x, y, key)
    stamp(roll, MOUTH, _lean(ROLL_TOP), ROLL_TOP - 3)
    over(image, closed(roll))
    sticks = cell()
    for x in (3, 7):
        for y in range(8, ROLL_TOP - 1):
            stamp(sticks, ("TB" if y == 8 else "5B",), _lean(y) + x, y)
    closed(sticks)
    # they go down into the mouth, so their line stops where its near lip begins
    rect(sticks, 0, ROLL_TOP - 2, CELL, 2, ".")
    return over(image, sticks)


# ---- the bust of nobody ------------------------------------------------------------------------------

BUSTO = (
    ".........WWWWW........",
    ".......WWWWWWWWE......",
    "......WFWWWWWWWEE.....",
    "......FWWFWWWWWWEF....",
    ".....WFWFWWFWWWWEF....",
    ".....WFWFWFWWWWWEEF...",
    ".....WWWWWFWWWWWEEF...",
    ".WWW.WFFFWWWWFFFEF.E..",
    "WWEEFWWWWWWWWWWWEFWEEF",
    "WEFEFWWEEWWWWEEWEEWEFF",
    "WEFFEWEEEWWWWEEEEEEFFF",
    "WEEFEWaaaWWWEaaaEEWEFF",
    ".WEEEWWWWWWWWEWWEEEFF.",
    "..WEEWEWWWWWWWEWEEEF..",
    "....WWWEWWWWEEEWWEEF..",
    "...WWWWWWWWWEEFWWWEEF.",
    "...WWWWWEFFFFFWWWWEEF.",
    "...WWWEWWWWWWWWEWWEEF.",
    "...WWWEWWaaaaWWEWEEEF.",
    "...WWWWWWEEEEWWWWEEEF.",
    "....WWWWWWWWWWWWEEEF..",
    "....EEWEEEEEEEEEEEFF..",
    "...WWWWWWWWWWWWWEEEFF.",
    "....EWWWWWWWWWWEEEFF..",
    "..WWWFFFFFFFFFFFFEEF..",
    ".WWWWWWWWEEEEEEEEEEFF.",
    "WWWWWWWWWWEEEEEEEEEEFF",
    ".FFFFFFFFFFaaaaaaaaaa.",
    "...WWWWWWWWWEEEEEFF...",
    "...FFFFFFFFFaaaaaaa...",
)
GULL = ("..www..", ".wwwww.", "wwwawwC", "CwwwDwC", ".CwwCwC", "..wC.C.", "..w....", "..C....")


def busto():
    """Plaster, warmer and darker than the toilet: somebody very pleased with himself and nobody at all. Three
    hairs combed over, eyes shut, two big ears, a ball of a nose and two chins. A gull has been by."""
    image = cell()
    put(image, BUSTO)
    put(image, GULL, 10, 0)
    return closed(image)


# ---- the rope ----------------------------------------------------------------------------------------

## Where the rope goes round each thing: the row of the dark line over its first turn (the mattress lies, so its
## turns go over it and this is a column) and the middle of the knot. It holds where it hides least: never the
## bust's face nor its chins, never the hole of the toilet, never the yacht, and on the mattress where a head goes.
TURNS = {"sillon": (22, 19), "bicicleta": (30, 19), "colchon": (24, 28), "taza": (31, 17), "telon_enrollado": (27, 18),
         "busto": (31, 19)}
## One round knot with two short ends: a bow turned every one of them into a present.
KNOT = (".TTT.", "TT5TT", "T5B5T", ".TTT.", ".T.5.", ".5.T.")


def soga(name, thing):
    """The rope laid round `thing`: two turns side by side, the knot before it with its two ends down. Its strands
    are light and its lines dark on every thing, white or cream or red. A turn ends on the thing's own dark line,
    so the rope is closed too and nothing sticks out of what it ties."""
    rope = cell()
    first, middle = TURNS[name]
    if name == "telon_enrollado":
        # round the roll, under the cloth that hangs loose of it
        thing = telon_enrollado(loose=False)
    if name == "colchon":
        for y in range(18, 39):
            strands = "n" + ("5" if y % 4 == 0 else "T") + "n" + ("5" if y % 4 == 2 else "T") + "n"
            stamp(rope, ("nnnnn" if y in (18, 38) else strands,), first - 2, y)
        knot_at = (first - 2, middle)
    else:
        for row, key in enumerate("nTnTn"):
            y = first + row
            for x in range(1, CELL - 1):
                if thing.alpha(x, y):
                    around = ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                    edge = not all(thing.alpha(*near) for near in around)
                    dot(rope, x, y, "n" if edge else "5" if key == "T" and (x + row) % 4 == 0 else key)
        knot_at = (middle - 2, first)
    tie = cell()
    stamp(tie, KNOT, *knot_at)
    return over(rope, closed(tie))


# ---- overboard ---------------------------------------------------------------------------------------

## A thing in the sea: the first wet row of its cell. Its point is the left top corner of column 20 of that row.
WATER = 31
## The last row of each thing's own cell that stays dry.
DRY = {"sillon": 28, "bicicleta": 28, "taza": 33, "telon": 25, "busto": 23}
## Two frames of foam along a water line: broken runs of uneven length.
FOAM = ("wCxwwwCC.xCwwC.CwwwCx.CCwwC.xwwCC.Cw", "CwwC.xCwwwC.CCwx.wwCC.CwwwCx.CCwwC.x")
WAKE = ((".....xCw", "..xwwC..", "wCx.....", "........", ".xCwwC.."), ("......xC", "...xCww.", "xwwC....", "........",
                                                                      "..xCwwC."))
SPRAY = (("w.", ".w", "wC", "Cw"), (".w", "w.", "Cw", "wC"))
## The bowl has water at last, and on the second frame it slops.
BOWL = ((".......", ".........", ".MzxMMMM.", "MLKKKzxLM", ".MLKKKLM."),
        ("..K..M.", ".M.xK....", ".MMxzMMM.", "MLzxKKKLM", ".MLKKKLM."))


## What each looks like whole.
WHOLE = {"sillon": sillon, "bicicleta": bicicleta, "taza": taza, "telon": telon, "busto": busto}


def _in_the_sea(thing, bottom, beat):
    """`thing` over its own dark foot, its last dry row of each column in `bottom`, and the foam along it."""
    out, ends = cell(), sorted(bottom)
    for x in ends:
        side = min(x - ends[0], ends[-1] - x)
        for down in range(1, 5):
            if side >= 2 * (down - 1) + (x * 7 % 3 == 0):
                dot(out, x, bottom[x] + down + 1, "J")
    over(out, thing)
    for x in range(ends[0] - 1, ends[-1] + 2):
        key = FOAM[beat][x % len(FOAM[beat])]
        # a gap shows its wet foot, so that the line is never open to the sea
        dot(out, x, bottom[min(max(x, ends[0]), ends[-1])] + 1, key if key != "." else "M")
    return out


def _slab(beat):
    """The mattress flat on the sea, seen over its near edge, one end up and then the other as the swell goes by."""
    image, bottom = cell(), {}
    top, side = WATER - 12, 2

    def lift(x):
        return round(math.cos((x - 7) / 26 * math.pi + math.pi * beat))
    for v in range(12):
        half = 10 + min(v, 9) * 0.32
        for x in range(round(20 - half), round(20 + half) + 1):
            across = (x - 20) / half
            stripe = min(abs(across - at) for at in (-0.78, -0.39, 0, 0.39, 0.78)) * half < 0.5
            if v >= 12 - side:
                key = "8" if stripe else "S" if v == 12 - side else "Z"
            elif v == 11 - side:
                key = "C" if stripe else "w"
            else:
                key = "9" if stripe else "w" if v == 0 or across < -0.95 else "4" if across > 0.88 else "W"
            y = top + v + lift(x) - 1
            dot(image, x, y, key)
            bottom[x] = max(bottom.get(x, 0), y)
    for v in (3, 7):
        for at in (-0.585, -0.195, 0.195, 0.585):
            x = round(20 + at * (10 + v * 0.32))
            stamp(image, ("D4", "S."), x, top + v + lift(x) - 1)
    closed(image)
    lay(image, SPRING, 3, top - TOP - 6 + beat)
    return image, bottom


def flota(name, beat):
    """A thing that has gone over, on the first or the second frame: a pixel lower, behind a line that stays."""
    if name == "colchon":
        return _in_the_sea(*_slab(beat), beat)
    whole = WHOLE[name]()
    if name == "taza":
        stamp(whole, BOWL[beat], 14, 24)
    dry = cell()
    for y in range(CELL):
        for x in range(CELL):
            row = y + WATER - 1 - DRY[name] + beat
            if whole.alpha(x, y) and 0 <= row < WATER:
                dry.set(x, row, whole.get(x, y))
    wide = [x for x in range(CELL) if whole.alpha(x, DRY[name])]
    out = _in_the_sea(dry, dict.fromkeys(range(wide[0], wide[-1] + 1), WATER - 1), beat)
    if name == "bicicleta":
        # nobody pedals, and there it goes
        stamp(out, WAKE[beat], 0, WATER - 1)
        stamp(out, SPRAY[beat], 30, WATER - 3)
    return out


# ---- the sign ----------------------------------------------------------------------------------------

SIGN = (26, 30)
## Two planks that never met well. Today's cream coat stops where the brush ran dry; past it show yesterday's
## green, the pink of the day before, and the wood.
BOARD = (
    ".TT5T555T5555T555555....",
    "T5mWWWWWWWWWWWWWXXmm5B..",
    "5mmWWWWWWWWWWWWWWWXXm5B.",
    "5XXWWWWWWWWWWWWWWXXXm5..",
    "5XWWWWWWWWWWWWWWWWWWXXB.",
    "5XWWWWWWWWWWWWWWWWWXXmB.",
    "5mXWWWWWWWWWWWWWWWXXXmB.",
    "bBeS444444444444444SeeBb",
    ".5mXWWWWWWWWWWWWWWWWWXXB",
    ".5XXWWWWWWWWWWWWWWWWXXmB",
    ".5XWWWWWWWWWWWWWWWWWWXmB",
    ".5XXWWWWWWWWWWWWWWXXXXmB",
    ".6mXXWWWWWWWWWXWWXXXmmB.",
    ".6mmXXXXWWWXXXXXXXmmm6B.",
    "..BBmmmXXXXXmmmmmmm6BBB.",
    "....BBBBBBBBBBBBBBB.....",
)
## An older trade, one coat down: the scissors show through five of the six. (The barber's own has them on top,
## lying down: standing open they read as the hands of a clock.)
SCISSORS = ("2.....2.", ".2...2..", "..2.2...", "...2....", ".22.22..", "2..2..2.", "2..2..2.", ".22.22..")
ICONS = {
    "sillon": (".rr..........", "r..r......nnn", "r..rr..nnnnn.", ".rrrrnnnn....", "....rnDn.....", ".rrrrnnnn....",
               "r..rr..nnnnn.", "r..r......nnn", ".rr.........."),
    "bicicleta": (".nn.....nn.", "nDn.....nDn", "nDnnnnnnnDn", "nDnddddDnDn", "nDn.....nDn", ".nn.....nn."),
    "colchon": ("bb.........", "bb.........", "bbCCCuuuuub", "bbCCuuuuuub", "bbUUUUUUUUb", "bbbbbbbbbbb", "bb........b",
                "bb........b"),
    "taza": ("..nnn....", "...n.....", "nnnnnnn..", "CssssaDn.", "nnnnnnDn.", ".....nnn.", ".........", "......L..",
             ".....LzL.", ".....LLL."),
    "telon": ("..nnn.....", "nnnnnnnnnn", "nDDCCCDDyn", "nDCuuzCDDn", "nDCuuuCDDn", "nDDCCCDDDn", "nnnnnnnnnn"),
    "busto": ("...nnnnn....", "..nwwWEEnn..", ".nwwWEEEEFn.", ".nWnnEEEEFn.", "nnWWEEFFEFn.", "nwwWEEFFEFn.",
              ".nnWEEEEFFn.", ".nWnEEEEFn..", "..nnWEEFnn..", "...nWEEFn...", ".nnnnnnnnnn.", ".nwWWEEEFFn.",
              ".nnnnnnnnnn."),
}


def cartel(business):
    """A home-made board on a stick, painted over once a business; its stick stands up behind it, askew."""
    image = canvas(*SIGN)
    for y in range(17, 29):
        stamp(image, ("6Bb",), 12, y)
    stamp(image, ("TBb",), 11, 1)
    paint.outline(image, "p")
    board = canvas(*SIGN)
    stamp(board, BOARD, 1, 2)
    if business != "sillon":
        stamp(board, SCISSORS, 3, 8)
    dot(board, 12, 3, "d")
    icon = ICONS[business]
    stamp(board, icon, 13 - len(icon[0]) // 2, 9 - len(icon) // 2)
    # One row down, so that the top of the stick looks over it.
    over(image, paint.outline(board, "p"), 0, 1)
    return image


# ---- the deck, for the boards ------------------------------------------------------------------------

## The deck's centre in a board's panel; the mast and the awning stand 61 px above it.
PANEL = (120, 112)
DECK = (60, 80)
## Felo's thing from the deck's centre, and how far under that point the last row of its cell falls: its line
## closes on the point's own row, 4 px in from the edge of the planks.
POINT = (18, -12)
FOOT_PX = 2
SEATS = ((-24, 3), (24, 3), (-18, -5), (18, -5))
LEAKS = ((8, -8), (24, -8))
## Who uses a thing: their cell of the person's sheet, how far their picture moves off the point where they stand,
## what goes over them, and how long a frame stays.
SITS = ("down", 0, 0, -7)
LIES = ("asleep", 0, 1, -9)
PEDALS = (("side", 1, -3, -17), ("side", 4, -3, -17))
USES = {"sillon": ((SITS, "sillon_delante"),),
        "bicicleta": ((PEDALS[0], "bicicleta_delante_1"), (PEDALS[1], "bicicleta_delante_2")),
        "colchon": ((LIES, "colchon_manta_1"), (LIES, "colchon_manta_2"))}


## How much lower the drops of the leaks hang while somebody uses the thing.
DROP_LOWER = 6
SMALL = letters.build(letters.DEFAULT_LETTERS)[0][1][1]


def hangs(picture):
    """Where the Node2D of a thing's bubble hangs from its point: `SpeechBubble` puts the tip of its tail 12 px over
    its node, and it has to end 2 px over the highest pixel of the picture, in the middle of that row."""
    top = min(y for y in range(CELL) if any(picture.alpha(x, y) for x in range(CELL)))
    row = [x for x in range(CELL) if picture.alpha(x, top)]
    return (row[0] + row[-1] + 1) // 2 - CELL // 2, top - 2 - (CELL - FOOT_PX) + 12


def bubble(image, x, y, text):
    """The game's speech bubble over a node at (x, y)."""
    tip, wide = y - 12, letters.width_of(text, SMALL)
    left, top, high = x - round(wide / 2) - 3, tip - 15, 13
    rect(image, left + 1, top, wide + 4, high, "1")
    rect(image, left, top + 1, wide + 6, high - 2, "1")
    rect(image, left + 1, top + 1, wide + 4, high - 2, "n")
    for row in range(3):
        rect(image, x - 3 + row, tip - 3 + row, 7 - 2 * row, 1, "1")
        rect(image, x - 2 + row, tip - 3 + row, 5 - 2 * row, 1, "n")
    dot(image, x, tip, "1")
    letters.draw(image, text, left + 3, tip - 5, SMALL, paint.RGBA["1"])


def _strip(name, index, width):
    sheet = png.read_png(kit.ART / f"{name}.png")
    return kit.cut(sheet, index * width, 0, width, sheet.height)


def _middle(image, picture, x, y):
    over(image, picture, x - picture.width // 2, y - picture.height // 2)


def posed(sheet, name, frame=0):
    """A pose of the kit's, or somebody lying with their eyes shut."""
    return kit.cut(sheet, 64, 96, 32, 32) if name == "asleep" else kit.pose(sheet, name, frame)


def rider(image, sheet, x, y, pose=("down", 0, 0, 0)):
    """Somebody standing at (x, y): their cell starts 16 px to the left of it and 27 above."""
    name, frame, dx, dy = pose
    over(image, posed(sheet, name, frame), x - 16 + dx, y - 27 + dy)


def crew():
    """Four players nobody mistakes for one another."""
    colours = kit.PLAYERS
    return [kit.person(hair="hair_1", skin=1, cloth=colours["blue"]),
            kit.person("body_woman", 1, "outfit_tee_saya", hair="hair_4", cloth=colours["red"]),
            kit.person(hair="hair_2", skin=0, cloth=colours["yellow"]),
            kit.person("body_woman", 2, "outfit_tee_saya", hair="hair_6", cloth=colours["green"])]


def _drop(image, x, y, lower=0):
    """The drop that asks for a hand at an open leak, 15 px above its jet."""
    drop = canvas(7, 8)
    stamp(drop, ("..c..", ".ccc.", "ccccc", "cWccc", "ccccc", ".ccc."), 1, 1)
    over(image, paint.outline(drop, "n"), x - 3, y - 22 + lower)


def raft(name, sheet, players, frame=0, used=False, tied=False, riders=4, companions=(), sail=0, leaks=(), on=None,
         says="", also=None):
    """The raft at sea with every fitting and Felo's thing (none with name ""), in the order the game draws it: on a
    panel of its own, or `on` a picture with the deck's centre at a point of it. `also(image, x, y)` draws what sits
    on the thing, whose point it is given."""
    image, (cx, cy) = on or (kit.ground("sea", *PANEL), DECK)
    thing_at = (cx + POINT[0] - CELL // 2, cy + POINT[1] + FOOT_PX - CELL)
    fitting = [_strip("structures/raft_fittings", index, 80) for index in range(5)]
    _middle(image, fitting[0], cx, cy - 37)
    over(image, _strip("structures/raft_sail", 4 + sail, 64), cx - 32, cy + 12 - 72)
    _middle(image, fitting[4], cx, cy - 24)
    _middle(image, _strip("structures/raft", 0, 96), cx, cy)
    if name:
        over(image, sheet[name], *thing_at)
    if tied:
        over(image, soga(name, sheet[name]), *thing_at)
    if also:
        also(image, cx + POINT[0], cy + POINT[1])
    _middle(image, fitting[1], cx - 40, cy - 5)
    _middle(image, paint.mirrored(fitting[1]), cx + 40, cy - 5)
    for x in (-26, 26):
        _middle(image, fitting[2], cx + x, cy + 13)
    _middle(image, fitting[3], cx, cy + 20)
    for x, y in leaks:
        over(image, _strip("fx/leak_spurt", 1, 9), cx + x - 4, cy + y - 12)
        _drop(image, cx + x, cy + y)
    over(image, _strip("structures/raft_sail", sail, 64), cx - 32, cy + 12 - 72)
    over(image, _strip("structures/raft_stove", 0, 16), cx - 16 - 8, cy + 14 - 16)
    for who, (x, y) in zip(companions, SEATS):
        rider(image, kit.somebody(who), cx + x, cy + y, ("crouch", 0, 0, 0))
    # Riders sort by where they stand, and the point is behind all four starts.
    if used:
        pose, front = USES[name][frame]
        rider(image, players[0], cx + POINT[0], cy + POINT[1], pose)
        over(image, sheet[front], *thing_at)
        # Whoever stands here for a second hides these drops, and it does not matter; whoever sits would hide them
        # for as long as they sit, so meanwhile the drops go over them, lower down: at their hands they are gloves.
        for x, y in leaks:
            _drop(image, cx + x, cy + y, DROP_LOWER)
    for index in range(1 if used else 0, riders):
        rider(image, players[index], cx - 12 + index * 8, cy)
    if says:
        x, y = hangs(sheet[name])
        bubble(image, cx + POINT[0] + x, cy + POINT[1] + y, says)
    return image


## Where a thing that goes over comes up, from the deck's centre (the east side; the toilet, the cutter's), how fast
## the sea takes it astern, in px a second, and the seconds each of its frames stays.
OVERBOARD = (74, 12)
ASTERN = 35.2
FLOAT_S = 0.6


def adrift(image, name, x, y, seconds):
    """A thing `seconds` after it went over at (x, y): the splash first, and then itself, falling astern."""
    if seconds < 0.2:
        over(image, _strip("sea/salpicon", 2, 48), x - 24, y - 31)
        return
    over(image, flota(name, int(seconds / FLOAT_S) % 2), x - CELL // 2, y + round(ASTERN * seconds) - WATER)


# ---- the beach, for the boards -----------------------------------------------------------------------

def shade(image, x, y, size=(12, 7)):
    """One of the game's own shadows, half clear, under what stands at (x, y)."""
    dark = png.read_png(kit.ART / "shadows" / f"shadow_{size[0]}x{size[1]}.png")
    left, top = x - size[0] // 2, y - 1
    for yy in range(dark.height):
        for xx in range(dark.width):
            r, g, b, a = dark.get(xx, yy)
            if a and 0 <= left + xx < image.width and 0 <= top + yy < image.height:
                under = image.get(left + xx, top + yy)
                mixed = (round(u + (v - u) * a / 255) for u, v in zip(under, (r, g, b)))
                image.set(left + xx, top + yy, (*mixed, 255))


def set_down(image, name, sheet, felo, people, at):
    """Felo with his sign and a thing, and whoever looks on, each on their own point and drawn by their row.
    `at` has the points of felo, sign and thing; `people` is (sheet, x, y, pose) rows."""
    draws = []
    for who, x, y, pose in [(felo, *at["felo"], "down"), *people]:
        shade(image, x, y)
        draws.append((y, kit.pose(who, pose), x - 16, y - 27))
    x, y = at["sign"]
    shade(image, x, y, (6, 3))
    draws.append((y, cartel(name), x - SIGN[0] // 2, y - SIGN[1]))
    x, y = at["thing"]
    shade(image, x, y, (23, 5))
    draws.append((y, sheet[name], x - CELL // 2, y + FOOT_PX - CELL))
    for _row, picture, left, top in sorted(draws, key=lambda draw: draw[0]):
        over(image, picture, left, top)
    return image


# ---- the boards --------------------------------------------------------------------------------------

BUSINESSES = tuple(ICONS)
PEOPLE = kit.SHEETS / "people"
## His shirt, light to dark; the braces, the bow tie and the apron are in their own colours in the sheet.
SHIRT = ("#ffffff", "#cbdbfc", "#9badb7", "#847e87")


def felo():
    return kit.person(outfit="outfit_felo", hair="hair_felo", skin=0, cloth=SHIRT, folder=PEOPLE)


def on_deck(name):
    return "telon_enrollado" if name == "telon" else name


def board_things(sheet):
    """The six beside a person, by day, by night and in fog."""
    things = [sheet[name] for name in BUSINESSES]
    return kit.scaled(kit.stacked([kit.line_up(things, hour=hour, gap=2) for hour in ("day", "night", "fog")]), 5)


def board_ropes(sheet):
    """Each of the six with its rope on, as it goes on the deck, and the mattress after a squall."""
    tied = []
    for name in BUSINESSES:
        image = sheet[on_deck(name)].copy()
        tied.append(over(image, soga(on_deck(name), image)))
    return kit.scaled(kit.line_up(tied + [sheet["colchon_mojado"]], "planks", gap=2, who=""), 5)


def board_felo(man):
    """Felo from every side, those of the game who have a moustache, and his six signs."""
    poses = [kit.pose(man, *pose) for pose in (("down", 0), ("side", 0), ("up", 0), ("side", 2), ("crouch", 0))]
    others = [kit.pose(kit.somebody(who), "down") for who in ("tito", "eusebio", "garrido", "papo")]
    signs = [cartel(name) for name in BUSINESSES]
    return kit.scaled(kit.stacked([kit.line_up(poses + others, who="", gap=2), kit.line_up(signs, gap=8)]), 5)


def board_beach(sheet, man):
    """Felo by his sign with each of the six, and somebody who has come to look."""
    at = {"felo": (64, 82), "sign": (32, 82), "thing": (96, 82)}
    palm = png.read_png(kit.ART / "structures" / "palm.png")
    looker = crew()[0]
    panels = []
    for name in BUSINESSES:
        image = kit.ground("beach", 150, 102)
        over(image, palm, 76 - palm.width // 2, 64 - palm.height)
        set_down(image, name, sheet, man, [(looker, 132, 90, "down")], at)
        panels.append(image)
    return kit.scaled(kit.stacked([kit.side_by_side(panels[:3], 4), kit.side_by_side(panels[3:], 4)]), 3)


def board_deck(sheet):
    """The raft with everything it can have and each of the six tied on it."""
    players, panels = crew(), []
    for index, name in enumerate(BUSINESSES):
        panels.append(raft(on_deck(name), sheet, players, tied=True, companions=("papo", "dayana"), sail=index % 2,
                           leaks=LEAKS if index % 2 else ()))
    return kit.scaled(kit.stacked([kit.side_by_side(panels[:3], 4), kit.side_by_side(panels[3:], 4)]), 4)


def board_loose(sheet):
    """The six not tied, a swell called, one rider at the lashings: what each says over itself."""
    players, panels = crew(), []
    for name in BUSINESSES:
        image = raft(on_deck(name), sheet, players[:1], riders=1, says="¡Sin amarrar!", on=(kit.ground("sea", 134, 144),
                                                                                           (62, 100)))
        panels.append(image)
    return kit.scaled(kit.stacked([kit.side_by_side(panels[:3], 4), kit.side_by_side(panels[3:], 4)]), 3)


def board_overboard(sheet):
    """The six in the sea on both frames, by day and by night, beside a person; and one going over, three times."""
    rows = []
    for frame, hour in ((0, "day"), (1, "day"), (0, "night")):
        row = kit.ground("sea", 276, 42)
        over(row, kit.pose(crew()[0], "down"), 2, 5)
        for index, name in enumerate(BUSINESSES):
            over(row, flota(name, frame), 34 + 40 * index, 1)
        rows.append(kit.scaled(kit.at_hour(row, hour), 5))
    moments = []
    for seconds in (0, 0.5, 2):
        image, (cx, cy) = kit.ground("sea", 172, 180), (70, 84)
        adrift(image, "telon", cx + OVERBOARD[0], cy + OVERBOARD[1], seconds)
        raft("", sheet, crew(), riders=2, on=(image, (cx, cy)))
        moments.append(image)
    return kit.stacked(rows + [kit.scaled(kit.side_by_side(moments, 4), 2)])


def board_hands(sheet):
    """The three used by hand: with everybody aboard, then alone with both frames of each."""
    players, everybody = crew(), []
    for name in USES:
        everybody.append(raft(name, sheet, players, used=True, tied=True, companions=("papo", "dayana"), leaks=LEAKS))
    alone = []
    for name in USES:
        for frame in range(len(USES[name])):
            alone.append(kit.cut(raft(name, sheet, players, frame, True, True, riders=1), 48, 24, 69, 68))
    return kit.scaled(kit.stacked([kit.side_by_side(everybody, 4), kit.side_by_side(alone, 6)]), 4)


# ---- whole screens, over the captures ----------------------------------------------------------------

## Where they stand on the captured crescent: him at the foot of the fourth palm, the thing two tiles from him on his
## row and the sign on his other side, all where no crown covers them; and the player ten tiles away from the thing,
## with the camera.
CRESCENT = {"felo": (376, 584), "sign": (408, 552), "thing": (344, 584)}
PLAYER = (488, 648)
## The captured HUD, piece by piece.
HUD = ((5, 4, 131, 66), (189, 4, 15, 11), (206, 4, 228, 26), (246, 32, 147, 10), (249, 318, 142, 10),
       (151, 329, 338, 29), (491, 327, 46, 10), (491, 339, 63, 10))


def screen(name, sheet, man, island=None):
    island = island or png.read_png(kit.CAPTURES / "sandbar_plain_1.png")
    shot = png.read_png(kit.CAPTURES / "sandbar_plain_1_frame.png")
    left, top = PLAYER[0] - 320, PLAYER[1] - 180
    view = kit.cut(island, left, top, 640, 360)
    at = {who: (x - left, y - top) for who, (x, y) in CRESCENT.items()}
    looker = kit.person(hair="hair_0", skin=2, cloth=kit.PLAYERS["blue"])
    set_down(view, name, sheet, man, [(looker, 320, 180, "up")], at)
    for x, y, width, height in HUD:
        over(view, kit.cut(shot, x, y, width, height), x, y)
    return view


## Where the captured crossing has its raft, what is wiped to lay ours there (its sea repeats every 64 px), and its
## HUD keeps: the box is under all of it.
RAFT_AT = (320, 184)
WIPED = (256, 112, 160, 120)


def screen_at_sea(sheet):
    """Four aboard with one in the chair, two companions, every fitting and two leaks, at the game's own size."""
    view = png.read_png(kit.CAPTURES / "sea_leak.png")
    x, y, width, height = WIPED
    over(view, kit.cut(view, x - 192, y, width, height), x, y)
    return raft("sillon", sheet, crew(), used=True, tied=True, companions=("papo", "dayana"), leaks=LEAKS,
                on=(view, RAFT_AT))


## The night's HUD of the two screens with the cutter: which capture, and the piece of it.
NIGHT_HUD = (("night/coast_cay_plain_2_frame", ((5, 4, 131, 56), (189, 4, 15, 11), (206, 4, 228, 26))),
             ("sea_leak", ((4, 62, 132, 22), (260, 32, 120, 10), (220, 68, 200, 12), (276, 318, 88, 10),
                           (151, 329, 338, 29), (491, 327, 46, 10), (491, 339, 63, 10))))
## The cutter's cell, its lens in it, and the row of it where the water comes to.
CUTTER, LENS, CUTTER_WATER = (160, 96), (112, 13), 86


def lit(image, share, box, key):
    """The searchlight's own colours, laid half clear over whatever is there; `box` gives a row its ends."""
    light = paint.RGBA[key]
    for y in range(image.height):
        for x in range(*box(y)):
            if 0 <= x < image.width:
                under = image.get(x, y)
                image.set(x, y, tuple(round(u + (v - u) * share) for u, v in zip(under[:3], light)) + (255,))


def dark(image, lights):
    """The moonlit dark of a night at sea, .45 of black away from `lights` (x, y, radius), in the game's three steps
    over the last 24 px of each."""
    for y in range(image.height):
        for x in range(image.width):
            clear = max(min(1.0, max(0.0, (r - math.hypot(x - lx, y - ly)) / 24)) for lx, ly, r in lights)
            share = 0.45 * (1 - math.ceil(clear * 3) / 3)
            if share:
                r, g, b, a = image.get(x, y)
                image.set(x, y, (round(r * (1 - share)), round(g * (1 - share)), round(b * (1 - share) + 8 * share), a))


def screen_with_cutter(sheet, name, line):
    """By night, the cutter to the west: the toilet thrown over for it a second ago, both going astern together with
    the light on it; or the backdrop unrolled in the light, and the captain waved on. Drawn in the game's order: what
    floats, the light over it, the ship, and the raft over all."""
    view, (cx, cy) = kit.ground("sea", 640, 360), RAFT_AT
    gone = name == "taza"
    slip = round(ASTERN * 0.7) if gone else 0
    left, top = (102, cy - 22 - 8 - CUTTER_WATER + slip) if gone else (64, cy - 55 - CUTTER_WATER)
    lane = cx - OVERBOARD[0] if gone else cx
    if gone:
        adrift(view, name, lane, cy + OVERBOARD[1], 0.7)
    lens, water = (left + LENS[0], top + LENS[1]), top + CUTTER_WATER

    def beam(half):
        def ends(y):
            if y < lens[1]:
                return 0, 0
            share = min(1.0, (y - lens[1]) / (water - lens[1]))
            return (round(lens[0] + (lane - half - lens[0]) * share), round(lens[0] + (lane + half - lens[0]) * share))
        return ends
    lit(view, 0.26, beam(24), "C")
    lit(view, 0.35, beam(1), "y")
    ship = kit.cut(png.read_png(kit.ART / "creatures" / "cutter.png"), 0, 0, *CUTTER)
    rect(ship, 0, CUTTER_WATER, CUTTER[0], CUTTER[1] - CUTTER_WATER, ".")
    over(view, ship, left, top)
    for x in range(left + 6, left + 140):
        dot(view, x, top + CUTTER_WATER, FOAM[0][x % 36] if FOAM[0][x % 36] != "." else "z")
    raft("" if gone else name, sheet, crew(), companions=("papo", "dayana"), on=(view, RAFT_AT))
    view = kit.at_hour(view, "night")
    dark(view, [(cx, cy, 96), (left + CUTTER[0] // 2, top + CUTTER[1] // 2, math.hypot(*CUTTER) / 2)]
         + [(lane, y, 32) for y in range(water, 361, 20)])
    for capture, pieces in NIGHT_HUD:
        shot = png.read_png(kit.CAPTURES / f"{capture}.png")
        for x, y, width, height in pieces:
            over(view, kit.cut(shot, x, y, width, height), x, y)
    wide = max(letters.width_of(row, SMALL) for row in line)
    rect(view, 320 - wide // 2 - 3, 82, wide + 6, 10 * len(line), "n")
    for index, row in enumerate(line):
        letters.draw(view, row, 320 - letters.width_of(row, SMALL) // 2, 90 + index * 10, SMALL, paint.RGBA["1"])
    return view


def looks(things, businesses, afloat):
    """What tareco_frames.tres names, for balsa.frames_file: each thing by its cell's name, the two cells of a pair as
    one look of two frames, then its rope (<business>_soga) and it in the sea (<thing>_mar)."""
    beats = {"bicicleta_delante": 1 / PEDAL_S, "colchon_manta": NAP_FPS}
    cells = {}
    for index, name in enumerate(things):
        look = name[:-2] if name[-2:] in ("_1", "_2") else name
        cells.setdefault(look, []).append((index * CELL, 0, CELL, CELL))
    found = [(look, "tareco", at, beats.get(look, 1.0)) for look, at in cells.items()]
    found += [(f"{name}_soga", "tareco_soga", [(index * CELL, 0, CELL, CELL)], 1.0)
              for index, name in enumerate(businesses)]
    return found + [(f"{name}_mar", "tareco_flota", [((index * 2 + beat) * CELL, 0, CELL, CELL) for beat in (0, 1)],
                     1 / FLOAT_S) for index, name in enumerate(afloat)]


def data_files():
    """What goes beside the parts and in scenes/npc/looks, and what names the sheets, ready to copy."""
    import balsa
    import merengue
    folder = kit.OUT / "data"
    folder.mkdir(parents=True, exist_ok=True)
    for name, text in (
            ("tareco_frames.tres", balsa.frames_file(looks(THINGS, BUSINESSES, BUSINESSES))),
            ("tareco_frames_ocho.tres", balsa.frames_file(looks(
                THINGS + merengue.THINGS, BUSINESSES + merengue.BUSINESSES, BUSINESSES + merengue.AFLOAT))),
            ("cartel_felo.txt", balsa.signs_text("cartel_felo", SIGN, [f"cartel_{name}" for name in BUSINESSES],
                                                 "Felo's six signs, with felo-y-el-tareco.")),
            ("cartel_felo_dos.txt", balsa.signs_text(
                "cartel_felo", SIGN, [f"cartel_{name}" for name in merengue.BUSINESSES],
                "The two signs more of el-frio-y-el-merengue.", len(BUSINESSES)))):
        (folder / name).write_text(text, encoding="utf-8", newline="\n")
    for part, layer, spanish, english in (("hair_felo", 2, "Raya al medio y bigote de manubrio",
                                           "Middle parting and handlebar moustache"),
                                          ("outfit_felo", 1, "Delantal, tirantes y lacito",
                                           "Apron, braces and bow tie")):
        text = "\n".join([
            '[gd_resource type="Resource" script_class="LookPart" format=3]', "",
            '[ext_resource type="Script" path="res://scripts/art/look_part.gd" id="1_part"]',
            f'[ext_resource type="Texture2D" path="res://assets/art/characters/parts/{part}.png" id="2_sheet"]', "",
            "[resource]", 'script = ExtResource("1_part")', f'id = &"{part}"', f'name_es = "{spanish}"',
            f'name_en = "{english}"', f"layer = {layer}", 'sheet = ExtResource("2_sheet")', ""])
        (PEOPLE / f"{part}.tres").write_text(text, encoding="utf-8", newline="\n")
    ramp = []
    for colour in SHIRT:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(colour)[:3]] + ["1"]
    look = "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        '[sub_resource type="Resource" id="Look_felo"]', 'script = ExtResource("2_player_look")', 'id = &"felo"',
        'body_id = &"body_man"', "skin_row = 0", 'outfit_id = &"outfit_felo"', 'hair_id = &"hair_felo"', "",
        "[resource]", 'script = ExtResource("1_look")', 'look = SubResource("Look_felo")',
        f"clothing = PackedColorArray({', '.join(ramp)})", ""])
    (folder / "felo.tres").write_text(look, encoding="utf-8", newline="\n")


def main():
    pictures = (sillon(), bicicleta(), colchon(), taza(), telon(), busto(), telon_enrollado(), sillon_delante(),
                bicicleta_delante(0), bicicleta_delante(1), manta(0), manta(1), colchon_mojado())
    sheet = dict(zip(THINGS, pictures))
    ropes = [soga(on_deck(name), sheet[on_deck(name)]) for name in BUSINESSES]
    signs = [cartel(name) for name in BUSINESSES]
    floats = [flota(name, frame) for name in BUSINESSES for frame in (0, 1)]
    kit.recipe_parts(kit.HERE / "people_felo.json", PEOPLE)
    # A sheet has one painter: the fridge and the cake go after the six, so that no number of theirs moves.
    import merengue
    kit.write(kit.side_by_side([*pictures, *merengue.cells()]), "tareco")
    kit.write(kit.side_by_side(ropes + merengue.ropes()), "tareco_soga")
    kit.write(kit.side_by_side(floats + merengue.floats()), "tareco_flota")
    kit.write(kit.side_by_side(signs + merengue.signs()), "cartel_felo")
    data_files()
    man = felo()
    boards = {"felo_cosas": board_things(sheet), "felo_sogas": board_ropes(sheet), "felo_quien": board_felo(man),
              "felo_playa": board_beach(sheet, man), "felo_balsa": board_deck(sheet),
              "felo_a_mano": board_hands(sheet), "felo_sin_amarrar": board_loose(sheet),
              "felo_al_agua": board_overboard(sheet)}
    boards["felo_pantalla"] = kit.scaled(screen("sillon", sheet, man), 2)
    boards["felo_pantalla_mar"] = kit.scaled(screen_at_sea(sheet), 2)
    boards["felo_pantalla_taza"] = kit.scaled(screen_with_cutter(sheet, "taza", (
        "Objeto blanco en el agua. ¿Eso es una...?", "Recójanla, que está nueva.")), 2)
    boards["felo_pantalla_yate"] = kit.scaled(screen_with_cutter(sheet, "telon", (
        "¡Adelante, capitán! ¡Bonito yate!",)), 2)
    near = [kit.cut(screen(name, sheet, man), 140, 46, 200, 146) for name in BUSINESSES]
    boards["felo_a_diez_pasos"] = kit.scaled(
        kit.stacked([kit.side_by_side(near[:3], 4), kit.side_by_side(near[3:], 4)]), 2)
    for name, board in boards.items():
        kit.write(board, name, kit.BOARDS)
    found = []
    # The water the pump throws has no line, as no water has, nor the strip of mattress over the blanket, which lies
    # on the mattress itself.
    bare = {"bicicleta_": ("c", "z", "w"), "colchon_ma": ("w", "W", "9")}
    for name, picture in sheet.items():
        found += kit.problems(picture, ("n",), name, bare.get(name[:10], ()))
    for name, picture in zip(BUSINESSES, ropes):
        found += kit.problems(picture, ("n",), f"soga {name}")
    for index, picture in enumerate(floats):
        # The sea closes it from below: foam, the wake and the dark of its foot have no line.
        found += kit.problems(picture, ("n",), f"flota {BUSINESSES[index // 2]}", ("w", "C", "x", "M", "J"))
    for name, picture in zip(BUSINESSES, signs):
        found += kit.problems(picture, ("p",), f"cartel {name}")
    for row in range(4):
        for column in range(10):
            found += kit.problems(kit.cut(man, column * 32, row * 32, 32, 32), ("k",), f"felo {column},{row}")
    print("\n".join(found) or "felo: no problems", file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
