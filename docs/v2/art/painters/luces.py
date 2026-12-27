"""Paints the coast of Florida on the last crossing, the four groups of lights that may stand on it and the mark
under the one the raft makes for (openspec change tres-luces; docs/v2/art/tres-luces.md is the builder's page).

Everything here shares one ruler: row 0 of every cell is row 43 of the 360 of the screen, the first under the goal
row, and the sea meets the land on row SHORE. The strip repeats every 640 px, because it slides with the raft. A
group's cell is laid with its column 24 on its lane, so the three layers of a place (what stands there, its lamps,
their light on the water) fall in register with no offsets to work out.

Usage: python3 -I docs/v2/art/painters/luces.py
"""
import pathlib
import sys

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kit  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from paint import RGBA, canvas, dot, noise, outline, over, rect, soft_noise, stamp  # noqa: E402

WIDE, TALL = 640, 24
SHORE = 12
CELL_W, CELL_H = 48, 24
MIDDLE = 24
## Where the three lanes fall on the strip with the raft on its line; the land stays low and plain round them,
## because any of the four places may be dealt to any of them.
LANES = (256, 320, 384)
PLACES = ("golf", "marina", "ventanita", "perros")
STATES = ("stands", "lit", "chosen", "ember", "afterglow")


# ---- the coast

PALM_TALL = (
    "..nn...n..",
    ".nnnn.nnn.",
    "nn.nnnnnnn",
    "n..nnnn..n",
    "..nn.n.n..",
    "..n..n....",
    ".....n....",
    "....n.....",
    "....n.....",
    "....n.....",
    "...n......",
)
PALM_MID = (
    "..nn.nn..",
    ".nnnnnnn.",
    "nn.nnn.nn",
    "n..nn...n",
    "...n.n...",
    "...n.....",
    "...n.....",
    "..n......",
    "..n......",
)
PALM_LOW = (
    ".nn.n..",
    "nnnnnn.",
    "n.nn.nn",
    "...n..n",
    "...n...",
    "....n..",
    "....n..",
)
# Far away and in the haze, so in the haze's own dark and with no line round them.
TOWER = (
    "...77...",
    ".777777.",
    "7777777i",
    ".77777i.",
    "..7..7..",
    "..7..7..",
    "..7777..",
    ".7....7.",
    ".7....7.",
    ".7....7.",
    ".7....7.",
)
FLATS = (
    "..77.....",
    "777777777",
    "7uu7uu7ii",
    "7777777ii",
    "7uu7uu7ii",
    "7777777ii",
    "7uu7uu7ii",
    "7777777ii",
    "7uu7uu7ii",
    "7777777ii",
    "7uu7uu7ii",
    "7777777ii",
)
HUT = (
    "..nnnn..",
    "nnnnnnnn",
    ".n7777n.",
    ".nnnnnn.",
    ".n....n.",
    ".n.nn.n.",
    ".nn..nn.",
)
RANCH = (
    "..nnnnnn..",
    "nnnnnnnnnn",
    ".n777777n.",
    ".n777n77n.",
)
## Where the land lets the sea in, and the flat road crosses it on its legs.
INLET = (462, 512)
## (picture, its left column): their feet are in the bushes, one row over the shore's dark foot.
NEAR = ((PALM_LOW, 24), (PALM_TALL, 104), (PALM_LOW, 114), (PALM_LOW, 152), (PALM_TALL, 199), (PALM_LOW, 211),
        (PALM_MID, 221), (PALM_MID, 284), (PALM_LOW, 349), (PALM_TALL, 409), (PALM_LOW, 420), (HUT, 522),
        (PALM_MID, 537)) + tuple((RANCH, 554 + 13 * i) for i in range(6))


