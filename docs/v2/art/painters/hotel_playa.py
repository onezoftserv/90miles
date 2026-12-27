"""Paints the beach of v2's hotel and what one can lay a hand on there (docs/v2/art/hotel-playa.md): umbrellas, lounge
chairs and their towels, the pedal boats and number seven's hook, the clothesline, the tap, the lifeguard's chair, the
hotel's signs, and the looks of what can be taken with the place each leaves empty.

Usage: python3 -I docs/v2/art/painters/hotel_playa.py [board ...]     (no name: every sheet and every board)
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, ellipse, key_at, line, noise, outline, over, rect, stamp  # noqa: E402

# The hotel's paint. Turquoise, dark to light; coral that has faded; white.
SHADE, TURQ, LIT = "L", "N", "X"
CORAL = "R"

_kept = {}


def once(paint):
    """Everything here is painted once a run: the whole-screen boards of six painters ask for it many times."""
    def kept(*args):
        key = (paint.__name__,) + args
        if key not in _kept:
            _kept[key] = paint(*args)
        return _kept[key]
    kept.__name__ = paint.__name__
    return kept


def lined(rows, key, width=0, height=0, x=1, y=1):
    """Hand-set rows with a closed line of `key` grown round them."""
    image = canvas(width or max(map(len, rows)) + 2, height or len(rows) + 2)
    stamp(image, rows, x, y)
    return outline(image, key)


# --- what can be taken: the beach umbrella folded round its pole ------------------------------------------------------
# A cell is 14x40; the pole goes into the sand at the bottom between columns 6 and 7. The cloth widens all the way down
# to its hem and the tie hardly pinches it: widest near its top, with a waist, it is a spear.

FOLDED = (
    "...kkkk...",
    "...kT6k...",
    "...k56k...",
    "..kwXNCk..",
    "..kwXNCk..",
    "..kwXNCk..",
    ".kwwXNCk..",
    ".kwwXNCXk.",
    ".kwwXNCXk.",
    ".kwwXNCXk.",
    ".kwXNwCXk.",
    ".kwXNwCXk.",
    "kwwXNwCXk.",
    "kwwXNwCXNk",
    "kwwXNwCXNk",
    "kwwXNwCXNk",
    ".kRRRRRrk.",
    ".kRRkRrrk.",
    "kwwXkRCXNk",
    "kwwXNkCXNk",
    "kwwXNwCXNk",
    "kwCXNwCXLk",
    "kCkXNkCXkk",
    ".k.kNkkLk.",
    "...kkkkk..",
    "...kT6k...",
    "...kT6k...",
    "...k5Bk...",
    "...kT6k...",
    "...kT6k...",
    "...kT6k...",
    "...k5Bk...",
    "...kT6k...",
    "...k56k...",
    "...k5Bk...",
    "..WkkkkZ..",
    ".WSSSSSZ6.",
)


@once
def umbrella_folded():
    image = canvas(14, 40)
    stamp(image, FOLDED, 2, 40 - len(FOLDED))
    return image


# --- the thatched umbrella --------------------------------------------------------------------------------------------

GUANO = (42, 45)
## The place of the shade is three pixels west of the pole, so that whoever sits there is beside it.
GUANO_AT = (17, 43)


@once
def umbrella_thatched(part):
    """`part` "roof" or "pole", both in the same cell."""
    image = canvas(GUANO[0], GUANO[1] - 1)
    if part == "pole":
        for y in range(16, 42):
            for x, key in enumerate("t6B" if y < 30 else "wCs"):
                dot(image, 19 + x, y, key)
        rect(image, 19, 30, 3, 2, TURQ)
        dot(image, 21, 30, SHADE)
        dot(image, 21, 31, SHADE)
        outline(image, "p")
        stamp(image, ("..WWWWWZ..", ".WSSSSSZ6."), 15, 42)
        return over(canvas(*GUANO), image, 0, 1)
    layer = 6
    for y in range(3, 24):
        share = (y - 3) / 20
        half = 2.5 + 16 * share ** 0.85
        for x in range(math.floor(20.5 - half), math.ceil(20.5 + half)):
            hang = int(noise(x, (y - 3) // layer, 21) * 3)
            at = (y - 3 + hang) % layer
            strand = noise(x, (y - 3 + hang) // layer, 22)
            if at == 0 and y > 5:
                key = "B"
            elif at == 1 and y > 5:
                key = "h"
            elif at >= layer - 2:
                key = "S" if strand > 0.55 else "t"
            else:
                key = "t" if strand > 0.5 else "6"
            side = (x - 20.5) / half
            if side > 0.55:
                key = {"S": "t", "t": "6", "6": "h", "h": "B"}.get(key, key)
            elif side < -0.5 and key == "6":
                key = "t"
            dot(image, x, y, key)
    for x in range(3, 39):
        drop = int(noise(x, 9, 24) * 4)
        for d in range(drop):
            dot(image, x, 24 + d, "6hhB"[d])
    stamp(image, ("t.S.6", ".tS6.", ".NNL.", "tSt6B"), 18, 0)
    return outline(over(canvas(*GUANO), image, 0, 1), "p")


# --- the pedal boats, and number seven --------------------------------------------------------------------------------
# A boat's cell is 56x44: its place is column 24, row 32, its bow to the beach, on the left, and with it go
# the post on the sand, the rope and the round plate every boat of the hotel has.

BOAT = (56, 44)
BOAT_AT = (24, 32)
SWAN = 2
## The column of the bow in the cell: from it the hull is 30 wide.
BOW = 20
DIGITS = {
    1: (".RR..", "RRR..", ".RR..", ".RR..", ".RR..", ".RR..", "RRRR."),
    2: ("RRRR.", "...RR", "...RR", ".RRR.", "RR...", "RR...", "RRRRR"),
    3: ("RRRR.", "...RR", "...RR", ".RRR.", "...RR", "...RR", "RRRR."),
    4: ("RR.RR", "RR.RR", "RR.RR", "RRRRR", "...RR", "...RR", "...RR"),
    5: ("RRRRR", "RR...", "RRRR.", "...RR", "...RR", "...RR", "RRRR."),
    6: (".RRR.", "RR...", "RRRR.", "RR.RR", "RR.RR", "RR.RR", ".RRR."),
    7: ("RRRRR", "...RR", "...RR", "..RR.", "..RR.", ".RR..", ".RR.."),
}
PLATE = (
    "...nnnnn...",
    ".nnwwwwwnn.",
    ".nwwwwwwwn.",
    "nwwwwwwwwwn",
    "nwwwwwwwwCn",
    "nwwwwwwwwCn",
    "nwwwwwwwwCn",
    "nwwwwwwwCCn",
    ".nwwwwwCCn.",
    ".nnCCCCCnn.",
    "...nnnnn...",
)
HULL = (
    "....wwwwwwwwwwwwwwwwwwwwwww...",
    "..wwCCCCCCCCCCCCCCCCCCCCCCwC..",
    ".wwCssssssssssssssssssssssCwC.",
    "wwwwwwwwwwwwwwwwwwwwwwwwwwwwwC",
    "wwwwwwwwwwwwwwwwwwwwwwwwwwwCCC",
    "wXXXXXXXXXXXXXXXXXXXXXXXXXXNNL",
    ".wwwwwwwwwwwwwwwwwwwwwwwwCCCs.",
    ".wwwwwwwwwwwwwwwwwwwwwwwCCCCs.",
    "..CCCCCCCCCCCCCCCCCCCCCCCsss..",
)
SEAT = (
    ".....XXN",
    ".....XNN",
    ".....XNL",
    ".....XNL",
    "XXXXXXNL",
    "NNNNNLLL",
)
PEDALS = (
    "..RR.",
    ".sd..",
    ".ds..",
    "RR...",
)
WHEEL = (
    "...wwww...",
    ".wwwwwwwC.",
    "wwwwwwwwCC",
    "XXXXXXXXNL",
    "wwwwwwwCCs",
    "wwwwwwwCCs",
)
NECK = (
    "...wwww...",
    "..wwwwwC..",
    ".wwnwwwC..",
    "oowwwwwC..",
    "..owwwCC..",
    "....wwwC..",
    ".....wwC..",
    "....wwwC..",
    "...wwwC...",
    "..wwwCC...",
    ".wwwwwCC..",
    ".wwwwwwC..",
    ".wwwwwwCC.",
)
POST = (
    ".NN.",
    "XNNL",
    ".wC.",
    ".wC.",
    ".wC.",
    ".wC.",
    ".wC.",
    ".wC.",
    ".wC.",
    ".ws.",
)


def _post(image, x, foot):
    """The mooring post of the row, the same for all seven: white, capped, an iron hook on its beach side."""
    piece = canvas(image.width, image.height)
    stamp(piece, POST, x, foot - len(POST))
    over(image, outline(piece, "n"))


def _rope(image, points, sag=2):
    (x0, y0), (x1, y1) = points
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    row = [(round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps + sag * math.sin(math.pi * i / steps)))
           for i in range(steps + 1)]
    for x, y in row:
        if key_at(image, x, y + 1) == ".":
            dot(image, x, y + 1, "a")
    for index, (x, y) in enumerate(row):
        dot(image, x, y, "w" if index % 4 else TURQ)


def number(digit):
    image = canvas(11, 11)
    stamp(image, PLATE, 0, 0)
    stamp(image, DIGITS[digit], 3, 2)
    return image


def _laid(image, rows, x, y, key="n"):
    piece = canvas(image.width, image.height)
    stamp(piece, rows, x, y)
    over(image, outline(piece, key))


@once
def pedal_boat(digit, frame=0):
    """One of the six, afloat: `frame` 0 lies, 1 lifts a pixel, 2 comes down with the ring of light wide."""
    image = canvas(*BOAT)
    up = 1 if frame == 1 else 0
    boat = canvas(*BOAT)
    y = 26 - up
    piece = canvas(*BOAT)
    stamp(piece, HULL, BOW, y)
    over(boat, outline(piece, "n"))
    _laid(boat, WHEEL, BOW + 20, y - 4)
    _laid(boat, SEAT, BOW + 7, y - 6)
    _laid(boat, PEDALS, BOW + 8, y - 1)
    _laid(boat, SEAT, BOW + 13, y - 2)
    if digit == SWAN:
        _laid(boat, NECK, BOW, y - 13)
    over(boat, number(digit), BOW - 1, y - 1)
    for x in range(BOAT[0]):
        for yy in range(36 - up, BOAT[1]):
            dot(boat, x, yy, ".")
    over(image, boat)
    _post(image, 4, 37)
    _rope(image, ((8, 29), (BOW, y + 3)), 2)
    # the sea holds its after half; the bow is on the sand
    wide = (1, 0, 2)[frame]
    for x in range(BOW + 9 - wide, BOW + 29 + wide):
        dot(image, x, 35, "z" if (x + frame) % 7 else "w")
    for x in range(BOW + 12 - wide, BOW + 19):
        dot(image, x, 37, "x")
    for x in range(BOW + 22, BOW + 28 + wide):
        dot(image, x, 37, "x")
    return image


# --- the lounge chairs and their towels -------------------------------------------------------------------------------
# A cell is 42x34 and its place column 15, row 28: the chair lies along the beach, its foot to the west and its back up
# at the east end. One sheet has the eight chairs in the map's order, the other the towel of each, to be laid on it at
# the same corner.

LOUNGER = (42, 34)
LOUNGER_AT = (15, 28)
HINGE = 24
SEAT_ROWS = (15, 21)
DEEP = SEAT_ROWS[1] - SEAT_ROWS[0] + 1
## Where somebody lies on it: how far from the chair's place their own is (column 16, row 27 of their 32x32 cell, as
## when they stand). The cell is the third of row 3, the one with its eyes shut, its head to the east.
LIE_AT = (5, -11)
CHAIRS = 8
DOREEN = 2


def _rise(x):
    """How far the chair's top has risen at column `x`: flat to the hinge, then up at one for one."""
    return max(0, x - HINGE)


