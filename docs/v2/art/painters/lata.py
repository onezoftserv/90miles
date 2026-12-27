"""La lata (change la-lata): the old cracker tin half sunk in the sand, open and closed, the small one that hangs
from the arrow's board, and the sign that says there is nothing there.

Writes docs/v2/art/sheets/lata.png (four cells of 16x16: open and empty, closed, hung, hung and swung) and
sign_lata.png (two cells of 24x34: the tin at its right, the tin at its left), what names them in the game
(docs/v2/art/data/lata_frames.tres and sign_lata.txt) and the boards docs/v2/art/boards/lata_*.png. The arrow's
post, its paper, the man in yellow and the night come from amarillo.py.

Usage: python3 -I docs/v2/art/painters/lata.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import amarillo  # noqa: E402
import balsa  # noqa: E402
import png  # noqa: E402
from paint import canvas, dot, key_at, outline, over, rect, stamp  # noqa: E402

CELL = 16
OPEN, CLOSED, HUNG, SWUNG = range(4)

# ---- the tin

## The house tin every house keeps for something else, round and seen from a little above: a pressed lid of bare metal
## with a ring in it, faded blue paint and the round cracker that was its picture, because it can have no name. The wind
## has heaped the sand on its right side; the heap is ground, so it has no outline and its lower edge is broken.
BODY = (
    ".n77777777777n..",
    ".nM99W4449988n..",
    ".nM9W44B44988n..",
    ".nM94B444t988n..",
    ".nM9444B4t98WWW.",
    ".nM994ttt98WSSSt",
    ".nM9999999WSSSSt",
    "tWWSW99WWSSSSSZt",
    ".tZZttZZSSZZttt.",
)
LID = (
    "...nnnnnnnnn....",
    "..nwwCCCCCCsn...",
    ".nwCsssssssCsn..",
    "nwCCwwwwwwCCCsn.",
    "naswCCCCCCCCsan.",
    "nCsaaaaaaaaaadn.",
    "nCCssssssoaaadn.",
)
## Open, the lid is gone: the same oval is the mouth, dark, with nothing in it, and light on the back of the rim.
MOUTH = (
    "...nnnnnnnnn....",
    "..nCCCsssssan...",
    ".nCppppiiiiian..",
    "nCnnnnnppppiian.",
    "nwnnnnnnnnnnnan.",
    "nsCnnnnnnnnnsan.",
    ".nsCwwwCCCssan..",
)
TIN_CLOSED = LID + BODY
TIN_OPEN = MOUTH + BODY
## The small one, without its wire: the lid (its first rows) stays under the wire and the rest swings a pixel. It hangs
## by the middle of the lid: a handle from side to side would make a bucket of it.
TIN_SMALL = (
    "..nnnnnnn..",
    ".nwwCCCCsn.",
    "nwCsssssCsn",
    "nssaaaaaadn",
    ".nM944498n.",
    ".nM444Bt8n.",
    ".nM4B44t8n.",
    ".nM444Bt8n.",
    ".nM94tt98n.",
    ".nnnnnnnnn.",
)
SMALL_LID_ROWS = 4
WIRE_X = 7
WIRE_ROWS = 3


def from_rows(rows):
    image = canvas(CELL, CELL)
    stamp(image, rows, 0, 0)
    return image


def small(lean):
    """The hung tin in its cell, its wire's top at (WIRE_X, 0), the body under the lid `lean` px aside."""
    image = canvas(CELL, CELL)
    rect(image, WIRE_X, 0, 1, WIRE_ROWS, "p")
    dot(image, WIRE_X + 1, 1, "p")
    half = len(TIN_SMALL[0]) // 2
    stamp(image, TIN_SMALL[SMALL_LID_ROWS:], WIRE_X - half + lean, WIRE_ROWS + SMALL_LID_ROWS)
    # The last row closes the lid's outline where the body has swung from under it.
    stamp(image, TIN_SMALL[:SMALL_LID_ROWS] + (".n.........",), WIRE_X - half, WIRE_ROWS)
    return image


def tins():
    return [from_rows(TIN_OPEN), from_rows(TIN_CLOSED), small(0), small(1)]


# ---- the sign