def _haze(art):
    """The light behind the land: the far water goes pale in long flat strokes, so what stands on the coast is dark
    against it at every hour. Its top is loose, for the open sea that runs on over it."""
    for y in range(SHORE):
        for x in range(WIDE):
            stroke = soft_noise(x, y * 40, 32, 31, WIDE) * 0.7 + soft_noise(x, y * 40, 8, 37, WIDE) * 0.3
            level = y + stroke * 3.6
            key = "z" if level > 5.3 else "M" if level > 3.6 else "L" if level > 2 else "."
            if key != ".":
                dot(art, x, y, key)


def _bushes():
    """How many rows of mangrove each column carries over the flat land."""
    rise = [0.0] * WIDE
    x = index = 0
    while x < WIDE:
        wide = 5 + int(noise(index, 1) * 9)
        tall = 0.6 + noise(index, 2) * 2.9
        if min(abs(x + wide / 2 - lane) for lane in LANES) < 26:
            tall = min(tall, 1.4)
        if x > INLET[1]:
            tall = min(tall, 0.8)
        for step in range(wide):
            across = (step + 0.5) / wide * 2 - 1
            place = (x + step) % WIDE
            rise[place] = max(rise[place], tall * (1 - across * across) ** 0.5)
        bare = int(noise(index, 5) * 14) if noise(index, 4) > 0.6 else 0
        x += max(3, wide - 1 - int(noise(index, 3) * 3)) + bare
        index += 1
    return rise


def _land(art):
    for x in range(WIDE):
        # The far land is drawn with a ruler: Florida is flat as a table, and that is the joke.
        for y in range(8 - (soft_noise(x, 0, 40, 3, WIDE) > 0.6), SHORE):
            dot(art, x, y, "7")
    stamp(art, FLATS, 176, SHORE - len(FLATS))
    stamp(art, TOWER, 437, SHORE - 1 - len(TOWER))
    rise = _bushes()
    for x in range(WIDE):
        if INLET[0] <= x < INLET[1]:
            continue
        top = 9 - round(rise[x])
        bank = min(abs(x - INLET[0] + 1), abs(x - INLET[1]))
        if bank < 3:
            top = max(top, 11 - bank)
        for y in range(top, SHORE):
            dot(art, x, y, "n" if y >= 10 else "q")
        # Sun on the bushes that face it, inside their dark edge.
        if top < 8 and rise[x] > rise[x - 1] - 0.2 and noise(x, 9) > 0.2:
            dot(art, x, top + 1, "v")
    for picture, x in NEAR:
        stamp(art, picture, x, SHORE - (2 if picture in (HUT, RANCH) else 1) - len(picture))


def _water(art):
    """A broken thread of foam, the turquoise of the shallows and a few loose strokes that end in the open sea."""
    for x in range(WIDE):
        inlet = INLET[0] <= x < INLET[1]
        foam = soft_noise(x, 5, 6, 21, WIDE)
        if inlet:
            for y, key in ((9, "M"), (10, "L"), (11, "L"), (12, "L")):
                dot(art, x, y, key)
        else:
            dot(art, x, SHORE, "C" if foam > 0.5 else "x" if foam > 0.3 else "Q")
        if soft_noise(x, 6, 10, 22, WIDE) > 0.22:
            dot(art, x, SHORE + 1, "L" if inlet else "X" if soft_noise(x, 6, 5, 29, WIDE) > 0.5 else "Q")
        if soft_noise(x, 7, 10, 23, WIDE) > 0.5:
            dot(art, x, SHORE + 2, "M")
        if soft_noise(x, 9, 8, 24, WIDE) > 0.7:
            dot(art, x, SHORE + 4, "M")
    rect(art, INLET[0] - 2, 8, INLET[1] - INLET[0] + 4, 1, "n")
    for x in range(INLET[0] + 2, INLET[1], 6):
        rect(art, x, 9, 1, 4, "n")


def coast():
    art = canvas(WIDE, TALL)
    _haze(art)
    _land(art)
    _water(art)
    return art


# ---- the lights