@once
def lounger(index=0):
    image = canvas(*LOUNGER)
    legs = canvas(*LOUNGER)
    for x, top in ((7, 23), (21, 23)):
        rect(legs, x, top, 1, 6, "w")
        rect(legs, x + 1, top, 1, 6, "s")
    # the prop that holds the back up, and the wheel at that end
    line(legs, 31, 15, 27, 27, "s")
    line(legs, 32, 15, 28, 27, "a")
    over(image, outline(legs, "n"))
    top = canvas(*LOUNGER)
    for x in range(5, 35):
        rise = _rise(x)
        first, last = SEAT_ROWS[0] - rise, SEAT_ROWS[1] - rise
        for y in range(first, last + 1):
            key = "wCw"[(x - 7) % 3] if (x - 7) % 3 else TURQ
            if (x - 7) // 3 % 2:
                key = {TURQ: "w"}.get(key, key)
            if index == 7 and x in (19, 20, 21):
                key = "."
            dot(top, x, y, key)
        dot(top, x, first, "w")
        dot(top, x, last, "w")
        dot(top, x, last + 1, "C" if x <= HINGE else "s")
    for x in (5, 6):
        rect(top, x, SEAT_ROWS[0], 1, DEEP, "w")
    over(image, outline(top, "n"))
    head = canvas(*LOUNGER)
    stamp(head, ("..XX.", ".XNNL", "XNNLL", "XNNLL", "XNNLL", "XNNLL", "XNLL.", ".LL.."), 30, SEAT_ROWS[0] - 9)
    over(image, outline(head, "n"))
    leaves(image, index)
    return image


BOOK = (
    "rRRRRRRR",
    "rRzzyzzR",
    "rRzyyyzR",
    "rRNNNNNR",
    "rRRRRRRR",
    "rwCwwCwC",
    ".wwCwwCs",
)
GLASSES = (
    "nnn.nnn",
    "nUnnnUn",
    "nnn.nnn",
)
BAG = (
    "...tttt...",
    "..t....t..",
    ".t......t.",
    ".t......t.",
    "tSSSSSSSt6",
    "tttttttt66",
    "NXNNXNNXLL",
    "tSt6tSt666",
    "St6tSt6t66",
    ".tttttt66.",
)
SLIPPERS = (
    "RRR.RRR",
    "RwR.RwR",
    "wRw.wRw",
    "RRr.RRr",
    "Rrr.Rrr",
)
## What lies on each chair besides its towel, and stays on it when the towel is gone.
KEEPS = {0: (BOOK, 11, 14), 3: (GLASSES, 13, 17), 5: (SLIPPERS, 12, 27), 7: (BAG, 22, 9)}


def leaves(image, index):
    if index in KEEPS:
        rows, x, y = KEEPS[index]
        piece = canvas(image.width, image.height)
        stamp(piece, rows, x, y)
        over(image, piece if rows is GLASSES else outline(piece, "p"))


def _weave(pattern, along, across, long):
    """One pixel of a towel: `along` from its foot end, `across` from its far edge, `long` its length."""
    end = min(along, long - 1 - along)
    if pattern == "bands":
        return {2: CORAL, 4: TURQ, 5: TURQ, 6: TURQ}.get(end, "w")
    if pattern == "stripes":
        return (LIT, TURQ, TURQ, "w", "w", "w")[along % 6]
    return "w" if across in (3, 4) else (LIT if across < 3 else TURQ)


