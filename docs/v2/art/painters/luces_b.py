"""Paints the lights on the coast of two more places to land (otros-cuatro-sitios): the movie shoot and somebody's
fifteenth birthday, two rows of cells made as luces.py makes the first four (its page: docs/v2/art/tres-luces.md).

The sheet, costa_luces_b.png, has the cells of costa_luces.png: what stands there, lit, chosen, ember, afterglow, with
column 24 on the lane. When the change is built its rows go under the others, in the order of Landfall.IDS.

Usage: python3 -I docs/v2/art/painters/luces_b.py
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402
import luces  # noqa: E402
from paint import canvas, dot, outline, over, rect, stamp  # noqa: E402

PLACES = ("pelicula", "quince")
## The middle of each lamp in its cell, and what it clears of the night's dark: the movie's reach farthest.
LAMPS = {
    "pelicula": ((11, 4), (21, 5)),
    "quince": ((9, 4), (14, 5), (19, 4), (30, 4), (35, 5), (40, 4)),
}
POOLS = {
    "pelicula": ((11, 34), (21, 34)),
    "quince": ((14, 26), (35, 26)),
}
WORDS = {"pelicula": "«¡Corten!»", "quince": "un vals"}
## The movie's camera on its legs, its nose to the lights: all of it dark, one reel bigger: two alike are two eyes.
CAMERA = (
    "..nn...nnn...",
    ".nnnn.nnnnn..",
    ".nnnn.nnnnn..",
    "..nn..nnnnn..",
    "..nn...nnn...",
    "n.nnnnnnnnnn.",
    "nnnaaaaaaaan.",
    "n.nnnnnnnnnn.",
    ".....nnn.....",
    "....n.n.n....",
    "...n..n..n...",
)
## The cake between the two wires, on its table.
CAKE = (
    ".....n.....",
    "....nwn....",
    "...nwwCn...",
    "...nwwCn...",
    "..nwwwCCn..",
    "..nwwwCCn..",
    "nnnnnnnnnnn",
    "nmmmmmmmmPn",
    "nmmmmmmmmPn",
)


def stands(place):
    """What is on the land at a place with its lights out: under the game's tint, like the land."""
    art = canvas(luces.CELL_W, luces.CELL_H)
    if place == "pelicula":
        for x in range(4, 46):
            dot(art, x, 9, "6" if 6 < x < 43 else "h")
            dot(art, x, 10, "h")
        stamp(art, CAMERA, 27, 0)
        for x, y in LAMPS[place]:
            rect(art, x, y, 1, 10 - y, "n")
            rect(art, x - 1, 9, 3, 1, "n")
            rect(art, x - 2, 10, 1, 1, "n")
            rect(art, x + 2, 10, 1, 1, "n")
            rect(art, x - 2, y - 2, 5, 5, "n")
    else:
        for x in range(luces.CELL_W):
            rect(art, x, 9, 1, 2, "e")
        rect(art, 0, 11, luces.CELL_W, 1, "n")
        for left in (4, 25):
            for x in (left, left + 20):
                rect(art, x, 1, 1, 9, "n")
            for step in range(20):
                dot(art, left + step, 1 + (4 < step < 16), "n")
        stamp(art, CAKE, 19, 1)
        for x, y in LAMPS[place]:
            rect(art, x - 1, y - 1, 3, 3, "n")
    return art


def lamp(art, place, x, y, state):
    """One lamp: a film light, white and twice as big as anybody else's, or a small paper lantern."""
    film = place == "pelicula"
    if state == "afterglow":
        dot(art, x, y, "5")
    elif state == "ember":
        rect(art, x - 1, y - 1, 3, 3, "6")
        dot(art, x, y, "4")
    elif film:
        rect(art, x - 2, y - 1, 5, 3, "w")
        rect(art, x - 1, y - 2, 3, 5, "w")
        for dx, dy in ((3, 0), (-3, 0), (0, 3), (0, -3)):
            dot(art, x + dx, y + dy, "1")
    else:
        stamp(art, ("414", "111", "o4o"), x - 1, y - 1)