## The middle of each place's lamps in its cell: how many, how far apart and how high they are is what tells a
## place, and they are the lamps its own picture shows ashore (sheets/landfall_*.png). No two lamps of one place
## are as far apart as the last of a group and the first of the next, or three groups in a row would read as one
## long string.
LAMPS = {
    "golf": ((14, 8), (36, 8)),
    "marina": tuple((6 + 7 * i, 8) for i in range(6)),
    "ventanita": ((24, 6),),
    "perros": ((11, 5), (16, 5), (24, 5), (29, 5)),
}
## What each group clears of the night's dark, (column, radius) on row POOL_ROW: pools that follow its lamps, so
## that at night a place is told apart by the shape of its pool too.
POOLS = {
    "golf": ((14, 26), (36, 26)),
    "marina": ((9, 28), (24, 28), (38, 28)),
    "ventanita": ((24, 28),),
    "perros": ((14, 26), (30, 26)),
}
POOL_ROW = 11
# The man of the golf course is already out in his cart: the left lamp is its headlamp. The right one is at the
# foot of the flag: there, even the hole has a light.
CART = (
    ".nnnnnnnnn..",
    "nsssssssssn.",
    ".nnnnnnnnn..",
    ".n..nn..n...",
    ".n.nnnn..n..",
    "nnnnnnnnnnn.",
    "nsssssssssnn",
    "nnnnnnnnnnnn",
    ".nn.....nn..",
)
FLAG = (
    "nnn....",
    "nrrnn..",
    "nrrrrnn",
    "nnnnn..",
)
## The marina's masts between the lamps: column, top row and whether its stay is seen coming down to the bow.
MASTS = ((9, 1, True), (16, 4, False), (23, 0, True), (31, 3, False), (37, 1, True))
# The coffee window: its striped awning slopes out over the counter, wider at each row down, and ends in scallops.
AWNING = (
    "...nnnnnnnnnnnnn...",
    "..nnbbnnbbbnnbbnn..",
    ".nnbbbnnbbbnnbbbnn.",
    "nnnnnnnnnnnnnnnnnnn",
    "n.nnn.nnn.nnn.nnn.n",
)
# What is lit in it, its top left on column 19 and row 4: the scallops hang over the light, the clear row is the
# counter, and under it is the front that the light of the window falls on.
HATCH = (
    ".1...1...1.",
    "11111111111",
    "11111111111",
    "11111111111",
    "...........",
    "66666666666",
)
PARASOL = (
    "..........nnnn..........",
    "......nnnnnnnnnnnn......",
    "...nnnPPPnPPPPnPPPnnn...",
    ".nnPPPPPnnPPPPnnPPPPPnn.",
    "nnnnnnnnnnnnnnnnnnnnnnnn",
)
# Fancy barking: a clipped poodle, waiting to be admired.
POODLE = (
    "...nnn....nnn",
    "..nnnnn...nnn",
    "nnnnnnn...nnn",
    "...nnn.....n.",
    "...nnnnnnnnn.",
    "....nnnnnnn..",
    "....nn...nn..",
    "....n.....n..",
    "...nn....nn..",
)