def _spread(image, pattern, first, last, hang, askew=0):
    """A towel laid over the chair from column `first` to `last`, `hang` rows down its near side."""
    for x in range(first, last + 1):
        rise, along = _rise(x), x - first
        drop = hang + (askew * along) // (last - first)
        for step in range(DEEP + drop):
            y = SEAT_ROWS[0] - rise + step
            key = _weave(pattern, along, step, last - first + 1)
            if step >= DEEP:
                key = {"w": "C", LIT: TURQ, TURQ: SHADE, CORAL: "r"}[key]
                if step == DEEP + drop - 1:
                    key = {"C": "s", TURQ: SHADE, SHADE: SHADE, "r": "r"}[key]
            dot(image, x, y, key)


@once
def towel(index=0):
    image = canvas(*LOUNGER)
    if index in (0, DOREEN, 3, 5, 6):
        pattern, first, last, hang, askew = {
            0: ("bands", 8, 31, 2, 0), DOREEN: ("stripes", 7, 31, 3, 0), 3: ("stripes", 8, 30, 3, 0),
            5: ("long", 7, 31, 2, 0), 6: ("bands", 7, 28, 1, 4)}[index]
        _spread(image, pattern, first, last, hang, askew)
    elif index == 4:
        _spread(image, "long", 25, 33, 8)
    else:
        rows = FOLDS[index]
        stamp(image, rows, 8 if index == 1 else 7, 13)
    outline(image, "k")
    if index == 4:
        for x in (26, 32):
            stamp(image, ("kkk", "kRk", "kRk", "krk", "kkk"), x - 1, SEAT_ROWS[0] - _rise(x) - 2)
    if index not in (5, 7):  # the slippers are on the sand, and the bag beside the towel
        leaves(image, index)
    return image


FOLDS = {
    1: ("..wwwwwwwww", ".wwwwwwwwwC", "wwwwwwwwwCC", "XXXXXXXXXNL", "wwwwwwwwwCs", "XXXXXXXXXNL", "wwwwwwwwwCs",
        "wwwwwwwwwCs"),
    7: ("..wwwwwwwwww", ".wwwwwwwwwwC", "wwwwwwwwwwCC", "wwwwwwwwwwCs", "NNNNNNNNNNLs", "wwwwwwwwwwCs", "NNNNNNNNNNLs",
        "CCCCCCCCCCss"),
}


# --- whoever lies on a chair ------------------------------------------------------------------------------------------
# The cell of a player who lies is the game's DEAD one (player_pose.gd): the head is upright, cut flat under the mouth and
# two pixels apart from the shirt. On a chair two towels go over it: one rolled under the head, that rises at both ends
# round the jaw, and one spread on the chest, down over the side of the chair. They close both cuts, and say that somebody
# has made themselves comfortable. The roll's inner line lies on the jaw's own, pixel for pixel, so the
# round of the face is seen, also of a brown head under brown hair. Both are one picture, 23x18.

ROLL = (
    ".kk............kk.",
    "kwk............kCk",
    "kwwk..........kwCk",
    "kwwwk........kwwCk",
    "kwNwk........kwNCk",
    "kwNwwkkkkkkkkwwNCk",
    "kwNwwwwwwwwwwwwNCk",
    "kCNwwwwwwwwwwCCNsk",
    ".kCNCCCCCCCCCCNsk.",
    "..kkkkkkkkkkkkkk..",
)
ON_CHEST = (
    "..kkkkk.",
    ".kwwwwwk",
    ".kwwwwCk",
    "kwwwwwCk",
    "kwwwwCCk",
    "kwwwwwCk",
    "kwwwwwCk",
    "kwwCwwCk",
    "kwwCwwCk",
    "kXXNXXNk",
    "kwwCwwCk",
    "kNNLNNLk",
    "kwwCwwCk",
    "kwCCwCsk",
    "kCskCssk",
    ".kk.kkk.",
)
## The top left of the two in the 32x32 cell of whoever lies there.
ROLL_AT = (7, 17)


@once
def towels_of_sleep():
    image = canvas(23, 18)
    stamp(image, ON_CHEST, 0, 0)
    stamp(image, ROLL, 5, 8)
    return image


def asleep(figure):
    """The cell of somebody who lies on a chair, out of their whole sheet: its place in it is `FEET`, which goes
    `LIE_AT` from the chair's. The roll goes three pixels under their cell, so the picture is taller than it."""
    return over(over(canvas(32, 38), kit.cut(figure, 64, 96, 32, 32)), towels_of_sleep(), *ROLL_AT)


# --- the lifeguard's chair --------------------------------------------------------------------------------------------
# A cell is 26x48 and its place column 13, row 43.

TOWER = (26, 48)
TOWER_AT = (13, 43)
## Where he sits: the middle of the seat's front edge, from the chair's place. His thighs begin there; his feet reach
## the second rung.
SEAT_AT = (0, -21)


