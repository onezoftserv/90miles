"""Paints what somebody left far inland on the middle islands (la-que-no-salio, docs/ART_RULES.md): a raft
finished and never launched, up on cement blocks; a mother-in-law's wooden suitcase; and a school's time
capsule. Each flies a red rag, the one seen from the landing, and has four frames: untouched, and once each of
its three things has been taken.

The raft is the game's own (rafts.py); the rest is seen from the front and a little from above, lit from the
top left. The rag is a sheet of its own (`trapo`, la-tierra-viva): the game hangs it on each pole and moves it
with the wind (RagLook). The sheets go in fixes/structures/ and structures.py copies them. The same run always
gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/tierra_adentro.py [names] [--out tools/art/fixes]
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import paint  # noqa: E402
import rafts  # noqa: E402
import trastos  # noqa: E402
from paint import dot, line, rect, stamp  # noqa: E402
from trastos import canvas, lay, outline, over  # noqa: E402

# The rag as the game hangs it, its knot round the pole's three pixels: hanging, stirred twice by a breath of air,
# and four that fly. Mirrored for a wind from the other side.
RAG = (
    ("rRr....", "RrRRr..", "...RRRr", "...rRRr", "...rRRr", "...rRr.", "....RRr", "....rRr", ".....r."),
    ("rRr.......", "RrRRr.....", "...RRRr...", "...rRRRr..", "....rRRRr.", ".....rRRRr", "......rRr.", ".......r.."),
    ("rRr.........", "RrRRRr......", "...RRRRRr...", "...rrRRRRRr.", ".....rrRRRRr", ".......rrRr.", ".........r.."),
    ("rRr..........", "RrRRr..rr....", "...RRRRRRRRr.", "...rRRrRRRRRr", "....rr..rrRr.", "..........r.."),
    ("rRr....rr....", "RrRRrrRRRr...", "...RRRRRRRRr.", "...rRRRrrRRRr", "....rrr...rRr", "...........r."),
    ("rRr...rrr....", "RrRrrRRRRRr..", "...RRRRrRRRRr", "...rRRr..rRRr", "....rr....rr."),
    ("rRr.......rr.", "RrRRr...rRRRr", "...RRRrRRRRRr", "...rRRRRRRrr.", "....rRRRr....", ".....rrr....."),
)
# Its cell, and where the pole's middle and the knot's first row are in it.
RAG_CELL = (31, 14)
RAG_POLE = (15, 2)


COCOS = (
    "...T....",
    ".gGT....",
    "gGGGgG..",
    "GGGgGGG.",
    ".vGGGGv.",
    "...vvv..",
)


def cocos(image, x, y):
    """Two green coconuts tied together, for whoever walks this far."""
    lay(image, COCOS, x, y, "n")


def rag(picture):
    """One picture of the rag in its cell, with nothing of the pole."""
    image = canvas(*RAG_CELL)
    lay(image, RAG[picture], RAG_POLE[0] - 1, RAG_POLE[1], "n")
    return image


def flag(image, x, foot, height, tilt=0):
    """A driftwood pole stuck in the sand for the red rag to hang from; `tilt` px it leans to the right."""
    pole = canvas(image.width, image.height)
    for row in range(height):
        at = x + round(tilt * row / height)
        stamp(pole, ("t6b" if row % 7 else "T6b",), at, foot - row)
    over(image, outline(pole, "n"))


# --- the raft that never left ---------------------------------------------------------------------

RAFT_AT = (12, 38)
LAMP = ("..s..", ".sss.", ".oyo.", ".yyy.", ".oyo.", "dsssd")


def wreck(tubes):
    """The game's raft coming apart, with the tubes under it or without them."""
    if tubes:
        return rafts.raft_breaking()
    own = rafts.tube
    rafts.tube = lambda *_args, **_named: None
    try:
        return rafts.raft_breaking()
    finally:
        rafts.tube = own


def block(image, x, y):
    """A hollow cement block, on its side: two dark holes in a pale face."""
    rect(image, x, y, 15, 8, "E")
    rect(image, x, y, 15, 2, "C")
    rect(image, x, y + 7, 15, 1, "a")
    rect(image, x + 14, y + 1, 1, 7, "a")
    for hole in (2, 8):
        rect(image, x + hole, y + 3, 4, 3, "D")
        rect(image, x + hole, y + 3, 4, 1, "d")


