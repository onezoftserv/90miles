"""Paints the pictures and the rubber stamps of the challenges ("las medidas"): python3 -I medidas_cunos.py

Sheets, in docs/v2/art/sheets/, a column for each medida in the order of its number (ORDER: 1, 2, 4 ... 128):
- medidas.png: the picture of its row, 22x16 on nothing (RowPicture gives the well, and the dark shape).
- medidas_cuno.png: its rubber stamp, 72x48 of ink on nothing; the first row in Spanish, the second in English; and
  a last column with the place of one not won.
- medidas_cuno_chico.png: the stamp small, 18x16, on its own bit of paper and with no word, for the summary.
- mark_cuno.png: 13x12, "you have its stamp", the same on every row of the list.
Boards, in docs/v2/art/boards/medidas_cunos_*.png: every drawing beside a person, and the screens they are for.

A stamp is one ink on the window's own paper: FULL where the pad was wet, DRY where it hardly was. No line round it,
no ground of its own, and nothing turned: what is off is the ink. Page: docs/v2/art/las-medidas.md
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import kit  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from paint import (RGBA, canvas, dot, ellipse, key_at, line, noise, outline, over, polygon, recoloured,  # noqa: E402
                   rect, soft_noise, stamp)

ORDER = ("operativo", "cangrejo", "temporada", "equipaje", "fosforo", "balsa", "expediente", "encargo")
# The list on the window: the gentlest first, equals by their number.
LISTED = ("cangrejo", "encargo", "operativo", "temporada", "equipaje", "fosforo", "balsa", "expediente")
PICTURE = (22, 16)
CUNO = (72, 48)
SMALL = (18, 16)
MARK = (13, 12)

# --- The pictures of the list --------------------------------------------------------------------
# 20x14 of the 22x16: what is solid, round which the black line grows; what is loose and has none (water, smoke); and
# what stands apart from the rest. "_" is a hole.

PICTURES = {
    "operativo": ((
        "...........ww.......",
        ".........wwwC.......",
        ".......wwwwwCs......",
        ".....OOwwwwnCC......",
        ".gggOOOwwwn__Cs.....",
        "gOOOOOOwwwn__Cs.....",
        "OOOOOOOwwCn__Cs.....",
        "vOOOvvvCCCn__Cs.....",
        ".vvvvvvCCCn__C......",
        "..qq.vvssCCCCs......",
        "..qqn....ssCCs......",
        "...qqn.....ss.......",
        "...qqn..............",
        "....nn..............",
    ), (
        "....................",
        "..................w.",
        ".................w..",
        "................w...",
        "....................",
        "....................",
        "................www.",
        "....................",
        "....................",
        "................w...",
        ".................w..",
        "..................w.",
    )),
    "cangrejo": ((
        "oR..R..........R..Rr",
        "RR.RR..........RR.RR",
        "RRRRR.wr....rw.RRRRr",
        ".RRR..wk....kw..RRr.",
        "..Rr..ww....ww..Rr..",
        "..Rr...r....r...Rr..",
        "...Rr.oRRRRRRr.Rr...",
        "....RRRRRRRRRRRr....",
        "....oRRRRRRRRRRr....",
        "...oRRRRkkkkRRRRr...",
        "...RRRRkRRRRkRRRr...",
        ".rr.rRRRRRRRRRRr.rr.",
        "r..r.rrrrrrrrrr.r..r",
        "..r..............r..",
    ), ()),
    "temporada": ((
        "....................",
        "........mmmm........",
        ".....mmPmmmmi.......",
        "...mmPPmmmPPii......",
        "..mPPPmmmPPPi.......",
        "..mPPmmmPPPi........",
        ".mPPmmmPPPi.........",
        ".mPmmmPPii..........",
        ".mPmmPi.4...........",
        ".mmPii...4..........",
        "..mi.....4..........",
        "..........4..o......",
        "..........4.oo......",
        "...........oo.......",
    ), (
        "...............C....",
        "..C.............C...",
        "...C.............C..",
        "....................",
        "..............C.....",
        "...............C....",
        "................C...",
        "....................",
        "............C.......",
        ".............C......",
        "..............C.....",
    )),
    "equipaje": ((
        "............BB......",
        "...........BBt......",
        "..........BBtcl.lc..",
        ".........BBtlUlUU...",
        "........BBt...tT....",
        ".......BBt...UUUi...",
        "......BBt..clUUUUi..",
        ".....BBt..clUwUUwUi.",
        "....BBt...lUUUUUUUi.",
        "...BBt....lUUUwUUUi.",
        "..BBt.....UUwUUUwii.",
        ".BBt......UUUUUUUii.",
        "BBt........UUUUUii..",
        "Bt..........iiiii...",
    ), ()),
    "fosforo": ((
        "....................",
        "....................",
        "....................",
        "....................",
        "...............Dn...",
        "..............Ddnn..",
        "..............nnnn..",
        ".............nnnn...",
        "...........onn......",
        "........1TBb........",
        "......1TTt..........",
        "....1TTt............",
        "..1TTt..............",
        "..Tt................",
    ), (
        "................C...",
        "...............CC...",
        "...............C....",
        "................C...",
    )),
    "balsa": ((
        "....b...............",
        "...4b...............",
        "..44b...............",
        "..4Rb...............",
        ".44Rb...............",
        ".444b...............",
        "4444b...............",
        "....b...............",
        "TTTTTTTTTTTT.TTTTTT.",
        ".ttttttttttttttttttt",
        "BBB1BBBBB1BBBBB1BBB.",
        "..DDDDDD....oooooo..",
        "..DD__DD....rrrrrr..",
    ), (
        "..........ww..ww....",
        ".........wCCwwCCw...",
        "........wC.wwC.Cw...",
        "........w..wwC..C...",
        "...........wwC..w...",
        ".......C...wwC......",
        "...........wwC...C..",
        "........w..wwC..w...",
        "..........wwwwC.....",
        "..........wwwwwC....",
        "....................",
        "....................",
        "....................",
        "....................",
        "zz..zzzz.zzzz..zzzz.",
    )),
    "expediente": ((
        "....................",
        "....................",
        ".55555..............",
        "54444455555555......",
        "545555555555555.....",
        "54444444444444h.....",
        "5444444444444h......",
        "5444444444444h......",
        "5444444444444h......",
        "5444444444444h......",
        "54444444444444......",
        "54444444444444h.....",
        "54444444444444h.....",
        "hhhhhhhhhhhhhhh.....",
    ), (), (
        "...........wwwwwww..",
        "...........w_____w..",
        "...........w_bbb_w..",
        "..........w__bbb_w..",
        "..........w__222_w..",
        "..........w__222_w..",
        "..........w___2__w..",
        "..........w_rrr_w...",
        ".........w_rrrrrw...",
        ".........wwwwwwww...",
    )),
    "encargo": ((
        "..TTTTT.TTTTTT......",
        ".T55555WT55555T.....",
        "T55555W5W555555T....",
        "T55555WWW555555T....",
        "WWWWWWWtWWWWWWWt....",
        "t66666WWW66666BB....",
        "t__666W666666_BB....",
        "t__6_6W66____6BB....",
        "t6666_W66____6BB....",
        "t66666W66____6BB....",
        "ccccccccccccccNN....",
        "t66666W6666666BB....",
        "C66666W6666666BB....",
        "CCBBBBWBBBBBBBBb....",
    ), (), (
        "................wwC.",
        "..............wwwsw.",
        ".............wwwsww.",
        ".............wwsww..",
        "............wwsww...",
        "............wsww....",
        "...........sww......",
        "..........s.........",
    )),
}


def picture(name):
    """What is solid gets its line, and its "_" is cut clear: the well shows through, and the dark shape has a hole
    there. The loose has no line. What stands apart (a photo, a feather) has its own line and 1 px clear round it."""
    solid, loose, *apart = PICTURES[name]
    image = canvas(*PICTURE)
    for i, rows in enumerate((solid, *apart)):
        top = canvas(*PICTURE)
        stamp(top, [row_.replace("_", "x") for row_ in rows], 1, 1)
        outline(top, "k")
        for y in range(PICTURE[1]):
            for x in range(PICTURE[0]):
                if i and any(key_at(top, x + dx, y + dy) != "." for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                    image.set(x, y, RGBA["."])
        over(image, top)
    stamp(image, loose, 1, 1)
    return recoloured(image, {"x": "."})


# --- The ink -------------------------------------------------------------------------------------

FULL, DRY = "P", "2"
# What is drawn or written on the rubber, until it is inked: it wears a pixel at a time, and the edges by patches.
CARVED = "r"
# The stamps' letters, 9 px tall with strokes of 2: cut in rubber, not written.
LETTERS = {
    "A": (".####.", "######", "##..##", "##..##", "######", "######", "##..##", "##..##", "##..##"),
    "B": ("#####.", "######", "##..##", "##..##", "#####.", "##..##", "##..##", "######", "#####."),
    "C": (".####.", "######", "##..##", "##....", "##....", "##....", "##..##", "######", ".####."),
    "D": ("#####.", "######", "##..##", "##..##", "##..##", "##..##", "##..##", "######", "#####."),
    "E": ("######", "######", "##....", "##....", "#####.", "##....", "##....", "######", "######"),
    "F": ("######", "######", "##....", "##....", "#####.", "#####.", "##....", "##....", "##...."),
    "G": (".####.", "######", "##..##", "##....", "##.###", "##..##", "##..##", "######", ".####."),
    "H": ("##..##", "##..##", "##..##", "######", "######", "##..##", "##..##", "##..##", "##..##"),
    "I": ("##",) * 9,
    "J": ("....##", "....##", "....##", "....##", "....##", "....##", "##..##", "######", ".####."),
    "K": ("##..##", "##..##", "##.##.", "####..", "###...", "####..", "##.##.", "##..##", "##..##"),
    "L": ("##...", "##...", "##...", "##...", "##...", "##...", "##...", "#####", "#####"),
    "M": ("##...##", "###.###", "#######", "#######", "##.#.##", "##.#.##", "##...##", "##...##", "##...##"),
    "N": ("##..##", "###.##", "###.##", "######", "######", "##.###", "##.###", "##..##", "##..##"),
    "O": (".####.", "######", "##..##", "##..##", "##..##", "##..##", "##..##", "######", ".####."),
    "Q": (".####.", "######", "##..##", "##..##", "##..##", "##.###", "##.##.", "#####.", ".##.##"),
    "R": ("#####.", "######", "##..##", "##..##", "#####.", "####..", "##.##.", "##..##", "##..##"),
    "S": (".####.", "######", "##..##", "###...", ".####.", "...###", "##..##", "######", ".####."),
    "T": ("######", "######", "..##..", "..##..", "..##..", "..##..", "..##..", "..##..", "..##.."),
    "U": ("##..##", "##..##", "##..##", "##..##", "##..##", "##..##", "##..##", "######", ".####."),
    "V": ("##..##", "##..##", "##..##", "##..##", "##..##", "##..##", "######", ".####.", "..##.."),
    "W": ("##...##", "##...##", "##...##", "##.#.##", "##.#.##", "#######", "#######", "###.###", "##...##"),
    "Y": ("##..##", "##..##", "##..##", "######", ".####.", "..##..", "..##..", "..##..", "..##.."),
    " ": ("...",) * 9,
}
TALL = 9


def word_width(text):
    return sum(len(LETTERS[letter][0]) + 1 for letter in text) - 1


def put(image, rows, x, y, key=CARVED):
    """Rows of "#" cut in the rubber, with their top left at x, y."""
    for dy, row in enumerate(rows):
        for dx, mark in enumerate(row):
            if mark == "#":
                dot(image, x + dx, y + dy, key)


def words(image, lines, middle, top, step=TALL + 2):
    """The stamp's word on one row or more, each in the middle of `middle`."""
    for i, line in enumerate(lines):
        x = middle - word_width(line) // 2
        for letter in line:
            put(image, LETTERS[letter], x, top + i * step)
            x += len(LETTERS[letter][0]) + 1