def reflections(art, place, x, state):
    """The light on the water under a lamp, in strokes; the chosen one's reach on toward the raft."""
    film = place == "pelicula"
    half, first, second = (3, "w", "1") if film else (1, "4", "t")
    strokes = {"lit": ((13, 0, half, first), (15, 1, half, second)), "ember": ((13, 0, half, "6"),), "afterglow": ()}
    strokes["chosen"] = strokes["lit"] + ((17, -1, half, first), (19, 1, max(half - 1, 1), second))
    for y, shift, reach, key in strokes[state]:
        rect(art, x - reach + shift, y, 2 * reach + 1, 1, key)


def lights(place, state):
    """One cell of the sheet."""
    if state == "stands":
        return stands(place)
    art = canvas(luces.CELL_W, luces.CELL_H)
    for x, y in LAMPS[place]:
        lamp(art, place, x, y, state)
    outline(art, "k")
    for x, _y in LAMPS[place]:
        reflections(art, place, x, state)
    return art


def sheet():
    made = canvas(luces.CELL_W * len(luces.STATES), luces.CELL_H * len(PLACES))
    for row, place in enumerate(PLACES):
        for column, state in enumerate(luces.STATES):
            over(made, lights(place, state), column * luces.CELL_W, row * luces.CELL_H)
    return made


# ---- the boards: luces.py's own, which then know these two places as well as its four

FIRST = luces.lights


def any_lights(place, state):
    return lights(place, state) if place in LAMPS else FIRST(place, state)


def boards():
    luces.lights = any_lights
    luces.LAMPS |= LAMPS
    luces.POOLS |= POOLS
    luces.WORDS |= WORDS

    def one(place, hour, state="lit"):
        view, at = luces.shore(("", place, ""), above=4, tall=luces.TALL)
        view = luces.tinted(view, luces.tint_of(hour))
        if hour == "night":
            view = luces.darkened(view, luces.pools(("", place, ""), at, 4))
        view = luces.lit(view, at, ("", place, ""), ("", state, ""), 4)
        return kit.cut(view, luces.LANES[1] - 32, 0, 64, 4 + luces.TALL)
    rows = []
    for hour in ("day", "night"):
        rows.append(kit.side_by_side([kit.scaled(one(place, hour, state), 6) for place in PLACES
                                      for state in ("lit", "chosen")], 4))
    everybody = luces.PLACES + PLACES
    for hour in ("day", "night"):
        rows.append(kit.side_by_side([kit.scaled(one(place, hour), 4) for place in everybody], 4))
        rows.append(kit.side_by_side([one(place, hour) for place in everybody], 4))
    kit.write(kit.stacked(rows, 6), "luces_b_grupos", kit.BOARDS)
    day = luces.screen(kit.CAPTURES, ("quince", "pelicula", "marina"), "day", 1, 0.0,
                       lines=("Tres luces, y no parpadean. Izquierda: un vals.",
                              "Al frente: «¡Corten!». Derecha: mástiles sonando."))
    night = luces.screen(kit.CAPTURES, ("golf", "quince", "pelicula"), "night", 1, 0.0, share=0.9,
                         lines=("Rema pa' la que más te guste. Al frente también se llega.",))
    kit.write(kit.stacked([day, night]), "luces_b_pantallas", kit.BOARDS)
    out = [kit.side_by_side([kit.scaled(one(place, "night", state), 5)
                             for state in ("lit", "ember", "afterglow", "stands", "chosen")], 4) for place in PLACES]
    kit.write(kit.stacked(out), "luces_b_apagarse", kit.BOARDS)


def main():
    made = sheet()
    found = kit.problems(made, ("k", "n"), "costa_luces_b", ("w", "1", "4", "t", "5", "6", "e", "h"))
    if found:
        raise SystemExit("\n".join(found[:20]))
    kit.write(made, "costa_luces_b")
    boards()
    return 0


if __name__ == "__main__":
    sys.exit(main())