SIGN_CELL = (24, 34)
POST_X = 10
## The official plate: a red ring with a bar through it, and level lines of print. No blue on it, or with the white and
## the red it is a flag.
PLATE = (
    "wwwwwwwwwwwwwwwwwwwwwC",
    "wwwrrrrrwwwwwwwwwwwwwC",
    "wwrrwwwrrwwwaaaaaaaawC",
    "wrrrwwwwwrwwwwwwwwwwwC",
    "wrwrrwwwwrwwaaaaaawwwC",
    "wrwwrrwwwrwwwwwwwwwwwC",
    "wrwwwrrwwrwwaaaaaaaawC",
    "wrwwwwrrwrwwwwwwwwwwwC",
    "wwrrwwwrrwwwaaaawwwwwC",
    "wwwrrrrrwwwwwwwwwwwwwC",
    "CCCCCCCCCCCCCCCCCCCCCC",
)
PLATE_AT = (1, 2)
## Somebody's flap of a box under it, hung from one nail, so its far end has dropped two px; torn below, where the
## corrugated edge shows. The arrow is a fast scrawl down to the corner beside the tin. Drawn for a tin at the right;
## "t" takes its light and its shade from where it is on the edge.
CARD = (
    "ttttt.........",
    "ttttdttttt....",
    "tttttttttttttt",
    "ttnnttttttttnt",
    "tttnnnttttnntt",
    "ttttnnnnttnntt",
    "tttttnnnnnnntt",
    "tttttttnnnnntt",
    "tttttttnnnnntt",
    "4BttnnnnnnnntB",
    ".4B4tttttttttt",
    ".....B4B4ttttt",
    ".........B4B4B",
)
CARD_AT = {True: (8, 17), False: (2, 17)}


def card(tin_right):
    """The cardboard, mirrored for a tin at the left, with its light from the left either way."""
    rows = CARD if tin_right else [row[::-1] for row in CARD]
    image = canvas(*SIGN_CELL)
    stamp(image, rows, *CARD_AT[tin_right])
    flat = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if key_at(flat, x, y) != "t":
                continue
            if "." in (key_at(flat, x - 1, y), key_at(flat, x, y - 1)):
                dot(image, x, y, "5")
            elif key_at(flat, x + 1, y) == ".":
                dot(image, x, y, "6")
    return outline(image, "p", corners=True)


def sign(tin_right=True):
    image = canvas(*SIGN_CELL)
    for y in range(1, SIGN_CELL[1] - 1):
        stamp(image, ("66Bb",), POST_X, y)
    outline(image, "n")
    over(image, card(tin_right))
    plate = canvas(*SIGN_CELL)
    stamp(plate, PLATE, *PLATE_AT)
    return over(image, outline(plate, "n", corners=True))


# ---- where the small one hangs

## The cell's top left in the post's own cell, for the board pointing left and right: always the tail end of the
## board, never the tip, and clear of the paper between them.
HUNG_AT = {False: (19, 15), True: (-4, 15)}


def hang(image, origin, right, swung=False):
    """The small tin on the post standing at `origin`."""
    x, y = HUNG_AT[right]
    return over(image, small(1 if swung else 0), origin[0] - amarillo.POST_ORIGIN[0] + x,
                origin[1] - amarillo.POST_ORIGIN[1] + y)


# ---- boards

def lay_tin(image, x, y, look):
    """The tin on the cell whose middle is x, y: its cell's foot 6 px under it."""
    return over(image, tins()[look], x - 8, y + 6 - CELL)