def wipe(image, x, y, width=1, height=1):
    for yy in range(max(y, 0), min(y + height, image.height)):
        for xx in range(max(x, 0), min(x + width, image.width)):
            image.set(xx, yy, RGBA["."])


def front(image, rows, x, y):
    """Rows of "#" that stand before what is there: 1 px clear round them."""
    for dy, row_ in enumerate(rows):
        for dx, mark_ in enumerate(row_):
            if mark_ == "#":
                wipe(image, x + dx - 1, y + dy - 1, 3, 3)
    put(image, rows, x, y)


def box(image, x, y, width, height, corners=True):
    """An edge of 2 px; its corners are worn round."""
    rect(image, x, y, width, 2, FULL)
    rect(image, x, y + height - 2, width, 2, FULL)
    rect(image, x, y, 2, height, FULL)
    rect(image, x + width - 2, y, 2, height, FULL)
    if corners:
        for cx, cy in ((x, y), (x + width - 1, y), (x, y + height - 1), (x + width - 1, y + height - 1)):
            wipe(image, cx, cy)


def edge_of(image, shape):
    """The 2 px just inside the edge of what is drawn on `shape`."""
    near = [(dx, dy) for dx in range(-2, 3) for dy in range(-2, 3) if dx * dx + dy * dy <= 4]
    for y in range(shape.height):
        for x in range(shape.width):
            if key_at(shape, x, y) != "." and any(key_at(shape, x + dx, y + dy) == "." for dx, dy in near):
                dot(image, x, y, FULL)