@once
def lifeguard_chair(kept=False):
    """High, white, with its ladder, and nobody on it; `kept` with the towel that keeps his place while he is off."""
    image = canvas(*TOWER)
    back = canvas(*TOWER)
    # the far legs, seen between the near ones
    for step in range(20):
        dot(back, 7 - step // 10, 24 + step, "s")
        dot(back, 18 + step // 10, 24 + step, "a")
    over(image, outline(back, "n"))
    # the back: a turquoise head board over three slats
    piece = canvas(*TOWER)
    rect(piece, 6, 2, 14, 4, TURQ)
    rect(piece, 6, 2, 14, 1, LIT)
    rect(piece, 19, 3, 1, 3, SHADE)
    for x, key in ((6, "w"), (7, "C"), (18, "w"), (19, "s")):
        rect(piece, x, 6, 1, 15, key)
    for y in (8, 12, 16):
        rect(piece, 8, y, 10, 3, "w")
        rect(piece, 8, y + 2, 10, 1, "C")
    over(image, outline(piece, "n"))
    # the seat and its arms
    seat = canvas(*TOWER)
    rect(seat, 4, 20, 18, 3, "w")
    rect(seat, 4, 22, 18, 2, "C")
    rect(seat, 21, 20, 1, 4, "s")
    for x in (4, 20):
        rect(seat, x, 14, 2, 6, "w")
        rect(seat, x + 1, 15, 1, 5, "s")
        rect(seat, x - 1, 13, 4, 1, "w")
    over(image, outline(seat, "n"))
    # the near legs, splayed, with the rungs of the ladder between them
    legs = canvas(*TOWER)
    for step in range(22):
        left, right = 5 - step // 7, 19 + step // 7
        for x, key in ((left, "w"), (left + 1, "C"), (right, "w"), (right + 1, "s")):
            dot(legs, x, 25 + step, key)
    for y in (29, 35, 41):
        step = (y - 25) // 7
        rect(legs, 7 - step, y, 12 + 2 * step, 1, "w")
        rect(legs, 7 - step, y + 1, 12 + 2 * step, 1, "s")
    over(image, outline(legs, "n"))
    if kept:
        cloth = canvas(*TOWER)
        rect(cloth, 8, 17, 10, 3, "w")
        rect(cloth, 8, 20, 10, 6, "w")
        rect(cloth, 8, 20, 10, 1, "C")
        rect(cloth, 8, 22, 10, 2, TURQ)
        rect(cloth, 8, 24, 10, 1, CORAL)
        rect(cloth, 17, 20, 1, 6, "C")
        over(image, outline(cloth, "n"))
    return image


# --- number seven -----------------------------------------------------------------------------------------------------
# The plate lies in the raft's own cell (96x64), at the raft's corner; the post with its hook and the rope in one of
# 30x36 whose place is column 20, row 31, on the sand of (20, 45).

SEVEN_AT = (77, 35)
HOOK = (30, 36)
HOOK_AT = (20, 31)
HOOK_POST = (
    "..XN...",
    ".XNNL..",
    ".XNNL..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..RRr..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
    "..wCs..",
)


@once
def seven():
    image = canvas(96, 64)
    over(image, number(7), *SEVEN_AT)
    return image


@once
def hook(frame=0):
    """0 the raft's rope on the hook; 1, 2 and 3 the hook alone, that swings."""
    image = canvas(*HOOK)
    piece = canvas(*HOOK)
    stamp(piece, HOOK_POST, 17, 12)
    rect(piece, 10, 16, 9, 1, "C")
    rect(piece, 10, 17, 9, 1, "a")
    over(image, outline(piece, "n"))
    if frame == 0:
        for side in (1, 0):
            _rope(image, ((10 + side, 23), (1 + side, 34)), 2)
    lean = (0, 0, -2, 2)[frame]
    iron = canvas(*HOOK)
    stamp(iron, (".Cs.", "C..a", "...a", "s..a", "sssa", ".aa."), 8 + lean, 18)
    over(image, outline(iron, "n"))
    return image


# --- the clothesline --------------------------------------------------------------------------------------------------
# 72x52, its place the line between (25,14) and (26,14): column 36, row 46. The hems are five or six
# pixels over the ground, so the feet of whoever is behind a sheet are seen, and their shadow.

LINE = (72, 52)
LINE_AT = (36, 46)
## The swan is Zenaida's (hotel_gente): it sits on the line as a bird on a wire, and the end of the towel it is folded
## out of hangs under it.
SWAN_ROWS = (
    "....www..........",
    "...wwwwC.........",
    "..wnwwwC.........",
    "oowwwwwC.....w...",
    ".oo..wwC....wwC..",
    ".....wwC...wwwwC.",
    "....wwwC..wwwCwC.",
    "....wwC..wwwCwwC.",
    "...wwwC.wwwCwwwCs",
    "..wwwwwwwwCwwwwCs",
    "..wwwwwwwCwwwwCCs",
    "..wwwwwwwwwwwwCCs",
    "...CCCCCCCCCCCCs.",
    "...wwwCwwwwwCwCs.",
    "...wwwCwwwwwCwCs.",
    "...wwCCwwwwCCwCs.",
    "...RRrRRRRRrRRRr.",
    "...wwCwwwwwCwwCs.",
    "...NNLNNNNNLNNNL.",
    "...NNLNNNNNLNNNL.",
    "...wwCwwwwCwwCCs.",
    "....C.CC.CCC.ss..",
)
## The two pegs that hold nothing: where whoever is asked to hang up a towel hangs it.
FREE_PEGS = (45, 52)


def _sag(x):
    """The line's row at column `x` of the cell."""
    return round(11 + 2.5 * (1 - ((x - 36) / 32) ** 2))


@once
def clothesline(frame=0):
    """Two posts, a line, a white sheet, a towel swan that sits on the line, two free pegs, a narrow turquoise sheet."""
    image = canvas(*LINE)
    for x in (3, 66):
        piece = canvas(*LINE)
        rect(piece, x, 8, 1, 41, "w")
        rect(piece, x + 1, 8, 2, 41, "C")
        rect(piece, x + 2, 9, 1, 40, "s")
        rect(piece, x - 2, 11, 7, 1, "w")
        rect(piece, x, 7, 3, 2, TURQ)
        over(image, outline(piece, "n"))
    for x in range(6, 66):
        dot(image, x, _sag(x), "p")
    for left, wide, tall, ramp, hem in ((7, 15, 27, "wCs", TURQ), (57, 9, 26, "zXN", "w")):
        cloth = canvas(*LINE)
        for x in range(left, left + wide):
            low = tall + round(math.sin((x - left) / 2.6 + frame * 2.1) * 0.9)
            for y in range(low):
                shift = round((0, 1, 2)[frame] * ((y + _sag(x) - 3) / (tall + 10)) ** 1.5)
                fold = math.sin((x - left) / 1.9 + frame * 1.1 + y * 0.05)
                key = ramp[1] if fold < -0.45 or x - left >= wide - 2 else ramp[0]
                if low - 5 <= y < low - 2:
                    key = {TURQ: (TURQ, SHADE), "w": ("w", "C")}[hem][fold < -0.45]
                if y == low - 1:
                    key = ramp[2] if fold < -0.45 else ramp[1]
                dot(cloth, x + shift, _sag(x) + 1 + y, key)
        over(image, outline(cloth, "n"))
        for x in (left + 1, left + wide - 3):
            stamp(image, ("6", "t", "6"), x + 1, _sag(x) - 1)
    bird, west = canvas(*LINE), 24 + (0, 1, 1)[frame]
    stamp(bird, SWAN_ROWS, west, 2)
    over(image, outline(bird, "n"))
    for x in (west + 4, west + 14):
        stamp(image, ("6", "t", "t", "6"), x, _sag(32) - 1)
    for x in FREE_PEGS:
        stamp(image, ("tB", "tB", "6B"), x, _sag(x) - 1)
    return image


HUNG = (
    ".tB.....tB.",
    "ktBkkkkktBk",
    "k6Bwwwww6Bk",
    "kwwwwwwwwCk",
    "kwwwCwwwCCk",
    "kwwwCwwwCCk",
    "kwwwCwwwCCk",
    "kwwwCwwwwCk",
    "kwwCCwwwwCk",
    "kwwCwwwCwCk",
    "kwwCwwwCwCk",
    "kwwCwwwCwCk",
    "kXXNXXXNXNk",
    "kwwCwwwCwCk",
    "kNNLNNNLNLk",
    "kwwCwwCCwCk",
    "kwCCwwCCCsk",
    "kCskCCCkssk",
    ".kk.kkk.kk.",
)
## The cell a hung towel is a pick-up of, and where the middle of that cell is in its picture.
HUNG_CELL, HUNG_AT = (26, 14), (0, 34)
## Where the tip of an errand's mark goes, from the middle of that cell: over the free pegs, two pixels clear.
MARK_AT = (5, -37)


@once
def towel_hung():
    """A towel of the hotel's that a player has hung: over the two free pegs, which are drawn on it again."""
    image = canvas(11, len(HUNG))
    stamp(image, HUNG, 0, 0)
    return image


# --- the tap ----------------------------------------------------------------------------------------------------------
# A cell is 24x32, its place column 12, row 25: a deep white basin open to whoever comes, enamel inside too, its corners
# round and a drain in its floor (dark and square inside, it is a screen), and out of its far wall a pipe with its spout
# and its handle.

TAP = (24, 32)
TAP_AT = (12, 25)
## How far north west of its cell's middle the place is, or the ranchon's roof covers a corner of it.
TAP_SHIFT = (-12, -6)


@once
def tap(frame=0):
    """0 dry, a drop at the spout; 1 and 2 the water runs."""
    image = canvas(*TAP)
    # what falls beside the basin, on the sand
    ellipse(image, 7, 29, 6.5, 2.9, "Z")
    ellipse(image, 7, 29.2, 5, 1.8, "6")
    pipe = canvas(*TAP)
    rect(pipe, 16, 7, 1, 9, "s")
    rect(pipe, 17, 8, 1, 8, "a")
    rect(pipe, 8, 7, 9, 1, "C")
    rect(pipe, 8, 8, 9, 1, "s")
    rect(pipe, 7, 8, 1, 4, "C")
    rect(pipe, 8, 9, 1, 3, "s")
    rect(pipe, 11, 3, 2, 4, "a")
    rect(pipe, 8, 1, 8, 1, LIT)
    rect(pipe, 8, 2, 8, 1, SHADE)
    over(image, outline(pipe, "n"))
    basin = canvas(*TAP)
    rect(basin, 1, 14, 22, 9, "w")
    rect(basin, 4, 15, 16, 1, "s")
    rect(basin, 3, 16, 18, 2, "s")
    rect(basin, 3, 18, 18, 2, "C")
    dot(basin, 3, 18, "s")
    rect(basin, 4, 20, 16, 1, "C")
    rect(basin, 22, 15, 1, 8, "C")
    rect(basin, 1, 22, 22, 1, "C")
    rect(basin, 3, 23, 18, 5, "w")
    rect(basin, 3, 23, 18, 1, "s")
    rect(basin, 3, 25, 18, 1, TURQ)
    rect(basin, 19, 24, 2, 4, "C")
    dot(basin, 19, 25, SHADE)
    dot(basin, 20, 25, SHADE)
    over(image, outline(basin, "n"))
    if frame:
        rect(image, 4, 19, 16, 2, "Q")
        for x in range(4, 20):
            if (x + frame * 2) % 5 == 0:
                dot(image, x, 20, "x")
        for y in range(13, 20):
            dot(image, 7, y, "w" if (y + frame) % 3 else "z")
            dot(image, 8, y, "c")
        for x, y in (((5, 18), (10, 18), (6, 19), (9, 19)), ((4, 19), (11, 19), (5, 17), (10, 17)))[frame - 1]:
            dot(image, x, y, "w")
    else:
        dot(image, 7, 17, TURQ)
        dot(image, 7, 18, SHADE)
        rect(image, 11, 19, 2, 1, "n")
    return image


# --- the other looks --------------------------------------------------------------------------------------------------

# The cap is over one side and the other is a handle one sees through; a red cap in the middle, over a black dot, is a
# hen, and anything curved on the label is that eye's smile. With its black line, which goes round the hole too.
JUG = (
    ".kkkkk.....",
    ".kXNLk.....",
    ".kNNLk.....",
    ".kwwCkkkk..",
    "kwwwwwwwCk.",
    "kwwwkkkkwCk",
    "kwwwk..kwCk",
    "kwwwk..kwCk",
    "kwwwk..kwCk",
    "kwwwwkkwwCk",
    "kNNNNNNNNLk",
    "kNNwNNNNNLk",
    "kNNNNwwNNLk",
    "kNwNNwwNNLk",
    "kNNNNNNNNLk",
    ".kCCCCCCCk.",
    "..kkkkkkk..",
)
MATTRESS = (
    "..XXXXXXXXXXXXXXXXXXLwwwww..",
    ".XNNNNNNNNNNNNNNNNNNLwwwwwC.",
    "..LLLLLLLLLLLLLLLLLLLwwwwwC.",
    ".wwwwwwwwwwwwwwwwwwwLwwwwwCC",
    "wwwwwwwwwwwwwwwwwwwwLwwwwwCC",
    ".CCCCCCCCCCCCCCCCCCCLwwwwwCC",
    ".XXXXXXXXXXXXXXXXXXXLwwwwwCC",
    "XNNNNNNNNNNNNNNNNNNNLwwwwwCC",
    ".LLLLLLLLLLLLLLLLLLLLwwwwCCC",
    ".wwwwwwwwwwwwwwwwwwwLwwwwCCC",
    ".wwwwwwwwwwwwwwwwwwwLwRwCCC.",
    "..CCCCCCCCCCCCCCCCCCLCCCCC..",
    "..sssssssssssssssssssssss...",
)
LEAVES = (
    "......hO........",
    ".....tOtO3......",
    "...O3thOth......",
    "...OttOht3oO....",
    "..3thO6thOt6....",
    ".tOt3ohtOth3hO..",
    "OthOtthO3ohtOt6.",
    "htO3ohtOthOt3ohB",
    ".BhBhhBhBBhBhBB.",
)
TIN = (
    ".s.as.sa..",
    ".sasassa..",
    "wwCCCCCCs.",
    "wsssssssa.",
    "XNNNNNNNL.",
    "XNNNNNNNL.",
    "wwwwwwCCs.",
    "CCCCCsaaa.",
)
TABLE = (
    ".wwwwwwwwwwwwwwww.",
    ".wwwwwwwwwwwwwwwC.",
    ".wwwwwwwwwwwwwwwC.",
    "wwwwwwwwwwwwwwwwCC",
    "wwwwwwwwwwwwwwwwCC",
    "wwwwwwwwwwwwwwwCCs",
    "XNNNNNNNNNNNNNNNNL",
    "LLLLLLLLLLLLLLLLLL",
    ".wC............ws.",
    ".wC............ws.",
    ".wC............ws.",
    ".wC............ws.",
    ".ws............ws.",
)
DISH = (
    "..NNN.oo.",
    ".NSSSwwN.",
    "NSSSwwSZL",
    "NSSZZZZZL",
    ".LLLLLLL.",
)


@once
def jug():
    image = canvas(11, 17)
    stamp(image, JUG, 0, 0)
    return image


@once
def mattress():
    return lined(MATTRESS, "k")


@once
def leaf_pile():
    return lined(LEAVES, "k")


@once
def nail_tin():
    return lined(TIN, "k")


LIGHTER = (
    ".ss.",
    "sasa",
    "RRRr",
    "2RRr",
    "2RRr",
    "RRRr",
    "RRrr",
)
## The table's cell, and where the middle of the island's cell is in it: the table stands six pixels north of that, so
## that sand is seen between its feet and the chair before it.
TABLE_CELL = (20, 22)
TABLE_AT = (8, 27)


@once
def little_table():
    """A little table of the hotel's with a low dish of sand on it, and somebody's end in the sand."""
    image = canvas(*TABLE_CELL)
    stamp(image, TABLE, 1, 8)
    outline(image, "n")
    stamp(image, DISH, 2, 8)
    return image


@once
def lighter():
    """The game's lighter beside the dish, in the table's own cell."""
    image = canvas(*TABLE_CELL)
    stamp(image, LIGHTER, 13, 4)
    return outline(image, "k")


@once
def print_of(what):
    """The place a thing leaves empty, flat on the ground: under it while it is there."""
    if what == "umbrella":
        image = canvas(24, 14)
        for y in range(14):
            for x in range(24):
                far = math.hypot((x + 0.5 - 12) / 1.8, y + 0.5 - 7)
                if 5.0 < far < 5.9 or 3.4 < far < 4.1:
                    dot(image, x, y, "Z" if y > 6 else "W")
        ellipse(image, 12, 7, 4, 2.6, "W")
        ellipse(image, 12, 7.4, 3, 1.9, "6")
        ellipse(image, 12, 7.2, 2, 1.1, "B")
        return image
    if what == "jug":
        image = canvas(14, 8)
        ellipse(image, 7, 4, 6, 3.4, "Z")
        ellipse(image, 7, 4, 4, 2.2, "6")
        for x, y in ((2, 3), (11, 5), (9, 1)):
            dot(image, x, y, "w")
        return image
    image = canvas(30, 12)
    rect(image, 2, 1, 26, 10, "4")
    for x in range(5, 24, 5):
        rect(image, x, 2, 2, 8, "S")
    return image


# What can be taken, but the towels, has one sheet of cells 36x44 whose point (18,38) goes on the middle of the island's
# cell; what stands a little off that middle has it already in its cell.

LOOK = (36, 44)
LOOK_AT = (18, 38)
LOOKS = ("sombrilla", "colchon", "pomo", "hojas", "puntillas", "fosforera")
## Its empty place, in a cell of 36x20 whose point (18,10) goes on the same middle.
PRINT = (36, 20)
PRINT_AT = (18, 10)
PRINTS = ("sombrilla", "colchon", "pomo")


@once
def look(which):
    picture, x, y = {
        "sombrilla": (umbrella_folded, 11, 2),
        "colchon": (mattress, 0, 27),
        "pomo": (jug, 16, 18),
        "hojas": (leaf_pile, 9, 31),
        "puntillas": (nail_tin, 12, 16),
        "fosforera": (lighter, LOOK_AT[0] - TABLE_AT[0], LOOK_AT[1] - TABLE_AT[1]),
    }[which]
    return over(canvas(*LOOK), picture(), x, y)


@once
def print_look(which):
    mark, x, y = {"sombrilla": ("umbrella", 6, 5), "colchon": ("mattress", -1, 6), "pomo": ("jug", 14, 1)}[which]
    return over(canvas(*PRINT), print_of(mark), x, y)


# --- the signs --------------------------------------------------------------------------------------------------------

# Every sign's cell is 32x38 and stands bottom centre on the middle of its cell, as StructureLook puts every sign. White
# boards framed in the hotel's turquoise on white posts, told one from another by the board's shape and one picture.

SIGN = (32, 38)
SIGN_AT = (16, 38)
SIGNS = ("botes", "mar", "programa", "bufe", "puerta")
LITTLE_BOAT = (
    "...ww..............",
    "..wkww.............",
    ".Rwwww....w....w...",
    "..R.ww...ww...ww...",
    "....ww..NwC..NwC...",
    "...ww...NwC..NwC...",
    "..wwwwwwwwwwwwwwwC.",
    "..wwwwwwwwwwwwwwCC.",
    "...LLLLLLLLLLLLLL..",
)
CLOCK = (
    "....nnnnn....",
    "..nnswnwsnn..",
    ".nwwwwnwwwwn.",
    ".nwwwwnwwwwn.",
    "nswwwwnwwwwsn",
    "nwwwwwnwwwwwn",
    "nnwwwwRwwwwnn",
    "nwwwwwnwwwwCn",
    "nswwwnnnwwwsn",
    ".nwwwnnnwwCn.",
    ".nwwwwnwwwCn.",
    "..nnswnwsnn..",
    "....nnnnn....",
)
HALF_SUN = (
    "..yyyy..",
    ".yyyyyy.",
    "yyyyyyyy",
    "oyyyyyyo",
)
## The lid's rim is 15 px and the board under it 11: with its line the sign is 17 wide, all the room there is between the
## ranchon's post and the main building.
LID = (
    "....wwwCC....",
    "..wwwwwwwCC..",
    ".wwCwwwwwCCs.",
    ".wCwwwwwwCCs.",
    "wwCwwwwwwwCCs",
    "wwwwwwwwwwCCs",
    "wwwwwwwwwCCss",
)
MEAL = (
    "..G...www",
    "w.w.w.www",
    "w.w.w.wwC",
    "wwwww.wwC",
    ".www..wwC",
    "..w...wC.",
    "..w...ss.",
    "..w...aa.",
    "..C...aa.",
    "..C...aa.",
    "..C...aa.",
)


def _panel(image, x, y, width, height, face="w", under="C"):
    """A board: its turquoise frame lit from the top left round a white face."""
    rect(image, x, y, width, height, TURQ)
    rect(image, x, y, width, 1, LIT)
    rect(image, x, y, 1, height, LIT)
    rect(image, x, y + height - 1, width, 1, SHADE)
    rect(image, x + width - 1, y + 1, 1, height - 1, SHADE)
    rect(image, x + 1, y + 1, width - 2, height - 2, face)
    rect(image, x + 1, y + height - 2, width - 2, 1, under)


def _legs(image, columns, top, foot=39):
    piece = canvas(32, 40)
    for x in columns:
        rect(piece, x, top, 1, foot - top, "w")
        rect(piece, x + 1, top, 1, foot - top, "s")
    over(image, outline(piece, "n"))


@once
def sign(which):
    image = canvas(32, 40)
    top = canvas(32, 40)
    if which == "botes":
        # the boat, and the seven plates on their hooks: the last is a slice of a branch. The lowest of the five: number
        # six is seen over it
        _legs(image, (5, 25), 20)
        _panel(top, 2, 13, 28, 15, LIT, LIT)
        stamp(top, LITTLE_BOAT, 7, 14)
        rect(top, 4, 23, 24, 3, TURQ)
        for x in range(4, 28):
            if x % 6 in (1, 2, 3):
                dot(top, x, 23, "w")
            if x % 6 in (4, 5):
                dot(top, x, 25, LIT)
        rect(top, 3, 13, 26, 1, "w")
        rect(top, 3, 26, 26, 1, "w")
        rect(top, 3, 14, 1, 12, "w")
        rect(top, 28, 14, 1, 12, "w")
        over(image, outline(top, "n"))
        for index in range(7):
            low = 1 if index == 6 else 0
            keys = ("t5", "56", "6B") if index == 6 else ("ww", "wC", "CC")
            piece = canvas(32, 40)
            stamp(piece, keys, 3 + index * 4, 30 + low)
            over(image, outline(piece, "n"))
    elif which == "mar":
        # six o'clock over a sun that goes into the water, and the board itself ends in waves
        _legs(image, (15,), 22)
        _panel(top, 5, 3, 22, 22)
        stamp(top, HALF_SUN, 12, 18)
        for x in range(5, 27):
            wave = (0, 1, 2, 2, 1, 0, 0)[(x - 5) % 7]
            for y in range(21 + wave, 27 + wave):
                dot(top, x, y, ("w", LIT, TURQ, TURQ, SHADE, SHADE)[y - 21 - wave])
        over(image, outline(top, "n"))
        stamp(image, CLOCK, 10, 4)
    elif which == "programa":
        # an easel with the day on it: a glass with ice, the glass, the staff's plate, the song, and the moon
        _legs(image, (7, 23), 8)
        _panel(top, 5, 5, 22, 28)
        rect(top, 5, 5, 22, 3, CORAL)
        for index, rows in enumerate((("CzC", "zwz", ".C."), ("C.C", "C.C", ".C."), (".s.", "sws", ".s."),
                                      (".pp", ".p.", "pp."), (".yt", "yt.", ".yt"))):
            y = 10 + index * 4
            stamp(top, rows, 8, y)
            rect(top, 13, y + 1, (10, 7, 9, 11, 6)[index], 1, "a")
        over(image, outline(top, "n"))
    elif which == "bufe":
        # a serving dish under its lid, wider than the narrow board it stands on: a knife, and a fork with one pea on it.
        # No plate between the two: at its size it is an "o", and the three are a word
        _legs(image, (10, 19), 26)
        rect(top, 10, 14, 11, 14, TURQ)
        rect(top, 10, 14, 1, 14, LIT)
        rect(top, 20, 14, 1, 14, SHADE)
        rect(top, 10, 27, 11, 1, SHADE)
        stamp(top, MEAL, 11, 15)
        stamp(top, LID, 9, 5)
        rect(top, 14, 3, 3, 2, "s")
        dot(top, 14, 3, "w")
        rect(top, 8, 12, 15, 1, "w")
        rect(top, 8, 13, 15, 1, "a")
        over(image, outline(top, "n"))
    else:
        # the shape of the card one hangs on a door's knob, and the door, which is not to be taken either
        _legs(image, (15,), 28)
        rect(top, 8, 7, 16, 23, TURQ)
        rect(top, 10, 5, 12, 2, TURQ)
        rect(top, 9, 8, 14, 21, "w")
        rect(top, 11, 6, 10, 2, "w")
        rect(top, 9, 27, 14, 1, "C")
        ellipse(top, 16, 10, 3.2, 3.2, TURQ)
        ellipse(top, 16, 10, 2.3, 2.3, ".")
        rect(top, 12, 16, 8, 11, SHADE)
        rect(top, 13, 17, 6, 10, TURQ)
        rect(top, 14, 18, 4, 3, LIT)
        rect(top, 14, 22, 4, 4, LIT)
        dot(top, 18, 22, "w")
        for shift in (0, 1):
            line(top, 10 + shift, 26, 20 + shift, 16, CORAL)
        over(image, outline(top, "n"))
    return kit.cut(image, 0, 2, *SIGN)


## The boats' board is drawn this far east of its cell's middle, or it covers the guard who stands beside it.
BOATS_EAST = 8
## The raft's picture as RaftBed lays it from (19,45): it leans west and lies two rows south.
RAFT_CORNER = (228, 701)


## The game's own shadow under each, by its size, and its middle from their place. 34x12 is y-la-balsa's.
CHAIR_SHADE, GUANO_SHADE = ("30x11", 6, 1), ("34x12", 5, 2)
TOWER_SHADE, LINE_SHADE = ("23x5", 0, 3), ("64x12", 0, -1)
SIGN_SHADE, BOATS_SHADE = ("6x3", 0, -3), ("23x5", 0, -2)
BODY_SHADE = ("12x7", 0, 1.5)


def _under(x, y, shade):
    return shade[0], x + shade[1], y + shade[2]


# --- things ----------------------------------------------------------------------------------------------------------

def things(state):
    import hotel
    taken = set(state.get("taken", ()))
    found = []

    def put(image, cell, ax, ay, flat=False, foot=None, **more):
        x, y = hotel.feet(*cell)
        found.append(hotel.Thing(image, x - ax, y - ay, y if foot is None else foot, flat, **more))
    for cell in hotel.cells("U"):
        x, y = hotel.feet(*cell)
        put(umbrella_thatched("pole"), cell, *GUANO_AT, foot=y - 1, shade=_under(x, y, GUANO_SHADE))
        put(umbrella_thatched("roof"), cell, *GUANO_AT, z=1)
    for index, cell in enumerate(hotel.cells("L")):
        x, y = hotel.feet(*cell)
        put(lounger(index), cell, *LOUNGER_AT, shade=_under(x, y, CHAIR_SHADE))
        if cell not in taken:
            # the game goes by a find's place, `hotel.holes` by the middle of its picture: number 4, that hangs at the
            # end of its chair, would open the chair under it
            put(towel(index), cell, *LOUNGER_AT, find=index != 4)
    for index, cell in enumerate(hotel.cells("k")):
        put(pedal_boat(index + 1, index % 3), cell, *BOAT_AT)
    put(tap(1 if state.get("tap") else 0), (23, 15), TAP_AT[0] - TAP_SHIFT[0], TAP_AT[1] - TAP_SHIFT[1])
    x, y = hotel.feet(24, 14)
    found.append(hotel.Thing(clothesline(0), x + 24 - LINE_AT[0], y - LINE_AT[1], y,
                             shade=_under(x + 24, y, LINE_SHADE)))
    if state.get("hung"):
        put(towel_hung(), HUNG_CELL, *HUNG_AT, foot=hotel.feet(*HUNG_CELL)[1] + 0.5, find=True)
    if state.get("lifeguard", "") != "drawn":
        away = state.get("hour", "day") != "day" or str(state.get("lifeguard", "")).startswith(("gone", "baja"))
        put(lifeguard_chair(away), (10, 32), *TOWER_AT, shade=_under(*hotel.feet(10, 32), TOWER_SHADE))
    for cell in hotel.cells("l"):
        put(little_table(), cell, *TABLE_AT)
    for glyph, which in zip("wujhnl", LOOKS):
        for cell in hotel.cells(glyph):
            if which in PRINTS:
                put(print_look(which), cell, *PRINT_AT, True)
            if cell not in taken:
                put(look(which), cell, *LOOK_AT, foot=hotel.feet(*cell)[1] + (0.5 if glyph in "nl" else 0), find=True)
    for glyph, which in zip("vEQYV", SIGNS):
        for cell in hotel.cells(glyph):
            east = BOATS_EAST if glyph == "v" else 0
            x, y = hotel.feet(*cell)
            put(sign(which), cell, SIGN_AT[0] - east, SIGN_AT[1], find=True,
                shade=_under(x + east, y, SIGN_SHADE if glyph != "v" else BOATS_SHADE))
    raft = state.get("raft", "hooked")
    if raft:
        x, y = RAFT_CORNER
        found.append(hotel.Thing(kit.cut(png.read_png(balsa.STRUCTURES / "raft.png"), 0, 0, 96, 64), x, y, 0, True,
                                 shade=(x + 49, y + 56, 42, 9)))
        if raft == "hooked":
            found.append(hotel.Thing(seven(), x, y, 1, True))
    put(hook(0 if raft == "hooked" else 1), (20, 45), *HOOK_AT)
    return found


# --- the sheets -------------------------------------------------------------------------------------------------------

def sheets():
    """Every sheet: its picture, the colours that may close it, and the loose ones that may lie on its edge."""
    row = kit.side_by_side
    boats = canvas(BOAT[0] * 3, BOAT[1] * 6)
    for digit in range(1, 7):
        over(boats, row([pedal_boat(digit, frame) for frame in range(3)]), 0, BOAT[1] * (digit - 1))
    return {
        "hotel_cosas": (row([look(which) for which in LOOKS]), "k", "WZS6"),
        "hotel_huecos": (row([print_look(which) for which in PRINTS]), "", ""),
        "hotel_tumbona": (row([lounger(index) for index in range(CHAIRS)]), "np", ""),
        "hotel_toalla": (row([towel(index) for index in range(CHAIRS)]), "k", "p"),
        "hotel_rollo": (towels_of_sleep(), "k", ""),
        "hotel_guano": (row([umbrella_thatched("pole"), umbrella_thatched("roof")]), "np", "WZS6"),
        "hotel_mesita": (little_table(), "n", ""),
        "hotel_bicis": (boats, "np", "waNzx"),
        "hotel_siete": (seven(), "np", ""),
        "hotel_gancho": (row([hook(frame) for frame in range(4)]), "np", "waN"),
        "hotel_toalla_tendida": (towel_hung(), "k", "tB"),
        "hotel_tendedera": (row([clothesline(frame) for frame in range(3)]), "np", "6tB"),
        "hotel_pila": (row([tap(frame) for frame in range(3)]), "np", "cwzZ6"),
        "hotel_silla": (row([lifeguard_chair(False), lifeguard_chair(True)]), "np", ""),
        "hotel_carteles": (row([sign(which) for which in SIGNS]), "np", ""),
    }


# --- the boards -------------------------------------------------------------------------------------------------------

## Where somebody who lands is, and the corner of the screen they see there: the camera stops at the island's west edge.
LANDING, LANDING_SCREEN = (168, 680), (0, 500)


def night_screen():
    """Half past three at night, just landed."""
    import hotel
    me = hotel.person(kit.pose(kit.person("body_man", 1, hair="hair_2"), "side"), *LANDING)
    return hotel.screen(LANDING_SCREEN, {"hour": "night"}, LANDING, [me])


## Where the man of the boats sits (hotel_gente).
BOATMAN = (255, 696)


def day_screen():
    """A hand on the hook in his sight."""
    import hotel
    import hotel_gente
    corner, at = (0, 551), (296, 731)
    me = hotel.person(kit.pose(kit.person("body_woman", 2, hair="hair_3"), "side"), *at)
    view = hotel.screen(corner, {"hour": "day"}, at, [me])
    hotel.call(view, "Suelte el gancho, haga el favor, que las cuento y siempre me dan siete.", BOATMAN[0] - corner[0],
               BOATMAN[1] - hotel_gente.WORDS["cuco sentado"] - corner[1])
    hotel.press(view, ("N\u00famero 7, enganchada", "El de los botes te mira"), 276 - corner[0], 772 - corner[1])
    return view


## The row of lounge chairs, and what is gone of it in the second half of its board: two poles and two towels.
ROW, ROW_SIZE = (180, 400), (172, 210)
GONE = ((16, 27), (12, 33), (17, 30), (13, 33))


def chairs_board():
    """The row whole above and with two poles and two towels gone below: by day, at dusk, and at night with a player."""
    import hotel
    who = kit.person("body_man", 2, hair="hair_4")
    at = (250, 520)
    rows = []
    for taken in ((), GONE):
        me = [hotel.person(kit.pose(who, "side"), *at)]
        views = [hotel.screen(ROW, {"hour": hour, "taken": taken}, at, me, False, ROW_SIZE)
                 for hour in ("day", "dusk", "night")]
        rows.append(kit.side_by_side(views, 4))
    return kit.scaled(kit.stacked(rows, 4), 3)


def boats_board():
    """Seven in a row, the raft hooked and free by day; under them its bed at night, hooked and free, by a player."""
    import hotel
    who = kit.person("body_woman", 0, hair="hair_5")
    day = [hotel.screen((216, 484), {"raft": raft}, None, (), False, (192, 292)) for raft in ("hooked", "free")]
    night, at = [], (297, 731)
    for raft in ("hooked", "free"):
        me = hotel.person(kit.pose(who, "side"), *at)
        night.append(hotel.screen((216, 684), {"raft": raft, "hour": "night"}, at, [me], False, (192, 104)))
    return kit.scaled(kit.stacked([kit.side_by_side(day, 4), kit.side_by_side(night, 4)], 4), 4)


def line_board():
    """The clothesline in its place: by day; by night with the mark of whoever was asked to hang up a towel over the two
    free pegs; and with the towel hung."""
    import hotel
    import hotel_turno
    corner, size, at = (352, 170), (130, 112), hotel.feet(26, 15)
    me = hotel.person(kit.pose(kit.person("body_woman", 1, hair="hair_1", cloth=kit.PLAYERS["red"]), "up"), *at)
    day = hotel.screen(corner, {"hour": "day"}, None, (), False, size)
    asked = hotel.screen(corner, {"hour": "night"}, at, [me], False, size)
    tip = [at + by - start for at, by, start in zip(hotel.feet(*HUNG_CELL), MARK_AT, corner)]
    over(asked, hotel_turno.mark(0), tip[0] - 5, tip[1] - 7)
    hung = hotel.screen(corner, {"hour": "night", "hung": True}, at, [me], False, size)
    return kit.scaled(kit.side_by_side([day, asked, hung], 3), 4)


def _bench(name, width, height, hour="day"):
    """A strip of ground and a hand that sets a picture on it by its point, with its shadow."""
    import hotel
    strip = kit.ground(name, width, height)

    def put(image, at, x, y, shade=None):
        if shade:
            hotel.shadow(strip, *_under(x, y, shade))
        over(strip, image, x - at[0], y - at[1])
    return strip, put


FEET = amarillo.FEET


def _somebody(body, skin, hair, pose="down"):
    return kit.pose(kit.person(body, skin, hair=hair), pose)


def things_board():
    """Every drawing beside a person: what can be taken and its place, the chairs, what gives shade or water and two who
    sleep, the line with a towel hung and with somebody behind a sheet, the signs, the boats and the hook; then the same
    few at dusk, at night and in fog."""
    wide, strips = 320, []
    me, her = _somebody("body_man", 1, "hair_1"), _somebody("body_woman", 2, "hair_3")
    strip, put = _bench("beach", wide, 56)
    put(me, FEET, 14, 46)
    for which, x in zip(LOOKS, (40, 78, 112, 146, 178, 204)):
        if which == "fosforera":
            put(little_table(), TABLE_AT, x, 52)
        put(look(which), LOOK_AT, x, {"pomo": 53, "puntillas": 62, "fosforera": 52}.get(which, 46))
    put(little_table(), TABLE_AT, 228, 52)
    for which, x in zip(PRINTS, (255, 287, 307)):
        put(print_look(which), PRINT_AT, x, 46 if which != "pomo" else 53)
    strips.append(strip)
    for first in (0, 4):
        strip, put = _bench("beach", wide, 48)
        for index in range(first, first + 4):
            x = 18 + (index - first) * 80
            for shift, on in ((0, False), (40, True)):
                put(lounger(index), LOUNGER_AT, x + shift, 40, CHAIR_SHADE)
                if on:
                    put(towel(index), LOUNGER_AT, x + shift, 40)
        strips.append(strip)
    strip, put = _bench("beach", wide, 62)
    put(umbrella_thatched("pole"), GUANO_AT, 24, 54, GUANO_SHADE)
    put(_somebody("body_man", 0, "hair_4", "crouch"), FEET, 24, 54)
    put(umbrella_thatched("roof"), GUANO_AT, 24, 54)
    sleepers = (kit.person("body_man", 1, hair="hair_1"),
                kit.person("body_woman", 2, "outfit_tee_saya", "hair_3", cloth=kit.PLAYERS["red"]))
    for x, index, who in zip((62, 106), (1, 3), sleepers):
        put(lounger(index), LOUNGER_AT, x, 54, CHAIR_SHADE)
        put(asleep(who), FEET, x + LIE_AT[0], 54 + LIE_AT[1])
    put(lifeguard_chair(False), TOWER_AT, 156, 54, TOWER_SHADE)
    put(lifeguard_chair(True), TOWER_AT, 186, 54, TOWER_SHADE)
    for frame, x in ((0, 218), (1, 246), (2, 274)):
        put(tap(frame), TAP_AT, x, 54)
    put(her, FEET, 304, 54)
    strips.append(strip)
    strip, put = _bench("beach", wide, 56)
    for frame, x in ((0, 40), (1, 120), (2, 200)):
        if frame:
            put(her if frame == 1 else me, FEET, x - 18 + 37 * (frame - 1), 47, BODY_SHADE)
        put(clothesline(frame), LINE_AT, x, 50, LINE_SHADE)
        if not frame:
            put(towel_hung(), HUNG_AT, x + 8, 50)
    for frame in range(3):
        put(hook((0, 2, 3)[frame]), HOOK_AT, 256 + frame * 28, 50)
    strips.append(strip)
    strip, put = _bench("beach", wide, 52)
    put(me, FEET, 16, 44)
    for index, which in enumerate(SIGNS):
        put(sign(which), SIGN_AT, 56 + index * 40, 46, SIGN_SHADE if index else BOATS_SHADE)
    put(number(7), (5, 10), 254, 40)
    put(her, FEET, 280, 44)
    strips.append(strip)
    strip, put = _bench("sea", wide, 92)
    for digit in range(1, 7):
        x, y = 34 + (digit - 1) % 3 * 72, 38 + (digit - 1) // 3 * 44
        put(pedal_boat(digit, (digit - 1) % 3), BOAT_AT, x, y)
    put(me, FEET, 260, 60)
    strips.append(strip)
    small = []
    for hour in ("dawn", "night", "fog"):
        strip, put = _bench("beach", 105, 98)
        put(umbrella_folded(), (7, 36), 12, 42)
        put(lounger(3), LOUNGER_AT, 34, 42, CHAIR_SHADE)
        put(towel(3), LOUNGER_AT, 34, 42)
        put(lounger(6), LOUNGER_AT, 78, 42, CHAIR_SHADE)
        put(me, FEET, 12, 90)
        put(sign("mar"), SIGN_AT, 34, 92, SIGN_SHADE)
        put(look("colchon"), LOOK_AT, 64, 90)
        put(number(7), (5, 10), 62, 70)
        put(hook(0), HOOK_AT, 95, 90)
        small.append(kit.at_hour(strip, hour))
    strips.append(kit.side_by_side(small, 2))
    return kit.scaled(kit.stacked(strips, 2), 5)


BOARDS = {
    "hotel_playa_cosas": things_board,
    "hotel_playa_tumbonas": chairs_board,
    "hotel_playa_botes": boats_board,
    "hotel_playa_tendedera": line_board,
    "hotel_playa_pantalla_noche": lambda: kit.scaled(night_screen(), 2),
    "hotel_playa_pantalla_dia": lambda: kit.scaled(day_screen(), 2),
}


def main(names):
    broken = []
    for name, (image, lines, loose) in sheets().items():
        broken += kit.problems(image, tuple(lines), name, tuple(loose))
        if not names or "sheets" in names:
            kit.write(image, name)
    for name, paint in BOARDS.items():
        if not names or name in names:
            kit.write(paint(), name, kit.BOARDS)
    for problem in broken[:40]:
        print(problem)
    print(len(broken), "problems")
    return 1 if broken else 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
