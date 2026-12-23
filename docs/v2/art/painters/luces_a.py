"""Paints the lights on the coast of two more places to land (otros-cuatro-sitios): the hotel pool and the line outside
the store, two rows of cells made as luces.py makes the first four (its page: docs/v2/art/tres-luces.md).

The sheet, costa_luces_a.png, has the cells of costa_luces.png: what stands there, lit, chosen, ember, afterglow, with
column 24 on the lane. When the change is built its rows go under the others, in the order of Landfall.IDS. The boards
show all eight, so luces_b.py's two are asked for too.

Usage: python3 -I docs/v2/art/painters/luces_a.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import luces  # noqa: E402
import luces_b  # noqa: E402
from paint import canvas, dot, outline, over, rect  # noqa: E402

PLACES = ("piscina", "cola")
## The middle of each lamp in its cell; the line's are the small ones, (x, y) the top left of their four px: an arch,
## as they go over the tent ashore.
LAMPS = {
    "piscina": tuple((9 + 10 * i, 3) for i in range(4)),
    "cola": tuple((11 + 4 * i, y) for i, y in enumerate((8, 5, 3, 2, 3, 5, 8))),
}
## What each clears of the night's dark (coast_pools).
POOLS = {
    "piscina": ((10, 26), (24, 26), (38, 26)),
    "cola": ((17, 26), (31, 26)),
}
WORDS = {"piscina": "olor a cloro", "cola": "«¿El último?»"}


def stands(place):
    """What is on the land at a place with its lights out: under the game's tint, like the land."""
    art = canvas(luces.CELL_W, luces.CELL_H)
    if place == "piscina":
        pool(art)
    else:
        tent(art)
    for x, y in LAMPS[place]:
        if place == "piscina":
            rect(art, x - 1, y - 1, 3, 3, "n")
        else:
            rect(art, x, y, 2, 2, "n")
    return art


def pool(art):
    """The only white thing on the coast: the terrace's wall with a pillar under each lamp, and the pool's turquoise
    shining under it, brighter than the sea it is beside."""
    rect(art, 2, 6, 44, 6, "n")
    rect(art, 3, 7, 42, 1, "w")
    rect(art, 3, 8, 42, 1, "C")
    rect(art, 3, 9, 42, 1, "s")
    rect(art, 3, 10, 42, 1, "Y")
    for x, _y in LAMPS["piscina"]:
        rect(art, x - 2, 5, 5, 6, "n")
        rect(art, x - 1, 5, 2, 5, "w")
        rect(art, x + 1, 5, 1, 5, "s")


def tent(art):
    """The store, a flat dark box with nothing on it, and before it the tent under its string of lights."""
    rect(art, 2, 3, 44, 9, "n")
    rect(art, 3, 5, 42, 1, "P")
    for x in (4, 7, 38, 41):
        rect(art, x, 7, 2, 4, "i")
    for y, half in ((4, 2), (5, 4), (6, 6), (7, 7), (8, 8), (9, 9), (10, 9), (11, 10)):
        for x in range(24 - half, 24 + half):
            dot(art, x, y, "n" if y == 11 else "G" if x < 23 else "e")
    for y, half in ((7, 1), (8, 2), (9, 2), (10, 3)):
        rect(art, 24 - half, y, 2 * half, 1, "n")


def lamp(art, place, x, y, state):
    """One lamp: the pool's as large as the marina's, the line's a bulb of four px."""
    (luces._lamp if place == "piscina" else luces._bulb)(art, x, y, state)


def lights(place, state):
    """One cell of the sheet."""
    if state == "stands":
        return stands(place)
    art = canvas(luces.CELL_W, luces.CELL_H)
    for x, y in LAMPS[place]:
        lamp(art, place, x, y, state)
    outline(art, "k")
    for x, _y in LAMPS[place]:
        luces._reflections(art, x, 1, state)
    return art


def sheet():
    made = canvas(luces.CELL_W * len(luces.STATES), luces.CELL_H * len(PLACES))
    for row, place in enumerate(PLACES):
        for column, state in enumerate(luces.STATES):
            over(made, lights(place, state), column * luces.CELL_W, row * luces.CELL_H)
    return made


# ---- the boards: luces.py's own, which then know all eight

FIRST = luces.lights
## In the order of Landfall.IDS.
EVERYBODY = luces.PLACES + PLACES + luces_b.PLACES


def any_lights(place, state):
    return lights(place, state) if place in LAMPS else luces_b.lights(place, state) if place in luces_b.LAMPS else \
        FIRST(place, state)


def one(place, hour, state="lit"):
    view, at = luces.shore(("", place, ""), above=4, tall=luces.TALL)
    view = luces.tinted(view, luces.tint_of(hour))
    if hour == "night":
        view = luces.darkened(view, luces.pools(("", place, ""), at, 4))
    view = luces.lit(view, at, ("", place, ""), ("", state, ""), 4)
    return kit.cut(view, luces.LANES[1] - 32, 0, 64, 4 + luces.TALL)


def boards():
    luces.lights = any_lights
    luces.LAMPS |= LAMPS | luces_b.LAMPS
    luces.POOLS |= POOLS | luces_b.POOLS
    luces.WORDS |= WORDS | luces_b.WORDS
    rows = [kit.side_by_side([kit.scaled(one(place, hour, state), 6) for place in PLACES
                              for state in ("lit", "chosen")], 4) for hour in ("day", "night")]
    kit.write(kit.stacked(rows, 6), "luces_a_grupos", kit.BOARDS)
    rows = []
    for hour in ("day", "night"):
        for some in (EVERYBODY[:4], EVERYBODY[4:]):
            rows.append(kit.side_by_side([kit.scaled(one(place, hour), 5) for place in some], 4))
        rows.append(kit.side_by_side([one(place, hour) for place in EVERYBODY], 4))
    kit.write(kit.stacked(rows, 6), "luces_ocho", kit.BOARDS)
    rows = []
    for place in PLACES:
        cells = []
        for state in ("lit", "ember", "afterglow", "stands", "chosen"):
            cells.append(kit.scaled(kit.cut(one(place, "night", state), 4, 0, 56, 4 + luces.TALL), 5))
        rows.append(kit.side_by_side(cells, 4))
    kit.write(kit.stacked(rows, 4), "luces_a_apagarse", kit.BOARDS)
    day = luces.screen(kit.CAPTURES, ("cola", "piscina", "ventanita"), "day", 1, 0.0,
                       lines=("Tres luces, y no parpadean. Izquierda: «¿El último?»",
                              "Al frente: olor a cloro. Derecha: olor a café."))
    night = luces.screen(kit.CAPTURES, ("marina", "cola", "piscina"), "night", 1, 0.0, share=0.9,
                         lines=("Rema pa' la que más te guste. Al frente también se llega.",))
    kit.write(kit.stacked([day, night]), "luces_a_pantallas", kit.BOARDS)


def main():
    made = sheet()
    found = kit.problems(made, ("k", "n"), "costa_luces_a", ("4", "5", "6"))
    if found:
        raise SystemExit("\n".join(found[:20]))
    kit.write(made, "costa_luces_a")
    # what goes into the game with the four new places: every row there is, in the order of Landfall.IDS, on
    # nothing: on the dark sheet of a board each lamp would be a box over the coast
    kit.write(kit.stacked([luces.lights_sheet(), made, luces_b.sheet()], 0, "."), "costa_luces_ocho")
    boards()
    return 0


if __name__ == "__main__":
    sys.exit(main())
