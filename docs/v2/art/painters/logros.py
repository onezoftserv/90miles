"""Los logros (change los-logros): one little picture for each achievement, the size of those of "Lo visto".

Writes docs/v2/art/sheets/logros.png: a column of 22x16 for each logro, in the order of the page
(openspec/changes/los-logros/lines.md, section 1), and under each its dark shape for one that is not won yet; and the
board docs/v2/art/boards/logros.png. Nearly all of them are pictures the game has: things from the bag, ways off, a
cay, an ending. New here: the fly and the crown.

Usage: python3 -I docs/v2/art/painters/logros.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import png  # noqa: E402
from paint import canvas, over, stamp  # noqa: E402

WIDE, TALL = 22, 16
UI = kit.ART / "ui"
ITEMS = kit.ART / "items"
## The dark a shape is, and the water and sky behind a scene's (the ones of vitrina_ways.png).
SHAPE = (34, 32, 52, 255)
DARK = (63, 63, 116, 255)
SKY = (69, 169, 207)

## A fly, from above, so nobody thinks of a raisin.
FLY = (
    "................",
    ".....n....n.....",
    "......n..n......",
    ".....nRnnRn.....",
    ".....nrnnrn.....",
    "......nnnn......",
    "..nnn.nGGn.nnn..",
    ".nwwwnnggnnwwwn.",
    ".nwCwwngGnwwCwn.",
    ".nwwCwwnnwwCwwn.",
    "..nwwCwnnwCwwn..",
    "...nwwngGnwwn...",
    "....nnnggnnn....",
    "...n..nGGn..n...",
    "..n....nn....n..",
    "................",
)
## The crown of somebody's fifteenth birthday: paste stones, and it goes back to the shop on Monday.
CROWN = (
    "................",
    ".......n........",
    "......nRn.......",
    "......nRn.......",
    "..n...nyn...n...",
    ".nCn.nyWyn.nCn..",
    ".nyn.nyyyn.nyn..",
    ".nyyynyyynyyyn..",
    ".nyWyyyWyyyWyn..",
    ".nyyyyyyyyyyyn..",
    ".nycyyyRyyycyn..",
    ".nhyyyyyyyyyhn..",
    ".nhhhhhhhhhhhn..",
    "..nnnnnnnnnnn...",
    "................",
    "................",
)


def middle(picture):
    """`picture` in the middle of a cell."""
    out = canvas(WIDE, TALL)
    over(out, picture, (WIDE - picture.width) // 2, (TALL - picture.height) // 2)
    return out


def shape(picture):
    """The same as a shape on the dark."""
    out = png.Image(WIDE, TALL)
    for y in range(TALL):
        for x in range(WIDE):
            out.set(x, y, SHAPE if picture.alpha(x, y) else DARK)
    return out


def scene(name, column):
    """A scene of the page of what has been seen, and its own dark one."""
    sheet = png.read_png(UI / f"vitrina_{name}.png")
    lit = sheet.crop(column * WIDE, 0, WIDE, TALL)
    return lit, sheet.crop(column * WIDE, TALL, WIDE, TALL) if sheet.height > TALL else dimmed(lit, of_people)


def dimmed(picture, stands):
    """A scene with no dark one of its own: the pixels that `stands` says are the shape, and the rest the dark."""
    out = png.Image(WIDE, TALL)
    for y in range(TALL):
        for x in range(WIDE):
            out.set(x, y, SHAPE if stands(*picture.get(x, y)[:3]) else DARK)
    return out


def of_the_fin(red, _green, blue):
    """Grey or black, and not the sea, the sky or the foam."""
    return blue - red < 30 and red < 200


def of_people(red, green, blue):
    """Neither sky, sun nor sand."""
    return min(red, green, blue) < 160 and green < 200 and (red, green, blue) != SKY


def item(name):
    made = middle(png.read_png(ITEMS / f"{name}.png"))
    return made, shape(made)


def drawn(rows):
    made = canvas(16, 16)
    stamp(made, rows, 0, 0)
    made = middle(made)
    return made, shape(made)


def small(name, column=0, wide=None):
    sheet = png.read_png(UI / f"{name}.png")
    made = middle(sheet.crop(column * (wide or sheet.width), 0, wide or sheet.width, sheet.height))
    return made, shape(made)


def cut(path, x, y):
    made = png.read_png(path).crop(x, y, WIDE, TALL)
    return made, dimmed(made, of_the_fin) if made.alpha(0, 0) else shape(made)


LOGROS = (
    ("first_run", lambda: item("foto_familia")),
    ("by_raft", lambda: item("nudo_pescador")),
    ("last_island", lambda: scene("cays", 10)),
    ("landing", lambda: item("llave_almendron")),
    ("companion", lambda: small("menu_join")),
    ("favours", lambda: item("sobre_tres_generaciones")),
    ("shark", lambda: item("cuchillo_abuelo")),
    ("driven_off", lambda: cut(UI / "boss_el_tigre.png", 74, 4)),
    ("dolphins", lambda: scene("ways", 5)),
    ("turtle", lambda: scene("ways", 6)),
    ("almendron", lambda: scene("ways", 4)),
    ("no_animal", lambda: drawn(FLY)),
    ("stamp", lambda: small("oficio_sello")),
    ("scenes", lambda: item("dominoes")),
    ("every_cay", lambda: item("sandals")),
    ("ways_off", lambda: item("tabla_vela")),
    ("never_caught", lambda: item("binoculars")),
    ("endings", lambda: small("journey_marks", 8, 11)),
    ("neighbours", lambda: cut(kit.SHEETS / "vecinos.png", 16, 102)),
    ("dailies", lambda: item("la_lista")),
    ("album", lambda: item("lobster")),
    ("runs", lambda: drawn(CROWN)),
    ("every_oficio", lambda: item("pliers")),
    ("landings", lambda: small("journey_raft")),
    ("every_companion", lambda: scene("endings", 0)),
    ("stood_up", lambda: item("medalla_caridad")),
    ("caught", lambda: item("pluma_galleguito")),
)


def main():
    sheet = canvas(WIDE * len(LOGROS), TALL * 2)
    for column, (_, paint) in enumerate(LOGROS):
        lit, dark = paint()
        sheet.paste(lit, column * WIDE, 0)
        sheet.paste(dark, column * WIDE, TALL)
    kit.write(sheet, "logros")
    kit.write(board(sheet), "logros", kit.BOARDS)


def board(sheet):
    """All of them nine a row, six times as large, each over its dark one."""
    across, gap = 9, 2
    small_board = canvas(across * (WIDE + gap) + gap, 3 * (2 * TALL + 3 * gap) + gap, "7")
    for column in range(len(LOGROS)):
        x = gap + column % across * (WIDE + gap)
        y = gap + column // across * (2 * TALL + 3 * gap)
        over(small_board, sheet.crop(column * WIDE, 0, WIDE, TALL), x, y)
        over(small_board, sheet.crop(column * WIDE, TALL, WIDE, TALL), x, y + TALL + gap)
    return kit.scaled(small_board, 6)


if __name__ == "__main__":
    main()