def lay_both(image, x, y, look, tin_right=True):
    """The sign on the cell whose middle is x, y (StructureLook stands it on its origin, over a round shadow), and the
    tin, over it, on the cell beside it."""
    amarillo.shade(image, x, y - 0.5, 6.5, 2.5)
    over(image, sign(tin_right), x - SIGN_CELL[0] // 2, y - SIGN_CELL[1])
    return lay_tin(image, x + (16 if tin_right else -16), y, look)


def spot(look, tin_right, under, hour):
    """A person, then the sign and the tin on two cells side by side."""
    image = kit.ground(under, 82, 46)
    amarillo.stand(image, kit.pose(kit.person(hair="hair_0", skin=2), "down"), 15, 36)
    lay_both(image, 44 if tin_right else 60, 36, look, tin_right)
    return image if hour == "day" else kit.at_hour(image, hour)


def board_tin():
    places = ((CLOSED, True), (OPEN, True), (CLOSED, False))
    strips = [kit.side_by_side([spot(look, right, under, hour) for look, right in places], 1)
              for under, hour in (("beach", "day"), ("shingle", "day"), ("beach", "night"), ("beach", "fog"))]
    kit.write(kit.scaled(kit.stacked(strips, 1), 6), "lata_cerca", kit.BOARDS)


## A free beach cell on a captured island of each kind, where the sign goes; the tin takes the next one. The rocky
## island's beach is shingle, and it is the hardest ground for both.
BEACHES = (
    ("coast_cay_plain_2", 216, 664, CLOSED, "day"),
    ("reef_traps_plain_3", 184, 856, CLOSED, "day"),
    ("rock_colony_plain_4", 408, 520, CLOSED, "day"),
    ("lighthouse_caridad_plain_4", 504, 344, OPEN, "day"),
    ("mangrove_maze_plain_3", 616, 936, OPEN, "day"),
    ("rock_colony_plain_4", 408, 520, OPEN, "night"),
)


def board_islands():
    cells = []
    for name, x, y, look, hour in BEACHES:
        island = lay_both(png.read_png(kit.CAPTURES / f"{name}.png"), x, y, look)
        cell = kit.cut(island, x - 44, y - 44, 104, 64)
        cells.append(cell if hour == "day" else kit.at_hour(cell, hour))
    rows = [kit.side_by_side(cells[i:i + 3], 1) for i in (0, 3)]
    kit.write(kit.scaled(kit.stacked(rows, 1), 5), "lata_islas", kit.BOARDS)


def board_arrow():
    """The post with its paper and the small tin, both ways it points, at rest and swung; then the two places where
    the man in yellow stands at the tail end of the board, right beside the tin."""
    man, lifted = amarillo.man(), amarillo.stops()["down"][1]
    strips = []
    for under, hour in (("beach", "day"), ("shingle", "day"), ("beach", "night"), ("beach", "fog")):
        image = kit.ground(under, 318, 54)
        amarillo.stand(image, kit.pose(kit.person(hair="hair_1"), "down"), 18, 36)
        for index, (right, swung) in enumerate(((False, False), (False, True), (True, False), (True, True))):
            origin = (54 + 38 * index, 36)
            amarillo.put_post(image, origin, right, 1 if swung else 0)
            hang(image, origin, right, swung)
        beside = ((212, False, 1, lifted), (300, True, -1, kit.pose(man, "down")))
        for x, right, side, figure in beside:
            amarillo.put_post(image, (x, 36), right, 0)
            hang(image, (x, 36), right, True)
            amarillo.beside(image, (x, 36), side, "down", figure)
        image = image if hour == "day" else kit.at_hour(image, hour)
        for x, _right, side, _figure in beside if hour == "night" else ():
            amarillo.put_lantern(image, (x, 36), side, "lit")
        strips.append(image)
    kit.write(kit.scaled(kit.stacked(strips, 1), 5), "lata_flecha", kit.BOARDS)


## Where the sign stands in the whole screens, on the beach below the raft's site; the tin is in the next cell.
SCREEN_SIGN = (264, 760)
SCREEN_PLAYER = (246, 758)


def screens():
    """An island with the sign and its tin has no tin on its arrow, and the other way round."""
    blue = kit.person(hair="hair_0", cloth=kit.PLAYERS["blue"], skin=2)
    sheet = amarillo.man()
    here = lay_both(amarillo.put_post(amarillo.bare_island(), amarillo.ISLAND_POST, False, 0), *SCREEN_SIGN, CLOSED)
    amarillo.beside(here, amarillo.ISLAND_POST, -1, "down", kit.pose(sheet, "down"))
    amarillo.stand(here, kit.pose(blue, "side"), *SCREEN_PLAYER)
    kit.write(kit.scaled(amarillo.finish(here, "day"), 2), "lata_pantalla_dia", kit.BOARDS)
    night = lay_both(here, *SCREEN_SIGN, OPEN)
    kit.write(kit.scaled(amarillo.finish(night, "night", SCREEN_PLAYER, -1), 2), "lata_pantalla_noche", kit.BOARDS)
    # On the island before, the arrow says where it waits.
    there = amarillo.put_post(amarillo.bare_island(), amarillo.ISLAND_POST, True, 0)
    hang(there, amarillo.ISLAND_POST, True)
    amarillo.beside(there, amarillo.ISLAND_POST, -1, "down", amarillo.stops()["down"][1])
    amarillo.stand(there, kit.pose(blue, "up"), 218, 704)
    kit.write(kit.scaled(amarillo.finish(there, "day"), 2), "lata_pantalla_flecha", kit.BOARDS)


def main():
    kit.write(kit.side_by_side(tins()), "lata")
    kit.write(kit.side_by_side([sign(True), sign(False)]), "sign_lata")
    amarillo.DATA.mkdir(parents=True, exist_ok=True)
    (amarillo.DATA / "lata_frames.tres").write_text(balsa.frames_file(
        [(look, "lata", ((index * CELL, 0, CELL, CELL),), 1.0) for index, look in enumerate(
            ("open", "closed", "hung", "swung"))]), encoding="utf-8", newline="\n")
    (amarillo.DATA / "sign_lata.txt").write_text(balsa.signs_text(
        "sign_lata", (24, 34), ("lata", "lata_izquierda"), "The sign of la-lata, the tin at its right and at its left."),
        encoding="utf-8", newline="\n")
    kit.recipe_parts(amarillo.RECIPE, amarillo.PEOPLE)
    board_tin()
    board_arrow()
    board_islands()
    screens()
    # The heap is sand and has no outline: its own tones are the edge.
    found = kit.problems(png.read_png(kit.SHEETS / "lata.png"), ("n", "p"), "lata", ("W", "S", "Z", "t"))
    found += kit.problems(png.read_png(kit.SHEETS / "sign_lata.png"), ("n", "p"), "sign_lata")
    for line in found:
        print(line, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