def cardboard(image, x, y, fallen=False):
    """The owner's sign: a square of cardboard with two lines of marker on it."""
    sign = canvas(image.width, image.height)
    rect(sign, x, y, 21, 12, "5")
    rect(sign, x, y, 21, 1, "T")
    rect(sign, x, y + 11, 21, 1, "6")
    stamp(sign, ("n.n.nn.nn.n.nn.nn", "n.n.n..nn.n.n..nn", ".n..nn.n.nn.nn.nn"), x + 2, y + 3)
    stamp(sign, ("rr.r.rr.r.rr",), x + 4, y + 8)
    if fallen:
        rect(sign, x + 17, y + 8, 4, 4, ".")
        rect_clear(sign, x + 17, y + 8, 4, 4)
    over(image, outline(sign, "n"))


def rect_clear(image, x, y, width, height):
    for yy in range(y, y + height):
        for xx in range(x, x + width):
            image.set(xx, yy, (0, 0, 0, 0))


def never_left(taken):
    """The raft on its blocks with the sail furled, the lamp and the sign on it; `taken` (0 the sail, 1 the
    nails and the lamp, 2 the tubes) leaves it in pieces on the sand, with what was not taken still about."""
    image = canvas(120, 110)
    x, y = RAFT_AT
    if taken is None:
        under = canvas(120, 110)
        for at in ((22, 97), (52, 99), (82, 97)):
            block(under, *at)
        over(image, outline(under, "n"))
        paint.over(image, rafts.raft_whole(), x, y)
        paint.over(image, rafts.sail_set(), x + 16, 5)
        paint.over(image, rafts.cloth_furled(), x + 16, 5)
        cardboard(image, 76, 74)
        lay(image, LAMP, 26, 62, "n")
        cocos(image, 62, 30)
        return image
    under = canvas(120, 110)
    for at in ((8, 98), (52, 100), (94, 97)):
        block(under, *at)
    over(image, outline(under, "n"))
    paint.over(image, wreck(taken != 2), x, y + 4)
    if taken != 0:
        # The sail came down with its yard, across the boards.
        paint.over(image, rafts.cloth_furled(), x + 18, y + 14)
    if taken != 1:
        lay(image, LAMP, 26, 66, "n")
    cardboard(image, 50, 92, True)
    flag(image, 100, 92, 34, 3)
    return image


# The suitcase's frame and the capsule's: the thing and its pole.
SMALL = (56, 46)


# --- the mother-in-law's suitcase -----------------------------------------------------------------

def suitcase(taken):
    """A wooden suitcase with brass corners and three belts, a note under the middle one. Taken from, it lies
    open: the lid up behind, the lining, and what was left (0 the food, 1 the suero, 2 the first-aid kit)."""
    image = canvas(*SMALL)
    flag(image, 38, 42, 38, 3)
    if taken is None:
        cocos(image, 43, 14)
    case = canvas(*SMALL)
    if taken is None:
        rect(case, 4, 19, 32, 3, "t")
        rect(case, 4, 19, 32, 1, "T")
        rect(case, 4, 22, 32, 18, "B")
        for row in (27, 33):
            rect(case, 4, row, 32, 1, "b")
        rect(case, 4, 39, 32, 1, "b")
        rect(case, 34, 22, 2, 18, "b")
        for x, body, dark in ((8, "7", "i"), (18, "r", "p"), (28, "v", "V")):
            rect(case, x, 19, 4, 21, body)
            rect(case, x + 3, 19, 1, 21, dark)
            stamp(case, ("yyyy", "y..y", "yttB"), x, 26)
        for x in (4, 33):
            for y in (20, 37):
                stamp(case, ("yyt", "ytB", "tBB"), x, y)
        stamp(case, (".pppppp.", "pp....pp"), 16, 16)
        lay(case, ("wwwwwwww", "wnnwnnnw", "wwwwwwww", "wnnnwnww", "wwwrrwwC"), 17, 30, "p")
    else:
        rect(case, 4, 12, 32, 14, "b")
        rect(case, 6, 14, 28, 11, "m")
        for x in range(6, 34, 4):
            rect(case, x, 14, 1, 11, "P")
        rect(case, 4, 12, 32, 1, "t")
        rect(case, 4, 26, 32, 4, "p")
        rect(case, 4, 30, 32, 10, "B")
        rect(case, 4, 30, 32, 1, "t")
        rect(case, 4, 35, 32, 1, "b")
        rect(case, 4, 39, 32, 1, "b")
        rect(case, 34, 30, 2, 10, "b")
        for x in (4, 33):
            stamp(case, ("yyt", "ytB", "tBB"), x, 37)
        # What she counted and nobody took.
        if taken != 0:
            for x in (7, 11):
                lay(case, ("CCC", "rrr", "rrr", "sss"), x, 24, "n")
        if taken != 1:
            for x in (18, 22):
                lay(case, (".6.", "zzz", "zCz", "zzz"), x, 24, "n")
        if taken != 2:
            # The cross of a pharmacy: a red one is an emblem protected by law (art-pass "Icons that need no name").
            lay(case, ("wwwww", "wweww", "weeew", "wweww"), 27, 24, "n")
        # The other note, on the lid.
        lay(case, ("wwwwwww", "wnnnwnw", "wwwwwww", "wnwnnww"), 16, 16, "p")
    over(image, outline(case, "n"))
    return image