def _stands(place):
    """What is on the land at a place with its lights out: under the game's tint, like the land."""
    art = canvas(CELL_W, CELL_H)
    if place == "golf":
        for x in range(CELL_W):
            rect(art, x, 9, 1, 2, "v" if x // 6 % 2 else "e")
        rect(art, 0, 11, CELL_W, 1, "n")
        stamp(art, CART, 0, 1)
        rect(art, 36, 0, 1, 10, "n")
        stamp(art, FLAG, 36, 0)
    elif place == "marina":
        rect(art, 2, 10, 44, 2, "n")
        for x in range(2, 46, 7):
            rect(art, x, 12, 1, 2, "n")
        for x, top, stay in MASTS:
            rect(art, x, top, 1, 10 - top, "n")
            for step in range(1, 6 - top if stay else 0):
                dot(art, x + step, top + step, "n")
    elif place == "ventanita":
        rect(art, 18, 4, 13, 8, "n")
        rect(art, 17, 8, 15, 1, "n")
        stamp(art, AWNING, 15, 0)
    elif place == "perros":
        for x in range(4, CELL_W):
            dot(art, x, 9, "6" if 8 < x < 32 or 34 < x < 45 else "h")
            dot(art, x, 10, "h" if x > 6 else "n")
        stamp(art, PARASOL, 9, 0)
        rect(art, 20, 5, 2, 6, "n")
        stamp(art, POODLE, 33, 0)
    for x, y in LAMPS[place]:
        if place == "perros":
            rect(art, x, y, 2, 2, "n")
        elif place != "ventanita":
            rect(art, x - 1, y - 1, 3, 3, "n")
    return art


def _lamp(art, x, y, state):
    """A lamp five px across, with its rays; (x, y) is its middle."""
    if state == "afterglow":
        dot(art, x, y, "5")
    elif state == "ember":
        rect(art, x - 1, y - 1, 3, 3, "6")
        dot(art, x, y, "4")
    else:
        rect(art, x - 1, y - 1, 3, 3, "1")
        for dx, dy in ((2, 0), (-2, 0), (0, 2), (0, -2)):
            dot(art, x + dx, y + dy, "4")


def _bulb(art, x, y, state):
    """One of the small lamps that hang from the parasol; (x, y) is the top left of its four px."""
    if state == "afterglow":
        rect(art, x, y + 1, 2, 1, "5")
    else:
        rect(art, x, y, 2, 2, "6" if state == "ember" else "1")


def _window(art, state):
    if state == "afterglow":
        rect(art, 23, 6, 3, 1, "5")
    elif state == "ember":
        stamp(art, [row.replace("1", "6") for row in HATCH[1:4]], 19, 5)
        rect(art, 21, 6, 7, 1, "4")
    else:
        stamp(art, HATCH, 19, 4)


def _reflections(art, x, half, state):
    """Short broken strokes on the water, under the lamp; the chosen light's reach on toward the raft."""
    strokes = {"lit": ((13, 0, half, "4"), (15, 1, half, "5")), "ember": ((13, 0, half, "6"),), "afterglow": ()}
    strokes["chosen"] = strokes["lit"] + ((17, -1, half, "4"), (19, 1, max(half - 1, 1), "5"))
    for y, shift, reach, key in strokes[state]:
        rect(art, x - reach + shift, y, 2 * reach + 1, 1, key)


def lights(place, state):
    """One cell of costa_luces.png."""
    if state == "stands":
        return _stands(place)
    art = canvas(CELL_W, CELL_H)
    if place == "ventanita":
        _window(art, state)
    for x, y in LAMPS[place]:
        if place != "ventanita":
            (_bulb if place == "perros" else _lamp)(art, x, y, state)
    outline(art, "k")
    if place == "perros" and state in ("lit", "chosen"):
        # The edge of the parasol catches the light over each lamp, so it hangs from it.
        for x, y in LAMPS[place]:
            rect(art, x, y - 1, 2, 1, "6")
    for x, _y in LAMPS[place]:
        _reflections(art, x, 5 if place == "ventanita" else 1, state)
    return art


## The course mark of false_shore_view.gd (a caret, 1 px over 3), big enough to be seen.
MARK = (
    ".....n.....",
    "....n1n....",
    "...n111n...",
    "..n11111n..",
    ".n1111111n.",
    "n111nnn111n",
    "nnnn...nnnn",
)


def mark():
    art = canvas(len(MARK[0]), len(MARK))
    stamp(art, MARK, 0, 0)
    return art


def lights_sheet():
    sheet = canvas(CELL_W * len(STATES), CELL_H * len(PLACES))
    for row, place in enumerate(PLACES):
        for column, state in enumerate(STATES):
            over(sheet, lights(place, state), column * CELL_W, row * CELL_H)
    return sheet


# ---- the boards (pictures for people; nothing below goes into the game)

## A norte's sky (resources/norte_tuning.tres, cloud_tint), and the dark a rider sees at night away from light
## (resources/light_tuning.tres and scripts/light/night_darkness.gdshader).
NORTE = (0.8, 0.84, 0.9)
SEA_DARK, EDGE, STEPS, OWN_SIGHT = 0.45, 24.0, 3, 96.0
TOP = 43
VIEW = (640, 360)
## The captures the whole screens are put together from: the open sea with the raft on it, the panels by day, and
## the clock's panel at night.
WORLD, PANELS, NIGHT = "sea_without_hud.png", "sea_with_hud.png", "night/reef_traps_plain_3_frame.png"


def tinted(image, tint):
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = image.get(x, y)
            out.set(x, y, tuple(round(v * t) for v, t in zip((r, g, b), tint)) + (a,))
    return out


def tint_of(hour):
    return NORTE if hour == "norte" else kit.HOURS[hour]


def darkened(image, pools):
    """The night away from light: `pools` are (x, y, radius) as NightDarkness gets them."""
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            lit = max((min(max((r - ((x + 0.5 - px) ** 2 + (y + 0.5 - py) ** 2) ** 0.5) / EDGE, 0.0), 1.0)
                       for px, py, r in pools), default=0.0)
            step = lit * STEPS
            lit = (int(step) + (step > int(step))) / STEPS
            dark = SEA_DARK * (1.0 - lit)
            if dark > 0.0:
                r, g, b, a = image.get(x, y)
                out.set(x, y, (round(r * (1 - dark)), round(g * (1 - dark)), round(b * (1 - dark) + 8 * dark), a))
    return out


def pools(places, at, above):
    return [(lane - MIDDLE + x + 0.5, above + POOL_ROW + 0.5, r)
            for place, lane in zip(places, at) if place for x, r in POOLS[place]]


def shore(places, hour="day", states=("lit", "lit", "lit"), offset=0, above=0, tall=TALL + 12, sea=None):
    """The strip with a place on each lane ("" for none), `offset` px to the east, at an hour of the game."""
    view = sea if sea is not None else kit.ground("sea", WIDE, above + tall)
    strip = coast()
    for shift in (-WIDE, 0, WIDE):
        over(view, strip, offset + shift, above)
    at = [lane + offset for lane in LANES]
    for lane, place in zip(at, places):
        if place:
            over(view, lights(place, "stands"), lane - MIDDLE, above)
    return view, at


def lit(view, at, places, states, above):
    """The lamps, over the tint and the dark, as an unshaded node draws them."""
    for lane, place, state in zip(at, places, states):
        if place and state in STATES[1:]:
            over(view, lights(place, state), lane - MIDDLE, above)
    return view


def strip_board():
    rows = []
    for hour, places in (("day", ("golf", "marina", "ventanita")), ("night", ("perros", "ventanita", "golf")),
                         ("norte", ("marina", "perros", "ventanita"))):
        view, at = shore(places, above=8)
        view = tinted(view, tint_of(hour))
        if hour == "night":
            view = darkened(view, pools(places, at, 8))
        rows.append(kit.scaled(lit(view, at, places, ("lit",) * 3, 8), 2))
    return kit.stacked(rows)


def groups_board():
    """The four places at 6x by day and by night, and at their real size under them."""
    def one(place, hour, state="lit"):
        view, at = shore(("", place, ""), above=4, tall=TALL)
        view = tinted(view, tint_of(hour))
        if hour == "night":
            view = darkened(view, pools(("", place, ""), at, 4))
        return kit.cut(lit(view, at, ("", place, ""), ("", state, ""), 4), LANES[1] - 32, 0, 64, 4 + TALL)
    rows = []
    for hour in ("day", "night"):
        cells = [one(place, hour) for place in PLACES]
        rows.append(kit.side_by_side([kit.scaled(cell, 6) for cell in cells], 4))
    rows.append(kit.side_by_side([kit.side_by_side([one(place, hour) for place in PLACES], 4)
                                  for hour in ("day", "night")], 16))
    return kit.stacked(rows, 6)


def out_board():
    """Going out, left to right: lit, ember, afterglow, dark; and the chosen one with its longer light."""
    rows = []
    for place in PLACES:
        cells = []
        for state in ("lit", "ember", "afterglow", "stands", "chosen"):
            view, at = shore(("", place, ""), above=2, tall=TALL)
            view = darkened(tinted(view, tint_of("night")), pools(("", place, ""), at, 2))
            lit(view, at, ("", place, ""), ("", state, ""), 2)
            cells.append(kit.scaled(kit.cut(view, LANES[1] - 28, 0, 56, 2 + TALL), 5))
        rows.append(kit.side_by_side(cells, 4))
    return kit.stacked(rows, 4)


# ---- the whole screens

WORDS = {"golf": "hierba cortá", "marina": "mástiles sonando", "ventanita": "olor a café",
         "perros": "ladridos finos"}
PANEL = (34, 37, 59, 255)
SMALL, LARGE = letters.build(letters.DEFAULT_LETTERS)


def said(image, text, x, line, face=SMALL, key="1"):
    letters.draw(image, text, x, line, face[1][1], RGBA[key])


def width(text, face=SMALL):
    return letters.width_of(text, face[1][1])


def outlined(image, text, middle, line, face=SMALL):
    """The words under the mark: the game's font with its one-pixel dark line, centred on the light's lane."""
    x = middle - width(text, face) // 2
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            said(image, text, x + dx, line + dy, face, "n")
    said(image, text, x, line, face)


def row_of(image, lines, top):
    """The crossing's line row, as wide as its words, in one row or two."""
    wide = max(width(text) for text in lines) + 8
    left, tall = VIEW[0] // 2 - wide // 2, 10 * len(lines)
    for y in range(tall):
        for x in range(wide):
            if not (x in (0, wide - 1) and y in (0, tall - 1)):
                image.set(left + x, top + y, PANEL)
    for index, text in enumerate(lines):
        x = VIEW[0] // 2 - width(text) // 2
        said(image, text, x + 1, top + 9 + 10 * index, key="n")
        said(image, text, x, top + 8 + 10 * index)


def progress(image, panels, top, share):
    """The strip with the drift gauge under its track, as the last crossing has it: 16 px tall."""
    over(image, kit.cut(panels, 220, 68, 200, 9), 220, top)
    over(image, kit.cut(panels, 220, 73, 200, 7), 220, top + 9)
    rect(image, 225, top + 3, 190, 10, "n")
    done = round(188 * share)
    rect(image, 226, top + 4, 188, 4, "7")
    rect(image, 226, top + 4, done, 4, "8")
    rect(image, 226 + done - 2, top + 2, 4, 8, "n")
    rect(image, 226, top + 10, 188, 2, "7")
    rect(image, 226, top + 10, round(188 * 33.5 / 40), 2, "r")
    rect(image, 226 + done - 1, top + 3, 2, 6, "y")


def window(image, source, x, y, wide, tall):
    """One of the capture's HUD windows, without the sea that shows round its cut corners."""
    for yy in range(tall):
        for xx in range(wide):
            pixel = source.get(x + xx, y + yy)
            edge = min(xx, yy, wide - 1 - xx, tall - 1 - yy) < 2
            if not (edge and (pixel[2] > 110 and pixel[2] > pixel[0] + 40)):
                image.set(x + xx, y + yy, pixel)


def clock(image, folder, night):
    """The clock's panel, with the last crossing's miles on it."""
    source = png.read_png(folder / (NIGHT if night else PANELS))
    panel = kit.cut(source, 188, 4, 247, 26)
    back = panel.get(112, 14)
    for x, y, wide, tall in ((20, 13, 70, 10), (118, 14, 117, 9), (41, 3, 8, 9)):
        for yy in range(y, y + tall):
            for xx in range(x, x + wide):
                panel.set(xx, yy, back)
    for dx, dy, key in ((1, 1, "n"), (0, 0, "1")):
        said(panel, "Milla 87 de 90", 22 + dx, 22 + dy, key=key)
        said(panel, "6", 42 + dx, 11 + dy, key=key)
    rect(panel, 122, 18, 98, 1, "1")
    rect(panel, 225, 18, 10, 1, "i")
    for x in (120, 128, 145, 164, 186, 209):
        rect(panel, x, 17, 3, 3, "1")
    rect(panel, 220, 15, 5, 7, "n")
    rect(panel, 221, 16, 3, 5, "y")
    whole = png.blank(*VIEW)
    over(whole, panel, 188, 4)
    window(image, whole, 189, 4, 15, 13)
    window(image, whole, 206, 4, 228, 26)


def screen(folder, places, hour="day", chosen=1, position=0.0, states=("lit", "lit", "lit"), lines=(), large=False,
           rocks=None, share=0.88):
    """A whole 640x360 view: the capture's sea and raft, the coast `position` tiles aside, then the panels."""
    world = png.read_png(folder / WORLD)
    # The capture's own horizon and rocks go: that stretch of sea is taken from 64 px further down.
    for y in range(40):
        for x in range(VIEW[0]):
            world.set(x, y, world.get(x, y + 64))
    view, at = shore(places, offset=-round(position * 16), above=TOP, sea=world)
    if rocks is not None:
        body, surf = (png.read_png(kit.ART / "sea" / name) for name in ("rock.png", "rock_surf.png"))
        for lane in (-5, 5):
            over(view, body, VIEW[0] // 2 + lane * 16 - 16, rocks - 14)
            over(view, kit.cut(surf, 0, 0, 36, 6), VIEW[0] // 2 + lane * 16 - 18, rocks + 10)
    view = tinted(view, tint_of(hour))
    if hour == "night":
        clear = pools([p if s != "stands" else "" for p, s in zip(places, states)], at, TOP)
        view = darkened(view, clear + [(320, 166, OWN_SIGHT)])
    lit(view, at, places, states, TOP)
    panels = png.read_png(folder / PANELS)
    for x, y, wide, tall in ((4, 4, 132, 56), (4, 62, 132, 22), (261, 32, 119, 10), (276, 318, 88, 10),
                             (151, 329, 338, 29), (491, 327, 46, 10), (491, 339, 63, 10)):
        window(view, panels, x, y, wide, tall)
    clock(view, folder, hour == "night")
    face, tall = (LARGE, 18) if large else (SMALL, 12)
    lane = at[chosen]
    over(view, mark(), lane - 5, 63)
    outlined(view, WORDS[places[chosen]], lane, 70 + tall - 2, face)
    top = 70 + tall + 1
    progress(view, panels, top, share)
    if lines:
        row_of(view, lines, top + 17)
    return view


def real_size_board(folder):
    """Six moments at the size they are played: the mark under each light, the settling, the second raft's one
    light, and the reef in front of it all."""
    three = ("golf", "marina", "ventanita")
    left = screen(folder, three, "day", 0, -3.0, share=0.9)
    ahead = screen(folder, ("perros", "golf", "marina"), "night", 1, 1.0,
                   lines=("Rema pa' la que más te guste. Al frente también se llega.",))
    right = screen(folder, ("marina", "perros", "ventanita"), "norte", 2, 2.0, large=True)
    out = screen(folder, three, "night", 1, 0.5, ("ember", "chosen", "ember"), share=0.95,
                 lines=("Se apagaron las otras dos. Uno ya viene acostumbrao.",))
    second = screen(folder, ("", "ventanita", ""), "day", 1, -1.0, ("", "chosen", ""), share=0.93,
                    lines=("Una sola luz: pa'llá fueron los tuyos.",))
    reef = screen(folder, three, "day", 1, 0.0, ("stands", "chosen", "stands"), rocks=44, share=0.97)
    rows = ((left, ahead), (right, out), (second, reef))
    return kit.stacked([kit.side_by_side(row, 4) for row in rows])


def screens(folder):
    hints = ("Tres luces, y no parpadean. Izquierda: hierba cortá.",
             "Al frente: mástiles sonando. Derecha: olor a café.")
    day = screen(folder, ("golf", "marina", "ventanita"), "day", 1, 0.0, lines=hints)
    night = screen(folder, ("perros", "ventanita", "golf"), "night", 0, -2.5, share=0.9,
                   lines=("Rema pa' la que más te guste. Al frente también se llega.",))
    kit.write(kit.scaled(day, 2), "luces_pantalla_dia", kit.BOARDS)
    kit.write(kit.scaled(night, 2), "luces_pantalla_noche", kit.BOARDS)
    kit.write(real_size_board(folder), "luces_pantallas", kit.BOARDS)


def check(image, name, outlined, open_edge):
    found = kit.problems(image, outlined, name, open_edge)
    if found:
        raise SystemExit("\n".join(found[:20]))


## What names the three sheets in the game: a node of the crossing, as every sheet of sea/ is on one. Light mode 1 is
## CanvasItemMaterial.LIGHT_MODE_UNSHADED.
IN_THE_CROSSING = """; The coast's nodes, for game/scenes/crossing/crossing.tscn. The lines with a ; stay out.

; 1. After the last [ext_resource]:
[ext_resource type="Script" path="res://scenes/crossing/coast_view.gd" id="41_coast"]
[ext_resource type="Texture2D" path="res://assets/art/sea/costa.png" id="42_costa"]
[ext_resource type="Texture2D" path="res://assets/art/sea/costa_luces.png" id="43_costa_luces"]
[ext_resource type="Texture2D" path="res://assets/art/sea/costa_marca.png" id="44_costa_marca"]

; 2. After those and before the first [node]:
[sub_resource type="CanvasItemMaterial" id="CanvasItemMaterial_coast_lamps"]
light_mode = 1

; 3. After the last [node]:
[node name="Coast" type="Node2D" parent="." groups=["art_view"]]
z_index = -37
z_as_relative = false
script = ExtResource("41_coast")
strip_texture = ExtResource("42_costa")
places_texture = ExtResource("43_costa_luces")
mark_texture = ExtResource("44_costa_marca")

[node name="Lamps" type="Node2D" parent="Coast"]
material = SubResource("CanvasItemMaterial_coast_lamps")
z_index = -36
z_as_relative = false
"""


def main():
    sheets = {"costa": coast(), "costa_luces": lights_sheet(), "costa_marca": mark()}
    # Open on purpose: the haze's loose top, the water, and "7", the far land and its two towers, which are too far
    # off for a line; and in the places' cells, the light on the water, on the parasol's edge and under the counter,
    # the lawn and the sand.
    check(sheets["costa"], "costa", ("n", "q"), ("L", "M", "z", "C", "x", "X", "Q", "7"))
    check(sheets["costa_luces"], "costa_luces", ("k", "n"), ("4", "5", "6", "e", "v", "h"))
    check(sheets["costa_marca"], "costa_marca", ("n",), ())
    for name, image in sheets.items():
        kit.write(image, name)
    (kit.OUT / "data").mkdir(parents=True, exist_ok=True)
    (kit.OUT / "data" / "crossing_costa.txt").write_text(IN_THE_CROSSING, encoding="utf-8", newline="\n")
    kit.write(strip_board(), "luces_tira", kit.BOARDS)
    kit.write(groups_board(), "luces_grupos", kit.BOARDS)
    kit.write(out_board(), "luces_apagarse", kit.BOARDS)
    screens(kit.CAPTURES)
    return 0


if __name__ == "__main__":
    sys.exit(main())