def inked(cut, text, salt, dry=(0.9, 0.6), worn=0.0):
    """The print of the rubber `cut` and its word `text`: patches where the pad was dry, most of them towards the
    corner `dry` points at, and a nick here and there along the edges. What is carved only loses a pixel at a time."""
    out = over(cut.copy(), text)
    whole = out.copy()
    near = [(dx, dy) for dx in (-2, -1, 0, 1, 2) for dy in (-2, -1, 0)]
    for y in range(out.height):
        for x in range(out.width):
            if key_at(whole, x, y) not in (FULL, CARVED):
                continue
            tilt = (x / out.width - 0.5) * dry[0] + (y / out.height - 0.5) * dry[1]
            lack = soft_noise(x, y, 9, salt) * 0.5 + soft_noise(x + y // 2, y, 3, salt + 1) * 0.5 + tilt * 0.4 + worn
            if key_at(whole, x, y) == CARVED:
                # Never two together, and never where the stroke is 1 px: an O with a gap in it is a C, an E a C too.
                alone = all(key_at(out, x + dx, y + dy) != DRY for dx, dy in near)
                thick = any(all(key_at(whole, x + dx, y + dy) == CARVED for dx in (0, a) for dy in (0, b))
                            for a in (-1, 1) for b in (-1, 1))
                if alone and thick and lack > 0.78 and noise(x, y, salt + 5) > 0.74:
                    dot(out, x, y, DRY)
            elif lack > 0.90:
                wipe(out, x, y)
            elif lack > 0.81:
                dot(out, x, y, DRY)
            elif noise(x, y, salt) > 0.95 and any(
                    key_at(whole, x + dx, y + dy) == "." for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                dot(out, x, y, DRY)
    return recoloured(out, {CARVED: FULL})


# --- The eight stamps ----------------------------------------------------------------------------
# Each paints its rubber on `cut` and its word on `text`, two canvases of 72x48.

CLAW = (
    "...###.##...",
    ".#####..###.",
    ".####....###",
    "####.....###",
    "####....####",
    "#####..#####",
    ".##########.",
    "..########..",
    "....####....",
    ".....###....",
    "......####..",
    ".......####.",
)
EYE = (
    ".#####.",
    "#######",
    "#.....#",
    "#..##.#",
    "#..##.#",
    ".#####.",
    "...##..",
    "...##..",
)
CRAB = (
    "......################......",
    "...######################...",
    "..########################..",
    ".#########.......##########.",
    ".########.#######.#########.",
    "############################",
)
APPEAL = (
    "##########",
    "#........#",
    "#.######.#",
    "#........#",
    "#.#####..#",
    "#........#",
    "#.######.#",
    "#........#",
    "#.###....#",
    "#........#",
    "##########",
)


def cuno_cangrejo(cut, text, lines):
    """An open drawer of the files, and the one it is about still in it, with his appeal in his claw."""
    line(cut, 2, 18, 8, 13, FULL)
    line(cut, 69, 18, 63, 13, FULL)
    rect(cut, 8, 13, 56, 1, FULL)
    wipe(cut, 14, 12, 42, 3)
    put(cut, APPEAL, 56, 1)
    front(cut, CLAW, 13, 3)
    front(cut, tuple(row_[::-1] for row_ in CLAW), 46, 3)  # he holds the paper: he is not printed on it
    put(cut, CRAB, 21, 12)
    put(cut, EYE, 28, 4)
    put(cut, EYE, 36, 4)
    box(cut, 1, 18, 70, 30)
    put(cut, ("############", "##........##"), 30, 43)  # its handle
    words(text, lines, 36, 21)


PARCEL = (
    "..#####.#############....",
    ".######.##############...",
    "#######.################.",
    "#######.#################",
    ".######.################.",
    ".........................",
    "##....###..............##",
    "##.##..##..###.........##",
    "##.##..##.#####........##",
    "##...#.##.#####........##",
    "##.....##..###.........##",
    "##.....##..............##",
    "##.....##..............##",
    "#########################",
    "#########################",
)
FEATHER = (
    ".......####",
    ".....######",
    "....####.##",
    "...####.##.",
    "...###.###.",
    "..###.####.",
    "..##.####..",
    "..##.###...",
    "..#.##.....",
    ".##........",
    ".#.........",
    "#..........",
)
SCRAWL = (
    "..##.......................",
    ".#..#..............#.......",
    ".#..#.............#.#......",
    "..##..#.##..#.....#.#..#...",
    ".#.#.##.#.#.##.#..##..#.#..",
    "#...##..#.#.#.#.###...#..##",
    "#...#...#..##..#...###.....",
    ".###.......................",
)
QUILL = (
    "...........##",
    ".........####",
    "........####.",
    ".......#.###.",
    "......###.##.",
    ".....#####...",
    ".....#.###...",
    "....###.#....",
    "....####.....",
    "...#.#.......",
    "..##.........",
    ".##..........",
    ".#...........",
    "#............",
)


def cuno_encargo(cut, text, lines):
    """A label with its corners cut: the box, and the cousin's scrawl, signed with a feather that came out of it."""
    shape = canvas(*CUNO)
    polygon(shape, [(8, 0), (64, 0), (72, 8), (72, 40), (64, 48), (8, 48), (0, 40), (0, 8)], FULL)
    edge_of(cut, shape)
    put(cut, PARCEL, 21, 3)
    front(cut, FEATHER, 36, 2)
    put(cut, SCRAWL, 13, 33)
    rect(cut, 12, 42, 48, 1, FULL)
    put(cut, QUILL, 42, 30)
    words(text, lines, 36, 20)


RAFT = (
    "......#........",
    "......##.......",
    "......####.....",
    "......######...",
    "......#######..",
    "......#........",
    "###############",
    ".#.#.#.#.#.#.#.",
    ".#############.",
)


def cuno_operativo(cut, text, lines):
    """A ring that is two arrows going round, and a raft that did as it was told."""
    gap = 12 if len(lines) == 2 else 8
    for y in range(48):
        for x in range(72):
            dx, dy = x + 0.5 - 36, y + 0.5 - 24
            headed = -gap - 4 < dy < 0 if dx > 0 else 0 < dy < gap + 4
            if 20.6 <= math.hypot(dx, dy) <= 23.9 and abs(dy) >= gap and not headed:
                dot(cut, x, y, FULL)
    out = math.sqrt(22.2 ** 2 - (gap + 3) ** 2)
    for i in range(6):
        wide = 11 - 2 * i
        rect(cut, round(37 + out) - wide // 2, 20 - gap + i, wide, 1, FULL)
        rect(cut, round(34 - out) - wide // 2, 27 + gap - i, wide, 1, FULL)
    if len(lines) == 2:
        put(cut, RAFT, 29, 4)
        waves = ((29, 44, 38),)
    else:
        put(cut, RAFT, 29, 7)
        waves = ((26, 47, 34), (28, 45, 38))
    for left, right, y in waves:
        for x in range(left, right):
            dot(cut, x, y + (0, 0, 1, 2, 2, 1)[x % 6], FULL)
    words(text, lines, 36, 15 if len(lines) == 2 else 20)


def cuno_temporada(cut, text, lines):
    """A T-shirt on the line, washed and not ironed."""
    shape = canvas(*CUNO)
    polygon(shape, [(25, 9), (30, 13), (42, 13), (47, 9), (57, 11), (72, 23), (64, 32), (59, 28), (59, 48), (13, 48),
                    (13, 28), (8, 32), (0, 23), (15, 11)], FULL)
    edge_of(cut, shape)
    for x in range(72):
        dot(cut, x, 6 if 12 < x < 60 else 5, FULL)
    for x in (20, 49):
        rect(cut, x, 2, 3, 10, FULL)
        wipe(cut, x + 1, 4)
    put(cut, ("....#", "...#.", "..#..", ".#...", "#...."), 17, 41)
    put(cut, ("#....", ".#...", "..#..", "...#.", "....#"), 50, 41)
    put(cut, (".#", "#.", "#."), 30, 43)
    for x, y in ((3, 35), (8, 41), (67, 35), (62, 42)):
        put(cut, (".#", "##", "##"), x, y)
    words(text, lines, 36, 19)


FISH = (
    ".........#..........",
    ".........##.........",
    ".........####.......",
    "..........####....##",
    "..........####..####",
    "...........########.",
    "...........######...",
    "...........####.....",
    "..........####......",
    "........#######.....",
    "......##..#####.....",
    "##..######.####.....",
    ".#####..###.###.....",
    "..######..####......",
    "..##.#####.###......",
    "..###..####.#.......",
    "...####..###........",
    "...#######..........",
    "....#####...........",
)
OAR = (
    ".###........",
    "#####.......",
    "#####.......",
    "######......",
    "######......",
    ".######.....",
    ".######.....",
    ".######.....",
    "..#####.....",
    "...####.....",
    "....##......",
    ".....##.....",
    ".....##.....",
    ".....##.....",
    "......##....",
    "......##....",
    ".......##...",
)


def cuno_equipaje(cut, text, lines):
    """One suitcase, about to burst, with what would not go in."""
    shape = canvas(*CUNO)
    polygon(shape, [(5, 20), (14, 18), (28, 16.5), (44, 16.5), (58, 18), (67, 20), (69, 27), (70, 34), (69, 42),
                    (67, 48), (5, 48), (3, 42), (2, 34), (3, 27)], FULL)
    edge_of(cut, shape)
    box(cut, 28, 10, 18, 8)
    put(cut, FISH, 51, 0)
    put(cut, OAR, 9, 1)
    words(text, lines, 36, 22)


CANDLES = (
    "...#..................",
    "...##....#............",
    "..###....##...........",
    ".#####..###...........",
    ".##.##.#####..........",
    ".#...###..##..........",
    ".##.##.#..##..........",
    "..###..####...........",
    "...#.....#............",
    ".#####....####........",
    "######...######.......",
    "##.###...###.###......",
    "##.###....###.###.....",
    "##.###.....###.###....",
    "##.###......###.###...",
    "##.###.......###.###..",
    "######........######..",
    "######.........####...",
)


def cuno_fosforo(cut, text, lines):
    """One candle takes its light from another."""
    shape = canvas(*CUNO)
    ellipse(shape, 36, 24, 36, 24, FULL)
    edge_of(cut, shape)
    put(cut, CANDLES, 26, 4)
    words(text, lines, 36, 23, TALL + 1)


HEART = (
    ".##...##.",
    "####.####",
    "#########",
    "#########",
    ".#######.",
    "..#####..",
    "...###...",
    "....#....",
)
PLANK = (
    "...##############################...",
    "..##################################",
    ".##########################.....###.",
    "###........#########################",
    "..#################################.",
    "###################################.",
    ".##################.........########",
    "#####.....########################..",
    "..#################################.",
    "#..#################################",
    "....############.################...",
)


def cuno_balsa(cut, text, lines):
    """A seal of quality, on a plank with a hole that somebody has grown fond of."""
    for y in range(48):
        for x in range(72):
            dx, dy = (x + 0.5 - 36) / 1.42, y + 0.5 - 24
            rim = 22.6 + 1.4 * math.cos(18 * math.atan2(dy, dx))
            if rim - 2.6 <= math.hypot(dx, dy) <= rim:
                dot(cut, x, y, FULL)
    put(cut, PLANK, 18, 28)
    for dy, row_ in enumerate(HEART):
        for dx, gone in enumerate(row_):
            if gone == "#":
                wipe(cut, 32 + dx, 30 + dy)
    put(cut, (".#.", "###"), 35, 40)  # and it drips
    words(text, lines, 36, 8, TALL + 1)


# The thumb: half its width, where its tip is, and how it leans.
THUMB, THUMB_TIP, THUMB_LEANS = 7.6, (8.0, 13.0), -0.5


def photo(cut, x0, y0, width, height):
    """Somebody who moved, and across the corner the thumb of whoever took it, which did not."""
    print_ = canvas(width, height, CARVED)
    for dx, key in ((-3, DRY), (3, DRY), (0, "w")):
        middle = width / 2 - 1 + dx
        ellipse(print_, middle, 10, 5.4, 6.6, key)
        rect(print_, int(middle - 2), 15, 5, 5, key)
        ellipse(print_, middle, 29, 9.5, 11, key)
        rect(print_, int(middle - 9), 29, 19, height - 29, key)
    sine, cosine = math.sin(THUMB_LEANS), math.cos(THUMB_LEANS)
    for y in range(height):
        for x in range(width):
            dx, dy = x + 0.5 - THUMB_TIP[0], y + 0.5 - THUMB_TIP[1]
            across, along = dx * cosine + dy * sine, dy * cosine - dx * sine
            reach = math.hypot(across, min(along - THUMB, 0))
            if reach > THUMB + 1:
                continue
            nail = max(math.hypot(max(abs(across) - 1.2, 0), max(6.2 - along, 0)), abs(across), along - 9.6)
            moon = abs(math.hypot(across, along - 15.4) - 4.4) < 0.5 and along < 13.4
            dot(print_, x, y, CARVED if THUMB - 1.9 < reach <= THUMB or 3.6 < nail <= 4.7 or moon else "w")
    for x in range(width):
        dot(print_, x, 0, CARVED)
        dot(print_, x, height - 1, CARVED)
    for y in range(height):
        dot(print_, 0, y, CARVED)
        dot(print_, width - 1, y, CARVED)
    over(cut, recoloured(print_, {"w": "."}), x0, y0)


def cuno_expediente(cut, text, lines):
    """The card of a file, with its photo."""
    box(cut, 0, 1, 72, 46)
    photo(cut, 4, 5, 22, 38)
    words(text, lines, 48, 13 if len(lines) == 2 else 8, 12 if len(lines) == 2 else 11)


CUNOS = {  # the rubber, its word in Spanish and in English, the salt of its ink, how worn
    "operativo": (cuno_operativo, ("CIRCULE",), ("MOVE", "ALONG"), 37, -0.10),
    "cangrejo": (cuno_cangrejo, ("QUEJA", "ARCHIVADA"), ("CASE", "CLOSED"), 3, 0.0),
    "temporada": (cuno_temporada, ("SECAR", "AL SOL"), ("LINE", "DRY"), 54, 0.0),
    "equipaje": (cuno_equipaje, ("UN SOLO", "BULTO"), ("ONE BAG", "ONLY"), 80, 0.0),
    "fosforo": (cuno_fosforo, ("CANDELA", "AJENA"), ("BORROWED", "FIRE"), 64, 0.0),
    "balsa": (cuno_balsa, ("COMO", "NUEVA"), ("LIKE", "NEW"), 105, 0.0),
    "expediente": (cuno_expediente, ("FOTO", "MOVIDA"), ("CAME", "OUT", "BLURRY"), 183, 0.0),
    "encargo": (cuno_encargo, ("ENTREGADO",), ("DELIVERED",), 20, 0.0),
}


def cuno(name, english=False):
    rubber, spanish, translated, salt, worn = CUNOS[name]
    cut, text = canvas(*CUNO), canvas(*CUNO)
    rubber(cut, text, translated if english else spanish)
    return inked(cut, text, salt, worn=worn)


def no_cuno():
    """The place of a stamp not won: the dashes the game puts round what is not there yet."""
    image = canvas(*CUNO)
    for x in range(4, 68):
        if (x - 4) % 8 < 5:
            dot(image, x, 1, "6")
            dot(image, x, 46, "6")
    for y in range(4, 44):
        if (y - 4) % 8 < 5:
            dot(image, 1, y, "6")
            dot(image, 70, y, "6")
    return image


# --- The small ones, and the mark ----------------------------------------------------------------

# "+" is where the ink is thin: whoever moved, a moment later. One thing on each, for at this size two things are a third.
SMALLS = {
    "operativo": (
        ".....#####......",
        "...#########..#.",
        "..###.....###.#.",
        ".##........####.",
        ".#.....#....###.",
        ".......##..####.",
        ".......###......",
        ".......####.....",
        "....#########...",
        ".....#######....",
        ".####...........",
        ".###..........#.",
        ".####........##.",
        ".#.###.....###..",
        ".#..#########...",
        "......#####.....",
    ),
    "cangrejo": (
        ".##.#......#.##.",
        "##.##......##.##",
        "##.##......##.##",
        ".###.##..##.###.",
        "..#..##..##..#..",
        "..##..#..#..##..",
        "...##########...",
        "..############..",
        ".##############.",
        "###############.",
        ".#####....#####.",
        ".####.####.####.",
        ".##.########.##.",
        "#..#.######.#..#",
        "..#..........#..",
    ),
    "temporada": (
        "################",
        "....#......#....",
        "...##......##...",
        "..####....####..",
        ".##..######..##.",
        "##............##",
        "##.#........#.##",
        ".###........###.",
        "...#........#...",
        "...#........#...",
        "...#...#....#...",
        "...#..#.....#...",
        "...##########...",
    ),
    "equipaje": (
        ".....######.....",
        ".....#....#.....",
        ".....#....#.....",
        ".##############.",
        "##.##......##.##",
        "#..##......##..#",
        "#..##......##..#",
        "################",
        "#..##.####.##..#",
        "#..##..##..##..#",
        "#..##......##..#",
        "##.##......##.##",
        ".##############.",
    ),
    "fosforo": (
        "...#.....#......",
        "..##....##......",
        ".#####.#####....",
        ".##.##.##.##....",
        ".##.##.##.##....",
        "..###...###.....",
        "...#.....#......",
        ".####....###....",
        ".#.##...#.###...",
        ".#.##...##.###..",
        ".#.##....##.###.",
        ".#.##.....##.###",
        ".####......#####",
        ".####.......###.",
    ),
    "balsa": (
        "......#..#......",
        "...##.####.##...",
        "..#.##....##.#..",
        "..##........##..",
        "..#..##..##..#..",
        ".##.########.##.",
        ".#..########..#.",
        "##..########..##",
        ".#...######...#.",
        ".##...####...##.",
        "..#....##....#..",
        "..##........##..",
        "..#.##....##.#..",
        "...##.####.##...",
        "......#..#......",
    ),
    "expediente": (
        "################",
        "#..............#",
        "#..####+++.....#",
        "#.######+++....#",
        "#.######+++....#",
        "#.######+++....#",
        "#..####+++.....#",
        "#...##+++......#",
        "#.#######+++...#",
        "##########+++..#",
        "##########+++..#",
        "################",
        "#..............#",
        "#..............#",
        "################",
    ),
    "encargo": (
        "............###.",
        "...........####.",
        "..........####..",
        ".#######.####...",
        "#...##...###.#..",
        "#...##...##..#..",
        "#######.##.####.",
        "#...##..#.....#.",
        "#.#.##.###....#.",
        "#...##.###....#.",
        "#.#.##.###....#.",
        "#...##........#.",
        "#...##........#.",
        "###############.",
    ),
}


def small(name):
    image = canvas(*SMALL, "4")
    rect(image, 17, 0, 1, 16, "5")
    rect(image, 0, 15, 18, 1, "5")
    rows = SMALLS[name]
    put(image, rows, 1, (16 - len(rows)) // 2, FULL)
    stamp(image, [row_.replace("#", ".").replace("+", DRY) for row_ in rows], 1, (16 - len(rows)) // 2)
    return image


def mark():
    """The rubber stamp itself, seen from its side: a tall handle on a wide flat foot, inked under it. With a low
    round handle, or a foot that opens downwards, it is the bell of a counter."""
    image = canvas(*MARK)
    stamp(image, (
        "....kkkkk....",
        "...k4TttBk...",
        "...kTtttBk...",
        "...kttBBbk...",
        "....ktBbk....",
        "....ktBbk....",
        "kkkkkTBbkkkkk",
        "k4TTTTTTTtttk",
        "ktttttttttBBk",
        "kBBBBBBBBBBbk",
        "kPPPPPPPPPPPk",
        "kkkkkkkkkkkkk",
    ), 0, 0)
    return image


# --- The game's own window, for the boards -------------------------------------------------------

UI = kit.ART / "ui"
INK, QUIET = "p", "b"
FACES = {}


def glyphs(face):
    if face not in FACES:
        drawn = letters.read(letters.DEFAULT_LETTERS / f"{face}.txt")
        FACES[face] = letters.build_face(letters.FACES[face], drawn, [])[1]
    return FACES[face]


def text_width(text, face="chica"):
    return sum(glyphs(face)[letter].advance for letter in text)


def write(image, text, x, y, key=INK, face="chica"):
    """`text` in the game's own letters, the top of its capitals on y."""
    base = y + glyphs(face)["H"].top
    for letter in text:
        glyph = glyphs(face)[letter]
        for px, up in glyph.pixels():
            dot(image, x + px, base - 1 - up, key)
        x += glyph.advance
    return x


def wrapped(text, width, face="chica"):
    rows, row = [], ""
    for one in text.split(" "):
        longer = f"{row} {one}" if row else one
        if text_width(longer + " ", face) <= width:  # as the engine counts, the space that ends the row too
            row = longer
        else:
            rows.append(row)
            row = one
    return rows + [row]


def ui(name):
    return png.read_png(UI / f"{name}.png")


def plate(name, width, height, edge=3):
    """A box of the theme at a size: its corners whole, the rest laid again and again."""
    source = ui(name)
    out = png.blank(width, height)

    def at(value, size, whole):
        if value < edge:
            return value
        return whole - (size - value) if value >= size - edge else edge + (value - edge) % (whole - 2 * edge)
    for y in range(height):
        for x in range(width):
            out.set(x, y, source.get(at(x, width, source.width), at(y, height, source.height)))
    return out


def laid(image, top, x, y, share):
    """`top` over `image` with `share` of its colour, as the theme's modulate does."""
    for yy in range(top.height):
        for xx in range(top.width):
            pixel = top.get(xx, yy)
            if pixel[3]:
                under = image.get(x + xx, y + yy)
                image.set(x + xx, y + yy, tuple(round(p * share + u * (1 - share))
                                                for p, u in zip(pixel[:3], under[:3])) + (255,))


NAMES = {
    "operativo": "Operativo nacional", "cangrejo": "La venganza del cangrejo", "temporada": "Temporada ciclónica",
    "equipaje": "Equipaje de mano", "fosforo": "Ni un fósforo", "balsa": "Balsa de segunda mano",
    "expediente": "Ya tienes expediente", "encargo": "El encargo",
}
CLASHES = {"operativo": ("temporada", "expediente"), "expediente": ("operativo", "temporada"),
           "fosforo": ("temporada",), "balsa": ("temporada",),
           "temporada": ("operativo", "fosforo", "balsa", "expediente")}
# What the boards read, from each change's lines.md and from las-medidas/lines.md.
HEAD = (("Las medidas", "Hasta dos. Estas las pones tú, que ya era hora.",
         "Si llegas, te ponen el cuño. Más nada.", "Volver"),
        ("The measures", "Up to two. This time you're the one making them, and about time.",
         "Make it across and you get the rubber stamp. That's all.", "Back"))
TWO = ("Dos juntas no se suman: se multiplican, como las colas.",
       "Two together don't add up. They multiply, like lines.")
SAID = {
    ("operativo", False): (
        "Operativo nacional",
        "«Se refuerza la vigilancia en todo el archipiélago, según disponibilidad de combustible.»",
        "O sea, hasta el mediodía.",
        "Qué cambia: Hay lancha en casi todos los cayos, y de día ve cualquier balsa que sale. Una vez al día se queda "
        "sin combustible: el altavoz dice la hora. Espérala a la sombra.",
        "Aprieta. No va con: Temporada ciclónica y Ya tienes expediente.",
        "Cuño: CIRCULE", "Te mandaron a circular y circulaste: noventa millas."),
    ("expediente", True): (
        "Ya tienes expediente (They've got a file on you)",
        "\"Be advised that your file has already made the crossing. You have not.\"",
        "Did it get there dry? I'm not promising anything.",
        "What changes: The plane and the drone photograph you in the open, and your fire too. Every photo is a cutter "
        "on the next crossing. They already have one.",
        "Pinches hard. Doesn't go with: Operativo nacional and Temporada ciclónica.",
        "Rubber stamp: CAME OUT BLURRY", "The photo in your file came out blurry. The only clear thing is the thumb."),
    ("temporada", False): (
        "Temporada ciclónica",
        "«La temporada ciclónica se extiende hasta nuevo aviso.»",
        "El aviso se lo llevó el viento.",
        "Qué cambia: Una turbonada cada siete u ocho minutos. Golpea la balsa que no esté amarrada, y si sales con una "
        "en camino te cae en el mar. Una lona recoge la lluvia.",
        "Aprieta. No va con: Operativo nacional, Ni un fósforo, Balsa de segunda mano y Ya tienes expediente.",
        "Cuño: todavía no lo tienes.", ""),
}


def behind():
    """The title's sky and city, in the shade a window lays over them."""
    image = canvas(640, 360, "n")
    for name in ("title_sky", "title_city"):
        over(image, ui(name))
    laid(image, canvas(640, 360, "k"), 0, 0, 0.4)
    return image


def row(image, name, x, y, width, tall, *, ticked=None, shut=False, focus=False, won=False, face="chica", label=""):
    """A row of a list as RowPicture leaves it."""
    button = plate("button", width, tall)
    if shut:
        laid(image, button, x, y, 0.3)
    else:
        over(image, button, x, y)
    rect(image, x + 1, y + 1, 22, tall - 2, "i" if shut else "7")
    rect(image, x + 23, y + 1, 1, tall - 2, "n")
    shown = picture(name)
    if shut:
        shown = recoloured(shown, {key: "k" for key in RGBA if key != "."})
    over(image, shown, x + 1, y + 1 + (tall - 2 - 16) // 2)
    letters_tall = glyphs(face)["H"].top
    write(image, label or NAMES[name], x + 28, y + (tall - letters_tall) // 2, INK if shut else "y" if focus else "1",
          face)
    right = x + width - 5
    if ticked is not None:
        tick = ui("check_on_dark" if ticked else "check_off_dark")
        tick = kit.scaled(tick, 2) if face == "grande" else tick
        over(image, tick, right - tick.width, y + (tall - tick.height) // 2)
        right -= tick.width + 6
    if won:
        over(image, mark(), right - MARK[0], y + (tall - MARK[1]) // 2)
    if focus:
        over(image, plate("focus_ring", width + 2, tall + 2, 2), x - 1, y - 1)


def window(focus, english, ticked, won, phone=False):
    """«Las medidas» on the whole 640x360, at a computer or on a phone, laid out as las-medidas says."""
    face = "grande" if phone else "chica"
    line, tall, gap = (16, 32, 3) if phone else (10, 18, 3)
    listed = 236 if phone else 204
    name, notice, answer, changes, hard, stamped, praise = SAID[focus, english]
    left, wide = (8, 624) if phone else (32, 576)
    said = wide - 16 - listed - (19 if phone else 10)
    text_tall = 16 if phone else 8
    blocks = [wrapped(text, said, face) for text in (notice, answer, changes, hard)]
    used = 16 + 5 + sum(len(rows) * line - line + text_tall + 5 for rows in blocks) + 8
    held = 242 if phone else max(8 * tall + 7 * gap, used + CUNO[1])
    whole = 352 if phone else held + 88
    top = (361 - whole) // 2
    image = behind()
    over(image, plate("panel_paper", wide, whole), left, top)
    head = HEAD[english]
    x, y = left + 8, top + 6
    write(image, head[0], left + (wide - text_width(head[0], "grande")) // 2, y + 2, INK, "grande")
    write(image, head[1], left + (wide - text_width(head[1], face)) // 2, y + 21 + (2 if phone else 0), QUIET, face)
    y += 21 + text_tall + 5
    rect(image, x, y + 1, wide - 16, 1, "B")
    y += 8
    shown = canvas(640, 400, "T")
    for i, one in enumerate(LISTED):
        shut = any(one in CLASHES.get(other, ()) for other in ticked)
        row(shown, one, x, 1 + i * (tall + gap), listed, tall, ticked=one in ticked, shut=shut,
            focus=one == focus, won=one in won, face=face)
    # A list longer than the window scrolls until the row in focus is in view.
    rolled = max(0, (LISTED.index(focus) + 1) * (tall + gap) - gap + 2 - held)
    over(image, kit.cut(shown, x - 1, rolled, listed + 2, held + 1), x - 1, y - 1)
    if phone:  # the bar of a list with more than it shows
        long = held * held // (8 * (tall + gap) - gap)
        for bar, start, end in (("pbbbbp", 0, held), ("nTttBn", rolled, rolled + long)):
            for yy in range(start, min(end, held)):
                stamp(image, (bar,), x + listed + 3, y + yy)
    at, down = x + listed + (19 if phone else 10), y
    write(image, name, at, down + 2, INK, "grande")
    down += 19 if phone else 21
    for i, rows in enumerate(blocks):
        for text in rows:
            write(image, text, at, down + (3 if phone else 0), QUIET if i == 1 else INK, face)
            down += line
        down += text_tall - line + (4 if phone else 5)
        if i == 1:
            rect(image, at, down + (2 if phone else 1), said, 1, "B")
            down += 7 if phone else 8
    if focus in won:
        write(image, stamped, at, down + (3 if phone else 0), INK, face)
        for i, text in enumerate(wrapped(praise, said - CUNO[0] - 8, face)):
            write(image, text, at, down + (5 if phone else 0) + (i + 1) * line, QUIET, face)
        over(image, cuno(focus, english), at + said - CUNO[0], down + phone)
    else:
        write(image, stamped, at, down + (3 if phone else 0), QUIET, face)
        over(image, no_cuno(), at + said - CUNO[0], down + phone)
    y += held + 5
    rect(image, x, y + 1, wide - 16, 1, "B")
    y += 8
    foot = TWO[english] if len(ticked) == 2 else head[2]
    write(image, foot, x, y + (tall - text_tall) // 2 + (2 if phone else 0), QUIET, face)
    back = max(text_width(head[3], face) + 12, 128 if phone else 0)
    over(image, plate("button", back, tall), left + wide - 8 - back, y)
    write(image, head[3], left + wide - 8 - back + (back - text_width(head[3], face)) // 2,
          y + (tall - glyphs(face)["H"].top) // 2, "1", face)
    return image


def things_board():
    """Every drawing at 4x, beside a person: the pictures lit and shut, the small ones in the summary's well, the
    stamps in both languages, and the mark on a row, on the row in focus and on a shut one."""
    board = canvas(400, 326, "T")
    over(board, kit.pose(kit.person(hair="hair_1"), "down"), 2, 8)
    for i, name in enumerate(LISTED):
        x = 38 + i * 27
        rect(board, x, 6, 22, 16, "7")
        over(board, picture(name), x, 6)
        rect(board, x, 26, 22, 16, "i")
        over(board, recoloured(picture(name), {key: "k" for key in RGBA if key != "."}), x, 26)
        prize(board, name, 266 + (i % 4) * 30, 2 + (i // 4) * 24)
        for english in (0, 1):
            over(board, cuno(name, bool(english)), 12 + (i % 2) * 192 + english * 88, 54 + (i // 2) * 60)
    row(board, "encargo", 4, 300, 121, 18, ticked=False, won=True)
    row(board, "fosforo", 129, 300, 132, 18, ticked=True, won=True, focus=True)
    row(board, "fosforo", 265, 300, 132, 18, ticked=False, won=True, shut=True)
    return kit.scaled(board, 4)


def prize(image, name, x, y):
    """The well a prize has on the run summary, with the small stamp in it."""
    over(image, plate("slot_selected", 20, 20), x, y)
    over(image, small(name), x + 1, y + 2)


def mounted(image, name, x, y, won=True):
    """The picture at three times its size as «Lo visto» holds it: its line, and the page's four paper corners."""
    rect(image, x, y, 68, 50, "p")
    rect(image, x + 1, y + 1, 66, 48, "7" if won else "i")
    shown = picture(name)
    if not won:
        shown = recoloured(shown, {key: "k" for key in RGBA if key != "."})
    over(image, kit.scaled(shown, 3), x + 1, y + 1)
    for right in (0, 1):
        for low in (0, 1):
            for i in range(11):
                yy = y + 49 - i if low else y + i
                for j in range(11 - i):
                    edge = i == 0 or j in (0, 10 - i)
                    dot(image, x + 67 - j if right else x + j, yy, "p" if edge else "T" if i == 1 and not low else "t")


def memories_board():
    """At 2x, two pieces of the game's screens: «Lo visto» of Recuerdos, on one won and on one that is not, and what
    was won on the run summary."""
    image = canvas(784, 262, "T")
    won = ("cangrejo", "encargo", "balsa")
    end = write(image, "Medidas: 3 de 8", 4, 5) + 5
    for i in range(8):  # the game's little bar of cells
        rect(image, end + i * 6, 5, 7, 7, "p")
        stamp(image, ("ggggg", "GGGGG", "GGGGG", "eeeee", "eeeee") if i < 3 else ("ttttt",) * 5, end + i * 6 + 1, 6)
    for i, name in enumerate(LISTED):
        row(image, name, 3, 15 + i * 20, 252, 18, shut=name not in won, focus=name == "cangrejo")
    for x, wide, name, told in (
            (276, 286, "cangrejo", (("QUEJA ARCHIVADA. El cangrejo apeló. Todavía 'tá esperando respuesta.",),
                                    ("«El compañero cangrejo ha presentado una queja formal.»", "Y trajo testigos.",
                                     "Con esta llegaste una vez."))),
            (578, 200, "expediente", (("«Se le informa que su expediente ya cruzó. Usted, todavía no.»",
                                       "¿Y llegó seco? Porque yo no prometo na'.",
                                       "Con esta todavía no has llegado."),))):
        mounted(image, name, x, 5, name in won)
        over(image, cuno(name) if name in won else no_cuno(), x + 78, 6)
        write(image, NAMES[name], x, 63, INK, "grande")
        y = 83
        for part in told:
            for text in part:
                for one in wrapped(text, wide):
                    write(image, one, x, y)
                    y += 10
            y += 3
    rect(image, 0, 184, 784, 78, "1")
    again = "Con esta has llegado %d veces."
    for i, (name, title, use) in enumerate((
            ("expediente", "Te pusieron el cuño: FOTO MOVIDA.",
             "La foto del expediente salió movida. Lo único claro es el dedo."),
            ("operativo", "Otra vez el cuño: CIRCULE.", again % 3),
            ("encargo", "Te pusieron el cuño: ENTREGADO.", "Tu primo firmó sin leer. Es de familia."),
            ("equipaje", "Te pusieron el cuño: UN SOLO BULTO.",
             "Seis artículos y una balsa. Si contaba, ya es tarde."),
            ("fosforo", "Otra vez el cuño: CANDELA AJENA.", again % 2),
            ("cangrejo", "Otra vez el cuño: QUEJA ARCHIVADA.", again % 4))):
        x, y = 6 + (i % 3) * 262, 190 + (i // 3) * 36
        prize(image, name, x, y)
        write(image, title, x + 26, y, "i")
        for j, part in enumerate(wrapped(use, 230)):
            write(image, part, x + 26, y + 11 + j * 10)
    return kit.scaled(image, 2)


def check(sheets):
    found = []
    for name, image, size in sheets:
        if (image.width, image.height) != size:
            found.append(f"{name} is {image.width}x{image.height}")
        found += kit.problems(image, outlined=(), name=name)
    return found


def main():
    pictures, stamps = canvas(22 * 8, 16), canvas(72 * 9, 96)
    smalls = canvas(18 * 8, 16)
    for i, name in enumerate(ORDER):
        over(pictures, picture(name), i * 22, 0)
        over(smalls, small(name), i * 18, 0)
        for english in (0, 1):
            over(stamps, cuno(name, bool(english)), i * 72, english * 48)
    for english in (0, 1):
        over(stamps, no_cuno(), 8 * 72, english * 48)
    sheets = (("medidas", pictures, (176, 16)), ("medidas_cuno", stamps, (648, 96)),
              ("medidas_cuno_chico", smalls, (144, 16)), ("mark_cuno", mark(), MARK))
    found = check(sheets)
    if found:
        raise SystemExit("\n".join(found))
    for name, image, _ in sheets:
        kit.write(image, name)
    kit.write(things_board(), "medidas_cunos_cosas", kit.BOARDS)
    kit.write(memories_board(), "medidas_cunos_recuerdos", kit.BOARDS)
    first = window("operativo", False, ("encargo", "operativo"), ("cangrejo", "operativo", "balsa"))
    kit.write(kit.scaled(first, 2), "medidas_cunos_pantalla", kit.BOARDS)
    others = [window("expediente", True, (), ("expediente", "encargo", "fosforo")),
              window("temporada", False, ("cangrejo",), ("cangrejo",)),
              window("operativo", False, ("encargo", "operativo"), ("operativo", "cangrejo"), phone=True),
              window("expediente", True, (), ("expediente",), phone=True)]
    kit.write(kit.stacked([kit.side_by_side(others[:2], 8), kit.side_by_side(others[2:], 8)], 8),
              "medidas_cunos_pantallas", kit.BOARDS)
    print("medidas_cunos: 4 sheets, 4 boards")


if __name__ == "__main__":
    main()