# --- the time capsule -----------------------------------------------------------------------------

def capsule(taken):
    """A cement block as high as a chest, whitewashed, with a blue band, a star and a date painted by children.
    Opened, its lid leans on its side and what was left shows (0 the flares, 1 the camping kit, 2 the letters)."""
    image = canvas(*SMALL)
    flag(image, 39, 42, 40, 2)
    if taken is None:
        cocos(image, 43, 13)
    body = canvas(*SMALL)
    top = 17
    rect(body, 6, top, 30, 25, "E")
    rect(body, 6, top, 2, 25, "w")
    rect(body, 33, top, 3, 25, "F")
    rect(body, 6, 31, 27, 5, "l")
    rect(body, 33, 31, 3, 5, "U")
    rect(body, 6, 40, 30, 2, "a")
    # A star, a sun and 1986, each by a different hand.
    stamp(body, ("...r...", "...r...", "rrrrrrr", ".rrrrr.", ".rr.rr.", "rr...rr"), 9, top + 5)
    stamp(body, ("y.y.y", ".yyy.", "yyyyy", ".yyy.", "y.y.y"), 25, top + 5)
    stamp(body, ("ww.www.www.w..", ".w.w.w.w.w.w..", ".w.www.www.www", ".w...w.w.w.w.w", ".w.www.www.www"), 13, 31)
    for x, y in ((10, 38), (21, 29), (29, 39), (16, 38)):
        stamp(body, ("Fa",), x, y)
    if taken is None:
        rect(body, 4, top - 5, 34, 6, "C")
        rect(body, 4, top - 5, 34, 2, "w")
        rect(body, 4, top, 34, 1, "a")
        rect(body, 35, top - 4, 3, 5, "F")
        stamp(body, ("s.s", "ddd"), 19, top - 7)
    else:
        rect(body, 6, top - 4, 30, 4, "C")
        rect(body, 8, top - 3, 25, 4, "q")
        if taken != 0:
            for x in (10, 13):
                lay(body, ("y", "r", "r", "r"), x, top - 6, "n")
        if taken != 1:
            lay(body, ("66666", "t666B", "tyy6B"), 17, top - 5, "n")
        if taken != 2:
            lay(body, ("wwwww", "wCwCw", "RwwwR"), 25, top - 5, "n")
    over(image, outline(body, "n"))
    if taken is not None:
        lid = canvas(*SMALL)
        for row in range(20):
            rect(lid, 1 + row // 5, 22 + row, 5, 1, "w" if row < 2 else "C")
            dot(lid, 5 + row // 5, 22 + row, "F")
        over(image, outline(lid, "n"))
    return image


PICTURES = {
    "la_que_no_salio": lambda: trastos.sheet([never_left(taken) for taken in (None, 0, 1, 2)]),
    "la_maleta": lambda: trastos.sheet([suitcase(taken) for taken in (None, 0, 1, 2)]),
    "la_capsula": lambda: trastos.sheet([capsule(taken) for taken in (None, 0, 1, 2)]),
    "trapo": lambda: trastos.sheet([rag(picture) for picture in range(len(RAG))]),
}


def main(argv=None):
    return rafts.painter({f"structures/{name}": (paint_it,) for name, paint_it in PICTURES.items()}, "tierra_adentro", __doc__, argv)


if __name__ == "__main__":
    main()
