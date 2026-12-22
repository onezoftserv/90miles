"""Paints the things of the wild (los-trastos-del-monte, docs/ART_RULES.md): the almendrón, the bus stop,
the billboard, the wells, the pools, the wedding's arch and the rest, each at the size it has beside a
person of 16x28.

A thing is seen from the front and a little from above, lit from the top left. A flat thing (a pool, a net,
a nest) lies on the ground as the ground does. Colours are the letters of paint.KEYS. The pictures go in
fixes/structures/ and fixes/terrain/, whole, and structures.py and terrain.py copy them; the same run
always gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/monte.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import ball, canvas, dot, ellipse, key_at, line, mirrored, noise, over, polygon, rect, recoloured, soft_noise, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"

# One tone down for whatever a shadow falls on.
DOWN = {"t": "6", "6": "B", "B": "b", "b": "p", "5": "6", "T": "5", "1": "T", "2": "3", "3": "B", "w": "C", "C": "s", "s": "a", "a": "d",
        "d": "D", "D": "q", "E": "F", "F": "a", "4": "5", "W": "S", "S": "Z", "Z": "6", "o": "B", "r": "p", "R": "r", "m": "R", "y": "t",
        "g": "G", "G": "e", "e": "v", "v": "q", "V": "q", "O": "v", "h": "V", "x": "Y", "Y": "e", "z": "9", "c": "9", "9": "8", "8": "7",
        "7": "n", "u": "i", "i": "n", "l": "U", "U": "i", "K": "J", "L": "K", "M": "L", "J": "n"}


LINES = "npq"


def outline(image, key):
    """A closed 1 px line grown round every drawn shape, but not round what is a line colour already, so a
    piece laid with its own line is not lined twice."""
    source = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            if source.alpha(x, y):
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                if key_at(source, x + dx, y + dy) not in "." + LINES:
                    dot(image, x, y, key)
                    break
    return image


# --- brushes --------------------------------------------------------------------------------------

def shade(image, x, y, width, height, table=None, steps=1):
    """The pixels of a rect a tone (or `steps`) darker, clear ones left clear."""
    table = table or DOWN
    for yy in range(y, y + height):
        for xx in range(x, x + width):
            key = key_at(image, xx, yy)
            for _ in range(steps):
                key = table.get(key, key)
            if key not in ".?":
                dot(image, xx, yy, key)


def plank(image, x, y, length, thick, ramp, salt, upright=False):
    """One sawn board or pole: lit along its first edge, dark along its last, a knot and a crack.
    `ramp` runs seam, shade, body, light."""
    seam, dark, body, light = ramp
    for along in range(length):
        for across in range(thick):
            key = body
            if across == 0:
                key = light
            elif across == thick - 1 and thick > 2:
                key = dark
            elif noise(along // 4, across, salt) < 0.2:
                key = dark
            if along in (0, length - 1) and thick > 2 and across:
                key = dark
            dot(image, x + (across if upright else along), y + (along if upright else across), key)
    if thick > 3 and length > 9:
        at = 3 + int(noise(salt, 7) * (length - 6))
        across = 1 + int(noise(salt, 8) * (thick - 2))
        dot(image, x + (across if upright else at), y + (at if upright else across), seam)
        dot(image, x + (across if upright else at + 1), y + (at + 1 if upright else across), seam)


def rope(image, x0, y0, x1, y1, light="t", dark="h"):
    """A laid rope: light and dark strands by turns."""
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    for i in range(steps + 1):
        dot(image, round(x0 + (x1 - x0) * i / steps), round(y0 + (y1 - y0) * i / steps), light if i % 3 else dark)


def sag(image, x0, y0, x1, y1, drop, key, every=0, other=None):
    """A line that hangs between two points; `every` n pixels it takes the `other` key."""
    steps = max(abs(x1 - x0), 1)
    last = None
    for i in range(steps + 1):
        t = i / steps
        x = round(x0 + (x1 - x0) * t)
        y = round(y0 + (y1 - y0) * t + drop * 4 * t * (1 - t))
        if last is not None and abs(y - last) > 1:
            for yy in range(min(y, last) + 1, max(y, last)):
                dot(image, x, yy, key)
        dot(image, x, y, other if every and other and i % every == 0 else key)
        last = y


def drum(image, x, y, length, thick, ramp, salt=0):
    """A 55 gallon drum lying on its side: two ribs, a lit top, a dark belly and its lid's rim."""
    dark, shaded, body, light = ramp
    for across in range(thick):
        t = across / (thick - 1)
        key = light if 0.12 < t < 0.35 else (body if t < 0.6 else (shaded if t < 0.86 else dark))
        inset = 1 if across in (0, thick - 1) else 0
        for along in range(inset, length - inset):
            tone = key
            if along in (length // 3, 2 * length // 3):
                tone = {light: "w" if light != "t" else "T", body: light, shaded: body, dark: shaded}[key]
            elif along in (length // 3 + 1, 2 * length // 3 + 1):
                tone = {light: body, body: shaded, shaded: dark, dark: dark}[key]
            elif salt and noise(along // 2, across // 2, salt) < 0.14:
                tone = {light: "t", body: "3", shaded: "B", dark: "b"}[key]
            dot(image, x + along, y + across, tone)
    for across in range(1, thick - 1):
        dot(image, x + length - 1, y + across, shaded if across < thick // 2 else dark)


# Letters: a small hand of 3x5 and a painted one with two pixel strokes.
SMALL = {
    "A": (".#.", "#.#", "###", "#.#", "#.#"), "C": (".##", "#..", "#..", "#..", ".##"), "D": ("##.", "#.#", "#.#", "#.#", "##."),
    "E": ("###", "#..", "##.", "#..", "###"), "I": ("#", "#", "#", "#", "#"), "L": ("#..", "#..", "#..", "#..", "###"),
    "M": ("#...#", "##.##", "#.#.#", "#...#", "#...#"), "O": ("###", "#.#", "#.#", "#.#", "###"), "P": ("##.", "#.#", "##.", "#..", "#.."),
    "R": ("##.", "#.#", "##.", "#.#", "#.#"), "S": (".##", "#..", ".#.", "..#", "##."), "T": ("###", ".#.", ".#.", ".#.", ".#."),
    "U": ("#.#", "#.#", "#.#", "#.#", "###"), "0": ("###", "#.#", "#.#", "#.#", "###"), "9": ("###", "#.#", "###", "..#", "##."),
    " ": ("..",) * 5,
}
BIG = {
    "A": ("..##..", ".####.", "##..##", "##..##", "######", "######", "##..##", "##..##", "##..##"),
    "B": ("#####.", "##..##", "##..##", "#####.", "#####.", "##..##", "##..##", "##..##", "#####."),
    "D": ("####..", "##.##.", "##..##", "##..##", "##..##", "##..##", "##..##", "##.##.", "####.."),
    "E": ("######", "##....", "##....", "#####.", "#####.", "##....", "##....", "##....", "######"),
    "I": ("##",) * 9,
    "L": ("##....",) * 7 + ("######",) * 2,
    "M": ("##...##", "###.###", "#######", "#######", "##.#.##", "##...##", "##...##", "##...##", "##...##"),
    "N": ("##..##", "###.##", "###.##", "######", "######", "##.###", "##.###", "##..##", "##..##"),
    "O": (".####.", "######", "##..##", "##..##", "##..##", "##..##", "##..##", "######", ".####."),
    "S": (".#####", "##....", "##....", "###...", ".####.", "...###", "....##", "....##", "#####."),
    "T": ("######", "######", "..##..", "..##..", "..##..", "..##..", "..##..", "..##..", "..##.."),
    "V": ("##..##", "##..##", "##..##", "##..##", "##..##", "##..##", ".####.", ".####.", "..##.."),
    " ": ("..",) * 9,
}


def letters(image, text, x, y, key, hand=None, gap=1, under=None):
    """Writes `text` with its top left at x, y; `under` is the key of a shadow a pixel down and right."""
    hand = hand or SMALL
    for tint, shift in ((under, 1), (key, 0)):
        at = x
        for letter in text:
            rows = hand[letter]
            if tint:
                for dy, row in enumerate(rows):
                    for dx, mark in enumerate(row):
                        if mark == "#":
                            dot(image, at + dx + shift, y + dy + shift, tint)
            at += len(rows[0]) + gap
    return at


def tin(image, x, y, width, height, salt, rust=0.2, rib=4):
    """Corrugated sheet: ribs down it, lit on their left, rust that runs from the nails."""
    for col in range(width):
        at = col % rib
        for row in range(height):
            key = ("C", "s", "s", "a")[at]
            spot = soft_noise(col, row * 0.7, 7, salt)
            if spot > 1 - rust:
                key = ("t", "3", "3", "B")[at]
            elif spot > 0.94 - rust:
                key = ("s", "a", "a", "d")[at]
            if row == 0:
                key = "w" if key in "Cs" else "t"
            elif row == height - 1:
                key = "d" if key in "Csa" else "b"
            if col >= width - 3 and row:
                key = DOWN.get(key, key)
            dot(image, x + col, y + row, key)


def pipe(image, x, y, height, thick=3, ramp="Dasw", rust=0.0, salt=1):
    """An upright pipe or post, round and lit from the left. `ramp` runs dark to light."""
    dark, body, light, edge = ramp
    for row in range(height):
        rusty = rust and noise(row // 3, salt) < rust
        for col in range(thick):
            key = light if col == 0 else (dark if col == thick - 1 else body)
            if col == 0 and row % 11 in (3, 4, 5):
                key = edge
            if rusty:
                key = {light: "t", edge: "t", body: "3", dark: "b"}[key]
            dot(image, x + col, y + row, key)


# --- the almendrón --------------------------------------------------------------------------------

BLUE_DRUM = ("n", "7", "8", "9")
RUST_DRUM = ("p", "b", "3", "t")
WOOD = ("p", "B", "6", "t")

CAR = (96, 64)
# The car seen from above: its ends, and the far and the near edge of its top. Its side hangs under that.
CAR_X = (5, 91)
CAR_Y = (18, 44)
CAR_DEEP = 17


WINDSCREEN_CRACK = {(33, 1), (32, 2), (31, 2), (30, 3), (33, 2), (34, 3), (35, 3), (32, 1), (36, 1), (35, 2), (28, 3), (29, 3)}


def _car_edges(x):
    """(far, near) rows of the car's top at column `x`, its nose at the right."""
    from_tail, from_nose = x - CAR_X[0], CAR_X[1] - x
    cut = 0
    if from_tail < 3:
        cut = (3, 1, 1)[from_tail]
    if from_nose < 8:
        cut = (9, 7, 5, 4, 3, 2, 1, 1)[from_nose]
    return CAR_Y[0] + cut, CAR_Y[1] - cut


def _weathered(image, box, salt, rust, primer=0.0):
    """Paint gone from a box in patches: to rust, and to grey primer."""
    x0, y0, width, height = box
    rusty = {"R": "3", "r": "B", "p": "b", "2": "t", "4": "6", "5": "B", "C": "a", "w": "s", "s": "d"}
    grey = {"R": "a", "r": "d", "2": "s", "p": "D"}
    for y in range(y0, y0 + height):
        for x in range(x0, x0 + width):
            key = key_at(image, x, y)
            patch = soft_noise(x, y * 1.6, 9, salt) * 0.86 + soft_noise(x, y, 3, salt + 1) * 0.14
            if patch > 1 - rust and key in rusty:
                dot(image, x, y, rusty[key])
            elif patch < primer and key in grey:
                dot(image, x, y, grey[key])


def car_picture(state):
    """One picture of the almendrón, an open fifties car pointing right: `beached` (as it was left: no
    tyres, no paint), `drums` (its drums tied under it), `whole` (a boat, with its deck of sticks and its
    propeller), `worn` and `breaking`."""
    image = canvas(*CAR)
    bare = state in ("beached", "drums")
    left, right = CAR_X
    far_edge, near_edge = CAR_Y
    foot = near_edge + CAR_DEEP
    afloat = state in ("whole", "worn", "breaking")
    if afloat:
        # the propeller on the old drive shaft, behind the bumper
        line(image, 2, 55, 7, 55, "a")
        stamp(image, ("ts", "ta", "6a", "da", "sa", "at", "B6"), 1, 52)
    # --- the side, under the near edge: red, a chrome spear, cream under it at the back
    for x in range(left, right + 1):
        _far, near = _car_edges(x)
        for down in range(1, CAR_DEEP + 1):
            if x < left + 2 and down > CAR_DEEP - 2 - (left + 2 - x):
                continue
            if down <= 2:
                key = "R"
            elif down <= 6:
                key = "r"
            elif down == 7:
                key = "w" if x % 11 else "C"
            elif down <= 12:
                key = ("4" if down < 11 else "5") if x < 62 - down else "r"
            elif down <= 14:
                key = "r"
            else:
                key = "p"
            dot(image, x, near + down, key)
    # the wheel arches, with no wheels in them
    for middle in (22, 75):
        for dx in range(-9, 10):
            tall = (4, 7, 8, 9, 10, 10, 11, 11, 11, 11)[9 - abs(dx)]
            for up in range(tall):
                dot(image, middle + dx, foot - up, "n" if up < tall - 1 else "2")
    # the door: two seams and a handle, and what somebody chalked on it
    for x in (38, 58):
        line(image, x, near_edge + 2, x, foot - 3, "p")
    rect(image, 41, near_edge + 4, 4, 1, "w")
    # the lamp in its hood on the near corner, the bumper round the nose
    rect(image, 85, near_edge - 1, 4, 5, "s")
    rect(image, 87, near_edge, 2, 3, "w")
    # --- the top
    for x in range(left, right + 1):
        far, near = _car_edges(x)
        for y in range(far, near + 1):
            key = "R"
            if y == far:
                key = "2"
            elif y == near:
                key = "2" if x < 84 else "R"
            dot(image, x, y, key)
    # the hood: a fender along each side, a raised spine between, the chrome bird on its nose
    for x in range(66, 90):
        far, near = _car_edges(x)
        for y, key in ((23, "r"), (24, "R"), (25, "2"), (30, "2"), (31, "r"), (37, "r"), (38, "p"), (39, "2")):
            if far < y < near and not (y == 25 and x > 84) and not (y == 30 and x > 86):
                dot(image, x, y, key)
    line(image, 67, 24, 67, 37, "r")
    stamp(image, ("Cww..", ".swww", ".aas."), 84, 29)
    rect(image, 88, 21, 2, 2, "w")
    for y in range(26, 50):
        dot(image, 92, y, "w" if y < 34 else ("C" if y < 42 else "s"))
    for y in range(26, 36, 2):
        dot(image, 91, y, "s")
        dot(image, 90, y, "a")
    # the trunk: its lid, and a fin along each side ending in a lamp
    rect(image, 8, 23, 19, 16, "R")
    line(image, 8, 23, 26, 23, "r")
    line(image, 8, 24, 25, 24, "2")
    line(image, 8, 24, 8, 38, "r")
    line(image, 8, 38, 26, 38, "r")
    stamp(image, ("w", "w", "s"), 10, 30)
    for y in (17, 41):
        polygon(image, [(3, y - 2), (7, y - 2), (30, y + 1), (30, y + 4), (4, y + 4)], "R")
        line(image, 3, y - 2, 7, y - 2, "2")
        line(image, 7, y - 2, 30, y + 1, "2")
        line(image, 4, y + 3, 29, y + 3, "r")
        rect(image, 2, y - 1, 2, 4, "o")
        dot(image, 2, y - 1, "y")
    # what the years and the salt did to the paint
    rust = {"beached": 0.62, "drums": 0.62, "whole": 0.36, "worn": 0.46, "breaking": 0.55}[state]
    _weathered(image, (0, 14, 58, 48), 5, rust, 0.3 if bare else 0.22)
    _weathered(image, (58, 14, 38, 48), 8, rust, 0.3 if bare else 0.22)
    if bare:
        stamp(image, ("ww.w.www.w.w", "............", "w.www.ww.www", "............", ".ww.w.w.ww.."), 42, near_edge + 7)
    # --- the cabin
    rect(image, 28, 20, 38, 23, "p")
    rect(image, 28, 20, 38, 3, "n")
    line(image, 27, 19, 66, 19, "C")
    line(image, 27, 43, 65, 43, "w")
    for x0 in (28, 44):
        for y in range(21, 43):
            pleat = (y - 21) % 4
            for dx in range(9):
                key = "6" if pleat == 3 else ("4" if dx < 4 else "T")
                if dx == 4:
                    key = "6"
                elif dx == 8:
                    key = "5"
                dot(image, x0 + dx, y, key)
            dot(image, x0 + 9, y, "n")
    stamp(image, (".kk.", "k..k", "k.sk", "k..k", ".kk."), 57, 23)
    # the windscreen, leaning back from the hood
    for y in range(19, 44):
        for lean in range(5):
            streak = (y + lean) % 13
            key = "w" if streak in (3, 4) else ("C" if streak == 6 else "z")
            for up in range(2):
                if state == "breaking" and lean in (0, 1, 2) and not 21 < y < 25:
                    continue
                if state != "whole" and state != "drums" and (y, lean) in WINDSCREEN_CRACK:
                    key = "8"
                dot(image, 66 - lean, y - lean * 2 - up, key)
    line(image, 67, 19, 67, 44, "s")
    line(image, 61, 9, 61, 33, "w")
    line(image, 62, 9, 62, 34, "C")
    line(image, 66, 43, 62, 34, "w")
    line(image, 67, 44, 63, 35, "s")
    line(image, 66, 18, 62, 9, "s")
    # --- what the crew did to it
    if bare:
        # a torn seat, its springs out, and grass that found the footwell
        rect(image, 31, 33, 4, 4, "p")
        stamp(image, ("s.s", ".s.", "s.s"), 31, 33)
        stamp(image, (".g...G", "gG.G.G", ".GgeG.", "..Ge.."), 38, 38)
    if afloat:
        gone = {"whole": (), "worn": (3,), "breaking": (1, 3)}[state]
        for index in range(5):
            y = 22 + index * 4
            if index in gone:
                rect(image, 26, y, 12, 4, "p")
                plank(image, 7, y, 9 + index, 4, WOOD, 30 + index)
                continue
            plank(image, 6 + (index * 3) % 4, y, 36 - (index * 5) % 3, 4, WOOD, 30 + index)
            for x in (12, 32):
                dot(image, x, y + 1, "s")
    if state == "breaking":
        # the sea in the footwell, a hole in the door, the hood sprung
        rect(image, 54, 26, 9, 16, "8")
        for x, y in ((55, 28), (59, 31), (56, 35), (60, 39)):
            line(image, x, y, x + 2, y, "c")
        ellipse(image, 49, 52, 5, 3.5, "n")
        stamp(image, ("6..6", ".66."), 47, 48)
        line(image, 68, 25, 86, 28, "n")
        line(image, 68, 26, 86, 29, "p")
    if state != "beached":
        for x, y, ramp, salt in ((9, 51, BLUE_DRUM, 0), (62, 51, RUST_DRUM, 3)):
            sunk = state == "breaking" and x > 40
            drum(image, x, y + (1 if sunk else 0), 28, 11 if sunk else 12, ramp, salt)
            if state != "whole" and state != "drums":
                stamp(image, (".bb.", "bnnb", ".bb."), x + 13, y + 4)
        for x in (13, 32, 67, 85):
            if state == "breaking" and x == 85:
                rope(image, x, 46, x + 3, 53)
                continue
            rope(image, x, 46, x, 62)
            rope(image, x + 1, 46, x + 1, 62, "6", "V")
            rope(image, x, 18, x, 23)
    return outline(image, "n")


def car():
    sheet = canvas(CAR[0] * 5, CAR[1])
    for index, state in enumerate(("beached", "drums", "whole", "worn", "breaking")):
        over(sheet, car_picture(state), index * CAR[0], 0)
    return sheet


# --- things somebody put on the cays ----------------------------------------------------------------

def parada():
    """The bus stop: a tin roof on four pipes, the blue board of its route, a bench, and its P on a post."""
    image = canvas(76, 64)
    # the slab
    rect(image, 2, 57, 57, 3, "E")
    rect(image, 2, 60, 57, 2, "F")
    rect(image, 2, 57, 57, 1, "W")
    stamp(image, ("n....", ".nn..", "...nn"), 40, 58)
    # the board at the back, and what is seen under it
    rect(image, 8, 24, 45, 20, "8")
    rect(image, 8, 24, 45, 4, "7")
    rect(image, 8, 28, 45, 1, "9")
    rect(image, 8, 42, 45, 2, "7")
    letters(image, "PARADA", 11, 31, "w")
    letters(image, "90", 41, 31, "y")
    line(image, 11, 38, 34, 38, "9")
    line(image, 11, 40, 28, 40, "9")
    for x, y in ((9, 39), (47, 40), (50, 30), (37, 41)):
        rect(image, x, y, 2, 2, "3")
    # the bench
    plank(image, 12, 46, 37, 3, ("p", "b", "6", "t"), 3)
    plank(image, 12, 49, 37, 2, ("p", "b", "B", "6"), 4)
    for x in (15, 44):
        rect(image, x, 51, 2, 7, "d")
        rect(image, x + 1, 51, 1, 7, "D")
    # the pipes and the roof
    for x in (5, 53):
        pipe(image, x, 22, 37, 3, "Dasw", 0.3, x)
        rect(image, x - 1, 57, 5, 2, "a")
    tin(image, 2, 8, 58, 14, 12, 0.34)
    for x in range(2, 60):
        dot(image, x, 21, "D")
        if x % 2:
            dot(image, x, 24, "n") if key_at(image, x, 24) == "7" else None
    for row in range(3):
        for x in list(range(2, 5 - row)) + list(range(57 + row, 60)):
            image.set(x, 8 + row, (0, 0, 0, 0))
    stamp(image, ("..GG....", ".GgeG.G.", "GeeGegGe"), 38, 6)
    # the P
    pipe(image, 66, 18, 42, 3, "Dasw", 0.18, 9)
    rect(image, 63, 58, 9, 3, "F")
    rect(image, 63, 58, 9, 1, "E")
    ellipse(image, 67.5, 11.5, 7.5, 7.5, "w")
    ellipse(image, 67.5, 11.5, 6.5, 6.5, "U")
    for y in range(5, 19):
        for x in range(60, 75):
            if key_at(image, x, y) == "U" and (x - 67) + (y - 11) > 5:
                dot(image, x, y, "u")
    stamp(image, ("www.", "ww.w", "w..w", "www.", "ww..", "w...", "w..."), 65, 8)
    stamp(image, ("www.", "w..w", "w..w", "www.", "w...", "w...", "w..."), 66, 8)
    rect(image, 61, 24, 13, 9, "w")
    rect(image, 61, 32, 13, 1, "s")
    letters(image, "90", 64, 26, "n")
    return outline(image, "n")


def valla():
    """The billboard: a red board on tall legs, its slogan, and the corner the hurricane kept."""
    image = canvas(120, 88)
    # the legs and their braces, behind the board
    for x in (16, 57, 98):
        for row in range(44):
            for col, key in enumerate("tB6bb" if row % 9 else "tBBbp"):
                dot(image, x + col, 42 + row, key)
    for x0, x1 in ((21, 56), (62, 97)):
        for step in range(3):
            line(image, x0, 56 + step, x1, 76 + step, ("6", "B", "b")[step])
            line(image, x0, 76 + step, x1, 56 + step, ("6", "B", "b")[step])
    # the lattice where the board is gone
    for y in (6, 17, 28):
        plank(image, 82, y, 35, 3, ("p", "b", "B", "6"), y)
    for x in (87, 101, 113):
        plank(image, x, 4, 34, 3, ("p", "b", "B", "6"), x, upright=True)
    # the board
    torn = [(3, 4), (84, 4), (88, 9), (86, 12), (94, 16), (93, 21), (103, 27), (104, 33), (117, 38), (117, 51), (3, 51)]
    polygon(image, torn, "r")
    for y in range(4, 51):
        for x in range(3, 117):
            if key_at(image, x, y) != "r":
                continue
            seam = (x - 3) % 23 == 22
            fade = soft_noise(x, y, 14, 4)
            key = "R" if fade > 0.56 else "r"
            if seam:
                key = "p" if fade < 0.4 else "b"
            if y == 4:
                key = "2"
            if y >= 48:
                key = "p"
            dot(image, x, y, key)
    rect(image, 4, 43, 113, 3, "4")
    rect(image, 4, 46, 113, 1, "5")
    for x in range(3, 118):
        for y in range(43, 47):
            if key_at(image, x, y - 1) == "." and key_at(image, x, y + 5) == ".":
                image.set(x, y, (0, 0, 0, 0))
    letters(image, "ADELANTE", 10, 12, "1", BIG, 2, "p")
    letters(image, "VAMOS BIEN", 10, 28, "y", BIG, 2, "p")
    # a torn edge shows the wood under the paint
    for (x0, y0), (x1, y1) in zip(torn[1:8], torn[2:9]):
        line(image, x0 - 1, y0, x1 - 1, y1, "t")
        line(image, x0 - 2, y0, x1 - 2, y1, "6")
    for x, y in ((74, 40), (24, 23), (47, 41)):
        stamp(image, (".666.", "66B66", ".6BB."), x, y)
    for x in (18, 59, 100):
        for y in (8, 47):
            if key_at(image, x, y) != ".":
                dot(image, x, y, "s")
    # what the gulls think of it
    stamp(image, ("wCw", ".w.", ".w.", "...", ".w."), 30, 4)
    stamp(image, ("ww", "wC", ".w"), 66, 4)
    # grass at its feet
    for x in (13, 55, 96):
        stamp(image, (".g...G...", "gG.G.Gg.G", "GeGGeGeGe"), x, 83)
    return outline(image, "n")


def _tray(image, x, y):
    """A canteen tray of pressed tin, on its side: four hollows in a rim."""
    rect(image, x, y, 18, 12, "s")
    rect(image, x, y, 18, 1, "w")
    rect(image, x, y, 1, 12, "C")
    rect(image, x, y + 11, 18, 1, "a")
    rect(image, x + 17, y + 1, 1, 11, "a")
    for at, top, wide, tall in ((2, 2, 7, 4), (2, 7, 7, 3), (10, 2, 6, 5), (10, 8, 6, 2)):
        rect(image, x + at, y + top, wide, tall, "a")
        rect(image, x + at, y + top, wide, 1, "d")
        rect(image, x + at, y + top + tall - 1, wide, 1, "C")


def antena():
    """The aerial: a long pole with four canteen trays wired to it in a cross, and at its foot the
    television with no guts that somebody watched the soap on."""
    image = canvas(52, 96)
    # the rabbit ears
    for lean in range(12):
        dot(image, 24 - lean // 2 - lean // 3, 12 - lean, "s")
        dot(image, 27 + lean // 2 + lean // 3, 12 - lean, "s")
        dot(image, 23 - lean // 2 - lean // 3, 12 - lean, "d")
    # the pole
    for row in range(80):
        for col, key in enumerate("tB6b" if row % 13 else "tBBp"):
            dot(image, 24 + col, 12 + row, key)
    # the trays, and the wire that holds them
    for y in (15, 31):
        plank(image, 6, y + 5, 40, 3, ("p", "b", "B", "6"), y)
        _tray(image, 5, y)
        _tray(image, 29, y)
        rect(image, 23, y + 4, 6, 1, "o")
        rect(image, 23, y + 7, 6, 1, "o")
    for row in range(46, 78, 5):
        rect(image, 24, row, 4, 1, "n")
    # the set on its crate
    rect(image, 25, 87, 24, 6, "B")
    rect(image, 25, 87, 24, 1, "t")
    rect(image, 25, 90, 24, 1, "p")
    rect(image, 25, 92, 24, 1, "b")
    rect(image, 24, 73, 26, 14, "B")
    rect(image, 24, 73, 26, 1, "t")
    rect(image, 24, 73, 1, 14, "6")
    rect(image, 48, 74, 2, 13, "b")
    rect(image, 24, 86, 26, 1, "b")
    rect(image, 26, 75, 15, 10, "s")
    rect(image, 27, 76, 13, 8, "n")
    rect(image, 28, 82, 11, 2, "p")
    stamp(image, ("..o.", ".oo.", "k..g"), 31, 80)
    dot(image, 27, 76, ".")
    rect(image, 27, 76, 1, 1, "s")
    for y in (76, 79):
        rect(image, 43, y, 3, 2, "4")
        dot(image, 45, y + 1, "6")
    for y in (82, 84):
        rect(image, 43, y, 4, 1, "p")
    # stones that keep the pole up
    ball(image, 21, 91, 4.5, 3, "DdaF")
    ball(image, 14, 92, 3, 2, "DdaF")
    rect(image, 2, 89, 3, 4, "6")
    rect(image, 4, 89, 1, 4, "b")
    outline(image, "n")
    # the guy to its stake and the lead down to the set, a pixel thick
    line(image, 22, 46, 4, 88, "n")
    sag(image, 28, 46, 40, 73, 4, "n")
    return image


RUSTY = "pb3o"


def faro_muerto():
    """The dead light: an iron tower eaten by salt, wide at its foot, a railing round a lantern with its
    panes out."""
    image = canvas(44, 104)
    # the footing
    rect(image, 2, 98, 40, 3, "E")
    rect(image, 2, 101, 40, 2, "F")
    top, foot = 34, 98

    def leg(row, left):
        t = (row - top) / (foot - top)
        inner, outer = 6, 15
        reach = inner + (outer - inner) * t
        return round(21.5 - reach) if left else round(21.5 + reach)

    # the far legs and the braces between, bay by bay
    bays = (34, 49, 65, 82, 98)
    for high, low in zip(bays[:-1], bays[1:]):
        for up, key in ((0, "3"), (1, "b")):
            line(image, leg(high, True) + 2, high + up, leg(low, False) - 2, low - 2 + up, key)
        for up, key in ((0, "B"), (1, "p")):
            line(image, leg(high, False) - 2, high + up, leg(low, True) + 2, low - 2 + up, key)
        for x in range(leg(low, True), leg(low, False) + 1):
            if low < foot:
                dot(image, x, low - 1, "o" if noise(x // 3, low) < 0.3 else "3")
                dot(image, x, low, "b")
    # the ladder up the middle
    for row in range(36, 98):
        dot(image, 19, row, "a")
        dot(image, 24, row, "d")
        if row % 3 == 0 and not (62 < row < 71):
            rect(image, 20, row, 4, 1, "s")
    # the near legs
    for row in range(top, foot + 1):
        old = noise(row // 4, 5)
        x = leg(row, True)
        for col, key in enumerate(("t" if old < 0.4 else "o", "3", "b")):
            dot(image, x + col, row, key)
        x = leg(row, False) - 2
        for col, key in enumerate(("3" if old < 0.6 else "o", "b", "p")):
            dot(image, x + col, row, key)
    for row in (49, 65, 82):
        for x in (leg(row, True), leg(row, False) - 2):
            rect(image, x, row - 1, 3, 3, "a")
            dot(image, x, row - 1, "s")
    # the riveted plate
    rect(image, 14, 72, 15, 9, "s")
    rect(image, 14, 72, 15, 1, "C")
    rect(image, 14, 80, 15, 1, "d")
    for y, wide in ((74, 11), (76, 9), (78, 5)):
        line(image, 16, y, 16 + wide, y, "D")
    dot(image, 26, 78, "3")
    dot(image, 27, 79, "3")
    # the gallery
    rect(image, 9, 30, 26, 2, "a")
    rect(image, 9, 30, 26, 1, "s")
    rect(image, 9, 32, 26, 2, "b")
    # the lantern: a drum of white paint, a frame with two panes left, a red cap askew
    rect(image, 15, 25, 14, 5, "C")
    rect(image, 15, 25, 3, 5, "w")
    rect(image, 26, 25, 3, 5, "s")
    stamp(image, ("3..", "33.", ".3b"), 20, 26)
    rect(image, 15, 13, 14, 12, "n")
    rect(image, 16, 14, 4, 10, "9")
    line(image, 16, 14, 19, 17, "z")
    line(image, 16, 16, 18, 18, "z")
    stamp(image, ("8...", "88..", "888.", ".88."), 25, 20)
    for x in (15, 20, 24, 28):
        rect(image, x, 13, 1, 12, "3" if x < 24 else "b")
    stamp(image, (".yy.", "tyyt", ".tt.", ".aa."), 20, 20)
    stamp(image, (".dd.", "daad", ".dd.", ".DD."), 20, 20)
    stamp(image, ("..", "..", "n.", ".."), 21, 20)
    polygon(image, [(12, 13), (17, 6), (25, 5), (31, 12), (31, 13)], "r")
    line(image, 12, 12, 17, 6, "R")
    line(image, 13, 12, 18, 6, "R")
    line(image, 17, 6, 22, 5, "2")
    stamp(image, ("3.3", ".33"), 22, 9)
    line(image, 21, 1, 21, 5, "s")
    # the railing, bent where something hit it
    line(image, 9, 23, 26, 23, "s")
    line(image, 26, 23, 34, 26, "s")
    for x, y in ((9, 23), (14, 23), (30, 24), (34, 26)):
        line(image, x, y, x, 30, "a")
    # grass and a gull's leavings
    stamp(image, ("ww", ".w", ".w"), 32, 31)
    stamp(image, (".g...", "gG.Gg", "GeGGe"), 1, 96)
    stamp(image, ("..g..G.", "G.GgeG.", "eGGeGeG"), 34, 98)
    return outline(image, "n")


def _rag(image, x, y, length, ramp, side=1, thick=4, wave=0.0):
    """A strip of cloth tied at x, y and blown to one side: folds dark to light, a torn end."""
    dark, body, light = ramp
    for along in range(length):
        rise = math.sin(along / 2.6 + wave) * 1.5 + along * 0.32
        wide = thick - (1 if along < 2 else 0)
        fold = math.sin(along / 1.7 + wave)
        if along >= length - 2 and (along + thick) % 2:
            wide -= 2
        for across in range(wide):
            key = light if across == 0 else (dark if across == wide - 1 or fold < -0.5 else body)
            dot(image, x + side * along, round(y + rise) + across, key)
    rect(image, x - 1, y, 2, thick - 1, dark)


def palo_de_los_nombres():
    """The post of the names: a driftwood trunk stood in the sand, cut all over with names, rags tied to
    whatever sticks out."""
    image = canvas(40, 56)
    # the trunk, a little crooked, silver on its lit side
    for row in range(5, 52):
        lean = round(math.sin(row / 11.0) * 1.4)
        half = 4 if row > 12 else 3
        for col in range(-half, half + 1):
            grain = noise(col, row // 5, 3)
            key = "5" if col < -1 else ("6" if col < 2 else "B")
            if col == -half:
                key = "T"
            elif col == half:
                key = "b"
            elif grain < 0.18:
                key = DOWN[key]
            dot(image, 16 + lean + col, row, key)
    # its broken arms
    for points in ([(12, 14), (4, 7), (3, 9), (12, 18)], [(18, 20), (27, 11), (28, 13), (19, 25)]):
        polygon(image, points, "6")
    line(image, 12, 14, 4, 7, "T")
    line(image, 18, 20, 27, 11, "5")
    line(image, 12, 17, 5, 10, "B")
    line(image, 19, 24, 27, 14, "b")
    stamp(image, (".5..", "T65.", "56B6"), 14, 3)
    # the names, one over the other
    for y, marks in ((17, "nn.n"), (24, "n.nn.n"), (26, ".nnn"), (31, "nn.nn"), (33, "n.n"), (38, ".nn.nn"), (40, "nnn.n"), (45, "n.nn")):
        lean = round(math.sin(y / 11.0) * 1.4)
        for at, mark in enumerate(marks):
            if mark == "n":
                dot(image, 13 + lean + at, y, "p")
                dot(image, 13 + lean + at, y + 1, "T" if at % 2 else "5")
    # the rags, tied to whatever sticks out and blown to the right
    _rag(image, 28, 12, 9, ("s", "C", "w"), 1, 4, 0.5)
    _rag(image, 13, 21, 5, ("p", "r", "R"), 1, 4, 1.0)
    _rag(image, 21, 22, 13, ("p", "r", "R"), 1, 5, 0.0)
    _rag(image, 5, 9, 4, ("u", "U", "l"), 1, 4, 2.0)
    for index, (dx, tall) in enumerate(((0, 9), (1, 12), (2, 11), (3, 7))):
        for down in range(tall):
            dot(image, 3 + dx + (1 if down > 6 else 0), 10 + down, ("l", "U", "U", "u")[index] if down % 5 else "u")
    _rag(image, 12, 35, 9, ("h", "t", "y"), 1, 3, 1.4)
    _rag(image, 20, 38, 9, ("h", "t", "y"), 1, 4, 0.3)
    _rag(image, 12, 45, 8, ("v", "e", "G"), 1, 3, 2.2)
    for down in range(8):
        dot(image, 13 + down // 4, 47 + down // 2, "G" if down % 3 else "e")
    # the heap at its foot
    for cx, cy, rx, ry in ((9, 52, 5, 3), (22, 52, 6, 3), (15, 53, 5, 2.5)):
        ball(image, cx, cy, rx, ry, "DdaF")
    return outline(image, "n")


def crag(image, x, y, width, height, salt, ramp="DdaFE", flat=0.34, corner=3):
    """A block of the key's rock: a lit top with a broken edge, a face with cracks, its right side in
    shade. `ramp` runs dark to light, `flat` is the share of its height that is its top."""
    dark, low, body, light, edge = ramp
    cracks = [int(width * share + noise(salt, i) * 4 - 2) for i, share in enumerate((0.34, 0.68)) if width > 11]
    for col in range(width):
        side = min(col, width - 1 - col)
        cut = max(0, corner - side) + (1 if noise(col // 3, salt) < 0.3 and side else 0)
        top, foot = cut, height - max(0, corner - 1 - side)
        lip = round(height * flat + (noise(col // 3, salt, 2) - 0.5) * 3)
        for row in range(top, foot):
            key = body
            if row == top:
                key = edge if col < width * 0.75 else light
            elif row < lip:
                key = light if noise(col // 3, row // 2, salt, 3) > 0.2 else edge
                if col > width * 0.8:
                    key = body
            elif row == lip:
                key = light if col % 5 < 3 else body
            elif col > width * 0.72 or row > height * 0.86:
                key = low
            elif noise(col // 4, row // 3, salt, 4) < 0.2:
                key = low
            elif col < 3:
                key = light
            for crack in cracks:
                bend = crack + int(noise(row // 4, crack, salt) * 3) - 1
                if row > lip and col == bend and noise(row // 3, crack, salt, 5) < 0.75:
                    key = dark
                elif row > lip + 1 and col == bend + 1 and key == body:
                    key = light
            dot(image, x + col, y + row, key)


def planta_electrica():
    """The hotel's generator under its lean-to: an engine with its radiator, its dial box and its chimney
    out through the tin, on a slab black with old oil."""
    image = canvas(68, 60)
    # the slab, and what the engine dripped
    rect(image, 3, 51, 62, 4, "E")
    rect(image, 3, 51, 62, 1, "W")
    rect(image, 3, 55, 62, 3, "F")
    ellipse(image, 27, 53, 9, 1.6, "D")
    ellipse(image, 25, 53, 5, 1, "n")
    # the back wall, in the dark under the roof
    for x in range(7, 61):
        for y in range(20, 45):
            key = "b" if (x - 7) % 6 else "p"
            dot(image, x, y, "p" if y < 25 and key == "b" else ("n" if y < 25 else key))
    # the engine: its feet, its block, the ribs of its head
    for x in (13, 33, 49):
        rect(image, x, 49, 5, 3, "D")
        rect(image, x, 49, 5, 1, "d")
    rect(image, 11, 37, 45, 12, "e")
    rect(image, 11, 37, 45, 1, "Y")
    rect(image, 11, 38, 1, 11, "Y")
    rect(image, 11, 46, 45, 3, "q")
    for x in range(22, 38):
        for y in range(29, 38):
            dot(image, x, y, ("s", "a", "a", "D")[(x - 22) % 4] if y > 30 else ("C" if y == 29 else "s"))
    for x in (23, 27, 31, 35):
        rect(image, x, 27, 2, 2, "3")
        dot(image, x, 27, "t")
    stamp(image, ("3bb3.", "b..b.", "3bb3."), 28, 41)
    rect(image, 24, 40, 3, 4, "o")
    # the radiator at its left, the fan's cage before it
    rect(image, 10, 31, 11, 18, "e")
    rect(image, 10, 31, 11, 1, "x")
    rect(image, 10, 31, 1, 18, "Y")
    rect(image, 12, 33, 8, 14, "n")
    for y in range(33, 47, 2):
        rect(image, 12, y, 8, 1, "a" if y < 41 else "d")
    rect(image, 13, 30, 3, 1, "s")
    # the dynamo at its right, a ribbed drum, and the box of dials over it
    for y in range(36, 49):
        t = (y - 36) / 12
        for x in range(40, 56):
            key = "t" if 0.1 < t < 0.3 else ("3" if t < 0.6 else ("B" if t < 0.85 else "b"))
            if (x - 40) % 4 == 3 and x < 53:
                key = DOWN[key]
            dot(image, x, y, key)
    rect(image, 41, 25, 14, 11, "a")
    rect(image, 41, 25, 14, 1, "C")
    rect(image, 41, 25, 1, 11, "s")
    rect(image, 54, 26, 1, 10, "d")
    stamp(image, (".ww.", "wwrw", "wrww", ".ww."), 43, 27)
    stamp(image, (".ww.", "wwww", "wwrw", ".rw."), 48, 27)
    rect(image, 43, 33, 2, 2, "r")
    rect(image, 47, 33, 2, 2, "v")
    rect(image, 51, 32, 2, 3, "n")
    # the cable that went to the hotel
    sag(image, 55, 33, 63, 50, 3, "n")
    # the poles and the roof, the chimney out through it
    for x in (5, 60):
        plank(image, x, 20, 34, 3, ("p", "b", "B", "6"), x, upright=True)
    tin(image, 1, 7, 66, 15, 23, 0.42)
    pipe(image, 29, 1, 9, 4, "Ddas", 0.5, 3)
    rect(image, 28, 0, 6, 1, "a")
    rect(image, 28, 9, 6, 2, "D")
    pipe(image, 30, 22, 7, 3, "Ddas", 0.5, 4)
    for x in range(35, 41):
        for y in range(9, 14):
            if noise(x, y, 6) < 0.5:
                dot(image, x, y, "D")
    stamp(image, (".g..G...", "gGGgeG.g", "GeGGeGGe"), 0, 55)
    return outline(image, "n")


def comite_post():
    """The post of the Comité del Cayo: a porch of its own under a red sign, the notice board at the back,
    a stool, and the bulb that watches the street: `dark`, then `lit`."""
    sheet = canvas(96, 56)
    for index in range(2):
        image = canvas(48, 56)
        # the board and its papers
        rect(image, 10, 27, 28, 17, "B")
        rect(image, 10, 27, 28, 1, "t")
        rect(image, 10, 43, 28, 1, "b")
        rect(image, 12, 29, 24, 13, "8")
        rect(image, 13, 30, 9, 11, "w")
        rect(image, 13, 30, 9, 2, "r")
        for y, wide in ((34, 7), (36, 5), (38, 7)):
            line(image, 14, y, 14 + wide - 1, y, "s")
        rect(image, 24, 30, 5, 6, "4")
        stamp(image, ("nn.", "n.n", "nnn"), 25, 31)
        rect(image, 24, 37, 11, 4, "C")
        line(image, 25, 38, 33, 38, "a")
        rect(image, 31, 30, 4, 5, "y")
        dot(image, 32, 32, "r")
        for x in (12, 34):
            rect(image, x, 44, 2, 9, "B")
            rect(image, x + 1, 44, 1, 9, "b")
        # the posts
        for x in (4, 41):
            plank(image, x, 20, 34, 3, ("p", "b", "6", "t"), x, upright=True)
            rect(image, x - 1, 52, 5, 2, "F")
        # the roof and the sign on its front
        tin(image, 1, 4, 46, 9, 31, 0.22)
        rect(image, 3, 13, 42, 9, "r")
        rect(image, 3, 13, 42, 1, "R")
        rect(image, 3, 21, 42, 1, "p")
        letters(image, "COMITE", 12, 15, "w")
        dot(image, 6, 17, "y")
        dot(image, 41, 17, "y")
        # the bulb
        lit = index == 1
        rect(image, 24, 22, 1, 3, "n")
        rect(image, 22, 25, 5, 1, "d" if not lit else "s")
        stamp(image, (".wyyw.", ".yyyy.", "..yy..") if lit else (".aaaa.", ".sCsa.", "..aa.."), 21, 26)
        if lit:
            for x, y in ((18, 27), (30, 27), (20, 31), (28, 31), (24, 32)):
                dot(image, x, y, "y")
        # a stool, and the mug of who keeps watch
        plank(image, 16, 47, 11, 2, ("p", "b", "6", "t"), 8)
        rect(image, 17, 49, 2, 5, "b")
        rect(image, 24, 49, 2, 5, "b")
        stamp(image, ("ww.", "CwC", "CC."), 20, 44)
        over(sheet, outline(image, "p"), index * 48, 0)
    return sheet


STONE = "DaFEW"
OLD_STONE = "DdaFO"


def _curb(image, cx, top, rx, ry, tall, ramp, water, salt):
    """A round well curb of cut stones, seen a little from above, with `water` down its shaft."""
    dark, low, body, light, edge = ramp
    for x in range(cx - rx, cx + rx + 1):
        t = (x - cx) / (rx + 0.5)
        drop = ry * math.sqrt(max(0.0, 1 - t * t))
        start, end = round(top + drop), round(top + drop) + tall
        for y in range(start, end + 1):
            course = (y - start) // 5
            row = (y - start) % 5
            arc = math.asin(max(-1.0, min(1.0, t))) / math.pi + 0.5
            stone = arc * 6 + (0.5 if course % 2 else 0)
            seam = (stone % 1) < 0.5 / rx * 3
            tone = noise(int(stone), course, salt)
            key = light if t < -0.35 else (body if t < 0.45 else low)
            if tone < 0.25:
                key = {light: body, body: low, low: dark}[key]
            if row == 4 or (seam and row != 4):
                key = low if t < 0.45 else dark
            elif row == 0 and key in (light, body):
                key = {light: edge, body: light}[key]
            dot(image, x, y, key)
    # the rim: a ring of flat stones round the shaft
    ellipse(image, cx + 0.5, top, rx + 0.5, ry + 0.5, light)
    for y in range(top - ry, top + ry + 1):
        for x in range(cx - rx, cx + rx + 1):
            if key_at(image, x, y) == light and ((x + 0.5 - cx - 0.5) / (rx + 0.5)) ** 2 + ((y + 0.5 - top) / (ry + 0.5)) ** 2 <= 1:
                angle = math.atan2((y - top) * rx / max(ry, 1), x - cx)
                if (angle + math.pi) * 14 / math.tau % 1 < 0.14:
                    dot(image, x, y, body)
                elif y < top - 1 and x < cx:
                    dot(image, x, y, edge)
                elif x > cx + rx * 0.6:
                    dot(image, x, y, body)
    ellipse(image, cx + 0.5, top, rx - 3.5, ry - 1.8, "n")
    ellipse(image, cx + 0.5, top + 1.2, rx - 4.5, ry - 3.0, water[0])
    line(image, cx - 5, top + 1, cx + 1, top + 1, water[1])
    dot(image, cx + 4, top + 2, water[1])


def _bucket(image, x, y):
    """A tin bucket full to the brim, its handle up, its top left at x, y."""
    piece = canvas(15, 16)
    stamp(piece, ("....ddddd....", "...d.....d...", "..d.......d..", ".CwwwwwwwCCs.", ".wMzMMMMMLLa.", ".sCwwCCCssad.", "..CwCsssaad..", "..CwCsssaad..",
                  "..taBBBBbbD..", "..swCsssaad..", "...sCsssad...", "...asssadD..."), 1, 1)
    over(image, outline(piece, "n"), x, y)


def _well(look, ramp, water, wood, salt, rust=0.0, moss=False):
    """A well: a round curb to the waist, two posts and a beam over it, a wheel and its rope, the bucket
    `up` on the curb, `down` the shaft, or a `broken` rope with none."""
    image = canvas(48, 60)
    # the far half of the frame: the beam, the wheel, the rope
    for x in (6, 39):
        plank(image, x, 9, 34, 3, wood, x, upright=True)
    plank(image, 3, 6, 42, 4, wood, 17)
    for x0, x1 in ((9, 14), (38, 33)):
        line(image, x0, 15, x1, 10, wood[2])
        line(image, x0, 16, x1, 11, wood[1])
    ellipse(image, 24, 14, 4, 4, "D")
    ellipse(image, 24, 14, 2.6, 2.6, "s" if not rust else "3")
    ellipse(image, 24, 14, 1, 1, "n")
    if look != "broken":
        rope(image, 27, 14, 40, 26)
        rope(image, 40, 26, 40, 33)
        rope(image, 39, 31, 41, 33)
    _curb(image, 24, 36, 18, 7, 15, ramp, water, salt)
    if look == "down":
        rope(image, 21, 15, 21, 36)
        rope(image, 22, 15, 22, 35, "6", "V")
    elif look == "up":
        for row in range(15, 32):
            dot(image, 21 + max(0, row - 24) // 2, row, "t" if row % 3 else "h")
        _bucket(image, 17, 30)
    else:
        for row in range(15, 24):
            dot(image, 21, row, "t" if row % 3 else "h")
        for x, y in ((20, 24), (22, 24), (19, 25), (21, 25), (23, 26)):
            dot(image, x, y, "T")
        stamp(image, ("tt.tht", "thtt.t", ".ttht."), 6, 53)
    if moss:
        for x in range(8, 41):
            for y in range(40, 58):
                if key_at(image, x, y) in ramp and soft_noise(x, y, 6, salt) > 0.66:
                    dot(image, x, y, "O" if x < 26 else "v")
        stamp(image, ("G.g.", "gGeG", ".Ge.", "..e."), 33, 40)
    stamp(image, (".g...", "gG.Gg", "GeGGe"), 3, 55)
    stamp(image, ("..g..", "G.Gg.", "eGGeG"), 38, 55)
    return outline(image, "n")


# --- what the people of the set pieces brought ----------------------------------------------------

LEAVES = ((".gG..", "gGGe.", "GGeev", ".evv."), ("..gg.", ".GGGe", "gGeev", "evv.."), (".gGg.", "GGeGe", ".eevv", "..v.."))
FLOWERS = {"m": (".m.", "mym", ".R."), "w": (".w.", "wyw", ".C."), "o": (".y.", "yoy", ".t."), "R": ("RmR", "mRr", ".r.")}


def boda_arco():
    """The wedding's arch: two poles and a hoop dressed in leaves and bougainvillea, a white cloth tied
    back on each side and a string of bulbs across it."""
    image = canvas(76, 76)
    points = []
    for y in range(68, 30, -3):
        points.append((9, y))
    for step in range(19):
        angle = math.pi + math.pi * step / 18
        points.append((round(38 + math.cos(angle) * 29), round(31 + math.sin(angle) * 24)))
    for y in range(31, 70, 3):
        points.append((67, y))
    # the poles show under the leaves
    for x in (7, 65):
        plank(image, x, 30, 42, 4, ("p", "b", "6", "t"), x, upright=True)
    # the cloth: it hangs from the hoop and is tied back at the poles
    for y in range(9, 66):
        hoop = 29 * math.sqrt(max(0.0, 1 - ((31 - min(y, 31)) / 24) ** 2))
        if y <= 42:
            open_at = 2 + 21 * ((y - 9) / 33) ** 0.8
        else:
            open_at = 23 - 5 * (y - 42) / 23
        for off in range(round(open_at), round(hoop)):
            fold = (off * 2 + y // 6) % 7
            key = "w" if fold < 4 else ("C" if fold < 6 else "s")
            if off == round(open_at):
                key = "C"
            dot(image, 38 - off, y, key)
            dot(image, 38 + off, y, key)
    for x in (12, 60):
        stamp(image, ("RmmR", "mRRm", "R..R"), x, 41)
    # the leaves, thick on the hoop and thinner down the poles
    for index, (x, y) in enumerate(points):
        reach = 2 if y < 34 else 1
        for clump in range(3 if y < 34 else 2):
            dx = round((noise(index, clump, 3) - 0.5) * 2 * reach * 2.2)
            dy = round((noise(index, clump, 4) - 0.5) * 2 * reach * 1.6)
            stamp(image, LEAVES[(index + clump) % 3], x + dx - 2, y + dy - 2)
    for index, (x, y) in enumerate(points):
        if index % 2 == 0 and (y < 34 or index % 4 == 0):
            dx = round((noise(index, 9) - 0.5) * 6)
            dy = round((noise(index, 10) - 0.5) * 5)
            stamp(image, FLOWERS["mRwoRm"[index // 2 % 6]], x + dx - 1, y + dy - 1)
    # a bow in the middle
    stamp(image, ("ww...ww", "wCwwwCw", ".wCRCw.", "..wCw..", ".wC.Cw.", ".C...C."), 35, 5)
    outline(image, "n")
    # a string of bulbs across, a pixel thick
    sag(image, 17, 26, 58, 26, 7, "n")
    for x, y, key in ((21, 29, "y"), (27, 32, "o"), (33, 34, "y"), (39, 34, "m"), (45, 34, "y"), (51, 32, "o"), (55, 29, "y")):
        bulb = canvas(5, 6)
        stamp(bulb, (".n.", key + "w" + key, key * 3, "." + key + "."), 1, 1)
        over(image, outline(bulb, "n"), x - 2, y - 1)
    return image


def boda_mesa():
    """The wedding's table: a cloth to the ground, a cake of three floors, a bottle of rum, glasses and a
    tray of croquettes."""
    image = canvas(52, 44)
    # the cloth: its top, its fall with folds, its hem
    for y in range(20, 42):
        for x in range(2, 50):
            if y < 28:
                key = "w" if y > 20 or x % 7 else "C"
                if x > 46:
                    key = "C"
            else:
                fold = (x * 3 + (y - 28) // 4) % 13
                key = "C" if fold < 6 else ("w" if fold < 10 else "s")
                if y == 28:
                    key = "s"
                if x > 45:
                    key = "s" if key == "C" else key
            if y == 41 and x % 6 in (0, 1):
                continue
            dot(image, x, y, key)
    for x in range(2, 50, 8):
        sag(image, x, 29, min(x + 8, 49), 29, 3, "G")
        stamp(image, FLOWERS["mRw"[x // 8 % 3]], x - 1, 28)
    # the cake
    for x, y, wide, tall in ((16, 17, 20, 7), (19, 11, 14, 6), (22, 6, 8, 5)):
        rect(image, x, y, wide, tall, "4")
        rect(image, x, y, wide, 1, "w")
        rect(image, x, y + 1, wide, 1, "1")
        rect(image, x + wide - 3, y + 1, 3, tall - 1, "5")
        rect(image, x, y + tall - 1, wide, 1, "T")
        for col in range(0, wide - 1, 3):
            dot(image, x + col, y + 2, "m")
            dot(image, x + col + 1, y + 2, "R")
            dot(image, x + col, y + 3, "m")
    stamp(image, ("n.w", "2.1", "nww", "n.w"), 24, 2)
    rect(image, 15, 24, 22, 1, "s")
    # the rum and the glasses
    stamp(image, (".r.", ".t.", ".6.", "6o6", "6oB", "144", "144", "6oB", "6oB"), 5, 15)
    stamp(image, (".v.", ".v.", "vGv", "vGv", "1w1", "vGv", "vGv"), 9, 18)
    for x, y in ((39, 21), (43, 23), (12, 24)):
        stamp(image, ("z.z", "zoz", ".C."), x, y)
    stamp(image, (".66.6.", "t6t6t6", "aCCCCa"), 41, 17)
    return outline(image, "n")


def boda_radio():
    """The wedding's radio: a big two-horned set on a beer crate, its aerial up."""
    image = canvas(28, 36)
    # the crate
    rect(image, 4, 23, 20, 12, "r")
    rect(image, 4, 23, 20, 1, "R")
    rect(image, 4, 34, 20, 1, "p")
    rect(image, 22, 24, 2, 10, "p")
    for y in (26, 30):
        for x in range(6, 21, 5):
            rect(image, x, y, 3, 2, "p")
            dot(image, x, y, "n")
    # the set
    line(image, 21, 9, 25, 1, "s")
    line(image, 9, 6, 18, 6, "a")
    line(image, 9, 6, 9, 9, "a")
    line(image, 18, 6, 18, 9, "a")
    rect(image, 2, 9, 24, 14, "a")
    rect(image, 2, 9, 24, 1, "C")
    rect(image, 2, 10, 1, 12, "s")
    rect(image, 25, 10, 1, 13, "d")
    rect(image, 2, 22, 24, 1, "d")
    for cx in (7, 21):
        ellipse(image, cx, 16.5, 4, 4.5, "n")
        ellipse(image, cx, 16.5, 2.8, 3.2, "D")
        ellipse(image, cx, 16.5, 1.2, 1.4, "s")
        dot(image, cx - 2, 14, "s")
    rect(image, 12, 11, 4, 2, "4")
    dot(image, 14, 11, "r")
    dot(image, 14, 12, "r")
    rect(image, 11, 15, 6, 4, "n")
    dot(image, 12, 16, "w")
    dot(image, 15, 16, "w")
    line(image, 11, 20, 16, 20, "s")
    dot(image, 4, 11, "r")
    return outline(image, "n")


def cola_lista():
    """The list of the line: a sheet nailed to a stick, a name on every line and most of them crossed off."""
    image = canvas(20, 32)
    plank(image, 8, 14, 17, 4, ("p", "b", "6", "t"), 5, upright=True)
    rect(image, 1, 2, 18, 18, "B")
    rect(image, 1, 2, 18, 1, "t")
    rect(image, 1, 19, 18, 1, "b")
    rect(image, 18, 3, 1, 16, "b")
    rect(image, 3, 4, 13, 14, "w")
    rect(image, 3, 17, 13, 1, "C")
    rect(image, 15, 4, 1, 14, "C")
    dot(image, 15, 17, "s")
    rect(image, 5, 5, 8, 1, "n")
    rect(image, 5, 6, 8, 1, "D")
    for y, wide, gone in ((9, 7, True), (11, 8, True), (13, 6, True), (15, 7, False)):
        rect(image, 5, y, wide, 1, "a" if gone else "i")
        dot(image, 4, y, "i")
        if gone:
            line(image, 4, y, 5 + wide, y, "R")
    dot(image, 9, 3, "s")
    # the pencil on its string
    line(image, 17, 6, 18, 12, "1")
    stamp(image, ("o", "o", "o", "n"), 18, 12)
    stamp(image, (".g..G.", "gGgeGg", "GeGGeG"), 6, 28)
    return outline(image, "n")


def _stone_heap(image, stones):
    for cx, cy, rx, ry in stones:
        piece = canvas(image.width, image.height)
        ball(piece, cx, cy, rx, ry, "DdaF", cut=(0.12, 0.5, 0.86))
        over(image, outline(piece, "q"))


def animo_places():
    """The places that lift or sink the spirit: the Virgencita in her niche, a raft that did not get there,
    a cairn, and the flowers a tended place gets."""
    sheet = canvas(4 * 48, 44)
    # the Virgencita: a niche of stones, plaster and a blue mantle, a stub of candle and a coin
    image = canvas(48, 44)
    _stone_heap(image, ((24, 7, 7, 5), (13, 11, 7, 5.5), (35, 11, 7, 5.5), (9, 20, 6.5, 6), (39, 20, 6.5, 6), (8, 30, 7, 6), (40, 30, 7, 6)))
    for y in range(9, 38):
        half = 11 if y > 17 else 11 - round((17 - y) ** 2 / 9)
        for x in range(24 - half, 24 + half + 1):
            dot(image, x, y, "n" if y < 16 or x < 17 else "p")
    stamp(image, (
        "....y.y....", "....yty....", "...yyyyy...", "...U424U...", "..lU222U...", "..lUU5UUU..", ".lUU1w1UUu.", ".lU1wyw1Uu.", "lUU12w21Uu.", "lUUw121wUuu",
        "lUU1w1w1Uuu", "lUU1www1Uuu", "lUUw1w1wUuu", "lUU1www1Uuu", "lUUy1y1yUuu", "lUUU111UUuu", ".lUUUUUUuu.", "sCCCCCCCCsa", ".aaaaaaaaa."), 18, 15)
    _stone_heap(image, ((9, 38, 8, 4.5), (39, 38, 8, 4.5), (24, 39, 9, 4)))
    stamp(image, ("y", "o", "w", "C", "C"), 14, 30)
    stamp(image, ("y", "o", "w", "C"), 35, 31)
    stamp(image, (".oy.", "ytto", ".oo."), 27, 36)
    for x, y, kind in ((16, 36, "R"), (12, 37, "w"), (20, 37, "m")):
        stamp(image, FLOWERS[kind], x, y)
    over(sheet, outline(image, "n"), 0, 0)
    # the raft that broke: boards, a burst tube, a life vest still buckled with nobody in it
    image = canvas(48, 44)
    piece = canvas(48, 44)
    polygon(piece, [(30, 34), (39, 6), (43, 8), (35, 35)], "6")
    line(piece, 30, 33, 39, 6, "t")
    line(piece, 34, 34, 42, 9, "b")
    stamp(piece, ("p", "p"), 37, 18)
    over(image, outline(piece, "n"))
    piece = canvas(48, 44)
    ellipse(piece, 13, 28, 12, 9, "D")
    ellipse(piece, 12.5, 27, 11, 7.6, "d")
    ellipse(piece, 11.5, 25.5, 8.6, 5, "a")
    ellipse(piece, 13, 27.5, 7.6, 4.8, "n")
    for y in range(24, 32):
        for x in range(7, 20):
            if ((x + 0.5 - 13) / 6.4) ** 2 + ((y + 0.5 - 28) / 3.6) ** 2 <= 1:
                piece.set(x, y, (0, 0, 0, 0))
    stamp(piece, ("nnn...", "nDDnn.", ".nnDDn", "...nnn"), 17, 21)
    over(image, outline(piece, "n"))
    for x, y, long, salt in ((14, 32, 32, 2), (2, 38, 40, 1)):
        piece = canvas(48, 44)
        plank(piece, x, y, long, 5, ("p", "b", "6", "t"), salt)
        for col in range(4):
            if (col + salt) % 2:
                piece.set(x + long - 1, y + col, (0, 0, 0, 0))
        over(image, outline(piece, "n"))
        rect(image, x + 4, y + 2, 1, 1, "s")
    piece = canvas(48, 44)
    stamp(piece, ("..ooo....ooo...", ".oyyoo..ooyoo..", ".oyooo..oooo3..", ".ooooo..oooo3..", "oooooooonooo33.", "oCwCCCCwsCCCs3.", "oooooooonooo33.", "oyoooossasooo33",
                  "ooooooooooooo33", "oCwCCCCwsCCCss3", "ooooooooooooo33", ".oooooossoooo33", ".3333333333333."), 18, 22)
    over(image, outline(piece, "n"))
    rope(image, 8, 36, 14, 42)
    over(sheet, outline(image, "n"), 48, 0)
    # the cairn
    image = canvas(48, 44)
    _stone_heap(image, ((14, 38, 8, 4.5), (33, 38, 9, 4.5), (23, 36, 7, 4), (18, 30, 7, 4), (29, 30, 7, 4.5), (23, 24, 6.5, 3.5), (24, 18, 4.5, 3.5), (23.5, 13, 3, 2.5)))
    stamp(image, (".g...", "gG.Gg", "GeGGe"), 5, 39)
    over(sheet, outline(image, "n"), 96, 0)
    # the flowers
    image = canvas(48, 44)
    stamp(image, (".m...w.", "mymRwyw", ".mRyRw.", ".GR.RG.", "..GeG..", "..eGe..", "..wCw..", "..C.C.."), 37, 34)
    over(sheet, outline(image, "n"), 144, 0)
    return sheet


def _drowned(image, packet):
    """The man tied to what was left of his raft, his cap over his face."""
    for y, x, long, salt in ((14, 2, 57, 1), (22, 4, 55, 2), (30, 1, 58, 3)):
        piece = canvas(66, 48)
        plank(piece, x, y, long, 6, ("p", "b", "6", "t"), salt)
        for row in range(1, 6, 2):
            piece.set(x + long - 1, y + row, (0, 0, 0, 0))
            piece.set(x, y + row, (0, 0, 0, 0))
        over(image, outline(piece, "n"))
    for x in (12, 50):
        piece = canvas(66, 48)
        plank(piece, x, 10, 31, 5, ("p", "b", "B", "6"), x, upright=True)
        over(image, outline(piece, "n"))
    # an arm at each side, the legs, the shirt over them, the head with its cap laid on the face
    for x, y, wide, tall, rows in (
            (24, 16, 14, 4, ("T5", "56", "66", "63")), (24, 31, 14, 4, ("55", "56", "66", "33")),
            (38, 19, 13, 6, ("SO", "OO", "OO", "OO", "Ov", "vv")), (38, 25, 13, 6, ("SO", "OO", "OO", "OO", "Ov", "vv")),
            (51, 20, 7, 4, ("T5", "56", "56", "63")), (51, 26, 7, 4, ("T5", "56", "56", "63"))):
        piece = canvas(66, 48)
        for row in range(tall):
            for col in range(wide):
                dot(piece, x + col, y + row, rows[row][0 if (col * 7 + row) % 5 else 1])
        if wide == 7:
            rect(piece, x + 5, y - 1, 2, 1, "5")
            rect(piece, x + 5, y - 1, 2, 5, "5")
            rect(piece, x + 6, y, 1, 4, "6")
        if wide == 14:
            rect(piece, x + 11, y, 3, tall, "5")
            rect(piece, x + 13, y + 1, 1, tall - 1, "3")
            rect(piece, x, y, 4, tall, "C")
            rect(piece, x, y + tall - 1, 4, 1, "s")
        over(image, outline(piece, "n"))
    piece = canvas(66, 48)
    for y in range(17, 33):
        for x in range(21, 39):
            corner = min(x - 21, 99) + min(y - 17, 32 - y)
            if corner < 3:
                continue
            key = "w" if y < 20 else ("s" if y > 30 else "C")
            if noise(x // 4, y // 5, 8) < 0.22:
                key = DOWN[key]
            dot(piece, x, y, key)
    over(image, outline(piece, "n"))
    piece = canvas(66, 48)
    ellipse(piece, 15.5, 25, 6, 5.5, "b")
    ellipse(piece, 17, 25, 4.5, 4.5, "5")
    stamp(piece, ("..uuuuu...", ".uUUUUUu..", "uUUllUUUU.", "uUUUlUUUUU", "uUUUUUUUU.", "uuUUUUUUU.", ".uuuUUUu.."), 10, 21)
    rect(piece, 18, 21, 4, 7, "8")
    rect(piece, 18, 21, 1, 7, "9")
    over(image, outline(piece, "n"))
    if packet:
        piece = canvas(66, 48)
        stamp(piece, ("..zz..z.", ".zwwzzz.", "zw444Tzz", "zw455Tz9", "zz4554z9", ".zTTT5z9", ".99999.."), 28, 21)
        over(image, outline(piece, "8"))
    for x in (25, 45):
        rope(image, x, 14, x, 36)
        rope(image, x + 1, 14, x + 1, 36, "6", "V")


def ahogado():
    """The drowned man: tied to his raft; under his stones, with a cross of two boards and his cap on it;
    and tied to his raft with the packet gone."""
    sheet = canvas(66 * 3, 48)
    for index in (0, 2):
        image = canvas(66, 48)
        _drowned(image, index == 0)
        over(sheet, outline(image, "n"), index * 66, 0)
    image = canvas(66, 48)
    for x, y, long, upright in ((11, 4, 36, True), (3, 12, 20, False)):
        piece = canvas(66, 48)
        plank(piece, x, y, long, 4, ("p", "b", "6", "t"), x, upright=upright)
        over(image, outline(piece, "n"))
    rope(image, 11, 11, 15, 16)
    rope(image, 15, 11, 11, 16)
    stamp(image, ("..uUUl..", ".uUUUUl.", "uUUUUUUl", "nnnnnnUU", "...9999."), 9, 1)
    _stone_heap(image, ((30, 25, 7, 5), (43, 24, 8, 5.5), (22, 31, 7, 5), (55, 30, 7, 5), (35, 31, 8, 5.5), (47, 32, 7, 5), (17, 39, 8, 5.5), (30, 39, 8, 5.5), (44, 40, 8, 5),
                        (57, 38, 7, 5.5)))
    stamp(image, FLOWERS["w"], 24, 41)
    stamp(image, FLOWERS["m"], 21, 43)
    over(sheet, outline(image, "n"), 66, 0)
    return sheet


# --- low things on the ground ----------------------------------------------------------------------

def turtle_nest():
    """The turtle's nest: the sand she turned over, with the two rows of her flippers coming up to it; then
    dug, a pit with the shells that were empty already."""
    sheet = canvas(72, 28)
    for index in range(2):
        image = canvas(36, 28)
        # the mound, or the ring of sand thrown out of the pit
        for y in range(28):
            for x in range(36):
                here = 1 - ((x + 0.5 - 18) / 13.5) ** 2 - ((y + 0.5 - 11) / 9) ** 2 + (soft_noise(x, y, 5, 3) - 0.5) * 0.3
                if here <= 0:
                    continue
                light = -(x - 18) / 13.5 * 0.5 - (y - 11) / 9 * 0.7
                key = "W" if light > 0.42 else ("S" if light > -0.02 else ("Z" if light > -0.42 else "6"))
                if noise(x // 2, y // 2, 5) < 0.12:
                    key = DOWN[key]
                dot(image, x, y, key)
        if index == 0:
            # the fans her flippers left, and an egg she did not cover
            for side in (-1, 1):
                for ray in range(4):
                    angle = 0.5 + ray * 0.42
                    x0, y0 = 18 + side * 4, 12
                    line(image, x0, y0, round(x0 + side * math.cos(angle) * 8), round(y0 - math.sin(angle) * 7 + 2), "Z")
                    line(image, x0, y0 + 1, round(x0 + side * math.cos(angle) * 8), round(y0 - math.sin(angle) * 7 + 3), "6" if ray % 2 else "t")
            piece = canvas(7, 7)
            stamp(piece, (".ww.", "wwwC", "wwCC", ".Cs."), 1, 1)
            over(image, outline(piece, "6"), 15, 9)
        else:
            ellipse(image, 18, 11, 8, 5, "B")
            ellipse(image, 18, 11.8, 7, 4, "b")
            ellipse(image, 18.5, 12.6, 5.5, 2.8, "p")
            for x, y in ((14, 12), (19, 13), (22, 11)):
                stamp(image, (".w.", "wCw", "p.p") if x != 19 else ("ww", "Cs"), x, y)
            stamp(image, ("wC.", ".ww"), 28, 17)
            stamp(image, ("wC",), 7, 16)
        # her track down to the water, a stroke of each flipper at a time
        outline(image, "p")
        for step, y in enumerate((22, 25)):
            stamp(image, ("pp.", ".pp"), 10 - step, y)
            stamp(image, (".pp", "pp."), 23 + step, y)
        over(sheet, outline(image, "p"), index * 36, 0)
    return sheet


def _chimney(image, cx, foot, half, tall, salt):
    """A crab's chimney: a cone of mud pellets, its hole at the top."""
    piece = canvas(image.width, image.height)
    top = foot - tall
    for y in range(top, foot + 1):
        t = (y - top) / tall
        reach = half * (0.46 + 0.54 * t ** 0.8)
        if t > 0.86:
            reach -= (t - 0.86) * 12
        for x in range(round(cx - reach), round(cx + reach) + 1):
            across = (x - cx) / half
            light = -across * 0.8 - t * 0.35 + 0.28
            # pellets, three wide and two tall, each lit on its own top
            row = (y + (x // 3) % 2) // 2
            pellet = noise(x // 3, row, salt)
            light += (pellet - 0.5) * 0.5 + (0.14 if (y + (x // 3) % 2) % 2 == 0 else -0.08)
            dot(piece, x, y, "t" if light > 0.62 else ("6" if light > 0.3 else ("B" if light > -0.08 else ("b" if light > -0.5 else "p"))))
    ellipse(piece, cx + 0.5, top + 1.5, half * 0.5, 2.6, "6")
    ellipse(piece, cx + 0.5, top + 1.5, half * 0.5 - 1, 1.7, "n")
    line(piece, round(cx - half * 0.35), top + 3, round(cx + half * 0.3), top + 3, "t")
    over(image, outline(piece, "n"))


def _blue_crab(image, x, y):
    piece = canvas(17, 11)
    stamp(piece, ("cc.......cc", "cl.w...w.lc", ".l.k...k.l.", "..lUUUUUl..", ".UllUUUUUu.", ".UUUUUUUuu.", "u.uuuuuu..u", "u.u.....u.u"), 1, 1)
    over(image, outline(piece, "n"), x, y)


def cangrejal():
    """The crab mounds: chimneys of mud the blue crabs raise among the roots, and the crabs at the door."""
    image = canvas(60, 44)
    for cx, foot, half, tall, salt in ((12, 22, 9, 15, 1), (36, 19, 10, 16, 2), (52, 30, 7, 12, 3), (23, 38, 11, 18, 4), (43, 41, 8, 12, 5)):
        _chimney(image, cx, foot, half, tall, salt)
    _blue_crab(image, 0, 28)
    _blue_crab(image, 45, 32)
    # one looks out of its door
    stamp(image, ("w..w", "k..k", "lUUl"), 22, 18)
    return outline(image, "n")


def escondite():
    """The hideout: a blue tarp tied low between two mangrove roots, cut branches thrown over it, and in
    its shade a mat, a tin and a jug."""
    image = canvas(80, 48)
    # the roots at each end, arching down to the mud
    for x0, y0, x1, y1, bow in ((6, 8, 1, 45, -3), (6, 8, 14, 46, 5), (8, 10, 7, 46, 2), (69, 7, 74, 45, 2), (69, 7, 61, 46, -5), (68, 9, 68, 46, -1)):
        for step in range(48):
            t = step / 47
            x = round(x0 + (x1 - x0) * t + bow * math.sin(t * math.pi))
            y = round(y0 + (y1 - y0) * t)
            rect(image, x, y, 3, 1, "B")
            dot(image, x, y, "6")
            dot(image, x + 2, y, "b")
    # what is under it, in the dark
    for y in range(24, 44):
        reach = 26 - max(0, 28 - y) // 2
        for x in range(38 - reach, 38 + reach):
            dot(image, x, y, "n" if y < 36 else "p")
    # the mat, the blanket, the tin, the jug
    for x in range(20, 48):
        for y in range(37, 43):
            dot(image, x, y, ("t", "6", "h")[(x + y) % 3] if y < 42 else "V")
    stamp(image, (".4444.", "4RR44T", "4444T5", "RR4TT5", ".T555."), 18, 34)
    stamp(image, (".CC.", "sssa", "rrrp", "rrrp", "sssa"), 49, 37)
    stamp(image, (".w..", "CCC.", "zzz9", "zMMK", "zMMK", "zMMK"), 54, 36)
    # the tarp: it sags from end to end, its folds run to the ties, its near edge hangs
    for x in range(7, 70):
        t = (x - 7) / 62
        dip = 4 * t * (1 - t)
        ridge = round(7 + 7 * dip)
        hem = round(23 + 5 * dip - (3 if 0.36 < t < 0.44 else 0) + math.sin(x / 2.3) * 0.8)
        for y in range(ridge, hem + 1):
            down = (y - ridge) / max(hem - ridge, 1)
            fold = math.sin((x - 38) / (3.2 + down * 3) + down * 2.2)
            key = "l" if down < 0.12 else ("U" if fold > -0.25 else "i")
            if fold > 0.72 and down < 0.6:
                key = "l"
            if down > 0.8:
                key = "i" if key == "U" else "U"
            if y == hem:
                key = "i"
            dot(image, x, y, key)
    for x, y in ((18, 15), (52, 14), (33, 21)):
        stamp(image, ("OOOO", "OvvO", "OOvO"), x, y)
    # the ropes that tie it, and the leaves over it
    for x, y in ((6, 7), (68, 6)):
        stamp(image, ("tht", "hth", "tht"), x, y)
    for x, y, flip in ((2, 1, 0), (10, 4, 1), (22, 9, 0), (58, 8, 1), (64, 0, 0), (69, 4, 1), (42, 12, 2)):
        for clump in range(3 if flip != 2 else 1):
            stamp(image, LEAVES[(clump + flip) % 3], x + (clump * 4) % 7 - 1, y + (clump * 3) % 5 - 1)
    return outline(image, "n")


def red_fantasma():
    """The ghost net: metres of green net the sea wadded over the rocks, its floats still on, its lead line
    trailing."""
    image = canvas(72, 44)
    _stone_heap(image, ((12, 14, 10, 7), (58, 32, 11, 7.5), (40, 11, 9, 6)))
    piece = canvas(72, 44)
    for y in range(44):
        for x in range(72):
            here = max(1 - ((x + 0.5 - 27) / 23) ** 2 - ((y + 0.5 - 23) / 13) ** 2, 1 - ((x + 0.5 - 48) / 18) ** 2 - ((y + 0.5 - 20) / 11) ** 2)
            here += (soft_noise(x, y, 6, 4) - 0.5) * 0.5
            if here <= 0:
                continue
            # the mesh, a knot every six pixels, pulled about by its own folds: lit, and in its own shade
            u, v = x + round(2 * math.sin(y / 6.0)), y + round(1.6 * math.sin(x / 9.0))
            corded = (u + v) % 6 == 0 or (u - v) % 6 == 0
            knot = (u + v) % 6 == 0 and (u - v) % 6 == 0
            lump = soft_noise(x, y * 1.5, 13, 8) - (y - 20) / 60
            if lump > 0.5:
                key = "w" if knot else ("x" if corded else "e")
            elif lump > 0.3:
                key = "x" if knot else ("Y" if corded else "v" if (u + v) % 6 == 3 else "q")
            else:
                key = "Y" if knot else ("e" if corded else "q")
            dot(piece, x, y, key)
    over(image, outline(piece, "q"))
    # the head rope and its floats
    last = None
    for step in range(9):
        t = step / 8
        x, y = round(6 + 58 * t), round(30 + math.sin(t * 7) * 6 - 6 * t)
        if last:
            rope(image, last[0], last[1], x, y)
            rope(image, last[0], last[1] + 1, x, y + 1, "6", "V")
        last = (x, y)
    for step in (0, 2, 4, 6, 8):
        t = step / 8
        x, y = round(6 + 58 * t), round(30 + math.sin(t * 7) * 6 - 6 * t)
        float_ = canvas(9, 8)
        stamp(float_, (".ooo.", "oyooo", "oyoo3", "ooo33", ".333."), 1, 1)
        over(image, outline(float_, "n"), x - 3, y - 3)
    # a bream that did not see it, weed
    fish = canvas(16, 10)
    stamp(fish, ("...ssss...", ".sCCCCss.s", "snCCCsssss", ".CwCCsssas", "..aaaaa..a"), 1, 1)
    over(image, outline(fish, "n"), 34, 17)
    stamp(image, ("G.G.", "eGeG", ".ee."), 18, 14)
    stamp(image, (".OG.", "vGOv", ".vv."), 50, 14)
    # loose ends on the ground
    outline(image, "q")
    for points in (((4, 26), (1, 31), (4, 36), (2, 41)), ((22, 36), (27, 41), (34, 39), (40, 42)), ((66, 26), (70, 21), (68, 16))):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            line(image, x0, y0, x1, y1, "q")
    return image


# --- water and stone --------------------------------------------------------------------------------

def _ripples(image, x, y, width, height, under, light, salt, share=0.09):
    """Short lights on still water, wherever `under` is drawn in the box."""
    for row in range(y, y + height, 2):
        for col in range(x, x + width, 6):
            if noise(col, row, salt) < share * 3:
                start = col + int(noise(col, row, salt, 1) * 4)
                for along in range(2 + int(noise(col, row, salt, 2) * 3)):
                    if key_at(image, start + along, row) in under:
                        dot(image, start + along, row, light)


def piscina():
    """The hotel's pool: a rim of cement, a wall of blue tiles going down on its far side with a few gone,
    a ladder, and half a metre of green rain with the leaves of every storm."""
    image = canvas(100, 70)
    # the walk round it, cracked, its corners cut
    for y in range(1, 69):
        for x in range(1, 99):
            corner = min(x - 1, 98 - x) + min(y - 1, 68 - y)
            if corner < 5:
                continue
            slab = (x // 14 + y // 14) % 2
            key = "E" if slab else "W"
            if x % 14 == 0 or y % 14 == 0:
                key = "F"
            elif noise(x // 3, y // 3, 5) < 0.06:
                key = "F"
            if y > 65:
                key = "F" if y == 66 else "a"
            dot(image, x, y, key)
    for points in (((8, 62), (14, 64), (17, 63), (24, 66)), ((86, 4), (90, 8), (89, 12), (94, 18)), ((3, 30), (6, 34), (5, 38))):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            line(image, x0, y0, x1, y1, "D")
    # the basin: its lip, its far wall of tiles, its water
    left, right, top, foot = 9, 90, 9, 60

    def inside(x, y, by=0):
        corner = min(x - left - by, right - by - x) + min(y - top - by, foot - by - y)
        return left + by <= x <= right - by and top + by <= y <= foot - by and corner >= 6 - by

    for y in range(top, foot + 1):
        for x in range(left, right + 1):
            if not inside(x, y):
                continue
            if not inside(x, y, 1):
                dot(image, x, y, "8")
                continue
            if not inside(x, y, 3):
                dot(image, x, y, "z" if y < 30 or x < 30 else "9")
                continue
            depth = y - (top + 3) - max(0, 5 - (x - left - 3)) - max(0, 5 - (right - 3 - x))
            if depth < 13:
                tile = (x - left) // 4, depth // 4
                key = "c" if noise(tile[0], tile[1], 9) < 0.7 else "z"
                if (x - left) % 4 == 3 or depth % 4 == 3:
                    key = "9"
                elif depth > 8:
                    key = "9" if (x + y) % 2 and depth < 11 else "e"
                if noise(tile[0], tile[1], 12) < 0.13:
                    key = "F" if depth % 4 != 3 else "a"
                if depth < 2:
                    key = "8"
            else:
                key = "O"
            if key == "O" and depth < 15:
                key = "v"
            dot(image, x, y, key)
    # the water: old and deep in the middle, scum at its edges
    for y in range(24, foot - 2):
        for x in range(left + 3, right - 2):
            if key_at(image, x, y) != "O":
                continue
            still = soft_noise(x, y * 1.5, 13, 3)
            if 0.42 < still < 0.8:
                dot(image, x, y, "v")
            elif still >= 0.8:
                dot(image, x, y, "e")
    _ripples(image, 12, 28, 76, 28, "Ov", "g", 21, 0.05)
    _ripples(image, 12, 27, 76, 28, "ve", "G", 22, 0.07)
    for x, y, leaf in ((20, 34, 0), (33, 50, 1), (47, 39, 2), (62, 52, 0), (72, 36, 1), (80, 47, 2), (27, 42, 2), (55, 30, 1), (41, 54, 0), (68, 44, 0)):
        stamp(image, (("tT.", "6tt"), ("o3", "3b"), (".gG", "Gge"))[leaf], x, y)
    # what the last guest left: a ball
    stamp(image, ("...qqqqq...", "..qRwwwyq..", ".qRRwwwyyq.", "qRRRwwwyytq", "qRRRwwCyytq", "qrRRwwCytCq", "qrRRwCCytsq", ".qrRwCCtsq.", "..qrCsstq..", "..vqqqqqv.."), 48, 38)
    # the ladder, at the far right
    for x in (74, 82):
        rect(image, x, 7, 2, 21, "s")
        rect(image, x, 7, 1, 21, "w")
        rect(image, x - 1, 5, 3, 3, "C")
        dot(image, x - 1, 5, "w")
    for y in (13, 18, 23):
        rect(image, 76, y, 6, 1, "C")
        rect(image, 76, y + 1, 6, 1, "a")
    # how deep it was
    rect(image, 14, 3, 9, 5, "8")
    stamp(image, ("w.www", "w.w.w", "w.www"), 16, 4)
    return outline(image, "n")


def _cut_block(image, x, y, width, top, front, salt, ramp="DdaFEW"):
    """A block of cut limestone: a lit top, a front with the marks of the wedges, a dark right edge."""
    dark, low, body, light, edge, bright = ramp
    whole, left, high = image, x, y
    image, x, y = canvas(width + 2, top + front + 2), 1, 1
    for row in range(top + front):
        for col in range(width):
            if row < top:
                key = edge if noise(col // 3, row // 2, salt) > 0.18 else light
                if row == 0 or col == 0:
                    key = bright
            else:
                key = light if noise(col // 4, row // 3, salt, 1) > 0.3 else body
                if row == top:
                    key = body
                if row >= top + front - 1:
                    key = low
            if col >= width - 2:
                key = DOWN[key]
            dot(image, x + col, y + row, key)
    for col in range(3, width - 3, 5):
        rect(image, x + col, y + top + 1, 1, 3, low)
    over(whole, outline(image, "q"), left - 1, high - 1)


def cantera():
    """The quarry's pit: a square cut in the rock, its walls in steps with the marks of the wedges, blocks
    left at its edge. `up` and `down` hold rain (`down` still shivers from the draw); `dry` holds mud."""
    sheet = canvas(264, 68)
    for index, look in enumerate(("up", "down", "dry")):
        image = canvas(88, 68)
        # the floor of cut rock round the pit
        for y in range(8, 66):
            for x in range(2, 86):
                corner = min(x - 2, 85 - x) + min(y - 8, 65 - y)
                if corner < 3:
                    continue
                key = "E" if noise(x // 5, y // 3, 7) > 0.24 else "F"
                if y in (8, 9) and x < 80:
                    key = "W"
                if y >= 64:
                    key = "a"
                dot(image, x, y, key)
        # two steps down on every side, the far ones showing their faces
        rect(image, 9, 17, 70, 42, "D")
        rect(image, 9, 17, 70, 8, "F")
        for x in range(9, 79):
            for y in range(17, 25):
                key = "F" if noise((x - 9) // 14, 3, 5) > 0.4 else "a"
                if (x - 9) % 14 == 13:
                    key = "d"
                elif (x - 9) % 14 in (3, 7, 10) and y < 21:
                    key = "d"
                elif y == 17:
                    key = "d"
                dot(image, x, y, key)
        rect(image, 9, 17, 4, 42, "a")
        rect(image, 9, 17, 1, 42, "d")
        rect(image, 13, 25, 62, 3, "E")
        rect(image, 13, 25, 62, 1, "W")
        rect(image, 13, 28, 3, 28, "F")
        rect(image, 72, 28, 3, 28, "E")
        rect(image, 75, 19, 4, 40, "F")
        rect(image, 78, 18, 1, 41, "E")
        rect(image, 13, 56, 62, 3, "E")
        rect(image, 9, 59, 70, 1, "W")
        # the second face, wet at its foot
        for x in range(16, 72):
            for y in range(28, 34):
                key = "a" if (x - 16) % 11 not in (2, 6) else "d"
                if y > 31:
                    key = "d"
                if (x - 16) % 19 == 18:
                    key = "D"
                dot(image, x, y, key)
        if look == "dry":
            for y in range(34, 56):
                for x in range(16, 72):
                    key = "h" if soft_noise(x, y * 1.4, 8, 2) > 0.45 else "V"
                    dot(image, x, y, key)
            for points in (((18, 40), (26, 43), (31, 39), (40, 44), (47, 41), (58, 46), (70, 42)), ((26, 43), (24, 50), (28, 55)), ((40, 44), (42, 51), (38, 55)),
                           ((58, 46), (55, 52), (60, 55)), ((31, 39), (33, 34)), ((47, 41), (50, 34)), ((42, 51), (55, 52)), ((24, 50), (16, 52))):
                for (x0, y0), (x1, y1) in zip(points, points[1:]):
                    line(image, x0, y0, x1, y1, "p")
            stamp(image, ("8M8..", "KLMLK", ".KJK."), 44, 47)
        else:
            for y in range(34, 56):
                for x in range(16, 72):
                    near = min(x - 16, 71 - x, y - 34, 55 - y)
                    key = "J" if near > 5 and soft_noise(x, y, 11, 4) > 0.4 else "K"
                    if near < 2:
                        key = "J" if y < 40 else "L"
                    dot(image, x, y, key)
            _ripples(image, 17, 37, 54, 18, "JKL", "M", 31 if look == "up" else 37, 0.1)
            if look == "up":
                stamp(image, ("www...", ".wwwww", "...ww."), 22, 38)
                stamp(image, ("xx.", ".xx"), 60, 50)
            else:
                for rx, ry, key in ((12, 5, "M"), (8, 3.4, "z"), (4, 1.6, "w")):
                    for step in range(80):
                        angle = step / 80 * math.tau
                        dot(image, round(44 + math.cos(angle) * rx), round(47 + math.sin(angle) * ry), key)
        # the blocks nobody took away, and one that split
        _cut_block(image, 3, 9, 18, 6, 9, 1)
        _cut_block(image, 23, 8, 14, 5, 7, 2)
        _cut_block(image, 65, 7, 19, 6, 10, 3)
        _cut_block(image, 6, 1, 14, 5, 7, 4)
        for x, y in ((70, 58), (74, 61), (66, 62)):
            stamp(image, ("EF.", "FaD"), x, y)
        stamp(image, (".g..", "gG.G", "GeG."), 6, 58)
        stamp(image, ("..g.", "G.Gg", ".GeG"), 46, 14)
        over(sheet, outline(image, "q"), index * 88, 0)
    return sheet


def pocetas():
    """The rock pools: hollows the sea wore in the limestone, each with its lit lip and the sky in it."""
    image = canvas(80, 52)
    pools = ((26, 15, 21, 10), (60, 17, 15, 9), (50, 37, 20, 10), (17, 37, 11, 7), (71, 38, 6, 4.5), (5, 26, 3.5, 2.5))

    def depth(x, y):
        """How far inside the nearest pool a pixel is: 0 at its rim, 1 in its middle."""
        best = -1.0
        for index, (cx, cy, rx, ry) in enumerate(pools):
            wobble = (soft_noise(x + index * 40, y * 1.3, 7, 13) - 0.5) * 0.42
            best = max(best, 1 - ((x + 0.5 - cx) / rx) ** 2 - ((y + 0.5 - cy) / ry) ** 2 + wobble)
        return best

    for y in range(1, 51):
        for x in range(1, 79):
            here = depth(x, y)
            if here <= 0:
                continue
            up_left, down_right = depth(x - 2, y - 2), depth(x + 2, y + 2)
            if here < 0.24 and up_left < here and up_left < 0.12:
                key = "D" if here > 0.1 else "a"
            elif down_right < 0.0:
                key = "W"
            elif down_right < 0.16:
                key = "E"
            elif here < 0.36:
                key = "L" if x + y > 40 else "K"
            elif here < 0.62:
                key = "K"
            else:
                key = "J"
            dot(image, x, y, key)
    for x, y, rows in ((17, 9, ("wwww..", ".wwwww", "...ww.")), (54, 12, ("www.", ".www")), (40, 32, ("wwwww..", "..wwwww")), (12, 34, ("ww.", ".ww"))):
        stamp(image, rows, x, y)
    _ripples(image, 6, 8, 68, 38, "JK", "M", 41, 0.09)
    # what lives in them: weed, a snail, a sprig of green on the rock
    stamp(image, ("G.G", "eGe", ".e."), 33, 20)
    stamp(image, ("o.", "3o"), 61, 22)
    stamp(image, ("eG.G", ".eGe"), 58, 41)
    return outline(image, "q")


def tide_pool():
    """The sandbar's pool: a dip in the sand the tide left full, a wet lip and three stones. One tile."""
    image = canvas(16, 16)
    stamp(image, (
        "................",
        ".....ttttt......",
        "...ttXXXXXttt...",
        "..tXXXXXXXXsst..",
        ".tXXXQQQQXXaad..",
        ".tXXQQQQQQXDDXt.",
        "tXXXQQQQQQQXXXt.",
        "tXXQQQQQQQQQXXt.",
        "tssXQQQQQQQQXXt.",
        "saadXQQQQQQXXXt.",
        "6DDDXXXQQQXXXt6.",
        ".6ttXXXXXXXXt6..",
        "..66ttXssadt6...",
        "....666aadD6....",
        ".......6666.....",
        "................"), 0, 0)
    return image


CHAMBER_WET = (((3, 6, "M"), (4, 6, "M"), (5, 6, "M"), (10, 11, "L"), (11, 11, "L")), ((9, 9, "M"), (10, 9, "M"), (11, 9, "M"), (4, 12, "L"), (5, 12, "L")),
               ((6, 10, "M"), (7, 10, "M"), (11, 6, "L"), (12, 6, "L")))
# A puddle with the light in it, a loose stone, weed, a star nobody took.
CHAMBER_DRY = (
    ((3, 9, "K"), (4, 9, "K"), (5, 9, "K"), (6, 9, "K"), (4, 8, "K"), (5, 8, "M"), (6, 8, "M"), (4, 10, "K"), (5, 10, "K"), (11, 11, "v"), (12, 10, "O"), (12, 11, "v")),
    ((9, 7, "F"), (10, 7, "F"), (11, 7, "F"), (9, 8, "F"), (10, 8, "D"), (11, 8, "D"), (4, 12, "v"), (5, 11, "O"), (5, 12, "v")),
    ((9, 11, "K"), (10, 11, "K"), (11, 11, "K"), (8, 12, "K"), (9, 12, "M"), (10, 12, "M"), (11, 12, "K"), (3, 7, "F"), (4, 7, "D")),
    ((7, 9, "o"), (6, 10, "o"), (7, 10, "t"), (8, 10, "o"), (6, 11, "3"), (8, 11, "3"), (12, 8, "F"), (12, 9, "D")))


def tide_chamber():
    """The cave's chamber: a hollow in the rock that the tide fills. A column for each set of sides on which
    it goes on (north 1, east 2, south 4, west 8); the floor bare above, under water below."""
    sheet = canvas(256, 32)
    for sides in range(16):
        for wet in range(2):
            north, east, south, west = (not sides & 1, not sides & 2, not sides & 4, not sides & 8)

            def edge(x, y):
                """Pixels from the hollow's rim: negative in the rock."""
                far = 99
                for closed, off in ((north, y - 1), (south, 14 - y), (west, x - 1), (east, 14 - x)):
                    if closed:
                        far = min(far, off)
                for closed, off in ((north and west, x + y - 5), (north and east, y - x + 10), (south and west, x - y + 10), (south and east, 25 - x - y)):
                    if closed:
                        far = min(far, off)
                return far

            for y in range(16):
                for x in range(16):
                    here = edge(x, y)
                    if here < 0:
                        continue
                    above = min(edge(x, y - step) for step in range(1, 5 if not wet else 3)) if north or edge(x, max(y - 4, 0)) < 0 else 9
                    if here == 0:
                        key = "s"
                    elif y < 8 and above < 0:
                        key = "q" if edge(x, y - 1) == 0 or edge(x, y - 2) == 0 else "D"
                    elif wet:
                        key = "J" if here > 3 and soft_noise(x, y, 8, 5, 16) > 0.45 else "K"
                    else:
                        tone = soft_noise(x, y, 8, 5, 16)
                        key = "a" if tone > 0.5 else "d"
                        if here == 1 and (x > 12 and east or y > 12 and south):
                            key = "F"
                    dot(sheet, sides * 16 + x, wet * 16 + y, key)
            marks = CHAMBER_WET[sides % 3] if wet else CHAMBER_DRY[(sides * 5 + 1) % 4]
            for x, y, key in marks:
                if edge(x, y) > 1 and key_at(sheet, sides * 16 + x, wet * 16 + y) not in "qDs" and not (key == "D" and wet):
                    dot(sheet, sides * 16 + x, wet * 16 + y, key)
    return sheet


def trocha():
    """The trail cut through the mangrove: trodden mud a stride wide, stubs with pale cut ends along it and
    the leaves that fell. A column for each set of sides on which it goes on, two rows of marks."""
    sheet = canvas(256, 32)
    for sides in range(16):
        for row in range(2):
            north, east, south, west = sides & 1, sides & 2, sides & 4, sides & 8

            def trodden(x, y):
                # each edge wavers inside the tile and comes back to its place where the next tile meets it
                def waver(along, salt):
                    return 0 if along in (0, 15) else round((noise(along // 2, salt, row, sides) - 0.5) * 2)
                low_x, high_x = 2 + waver(y, 1), 13 + waver(y, 2)
                low_y, high_y = 2 + waver(x, 3), 13 + waver(x, 4)
                across, along = low_x <= x <= high_x, low_y <= y <= high_y
                middle = across and along and min(x - low_x, high_x - x) + min(y - low_y, high_y - y) >= 2
                return bool(middle or (north and across and y < 8) or (south and across and y >= 8) or (west and along and x < 8) or (east and along and x >= 8))

            for y in range(16):
                for x in range(16):
                    if not trodden(x, y):
                        continue
                    key = "h"
                    if y > 0 and not trodden(x, y - 1) or x > 0 and not trodden(x - 1, y):
                        key = "p"
                    elif y < 15 and not trodden(x, y + 1) or x < 15 and not trodden(x + 1, y):
                        key = "t" if noise(x // 2, y // 2, sides, row) < 0.6 else "6"
                    elif soft_noise(x, y, 4, 7 + row, 16) > 0.74:
                        key = "B"
                    dot(sheet, sides * 16 + x, row * 16 + y, key)
            # a foot and the next one, a chip of wood, a leaf
            for x, y, rows in (((5, 5, ("bb", "bV")), (9, 9, ("bb", "bV")), (11, 5, ("t",)), (4, 11, ("Ge",))) if row == 0 else
                               ((8, 4, ("bb", "bV")), (5, 9, ("bb", "bV")), (11, 10, ("Gg",)), (10, 7, ("tT",)))):
                stamp(sheet, rows, sides * 16 + x, row * 16 + y)
            # the stubs
            spots = ((0, 3), (13, 1), (13, 11), (1, 12)) if row == 0 else ((1, 1), (13, 4), (12, 12), (0, 9))
            for x, y in spots:
                beside = (north and y < 3 and 2 < x < 12, south and y > 10 and 2 < x < 12, west and x < 3 and 2 < y < 12, east and x > 11 and 2 < y < 12)
                if not any(beside):
                    stamp(sheet, ("T5", "6b", "bp"), sides * 16 + x, row * 16 + y)
    return sheet


GULL = ("..www.......", ".wwkww......", "oyCwww......", "...wwwssss..", "..wwwsssssan", "..Cwwssssaan", "...CCwssss..", "....CCCC....")
NEST = (".tt.6t.tb.", "t6bb6bb6tb", ".b6t6b6bb.", "..bbpbpb..")


def _gull(image, x, y, flip=False):
    piece = canvas(12, 8)
    stamp(piece, GULL, 0, 0)
    over(image, mirrored(piece) if flip else piece, x, y)


def colonia_de_aves():
    """The bird colony: a low ridge of rock, white from years of birds, a nest on every ledge. It comes to
    a person's chest, so whoever tends the birds from behind it is not lost."""
    image = canvas(92, 39)
    crag(image, 26, 11, 38, 24, 3, "DdaFE", 0.3)
    crag(image, 3, 17, 30, 20, 7, "DdaFE", 0.32)
    crag(image, 57, 16, 32, 21, 5, "DdaFE", 0.32)
    crag(image, 16, 25, 28, 13, 11, "DdaFE", 0.4)
    crag(image, 46, 27, 24, 11, 13, "DdaFE", 0.4)
    # what the birds left, down from each ledge
    for x, y, wide, long, salt in ((29, 13, 32, 12, 1), (5, 19, 25, 11, 2), (60, 18, 26, 11, 3), (19, 27, 22, 8, 4), (49, 29, 18, 7, 5)):
        for col in range(wide):
            drop = int(noise((x + col) // 2, salt) ** 1.6 * long)
            for row in range(drop):
                if key_at(image, x + col, y + row) != ".":
                    dot(image, x + col, y + row, "w" if row < drop - 2 and noise(col // 2, salt, 9) > 0.35 else "C")
    # nests, eggs, and who sits on them
    for x, y in ((40, 9), (8, 15), (72, 14), (24, 23), (53, 25)):
        stamp(image, NEST, x, y)
    for x, y in ((55, 23), (58, 23), (26, 21), (29, 21)):
        stamp(image, ("ww", "wC", "Cs"), x, y)
    _gull(image, 39, 2)
    _gull(image, 6, 8)
    _gull(image, 72, 7, True)
    stamp(image, (".G.g.", "GgeGe", ".eGe."), 41, 34)
    return outline(image, "n")


def cueva_radio():
    """The radio's cave: a low mouth in a hump of rock, a set with no batteries on a crate inside, and an
    aerial wire that goes up to a stick."""
    image = canvas(92, 72)
    crag(image, 20, 14, 46, 34, 3, "DdaFE", 0.26, 6)
    crag(image, 6, 24, 34, 38, 8, "DdaFE", 0.26, 6)
    crag(image, 46, 22, 36, 40, 5, "DdaFE", 0.26, 6)
    crag(image, 24, 28, 38, 32, 12, "DdaFE", 0.2, 5)
    crag(image, 2, 46, 18, 22, 16, "DdaFE", 0.36, 4)
    crag(image, 70, 48, 18, 20, 21, "DdaFE", 0.36, 4)
    # the mouth, its far wall lost in the dark
    for y in range(38, 68):
        for x in range(22, 66):
            t = (y + 0.5 - 68) / 30.0
            reach = 20 * math.sqrt(max(0.0, 1 - t * t)) + (noise(y // 3, 4) - 0.5) * 2
            if abs(x + 0.5 - 44) <= reach:
                dot(image, x, y, "n")
                if abs(x + 0.5 - 44) > reach - 2.4:
                    dot(image, x, y, "q" if x > 44 else "D")
    for x in range(27, 62):
        for y in range(63, 68):
            if key_at(image, x, y) == "n" and (y > 64 or noise(x // 3, y) < 0.5):
                dot(image, x, y, "p" if y < 66 else "D")
    # a sack for a curtain, pulled aside
    for col in range(9):
        for row in range(20 - (col // 3) * 4):
            fold = (col + row // 6) % 4
            dot(image, 28 + col, 42 + row, ("t", "6", "h", "V")[fold])
    rope(image, 27, 41, 44, 39)
    # the set on its crate
    rect(image, 42, 58, 17, 9, "B")
    for y in (58, 62):
        rect(image, 42, y, 17, 1, "t")
        rect(image, 42, y + 3, 17, 1, "p")
    rect(image, 44, 47, 15, 11, "r")
    rect(image, 44, 47, 15, 1, "R")
    rect(image, 44, 57, 15, 1, "p")
    rect(image, 45, 49, 7, 7, "p")
    for y in (50, 52, 54):
        rect(image, 46, y, 5, 1, "s")
    rect(image, 53, 49, 5, 3, "4")
    line(image, 55, 49, 55, 51, "r")
    stamp(image, ("ss.ss", "aa.aa"), 53, 54)
    line(image, 57, 46, 61, 39, "s")
    # the wire, up to the stick
    plank(image, 78, 4, 46, 3, ("p", "b", "6", "t"), 7, upright=True)
    plank(image, 71, 8, 18, 3, ("p", "b", "6", "t"), 9)
    for x in (72, 87):
        rect(image, x, 5, 2, 3, "C")
    # a tin of his coffee, grass
    stamp(image, ("sCs", "rrp", "wwC", "rrp"), 63, 62)
    stamp(image, (".g...G", "gGgeG.", "GeGGeG"), 0, 65)
    stamp(image, ("G..g..", "eG.GgG", "GeGeGe"), 84, 65)
    outline(image, "n")
    sag(image, 73, 5, 59, 37, 6, "n")
    sag(image, 73, 5, 87, 5, 2, "n")
    return image


PINE_POST = ("p", "b", "6", "t")
RUST_POST = ("p", "b", "3", "o")


def pozo_faro():
    """The lighthouse's well: up, down and broken."""
    sheet = canvas(144, 60)
    for index, look in enumerate(("up", "down", "broken")):
        over(sheet, _well(look, STONE, ("K", "M"), PINE_POST, 4), index * 48, 0)
    return sheet


def pozo_oxidado():
    """The village's old well: its frame gone to rust, its water green, moss on the stones."""
    return _well("broken", OLD_STONE, ("v", "O"), RUST_POST, 9, rust=0.8, moss=True)


def crab_nest():
    """The land crabs' nest: a heap of dug sand with three burrows. Quiet, eyes out, claws out, kicked in."""
    sheet = canvas(112, 20)
    for index in range(4):
        image = canvas(28, 20)
        kicked = index == 3
        for x in range(1, 27):
            t = (x + 0.5 - 14) / 12.6
            if kicked:
                height = 5.2 * max(0.0, 1 - t * t) ** 0.6 + (soft_noise(x, 0, 4, 21) - 0.5) * 4
            else:
                height = 16.6 * max(0.0, 1 - abs(t) ** 2.1) ** 0.8 + (soft_noise(x, 0, 5, 11) - 0.5) * 1.6
            top = 18 - max(1, round(height))
            for y in range(top, 19):
                deep, side = y - top, t + (y - 10) * 0.05
                tone = soft_noise(x, y * 1.3, 4, 5)
                if deep == 0:
                    key = "T" if t < 0.35 else "t"
                elif side < -0.15 and deep < 7:
                    key = "5" if tone > 0.42 else "t"
                elif side > 0.5 or y > 16:
                    key = "6" if tone > 0.4 else "B"
                else:
                    key = "t" if tone > 0.36 else "6"
                dot(image, x, y, key)
        if kicked:
            for x, y, rows in ((6, 14, (".BBB.", "BbppB", ".BtB.")), (17, 15, ("BppB", ".BB."))):
                stamp(image, rows, x, y)
        else:
            stamp(image, ("..TTTTT..", ".TnnnnnT.", "TnnnnnnnT", "BnnnnnnnB", "BnnnnnnnB", ".BBbbbBB."), 4, 11)
            stamp(image, (".TTTT.", "TnnnnT", "BnnnnB", "BnnnnB", ".BbbB."), 17, 12)
            stamp(image, (".TTT.", "TnnnT", "BnnnB", ".BbB."), 13, 5)
            # the sand they carried out
            for x, y in ((14, 16), (24, 17), (20, 8), (7, 8)):
                stamp(image, ("T6", "6B"), x, y)
        if index == 1:
            stamp(image, ("w.w", "k.k", "rRr"), 7, 12)
            stamp(image, ("w.w", "k.k", "rRr"), 19, 13)
        elif index == 2:
            stamp(image, ("nn..w.w..nn", "noonknknoon", "nRnRRRRRnRn", ".nRRRrrrRn.", "..nrrrrrn.."), 3, 10)
            stamp(image, ("..w.w.nn", "nnknknoo", "nRRRRnRn", "nrRrrrn."), 16, 11)
            stamp(image, ("w.w", "k.k", "rRr"), 14, 5)
        over(sheet, outline(image, "k"), index * 28, 0)
    return sheet


# name -> (the folder under fixes/, the painter)
THINGS = {paint.__name__: ("structures", paint) for paint in (
    car, parada, valla, antena, faro_muerto, palo_de_los_nombres, planta_electrica, comite_post, pozo_faro, pozo_oxidado,
    piscina, cantera, pocetas, colonia_de_aves, cueva_radio,
    turtle_nest, cangrejal, escondite, red_fantasma, boda_arco, boda_mesa, boda_radio, cola_lista, animo_places, ahogado)}
THINGS.update({paint.__name__: ("terrain", paint) for paint in (tide_pool, tide_chamber, trocha)})
THINGS["crab_nest"] = ("creatures", crab_nest)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("names", nargs="*", choices=[[], *THINGS], default=[])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    for name in args.names or THINGS:
        folder, paint = THINGS[name]
        png.write_png(pathlib.Path(args.out) / folder / (name + ".png"), paint())
        print(f"monte.py: {folder}/{name}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
