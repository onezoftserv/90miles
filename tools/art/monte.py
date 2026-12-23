"""Paints the things of the wild (los-trastos-del-monte, docs/ART_RULES.md): the almendrón, the bus stop,
the billboard, the wells, the pools, the wedding's arch and the rest, each at the size it has beside a
person of 16x28.

A thing is seen from the front and a little from above, lit from the top left. A flat thing (a pool, a net,
a nest) lies on the ground as the ground does. Colours are the letters of paint.KEYS. The pictures go in
fixes/structures/, fixes/creatures/ and fixes/terrain/, whole, and structures.py, creatures.py and
terrain.py copy them; the same run always gives the same bytes. No packs, standard library only.

Usage: python -I tools/art/monte.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import ball, canvas, dot, ellipse, key_at, line, mirrored, noise, over, polygon, rect, soft_noise, stamp  # noqa: E402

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
    "N": ("###", "#.#", "#.#", "#.#", "#.#"), "V": ("#.#", "#.#", "#.#", "#.#", ".#."), " ": ("..",) * 5,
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
    "V": ("##..##", "##..##", "##..##", "##..##", "##..##", ".####.", ".####.", "..##..", "..##.."),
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


def _car_edges(x):
    """(far, near) rows of the car's top at column `x`, its nose at the right."""
    from_tail, from_nose = x - CAR_X[0], CAR_X[1] - x
    cut = 0
    if from_tail < 3:
        cut = (3, 1, 1)[from_tail]
    if from_nose < 8:
        cut = (9, 7, 5, 4, 3, 2, 1, 1)[from_nose]
    return CAR_Y[0] + cut, CAR_Y[1] - cut


def _blot(image, spots, table, salt):
    """Whole patches of another material on what is drawn: `spots` holds (middle x, middle y, half width,
    half height), `table` the key each key turns into."""
    for cx, cy, rx, ry in spots:
        for y in range(math.floor(cy - ry) - 1, math.ceil(cy + ry) + 2):
            for x in range(math.floor(cx - rx) - 1, math.ceil(cx + rx) + 2):
                far = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 + (soft_noise(x, y, 4, salt) - 0.5) * 0.8
                key = key_at(image, x, y)
                if far <= 1 and key in table:
                    dot(image, x, y, table[key])


RUSTED = {"R": "3", "r": "B", "p": "b", "2": "t", "4": "6", "5": "B", "C": "a", "w": "s", "s": "d"}


PRIMED = {"R": "a", "r": "d", "2": "s", "p": "D", "4": "s", "5": "a"}


GLAZED = {"p": "7", "n": "7", "b": "8", "k": "7", "R": "3", "2": "2", "r": "B", "C": "C", "4": "C", "T": "s", "5": "a", "6": "a", "3": "a", "B": "d", ".": "9"}


RUST_SPOTS = {
    "beached": ((87, 26, 6, 5), (71, 41, 6, 3), (13, 41, 9, 3.4), (35, 49, 4, 4), (57, 61, 7, 3), (14, 27, 7, 3), (84, 53, 6, 4), (42, 60, 6, 2.6), (23, 20, 7, 2)),
    "drums": ((87, 26, 6, 5), (71, 41, 6, 3), (13, 41, 9, 3.4), (35, 49, 4, 4), (57, 59, 7, 3.6), (14, 27, 7, 3), (23, 20, 7, 2)),
    "whole": ((88, 26, 4, 3.4), (56, 60, 5, 2.4), (9, 42, 4, 2.6), (72, 42, 3.4, 1.8)),
    "worn": ((87, 26, 6, 4.4), (56, 59, 7, 3.6), (10, 41, 6, 3.4), (72, 41, 5, 2.6), (40, 48, 4, 3), (74, 21, 5, 2)),
    "breaking": ((87, 27, 7, 6), (56, 59, 8, 4), (10, 41, 7, 3.6), (72, 41, 7, 3), (40, 48, 5, 4), (74, 21, 8, 2.4), (45, 58, 5, 3)),
}


PRIMER_SPOTS = {"beached": ((78, 34, 6, 3), (18, 33, 5, 3), (47, 46, 5, 1.6)), "drums": ((78, 34, 6, 3), (18, 33, 5, 3), (47, 46, 5, 1.6)), "whole": ((78, 36, 4, 1.8),),
                "worn": ((79, 35, 5, 2.4),), "breaking": ((79, 36, 6, 2.6), (30, 48, 4, 2))}


def car_picture(state):
    """One picture of the almendrón, an open fifties car pointing right: `beached` (as it was left: no
    tyres, no shine), `drums` (its drums tied under it), `whole` (a boat, with its deck of sticks and its
    propeller), `worn` and `breaking`."""
    image = canvas(*CAR)
    bare = state in ("beached", "drums")
    left, right = CAR_X
    far_edge, near_edge = CAR_Y
    foot = near_edge + CAR_DEEP
    afloat = state in ("whole", "worn", "breaking")
    # its shade on the sand, a little to the right (at sea it is under the water)
    rect(image, 9, foot - 1, 83, 3, "n")
    if afloat:
        # the propeller on the old drive shaft, behind the bumper
        line(image, 2, 55, 7, 55, "a")
        stamp(image, ("ts", "ta", "6a", "da", "sa", "at", "B6"), 1, 52)
    # --- the side, under the near edge: red, a chrome spear, cream under it at the back
    for x in range(left, right + 1):
        _far, near = _car_edges(x)
        for down in range(1, CAR_DEEP + 1):
            if x < left + 2 and down > CAR_DEEP - 2 - (left + 2 - x) or x > 88 and down > CAR_DEEP - (x - 88):
                continue
            if down <= 2:
                key = "R"
            elif down == 7 and x < 79:
                key = "w" if x % 11 else "C"
            elif down == 8 and x < 79:
                key = "p"
            elif 8 < down <= 13 and x < 70 - down:
                key = "4" if down < 12 else "5"
            elif down <= 14:
                key = "r"
            else:
                key = "p"
            dot(image, x, near + down, key)
    # the wheel arches, a lit lip round each; no tyres in them, a drum on a block at most
    for middle in (22, 74):
        for dx in range(-9, 10):
            tall = (4, 7, 8, 9, 10, 10, 11, 11, 11, 11)[9 - abs(dx)]
            for up in range(tall):
                dot(image, middle + dx, foot - up, "n" if up < tall - 1 else ("2" if dx < 5 else "r"))
        if state == "beached":
            rect(image, middle - 5, foot - 2, 12, 3, "a")
            rect(image, middle - 5, foot - 2, 12, 1, "E")
            ellipse(image, middle + 0.5, foot - 5.5, 4.4, 4.4, "b")
            ellipse(image, middle + 0.2, foot - 5.8, 3.4, 3.4, "3")
            ellipse(image, middle + 0.5, foot - 5.5, 1.6, 1.6, "D")
            dot(image, middle - 1, foot - 7, "s")
    # the door: two seams and a handle
    for x in (37, 60):
        line(image, x, near_edge + 2, x, foot - 3, "p")
    rect(image, 41, near_edge + 4, 4, 1, "w")
    # --- the top
    for x in range(left, right + 1):
        far, near = _car_edges(x)
        for y in range(far, near + 1):
            dot(image, x, y, "2" if y == far or y == near and x < 84 else ("R" if y < 37 else "r"))
    # the hood: a fender along each side, one raised crease between them, the chrome jet on its nose
    for x in range(67, 90):
        far, near = _car_edges(x)
        for y, key in ((23, "r"), (24, "p"), (25, "2"), (30, "2"), (31, "2"), (32, "r"), (37, "p"), (38, "2"), (39, "R")):
            if far < y < near and not (y in (24, 25) and x > 85) and not (y in (37, 38) and x > 86):
                dot(image, x, y, key)
    stamp(image, ("....w..", "CwwwwwC", ".sssss.", "....a.."), 82, 29)
    # the trunk: its lid and its lock, and a fin along each side ending in a lamp
    rect(image, 8, 23, 19, 14, "R")
    for x0, y0, x1, y1, key in ((9, 23, 25, 23, "p"), (9, 24, 25, 24, "2"), (8, 24, 8, 36, "p"), (9, 37, 25, 37, "p"), (9, 36, 25, 36, "r")):
        line(image, x0, y0, x1, y1, key)
    stamp(image, ("w", "w", "s"), 10, 29)
    for y in (17, 41):
        polygon(image, [(3, y - 2), (8, y - 2), (30, y + 1), (30, y + 4), (4, y + 4)], "R")
        line(image, 3, y - 2, 8, y - 2, "2")
        line(image, 8, y - 2, 30, y + 1, "2")
        line(image, 4, y + 3, 29, y + 3, "r")
    # what the years and the salt did to the paint
    _blot(image, PRIMER_SPOTS[state], PRIMED, 3)
    _blot(image, RUST_SPOTS[state], RUSTED, 7)
    for y in (17, 41):
        stamp(image, ("wo.", "oor", "oor", "srs"), 2, y - 1)
    # --- the nose: a round lamp under the brow of the fender, the teeth of the grille round the corner, the bumper
    stamp(image, (".sCCCs.", "sCwwwCa", "CwwwzCa", "CwwzzCa", "CwzzsCa", "sCzssCa", ".aCCCa."), 78, near_edge - 2)
    for x in range(86, 92):
        _far, near = _car_edges(x)
        for down in range(2, 10):
            key = "C" if down in (2, 9) else ("n" if x % 2 else ("w" if down < 6 else "s"))
            dot(image, x, near + down, key)
    for x in range(80, 92):
        _far, near = _car_edges(x)
        for down, key in ((11, "w"), (12, "C"), (13, "a")):
            dot(image, x, near + down, key)
    for y in range(27, 47):
        dot(image, 92, y, "C" if y < 40 else "s")
        dot(image, 93, y, ("w" if y < 36 else "C") if y > 28 else ".")
    stamp(image, ("CC", "wC", "Cs", "as"), 87, 50)
    for x in range(4, 13):
        for down, key in ((11, "C"), (12, "s"), (13, "a")):
            dot(image, x, near_edge + down, key)
    if bare:
        # what somebody chalked on the door, before nobody bought it
        letters(image, "VENDO", 39, near_edge + 9, "i")
    # --- the cabin
    rect(image, 28, 20, 38, 23, "p")
    rect(image, 28, 20, 38, 2, "n")
    line(image, 27, 19, 66, 19, "C")
    line(image, 27, 43, 66, 43, "w")
    for x0 in (28, 43):
        # a bench: the roll of its back, then the seat in padded tucks
        for y in range(21, 43):
            end = y in (21, 42)
            for dx, key in enumerate("44T5"):
                if not (end and dx in (0, 3)):
                    dot(image, x0 + dx, y, "5" if end else key)
            for dx in range(6):
                key = ("4", "T", "T", "5")[(y - 21) % 4]
                if dx == 5:
                    key = "6"
                if not (end and dx == 5):
                    dot(image, x0 + 4 + dx, y, "6" if y == 42 else key)
            dot(image, x0 + 4, y, "6")
            dot(image, x0 + 10, y, "n")
    # the dash and the wheel
    rect(image, 61, 21, 5, 22, "b")
    rect(image, 61, 21, 1, 22, "3")
    for y in (25, 30, 35):
        stamp(image, ("Cw", "sC"), 63, y)
    stamp(image, (".kk.", "k..k", "k.sk", "k.sk", "k..k", ".kk."), 57, 23)
    if bare:
        # a torn seat, its springs out, and grass that found the footwell
        rect(image, 32, 33, 4, 4, "p")
        stamp(image, ("s.s", ".s.", "s.s"), 32, 33)
        stamp(image, (".g...G", "gG.G.G", ".GgeG.", "..Ge.."), 37, 39)
    # the windscreen, two panes in a chrome frame, leaning back from the hood: the cabin shows through it
    under = image.copy()
    for lean in range(1, 6):
        for y in range(20 - lean, 44 - lean):
            key = GLAZED.get(key_at(under, 67 - lean, y), "9")
            if (y + lean * 2) % 12 in (3, 4):
                key = "w" if (y + lean * 2) % 12 == 3 else "z"
            if bare or state in ("worn", "breaking"):
                if (y, lean) in {(33, 1), (32, 2), (31, 3), (30, 4), (33, 3), (34, 4), (29, 5), (31, 5), (34, 2)}:
                    key = "n"
            if state == "breaking" and 22 < y + lean < 32:
                key = key_at(under, 67 - lean, y)
            dot(image, 67 - lean, y, key)
    line(image, 61, 14, 61, 38, "w")
    line(image, 62, 14, 62, 37, "d")
    line(image, 67, 20, 67, 44, "C")
    line(image, 68, 20, 68, 44, "D")
    for x0, y0, x1, y1 in ((61, 14, 67, 20), (61, 26, 67, 32), (61, 38, 67, 44)):
        line(image, x0, y0, x1, y1, "w")
        line(image, x0, y0 + 1, x1, y1 + 1, "d")
    # --- what the crew did to it
    if afloat:
        gone = {"whole": (), "worn": (3,), "breaking": (1, 3)}[state]
        for index in range(5):
            y = 22 + index * 4
            if index in gone:
                rect(image, 26, y, 12, 4, "p")
                plank(image, 7, y, 9 + index, 4, WOOD, 30 + index)
                continue
            plank(image, 6 + (index * 3) % 4, y, 35 - (index * 5) % 3, 4, WOOD, 30 + index)
            for x in (12, 32):
                dot(image, x, y + 1, "s")
    if state == "breaking":
        # the sea in the footwell, a hole in the door, the hood sprung
        rect(image, 54, 26, 7, 16, "8")
        for x, y in ((55, 28), (57, 31), (55, 35), (57, 39)):
            line(image, x, y, x + 2, y, "c")
        ellipse(image, 49, 53, 5, 3.5, "n")
        stamp(image, ("6..6", ".66."), 47, 49)
        line(image, 69, 26, 86, 28, "n")
        line(image, 69, 27, 86, 29, "p")
    if state != "beached":
        for x, y, ramp, salt in ((9, 51, BLUE_DRUM, 0), (60, 52, RUST_DRUM, 3)):
            sunk = state == "breaking" and x > 40
            drum(image, x, y + (1 if sunk else 0), 27, 10 if sunk else (12 if x < 40 else 11), ramp, salt)
            if state != "whole" and state != "drums":
                stamp(image, (".bb.", "bnnb", ".bb."), x + 13, y + 4)
        for x in (13, 31, 64, 81):
            if state == "breaking" and x == 81:
                rope(image, x, 54, x + 4, 61)
                continue
            rope(image, x, 46 if x < 70 else 51, x, 62)
            rope(image, x + 1, 46 if x < 70 else 51, x + 1, 62, "6", "V")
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
    # the slab, and its shade
    rect(image, 5, 61, 57, 3, "n")
    rect(image, 65, 60, 10, 3, "n")
    rect(image, 2, 57, 57, 3, "E")
    rect(image, 2, 60, 57, 2, "F")
    rect(image, 2, 57, 57, 1, "W")
    stamp(image, ("n....", ".nn..", "...nn"), 40, 58)
    # the board at the back, and what is seen under it
    rect(image, 8, 22, 45, 2, "n")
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
            # the sun took one band of it, from the top left down
            fade = 14 < (x - 3) * 0.42 + (y - 4) + (noise(y // 3, 4) - 0.5) * 3 < 33
            key = "R" if fade else "r"
            if seam:
                key = "b" if fade else "p"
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
    for x, y in ((33, 4), (68, 4)):
        stamp(image, ("ws", "ws", "ws", "w."), x, y)
    # grass at its feet
    for x in (13, 55, 96):
        rect(image, x + 3, 85, 9, 2, "n")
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
    # the set on its crate, and its shade
    rect(image, 28, 92, 23, 3, "n")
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
    # the paper in its nylon bag, tied to the pole at the height of the eyes
    stamp(image, ("CwwwwC", "wddddw", "wwwwww", "wdddww", "wwwwww", "wddddw", "wwwwwC", "C8888s"), 23, 54)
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


def faro_muerto():
    """The dead light: an iron tower eaten by salt, four splayed legs round a tube that still has the red and
    the white of its bands, a gallery, and a lantern with its great lens cracked and no lamp in it."""
    image = canvas(44, 104)
    # the footing
    rect(image, 2, 98, 40, 3, "E")
    rect(image, 2, 98, 40, 1, "W")
    rect(image, 2, 101, 40, 2, "F")
    rect(image, 32, 98, 10, 5, "a")
    top, foot = 34, 98

    def leg(row):
        """How far from the middle a leg stands at a row."""
        return 8 + round(8 * (row - top) / (foot - top))

    # the struts from leg to leg, the ground seen between them
    bays = (34, 50, 66, 82, 98)
    for low in bays[1:-1]:
        rect(image, 21 - leg(low), low - 1, 2 * leg(low) + 1, 1, "s")
        rect(image, 21 - leg(low), low, 2 * leg(low) + 1, 1, "D")
    # the tube, a band of each colour by turns, its paint gone to rust from the seams down
    tube = canvas(44, 104)
    for row in range(33, 99):
        band = (row - 33) // 11
        for col in range(10):
            red = band % 2 == 0
            key = ("mRRRrrrrpp" if red else "wwwCCCssaa")[col]
            if (row - 33) % 11 == 10:
                key = "r" if red and col < 6 else ("p" if red else "s" if col < 6 else "a")
            worn = soft_noise(col, row * 0.55, 5, 23)
            if worn > 0.72 and row > 38:
                key = ("t" if col < 2 else "3" if col < 6 else "B" if col < 8 else "b")
            dot(tube, 17 + col, row, key)
    stamp(tube, ("nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn", "nnnnn"), 19, 88)
    rect(tube, 18, 87, 1, 11, "s")
    rect(tube, 18, 87, 7, 1, "s")
    stamp(tube, ("ad", "ad", "ad", "ad", "sd", "ad", "ad", "ad", "ad", "ad"), 23, 88)
    for y in (44, 66):
        rect(tube, 21, y, 3, 5, "n")
        rect(tube, 21, y - 1, 3, 1, "s")
    over(image, outline(tube, "n"))
    # the plate riveted over its door
    stamp(image, ("nnnnnnnnn", "nCwwwwwCn", "nwdddddwn", "nwwwwwwwn", "nCdddwwsn", "nnnnnnnnn"), 17, 79)
    # the near legs, slate, the rust only at the joints
    legs = canvas(44, 104)
    for row in range(top, foot + 1):
        for x, keys in ((21 - leg(row) - 1, "sad"), (21 + leg(row) - 1, "adD")):
            for col, key in enumerate(keys):
                if min(abs(row - joint) for joint in bays) < 3 and noise(row // 2, col, x) < 0.75:
                    key = "3Bb"[col]
                dot(legs, x + col, row, key)
    for row in bays[1:]:
        for x in (21 - leg(row) - 2, 21 + leg(row) - 2):
            rect(legs, x, row - 2, 5, 3, "a")
            rect(legs, x, row - 2, 5, 1, "s")
            dot(legs, x + 2, row - 1, "3")
    over(image, outline(legs, "n"))
    # the gallery, a trace of the red under it
    rect(image, 9, 29, 25, 2, "s")
    rect(image, 9, 29, 25, 1, "C")
    rect(image, 9, 31, 25, 2, "r")
    rect(image, 27, 31, 7, 2, "p")
    rect(image, 13, 31, 4, 2, "3")
    # the lantern: its sill, its panes, the lens between them, the frame before it
    rect(image, 14, 26, 15, 3, "C")
    rect(image, 14, 26, 4, 3, "w")
    rect(image, 25, 26, 4, 3, "s")
    rect(image, 14, 11, 15, 15, "n")
    rect(image, 15, 12, 4, 13, "8")
    line(image, 15, 17, 18, 13, "c")
    line(image, 15, 20, 18, 16, "z")
    stamp(image, ("...8", "...8", "..88", ".888", "8888"), 24, 20)
    stamp(image, ("..CCCs..", ".CwwCss.", "aaaaaaaD", "CwwCCCss", "CwCCCsss", "aaaaaaaD", "CwwCCCss", "CwCCCsss", "aaaaaaaD", ".CCCCss.", "..dddd..", "..DDDD.."), 18, 14)
    for x, y in ((23, 14), (23, 15), (22, 16), (22, 17), (21, 18), (22, 19), (22, 20)):
        dot(image, x, y, "n")
    for x, key in ((14, "s"), (28, "d")):
        rect(image, x, 11, 1, 15, key)
    # the cap, its ball, a sheet of it sprung
    polygon(image, [(11, 11), (15, 5), (20, 3), (23, 3), (28, 5), (32, 11)], "r")
    polygon(image, [(11, 11), (15, 5), (20, 3), (21, 3), (18, 7), (17, 11)], "R")
    line(image, 14, 6, 19, 3, "2")
    rect(image, 11, 10, 21, 1, "p")
    stamp(image, (".33", "3B3", "33."), 25, 6)
    stamp(image, ("CCs", "Csa", "saa"), 20, 0)
    # the railing, bent where something hit it
    rail = canvas(44, 104)
    line(rail, 9, 22, 13, 22, "s")
    line(rail, 30, 22, 33, 25, "s")
    for x, y in ((9, 22), (12, 22), (30, 22), (33, 25)):
        line(rail, x, y, x, 28, "a")
    over(image, outline(rail, "n"))
    stamp(image, (".g...", "gG.Gg", "GeGGe"), 1, 96)
    stamp(image, ("..g..G.", "G.GgeG.", "eGGeGeG"), 34, 99)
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
    """The post of the names: a driftwood trunk stood in the sand, names cut where its bark is off, rags tied
    to whatever sticks out."""
    image = canvas(40, 56)
    # the trunk, a little crooked, silver on its lit side
    for row in range(5, 52):
        lean = round(math.sin(row / 11.0) * 1.4)
        half = 4 if row > 12 else 3
        for col in range(-half, half + 1):
            grain = noise(col, row // 5, 3)
            key = "6" if col < 2 else "B"
            if col == -half:
                key = "t"
            elif col == half:
                key = "b"
            elif grain < 0.18:
                key = DOWN[key]
            dot(image, 16 + lean + col, row, key)
    # its broken arms
    for points in ([(12, 14), (4, 7), (3, 9), (12, 18)], [(18, 20), (27, 11), (28, 13), (19, 25)]):
        polygon(image, points, "6")
    line(image, 12, 14, 4, 7, "t")
    line(image, 18, 20, 27, 11, "t")
    line(image, 12, 17, 5, 10, "B")
    line(image, 19, 24, 27, 14, "b")
    stamp(image, (".5..", "T65.", "56B6"), 14, 3)
    # where the bark is off, the wood pale, a name on every line
    for y, rows in ((9, ("bbbbbb", "TTTTT5", "TbTbbT", "TTTTT5", "bbTbT5", "TTTT55")), (26, ("bbbbbbb", "TTTTTT5", "TbbTbT5", "TTTTTT5", "TbTbbb5", "TTTTTT5", "TbbbTb5", "TTTTT55"))):
        stamp(image, rows, 13 + round(math.sin((y + 3) / 11.0) * 1.4), y)
    # the rags, tied to whatever sticks out and blown to the right
    _rag(image, 28, 12, 9, ("s", "C", "w"), 1, 4, 0.5)
    _rag(image, 13, 20, 5, ("p", "r", "R"), 1, 4, 1.0)
    _rag(image, 21, 21, 13, ("p", "r", "R"), 1, 5, 0.0)
    _rag(image, 5, 9, 4, ("u", "U", "l"), 1, 4, 2.0)
    for index, (dx, tall) in enumerate(((0, 9), (1, 12), (2, 11), (3, 7))):
        for down in range(tall):
            dot(image, 3 + dx + (1 if down > 6 else 0), 10 + down, ("l", "U", "U", "u")[index] if down % 5 else "u")
    _rag(image, 12, 36, 9, ("h", "t", "y"), 1, 3, 1.4)
    _rag(image, 20, 39, 9, ("h", "t", "y"), 1, 4, 0.3)
    _rag(image, 12, 45, 8, ("v", "e", "G"), 1, 3, 2.2)
    for down in range(8):
        dot(image, 13 + down // 4, 47 + down // 2, "G" if down % 3 else "e")
    # the heap at its foot
    for cx, cy, rx, ry in ((9, 52, 5, 3), (22, 52, 6, 3), (15, 53, 5, 2.5)):
        ball(image, cx, cy, rx, ry, "DdaF")
    return outline(image, "n")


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
        for y in range(15, 51):
            key = "b" if (x - 7) % 6 else "p"
            dot(image, x, y, ("p" if key == "b" else "n") if y < 19 or y > 44 else key)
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
        plank(image, x, 14, 40, 3, ("p", "b", "B", "6"), x, upright=True)
    tin(image, 1, 7, 66, 9, 23, 0.42)
    pipe(image, 29, 1, 9, 4, "Ddas", 0.5, 3)
    rect(image, 28, 0, 6, 1, "a")
    rect(image, 28, 9, 6, 2, "D")
    pipe(image, 30, 16, 13, 3, "Ddas", 0.5, 4)
    # a bulb on its cord, unlit: the game lights it while the engine runs (planta_electrica's lamp_offset)
    line(image, 48, 16, 48, 17, "n")
    stamp(image, ("nDDn", "naan", "naan", ".nn."), 46, 18)
    for x in range(35, 41):
        for y in range(8, 12):
            if noise(x, y, 6) < 0.4:
                dot(image, x, y, "D")
    stamp(image, (".g..G...", "gGGgeG.g", "GeGGeGGe"), 0, 55)
    return outline(image, "n")


# What a lamp does to the board under it, a tone toward cream.
LIT = {"B": "t", "t": "4", "b": "6", "8": "M", "r": "R", "s": "5", "4": "1", "C": "1", "a": "6", "w": "1", "y": "y", "d": "a"}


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
        if index == 1:
            # what the bulb lights: a cone with a hard edge down the board
            for y in range(28, 44):
                half = 3 + (y - 28) // 2
                for x in range(24 - half, 24 + half):
                    dot(image, x, y, LIT.get(key_at(image, x, y), key_at(image, x, y)))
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
        rect(image, 21, 24, 7, 2, "D")
        rect(image, 22, 24, 5, 1, "d")
        stamp(image, ("yyyyy", "ywwwy", "ywwwy", ".yyy.") if lit else (".aaa.", "aCssa", ".sss.", "..a.."), 22, 26)
        # a stool, and the mug of who keeps watch
        plank(image, 16, 47, 11, 2, ("p", "b", "6", "t"), 8)
        rect(image, 17, 49, 2, 5, "b")
        rect(image, 24, 49, 2, 5, "b")
        stamp(image, ("ww.", "CwC", "CC."), 20, 44)
        over(sheet, outline(image, "p"), index * 48, 0)
    return sheet


STONE = "DaFEW"
OLD_STONE = "DdaFE"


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
    dot(image, cx, top - ry - 1, ".")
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


def _moss(image, cx, top, rx, ry, tall, tongues):
    """Moss on a curb, in rounded tongues: `tongues` holds (middle, half width, length), down from the rim
    for a positive length and up from the foot for a negative one."""
    for middle, half, length in tongues:
        for x in range(middle - half, middle + half + 1):
            t = (x - cx) / (rx + 0.5)
            if abs(t) >= 1:
                continue
            start = round(top + ry * math.sqrt(1 - t * t))
            reach = round(abs(length) * math.sqrt(max(0.0, 1 - ((x - middle) / (half + 0.5)) ** 2)))
            for step in range(reach):
                y = start + step if length > 0 else start + tall - step
                edge = step == reach - 1 if length < 0 else step == 0
                key = "G" if edge or (x == middle - half and length > 0) else ("v" if step < reach - 1 or length < 0 else "q")
                if key == "v" and noise(x // 2, step // 2, 6) < 0.16:
                    key = "e"
                dot(image, x, y, key)


def _well(look, ramp, water, wood, salt, rusty=False, moss=False):
    """A well: a round curb to the waist, two posts and a beam over it, a wheel and its rope, the bucket
    `up` on the curb, `down` the shaft, or a `broken` rope with none. On its way (la-candela-viva) it `hangs`
    over the water, dripping, or `dips`, its rim going under in a ring."""
    image = canvas(48, 60)
    # the far half of the frame: the beam, the wheel, the rope
    for x in (6, 39):
        plank(image, x, 9, 34, 3, wood, x, upright=True)
    plank(image, 3, 6, 42, 4, wood, 17)
    for x0, x1 in ((9, 14), (38, 33)):
        line(image, x0, 15, x1, 10, wood[2])
        line(image, x0, 16, x1, 11, wood[1])
    if rusty:
        # iron straps at the corners, and the rust that runs from them
        for x in (5, 38):
            rect(image, x, 6, 5, 4, "d")
            rect(image, x, 6, 5, 1, "a")
            rect(image, x + 4, 7, 1, 3, "D")
        for x, y, rows in ((6, 10, ("o3", "3o", "3.")), (39, 10, ("3o", "o3", ".3", ".o")), (6, 25, ("o3", "3.", "3o")), (40, 29, ("3o", ".3")), (18, 7, ("3o3", ".3.")), (30, 7, ("o33",)), (8, 34, ("o", "3"))):
            stamp(image, rows, x, y)
    ellipse(image, 24, 14, 4, 4, "D")
    ellipse(image, 24, 14, 2.6, 2.6, "s" if not rusty else "3")
    ellipse(image, 24, 14, 1, 1, "n")
    if look in ("hangs", "dips"):
        # the wheel is turning: a spoke across it, one way and the other
        for step in (-2, 2):
            dot(image, 24 + step, 14 + (step if look == "hangs" else -step), "D")
    if look != "broken":
        rope(image, 27, 14, 40, 26)
        rope(image, 40, 26, 40, 33)
        rope(image, 39, 31, 41, 33)
    _curb(image, 24, 36, 18, 7, 15, ramp, water, salt)
    if look == "down":
        rope(image, 21, 15, 21, 36)
    elif look == "up":
        rope(image, 21, 15, 21, 30)
        _bucket(image, 14, 30)
    elif look == "hangs":
        rope(image, 21, 15, 21, 22)
        _bucket(image, 14, 21)
        for x, y in ((19, 38), (23, 40), (19, 41)):
            dot(image, x, y, "c")
    elif look == "dips":
        rope(image, 21, 15, 21, 27)
        tin = canvas(48, 60)
        _bucket(tin, 14, 27)
        for y in range(36):
            for x in range(48):
                if tin.alpha(x, y):
                    image.set(x, y, tin.get(x, y))
        line(image, 13, 36, 29, 36, "c")
        line(image, 11, 37, 14, 37, "9")
        line(image, 28, 37, 31, 37, "9")
        line(image, 16, 38, 26, 38, "9")
    else:
        rope(image, 21, 15, 21, 21)
        stamp(image, ("ttt", "tTt", "T.t"), 20, 22)
    if moss:
        _moss(image, 24, 36, 18, 7, 15, ((11, 4, 8), (19, 3, 5), (35, 4, 9), (28, 2, 4), (15, 5, -5), (31, 4, -6), (39, 2, -4)))
        stamp(image, ("G.g.", "gGeG", ".Ge.", "..e."), 24, 42)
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
    """The wedding's radio: a tape player with one big horn on a beer crate, its aerial up."""
    image = canvas(28, 36)
    # the crate, its shade, its boards
    rect(image, 6, 33, 20, 3, "n")
    rect(image, 4, 22, 20, 12, "B")
    for y in (22, 26, 30):
        rect(image, 4, y, 20, 1, "t")
        rect(image, 4, y + 3, 20, 1, "p")
    for x in (4, 22):
        rect(image, x, 22, 2, 12, "6" if x == 4 else "b")
        for y in (24, 28, 32):
            dot(image, x, y, "n")
    # the set: its handle, its aerial, its case
    line(image, 20, 10, 24, 2, "s")
    dot(image, 24, 1, "w")
    rect(image, 9, 8, 9, 1, "a")
    for x in (9, 17):
        rect(image, x, 8, 1, 3, "a")
    rect(image, 5, 11, 18, 11, "a")
    rect(image, 5, 11, 18, 1, "C")
    rect(image, 5, 11, 1, 11, "s")
    rect(image, 22, 12, 1, 10, "d")
    rect(image, 5, 21, 18, 1, "D")
    # one big horn, and what is left for the tape, the dial and the knobs
    ellipse(image, 10.5, 16.5, 4.5, 4.5, "n")
    ellipse(image, 10.5, 16.5, 3.4, 3.4, "D")
    ellipse(image, 10.2, 16.2, 1.6, 1.6, "s")
    rect(image, 16, 13, 6, 2, "4")
    dot(image, 18, 13, "r")
    dot(image, 18, 14, "r")
    rect(image, 16, 16, 6, 4, "n")
    rect(image, 17, 17, 4, 1, "R")
    rect(image, 17, 18, 4, 1, "4")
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


BUNCH = ("....mm......", "...mRRm.....", "..mRyyRm.ww.", "..mRyyRmwyyw", ".oomRRm.wyyw", "oyyomm.G.ww.", "oyyoGGGeGG..", ".ooGeGGeGeG.", "..GwwwwwwCe.", "...wwwwwC...",
         "....wwwC....", "....wwCC....", ".....wC.....", ".....CC.....")


VEST = ("..oooo.....ooo..", ".ootoo.....oooo.", ".otooo.....oooo3", ".ooooo.....oooo3", ".oooooo...ooooo3", "..oooooo.ooooo3.", "...ooooo3oooo3..", "..oooooo3ooooo3.", ".ooooooo3oooooo3",
        ".CssssssDDsssssa", ".ooooooo3oooooo3", ".ooooooo3oooooo3", ".CssssssDDsssssa", ".oooooo33ooooo33", "..333333.333333.")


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
    # the raft that broke: its tube, whole and with no air, two boards, an oar stuck in the sand, and a life
    # vest open on them with nobody in it
    image = canvas(48, 44)
    piece = canvas(48, 44)
    for y in range(1, 36):
        middle = 35 + round((35 - y) * 0.16)
        # a thin shaft, then a blade painted white, with its rib and a red stripe
        half = {1: 3, 13: 3, 14: 2}.get(y, 4 if y < 13 else 1)
        for x in range(middle - half, middle + half + 1):
            side = x - middle
            if y > 14:
                key = ("t", "6", "b")[side + 1]
            elif y in (4, 5, 6):
                key = "r" if side > 1 else "R"
            else:
                key = "s" if side == 0 else ("C" if side > 1 else "w")
            dot(piece, x, y, key)
    over(image, outline(piece, "n"))
    piece = canvas(48, 44)
    for y in range(12, 32):
        for x in range(1, 30):
            outer = ((x + 0.5 - 14) / 12) ** 2 + ((y + 0.5 - 22) / 7.4) ** 2
            inner = ((x + 0.5 - 14) / 5.4) ** 2 + ((y + 0.5 - 21.4) / 2.5) ** 2
            if outer > 1 or inner < 1:
                continue
            light = -(x - 14) / 12 * 0.5 - (y - 22) / 7.4 * 0.9
            key = "a" if light > 0.62 else ("d" if light > 0.1 else ("D" if light > -0.5 else "q"))
            if 1 <= inner < 1.5 and y < 21:
                key = "q"
            dot(piece, x, y, key)
    for x, y in ((5, 19), (9, 17), (15, 16), (20, 17), (23, 20)):
        line(piece, x, y, x + 1, y + 1, "D")
    line(piece, 5, 17, 9, 16, "F")
    over(image, outline(piece, "n"))
    for x, y, long, salt in ((12, 31, 34, 2), (2, 38, 40, 1)):
        piece = canvas(48, 44)
        plank(piece, x, y, long, 5, ("p", "b", "6", "t"), salt)
        for col in range(5):
            if (col + salt) % 2:
                piece.set(x + long - 1, y + col, (0, 0, 0, 0))
                piece.set(x + long - 2, y + col, (0, 0, 0, 0))
        over(image, outline(piece, "n"))
        rect(image, x + 4, y + 2, 1, 1, "s")
    piece = canvas(48, 44)
    stamp(piece, VEST, 17, 23)
    # the strap that tore
    for (x0, y0), (x1, y1) in zip(((32, 35), (35, 37), (36, 41)), ((35, 37), (36, 41), (41, 42))):
        line(piece, x0, y0, x1, y1, "s")
    over(image, outline(piece, "n"))
    over(sheet, outline(image, "n"), 48, 0)
    # the cairn
    image = canvas(48, 44)
    _stone_heap(image, ((14, 38, 8, 4.5), (33, 38, 9, 4.5), (23, 36, 7, 4), (18, 30, 7, 4), (29, 30, 7, 4.5), (23, 24, 6.5, 3.5), (24, 18, 4.5, 3.5), (23.5, 13, 3, 2.5)))
    stamp(image, (".g...", "gG.Gg", "GeGGe"), 5, 39)
    over(sheet, outline(image, "n"), 96, 0)
    # the flowers
    image = canvas(48, 44)
    stamp(image, BUNCH, 34, 29)
    over(sheet, outline(image, "n"), 144, 0)
    return sheet


def _drowned(image, packet):
    """The man tied to what was left of his raft: on his back as if asleep, his cap pulled down over his eyes, one
    arm along his side and the other folded on his chest, his trousers and his bare feet."""
    for y, x, long, salt in ((14, 3, 56, 1), (22, 5, 53, 2), (30, 2, 58, 3)):
        piece = canvas(66, 48)
        plank(piece, x, y, long, 6, ("p", "b", "B", "3"), salt)
        for row in range(1, 6, 2):
            piece.set(x + long - 1, y + row, (0, 0, 0, 0))
            piece.set(x, y + row, (0, 0, 0, 0))
        over(image, outline(piece, "n"))
    for x in (8, 50):
        piece = canvas(66, 48)
        plank(piece, x, 10, 31, 5, ("p", "b", "6", "t"), x, upright=True)
        over(image, outline(piece, "n"))
        for y in (16, 32):
            for step in range(3):
                line(image, x - 1, y + step, x + 5, y + step, ("t", "h", "6")[step])
    # the rope that holds him, round the logs and under his arms
    for x in (36, 37):
        rope(image, x, 13, x, 36, "T" if x == 36 else "t", "h")

    def part(line_key, *shapes):
        piece = canvas(66, 48)
        for shape in shapes:
            shape(piece)
        over(image, outline(piece, line_key))

    def limb(points, key, low):
        """A polygon in one tone, its lower edge in the next."""
        def draw(piece):
            polygon(piece, points, key)
            for x in range(66):
                rows = [y for y in range(48) if key_at(piece, x, y) == key]
                if rows:
                    dot(piece, x, rows[-1], low)
        return draw

    # the arm that lies along his far side
    part("n", lambda piece: stamp(piece, ("5555T5", "555555", "222223"), 33, 16))
    # the feet, their soles to us, then the trousers, taken in to the ankle
    for y in (18, 25):
        part("n", lambda piece, y=y: stamp(piece, ("..T2T.", "552222", "552223", "333233"), 44, y))
    for y, crease in ((18, 1), (25, 2)):
        part("n", lambda piece, y=y: stamp(piece, ("SSSSSS....", "OOOOOOSSSS", "OOOOOOOOOS", "OOOOOOOOOS", "OvOOOOOOvS", "vvvOOOvvvv", "..vvvv....") if y == 18 else (
            ("..SSSS....", "SSOOOOSSSS", "OOOOOOOOOS", "OOOvOOOOOS", "OOOOvOOOvS", "OOOOOOvvvv", "vvvvvv....")), 36, y))
    # the rope over his hips
    for y in range(18, 33):
        dot(image, 36, y, "T" if y % 3 else "h")
        dot(image, 37, y, "t" if (y + 1) % 3 else "h")
    # the shirt, open at the neck, its buttons down the middle
    part("n", lambda piece: polygon(piece, [(23, 20), (25, 16), (33, 16), (35, 19), (35, 31), (31, 33), (26, 33), (23, 30)], "C"),
         lambda piece: rect(piece, 26, 16, 7, 2, "w"), lambda piece: line(piece, 25, 19, 34, 19, "s"), lambda piece: line(piece, 26, 32, 34, 30, "s"),
         lambda piece: stamp(piece, ("55s.", "555s", "5552", "552s", "22s."), 22, 23))
    # the head, the cap pulled down over the eyes, its bill to the nose
    part("n", lambda piece: stamp(piece, (
        "...UUuu5......", ".UUUUu8b555...", "UlUUUu88n5555.", "UllUUu98n55555", "UlUUUu98n55555", "UUUUUu988nT535", "UUUUUu988nT335", "UUUUUu988n5535", "uUUUUu98n55552",
        "uUUUUu88n55552", ".uUUuu8b55522.", "..uuuu8b5522..", "......2552...."), 9, 19))
    stamp(image, ("555", "555", "552", "222"), 22, 24)
    # the pocket, and the packet in its nylon bag
    if packet:
        piece = canvas(66, 48)
        stamp(piece, ("......cz", "zzzzzzc.", "zwwwwRz9", "zwaaww9.", "zwwwww9."), 26, 17)
        over(image, outline(piece, "7"))
    else:
        stamp(image, ("ssssss", "a....a", "a....a", "aaaaaa"), 27, 20)
    # the arm folded over it: the sleeve along the shirt's lower edge, the bent elbow, the hand on his chest
    part("d", limb([(25, 28), (32, 28), (36, 30), (35, 34), (26, 34)], "C", "s"), lambda piece: line(piece, 26, 28, 32, 28, "w"))
    part("3", limb([(30, 25), (33, 25), (36, 28), (35, 31), (33, 29)], "5", "2"), lambda piece: stamp(piece, ("T555", "5555", ".552"), 28, 24))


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
    piece = canvas(66, 48)
    stamp(piece, ("...UUU.....", ".UUllUUu...", "UUlUUUUUu..", "UUUUUUUuu..", "uuuuuuuu889", "...88999998"), 8, 0)
    over(image, outline(piece, "n"))
    _stone_heap(image, ((30, 25, 7, 5), (43, 24, 8, 5.5), (22, 31, 7, 5), (55, 30, 7, 5), (35, 31, 8, 5.5), (47, 32, 7, 5), (17, 39, 8, 5.5), (30, 39, 8, 5.5), (44, 40, 8, 5),
                        (57, 38, 7, 5.5)))
    piece = canvas(66, 48)
    stamp(piece, BUNCH, 23, 32)
    over(image, outline(piece, "n"))
    over(sheet, outline(image, "n"), 66, 0)
    return sheet


# --- low things on the ground ----------------------------------------------------------------------

def turtle_nest():
    """The turtle's nest, with no line round it, as the ground has none: a low mound of the beach's own sand
    with the sweeps of her flippers and two eggs she did not cover, and the two rows of strokes she left
    coming up from the water; then dug, a ragged pit with the sand thrown to one side and empty shells."""
    sheet = canvas(72, 28)
    for index in range(2):
        image = canvas(36, 28)
        # her track: a comma of each flipper at a time, from under the mound out of the bottom of the picture
        for step, y in enumerate((14, 18, 22, 26)):
            for side in (-1, 1):
                at = 17 + side * (6 if step % 2 else 5) + (0 if side < 0 else 1)
                stamp(image, ("tt.", ".tt", "..t") if side < 0 else (".tt", "tt.", "t.."), at - 1 + side, y - (1 if side > 0 else 0))
        # the mound, lit on its upper left, its far edge lost in the sand
        for y in range(28):
            for x in range(36):
                nx, ny = (x + 0.5 - 18) / 14.5, (y + 0.5 - 9) / 7.5
                here = 1 - nx * nx - ny * ny + (soft_noise(x, y, 5, 3) - 0.5) * 0.24
                if here <= 0:
                    continue
                light = -nx * 0.55 - ny * 0.8
                broken = noise(x // 3, y // 2, 5)
                key = "S"
                if here < 0.3 and light > 0.3:
                    key = "W"
                elif light > 0.12 and here < 0.62 and broken < 0.6:
                    key = "W"
                elif here < 0.2 and light < -0.35 and broken > 0.24:
                    key = "6"
                elif here < 0.42 and light < -0.2:
                    key = "t" if broken > 0.16 else "Z"
                elif light < -0.1:
                    key = "Z"
                dot(image, x, y, key)
        if index == 0:
            # the sweeps of her back flippers, a lit ridge beside each
            for points in (((9, 9), (12, 6), (17, 5)), ((12, 11), (15, 8), (20, 7)), ((27, 10), (25, 7), (21, 6)), ((24, 12), (22, 10), (18, 9))):
                for (x0, y0), (x1, y1) in zip(points, points[1:]):
                    line(image, x0, y0 + 1, x1, y1 + 1, "t")
                    line(image, x0, y0, x1, y1, "W")
            for x, y in ((14, 10), (18, 11)):
                stamp(image, (".ww.", "wwwC", "wwCs", "6666"), x, y)
        else:
            # the pit: a dark lip above, its far wall, its floor
            for y in range(2, 18):
                for x in range(6, 27):
                    here = 1 - ((x + 0.5 - 16) / 9) ** 2 - ((y + 0.5 - 9) / 5) ** 2 + (soft_noise(x, y, 3, 9) - 0.5) * 0.45
                    if here <= 0:
                        continue
                    above = 1 - ((x + 0.5 - 16) / 9) ** 2 - ((y - 2.5 + 0.5 - 9) / 5) ** 2 + (soft_noise(x, y - 2.5, 3, 9) - 0.5) * 0.45
                    below = 1 - ((x + 0.5 - 16) / 9) ** 2 - ((y + 1 + 0.5 - 9) / 5) ** 2 + (soft_noise(x, y + 1, 3, 9) - 0.5) * 0.45
                    dot(image, x, y, "p" if above <= 0 else ("6" if below <= 0 else ("B" if here > 0.3 else "b")))
            # the sand she had over them, thrown to the right
            for y in range(4, 18):
                for x in range(22, 36):
                    nx, ny = (x + 0.5 - 28.5) / 6.6, (y + 0.5 - 11) / 5.6
                    if nx * nx + ny * ny + (soft_noise(x, y, 3, 4) - 0.5) * 0.4 < 1:
                        light = -nx * 0.6 - ny * 0.8
                        dot(image, x, y, "W" if light > 0.3 else ("S" if light > -0.1 else ("t" if light > -0.55 else "6")))
            for x, y, rows in ((11, 9, ("ww.", "wCC", ".s.")), (17, 11, ("wwC", "Css")), (5, 14, (".ww", "wCs", "666")), (26, 7, ("www", "CCs", ".6."))):
                stamp(image, rows, x, y)
        over(sheet, image, index * 36, 0)
    return sheet


def _pellet(image, x, y, ramp="BbtT", big=False):
    """A ball of dug mud, its light on the upper left."""
    low, dark, body, light = ramp
    rows = ((".lb.", "lbbo", "bboo", ".oo.") if big else ("lb", "bo"))
    table = {"l": light, "b": body, "o": low}
    stamp(image, tuple("".join(table.get(mark, ".") for mark in row) for row in rows), x, y)


def _chimney(image, cx, foot, half, tall, salt, front=None):
    """A crab's burrow in wet mud: a low ring, wider than it is tall, its lip rolled out of balls of mud and
    more of them spilled at its foot. `front` draws who looks out of it, before the near lip."""
    piece = canvas(image.width, image.height)
    top = foot - tall
    rim = half * 0.6
    for x in range(round(cx - half), round(cx + half) + 1):
        aside = abs(x - cx)
        start = top + 1 if aside <= rim else top + 1 + (tall - 3) * ((aside - rim) / (half + 0.6 - rim)) ** 0.75
        end = foot - 2.6 * (1 - math.sqrt(max(0.0, 1 - (aside / (half + 0.6)) ** 2)))
        for y in range(round(start), round(end) + 1):
            light = -(x - cx) / half * 0.85 - (y - top) / tall * 0.4 + 0.34 + (soft_noise(x, y * 1.4, 3, salt) - 0.5) * 0.5
            dot(piece, x, y, "t" if light > 0.5 else ("6" if light > 0.14 else ("B" if light > -0.34 else "b")))
    deep = 2.7
    balls = max(9, round(half * 1.5))
    spots = []
    for step in range(balls):
        angle = math.tau * (step + 0.3) / balls
        spots.append((math.sin(angle), round(cx + math.cos(angle) * rim) - 1, round(top + math.sin(angle) * deep) - 1, math.cos(angle)))
    spots.sort()
    for near, x, y, side in spots:
        if near < 0:
            ball(piece, x + 1.5, y + 1.5, 2, 1.9, "bB6t" if side > 0.4 else "B6tT")
    ellipse(piece, cx + 0.5, top + 0.8, rim - 1, deep - 0.2, "n")
    if front:
        front(piece, cx, top)
    for near, x, y, side in spots:
        if near >= 0:
            ball(piece, x + 1.5, y + 1.5, 2, 1.9, "bB6t" if side > 0.4 else "B6tT")
    over(image, outline(piece, "n"))


def cangrejal():
    """The crab mounds: low chimneys of wet mud that the land crabs raise among the roots, balls of it
    spilled at their feet, and two of them at the door."""
    image = canvas(60, 44)

    def climbing(piece, cx, top):
        crab = canvas(60, 44)
        line(crab, cx + 3, top, cx + 5, top - 4, "r")
        stamp(crab, tuple(row[::-1] for row in PINCER), cx + 3, top - 9)
        stamp(crab, ("w..w", "a..a"), cx - 3, top - 4)
        stamp(crab, (".RRRr.", "RRmRrr", "RRRrrr", "RRrrrr"), cx - 4, top - 2)
        over(piece, outline(crab, "n"))

    def looking(piece, cx, top):
        stamp(piece, ("w.w", "a.a"), cx - 1, top - 1)

    for cx, foot, half, tall, salt, front in ((12, 15, 11, 9, 1, None), (40, 17, 13, 10, 2, looking), (51, 30, 8, 7, 3, None), (20, 36, 15, 12, 4, climbing),
                                              (43, 41, 10, 8, 5, None)):
        _chimney(image, cx, foot, half, tall, salt, front)
    for x, y, big in ((3, 19, True), (1, 25, False), (28, 38, True), (55, 35, True), (36, 22, False), (9, 39, False), (32, 26, False)):
        piece = canvas(60, 44)
        _pellet(piece, x, y, "B66t" if not big else "B66t", big)
        over(image, outline(piece, "n"))
    return outline(image, "n")


def escondite():
    """The hideout: a blue tarp slung low between two mangrove roots, cut branches thrown over it, and in its
    shade a mat on trodden ground, a tin and a jug."""
    image = canvas(80, 48)
    # what is under it: the bush behind, lost in the dark, and the ground they trod, down to the front feet
    for y in range(22, 46):
        reach = 27 + max(0, y - 34) // 5
        for x in range(39 - reach, 39 + reach):
            lit = y - 41 + (soft_noise(x, 3, 5, 6) - 0.5) * 4
            key = "n" if y < 33 else ("p" if y == 33 else ("V" if lit < 0 else "h"))
            if y > 44 and noise(x // 2, 8) < 0.4:
                continue
            dot(image, x, y, key)
    # litter over the edge of it
    for x, y, key in ((17, 43, "O"), (23, 45, "v"), (30, 44, "O"), (45, 45, "v"), (57, 44, "O"), (62, 42, "v"), (52, 43, "t")):
        rect(image, x, y, 2, 1, key)
    # the mat, seen from above, its weave and its shade
    polygon(image, [(21, 43), (25, 34), (53, 34), (49, 43)], "p")
    polygon(image, [(20, 42), (24, 34), (52, 34), (48, 42)], "6")
    for y in range(34, 42):
        for x in range(18, 54):
            if key_at(image, x, y) == "6":
                weave = (x + (y - 34) // 2) % 4
                dot(image, x, y, "t" if weave < 2 and y % 2 == 0 else ("5" if weave >= 2 and y % 2 else "6"))
    line(image, 20, 41, 47, 41, "B")
    line(image, 24, 34, 51, 34, "B")
    # the pillow
    piece = canvas(80, 48)
    stamp(piece, (".4444444.", "444444445", "444444455", "444444555", ".5555555."), 24, 33)
    over(image, outline(piece, "p"))
    # the tin and the jug on the ground beside it
    for x, y, rows in ((52, 37, (".CC.", "CssR", "rRrp", "rRrp", "sssa")), (57, 35, (".uu..", ".zz..", "zCzz9", "zCz99", "xKKKJ", "KMKKJ", "KKKJJ"))):
        piece = canvas(80, 48)
        stamp(piece, rows, x, y)
        over(image, outline(piece, "n"))
    # the roots at each end, arching down to the mud
    roots = canvas(80, 48)
    for x0, y0, x1, y1, bow in ((7, 9, 11, 45, 4), (7, 8, 2, 46, -3), (70, 9, 65, 45, -4), (70, 7, 75, 46, 3)):
        for step in range(48):
            t = step / 47
            x = round(x0 + (x1 - x0) * t + bow * math.sin(t * math.pi))
            y = round(y0 + (y1 - y0) * t)
            rect(roots, x, y, 3, 1, "B")
            dot(roots, x, y, "6")
            dot(roots, x + 2, y, "b")
    over(image, outline(roots, "n"))
    # the tarp: lit on its ridge, a fold from each tied corner to the low middle, shade only under the sag
    tarp = canvas(80, 48)
    for x in range(8, 71):
        t = (x - 8) / 62
        dip = 4 * t * (1 - t)
        ridge = round(6 + 6 * dip)
        hem = round(20 + 8 * dip)
        for y in range(ridge, hem + 1):
            down = (y - ridge) / max(hem - ridge, 1)
            key = "U"
            if down < 0.16 or (down < 0.34 and t < 0.42):
                key = "l"
            if down > 0.72 - 0.1 * dip and 0.2 < t < 0.86:
                key = "i"
            if y >= hem:
                key = "i"
            dot(tarp, x, y, key)
    for x0, y0, x1, y1, drop in ((9, 9, 36, 22, 3), (9, 13, 30, 26, 2), (69, 9, 42, 22, 3), (69, 13, 50, 26, 2)):
        for step in range(40):
            t = step / 39
            x, y = round(x0 + (x1 - x0) * t), round(y0 + (y1 - y0) * t + drop * 4 * t * (1 - t))
            if key_at(tarp, x, y) != ".":
                dot(tarp, x, y, "i")
            if key_at(tarp, x, y - 1) in "Ui":
                dot(tarp, x, y - 1, "l")
    for x, y in ((22, 14), (51, 16)):
        rect(tarp, x, y, 5, 5, "8")
        rect(tarp, x, y, 5, 1, "9")
        for dx, dy in ((0, 0), (4, 0), (0, 4), (4, 4)):
            dot(tarp, x + dx, y + dy, "C")
    over(image, outline(tarp, "n"))
    # the ropes that tie it, and the leaves over it
    for x, y in ((6, 7), (69, 6)):
        stamp(image, ("tht", "hth", "tht"), x, y)
    for x, y, flip in ((2, 1, 0), (9, 3, 1), (22, 7, 0), (57, 7, 1), (64, 0, 0), (69, 4, 1)):
        for clump in range(3):
            stamp(image, LEAVES[(clump + flip) % 3], x + (clump * 4) % 7 - 1, y + (clump * 3) % 5 - 1)
    return outline(image, "n")


def red_fantasma():
    """The ghost net: metres of green net the sea wadded over the rocks in three folds, a fish in one of them,
    its floats still on, its torn edge spread on the sand."""
    image = canvas(72, 44)
    _stone_heap(image, ((12, 14, 10, 7), (59, 32, 10, 7.5), (41, 10, 9, 6)))

    def mesh(x, y):
        """Whether a cord of the net runs here: diamonds six pixels wide."""
        return (x + y) % 6 == 0 or (x - y) % 6 == 0
    # the edge that lies open: cords and no cloth, the sand between them
    for y in range(24, 44):
        for x in range(4, 60):
            reach = 1 - ((x + 0.5 - 28) / 25) ** 2 - ((y + 0.5 - 28) / 14.5) ** 2 + (noise(x // 5, 3) - 0.5) * 0.4
            if reach > 0 and mesh(x, y) and key_at(image, x, y) == ".":
                dot(image, x, y, "q")
    # the folds, from the back to the front, each lit on its upper left and dark where it tucks under
    for cx, cy, rx, ry, lean in ((42, 15, 22, 8.5, 0.1), (19, 21, 16, 9.5, 0.05), (44, 26, 18, 8.5, -0.08)):
        piece = canvas(72, 44)
        for y in range(44):
            for x in range(72):
                nx = (x + 0.5 - cx) / rx
                ny = (y + 0.5 - cy - nx * lean * rx) / ry
                if nx * nx + ny * ny + (soft_noise(x, y, 6, cx) - 0.5) * 0.3 > 1:
                    continue
                light = -nx * 0.3 - ny * 0.9 + (soft_noise(x, y * 1.3, 11, cy) - 0.5) * 0.3
                if light > -0.18:
                    key = "Q" if mesh(x, y) else "e"
                elif light > -0.62:
                    key = "e" if mesh(x, y) else "v"
                else:
                    key = "q"
                dot(piece, x, y, key)
        over(image, outline(piece, "q"))
    # a snapper that did not see it, a cord over its back
    fish = canvas(18, 9)
    stamp(fish, ("....aaaa....aa", "..aaCCCCaa.aas", ".aCnCCCCCsaas.", "CCCCwCCCCCss..", ".wwwwwwwCsass.", "...wwwss...sss"), 1, 1)
    over(image, outline(fish, "n"), 24, 13)
    line(image, 33, 13, 30, 19, "Y")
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
    outline(image, "q")
    # loose ends on the ground
    for points in (((4, 26), (1, 31), (4, 36), (2, 41)), ((66, 26), (70, 21), (68, 16))):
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


def _pit(image, holds, wall, faces, floor, side=3):
    """A hole in the ground, seen from the front and above: `holds(x, y)` is its mouth. The far wall shows its
    face, `wall` px of it (`faces(x, y, down)` gives its key), the left side lies in shade, the right one is
    lit, and `floor(x, y)` paints the rest. Nothing is drawn round it: the ground ends where it begins."""
    for y in range(image.height):
        for x in range(image.width):
            if not holds(x, y):
                continue
            down = next((step for step in range(wall) if not holds(x, y - step - 1)), None)
            if down is not None:
                dot(image, x, y, faces(x, y, down))
            elif not holds(x - side, y):
                dot(image, x, y, "D" if not holds(x - 1, y) else "d")
            elif not holds(x + side, y):
                dot(image, x, y, "E" if not holds(x + 1, y) else "F")
            else:
                dot(image, x, y, floor(x, y))


def piscina():
    """The hotel's pool, sunk in the ground: broken paving with the grass coming in, a wall of blue tiles
    going down on its far side with the line of the slime, a ladder, dark water, and mats of algae."""
    image = canvas(100, 70)
    left, right, top, foot = 10, 89, 10, 59

    def inside(x, y, by=0):
        corner = min(x - left - by, right - by - x) + min(y - top - by, foot - by - y)
        return left + by <= x <= right - by and top + by <= y <= foot - by and corner >= 6 - by

    # the paving: a ring of slabs, each broken off where it will, some gone
    gone = {(0, 1), (6, 0), (6, 5), (3, 5), (0, 4)}
    for y in range(70):
        for x in range(100):
            slab = x * 7 // 100, y * 6 // 70
            x0, y0 = slab[0] * 100 / 7, slab[1] * 70 / 6
            if inside(x, y) or slab in gone:
                continue
            edge = min(x, 99 - x, y, 69 - y)
            cut = 1 + noise(x // 4 if min(y, 69 - y) == edge else y // 4, slab[0] + slab[1] * 9, 4) * 3.2
            corner = min(x, 99 - x) + min(y, 69 - y)
            if edge < cut or corner < 8 + noise(slab[0], slab[1], 7) * 4:
                continue
            key = "E" if noise(slab[0], slab[1], 2) < 0.6 else "F"
            if x - x0 < 1 or y - y0 < 1:
                key = "a"
            elif x - x0 < 2 or y - y0 < 2:
                key = "W"
            elif noise(x // 3, y // 3, 5) < 0.05:
                key = DOWN[key]
            dot(image, x, y, key)
    for points in (((14, 65), (19, 63), (22, 65)), ((91, 14), (94, 18), (93, 23)), ((4, 26), (6, 31), (5, 35)), ((60, 3), (63, 6), (62, 9))):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            line(image, x0, y0, x1, y1, "D")

    # the basin: its lip, its tiles going down, its water
    def faces(x, y, down):
        tile = (x - left) // 4, down // 4
        if down < 2:
            return "7"
        if down > 10:
            return "v" if down > 11 or x % 3 else "e"
        if noise(tile[0], tile[1], 12) < 0.12:
            return "a" if down % 4 == 1 or (x - left) % 4 == 3 else "F"
        if (x - left) % 4 == 3 or down % 4 == 1:
            return "8"
        return "9" if down > 8 else ("c" if noise(tile[0], tile[1], 9) < 0.75 else "z")

    mats = ((22, 31, 12, 4.4), (47, 34, 13, 5), (19, 51, 9, 5), (45, 54, 14, 5), (80, 52, 9, 5), (82, 37, 7, 4.6), (33, 43, 7, 3.2), (64, 30, 6, 2.6))

    def algae(x, y):
        """Over zero on a mat, under it in the open water."""
        return max(1 - ((x + 0.5 - cx) / rx) ** 2 - ((y + 0.5 - cy) / ry) ** 2 for cx, cy, rx, ry in mats) + (soft_noise(x, y * 1.2, 5, 3) - 0.5) * 0.7

    def floor(x, y):
        if algae(x, y) <= 0:
            if algae(x, y - 1) > 0 or algae(x - 1, y - 1) > 0:
                return "n"
            return "u" if soft_noise(x, y * 2, 8, 12) > 0.56 else "7"
        if algae(x - 1, y - 1) <= 0 or algae(x, y - 1) <= 0:
            return "G"
        return "e" if algae(x, y) < 0.42 or noise(x // 2, y, 8) < 0.16 else "v"
    _pit(image, lambda x, y: inside(x, y, 2), 14, faces, floor, 0)
    for y in range(top, foot + 1):
        for x in range(left, right + 1):
            if inside(x, y) and not inside(x, y, 2):
                dot(image, x, y, "8" if not inside(x, y, 1) and (y > 40 or x > 60) else ("z" if y < 34 or x < 20 else "9"))
    for x, y, long in ((21, 41, 5), (27, 49, 4), (62, 53, 6), (55, 43, 4), (71, 32, 3), (66, 39, 2)):
        line(image, x, y, x + long - 1, y, "9")
        line(image, x + 1, y, x + long - 3, y, "z")
    for x, y, leaf in ((36, 38, 0), (49, 33, 2), (58, 48, 1), (43, 53, 0), (80, 52, 1)):
        stamp(image, (("tT.", "6tt"), ("o3", "3b"), (".gG", "Gge"))[leaf], x, y)
    # what the last guest left: a ball, and its light in the water
    stamp(image, ("...qqqqq...", "..qRwwwyq..", ".qRRwwwyyq.", "qRRRwwwyytq", "qRRRwwCyytq", "qrRRwwCytCq", "qrRRwCCytsq", ".qrRwCCtsq.", "..qrCsstq..", "...qqqqq..."), 63, 38)
    stamp(image, ("rrCCtt",), 66, 49)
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
    rect(image, 17, 3, 9, 5, "8")
    stamp(image, ("w.www", "w.w.w", "w.www"), 19, 4)
    # the grass that came in
    for x, y, rows in ((3, 14, (".g..G.", "gGgeGg", "GeGGeG")), (88, 6, ("..g.", "G.Gg", ".GeG")), (45, 63, (".g...G.", "gG.gGeg", "GeGGeGG")), (90, 60, (".g..", "gG.G", "GeG.")), (2, 48, ("g.G", "GeG")),
                       (52, 65, ("g.G.", "GeGe"))):
        stamp(image, rows, x, y)
    return image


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
    """The quarry's pit, sunk in the key's rock: cut in two steps, the wedges' marks down its far walls, its
    lip notched where blocks came out, some of them left beside it. `up` and `down` hold rain (`down` still
    shivers from the draw); `dry` holds mud."""
    mouth = ((8, 15, 72, 47), (4, 24, 8, 16), (78, 30, 6, 20), (30, 11, 22, 8), (18, 60, 26, 4))
    well = ((15, 29, 57, 29), (28, 26, 26, 6), (70, 36, 5, 14))

    def within(boxes):
        return lambda x, y: any(x0 <= x < x0 + wide and y0 <= y < y0 + tall for x0, y0, wide, tall in boxes)
    outer, inner = within(mouth), within(well)

    def cut(tall, salt):
        def faces(x, y, down):
            if down == 0:
                return "D"
            block = (x + 3) // 13
            if (x + 3) % 13 == 12:
                return "D"
            if down == tall - 1:
                return "D"
            if (x + 3) % 13 in (3, 6, 9) and down < 4:
                return "d"
            return "F" if noise(block, salt) > 0.55 else "a"
        return faces

    sheet = canvas(264, 68)
    for index, look in enumerate(("up", "down", "dry")):
        image = canvas(88, 68)
        # the lip, worn to a paler stone, a chip gone here and there
        for y in range(68):
            for x in range(88):
                if outer(x, y):
                    continue
                near = min((abs(dx) + abs(dy) for dx in range(-2, 3) for dy in range(-2, 3) if outer(x + dx, y + dy)), default=9)
                if near <= 1 and noise(x // 3, y // 3, 5) > 0.12:
                    dot(image, x, y, "W" if noise(x // 4, y // 4, 6) > 0.35 else "E")
                elif near == 2 and noise(x // 3, y // 3, 8) > 0.5:
                    dot(image, x, y, "E")

        def bottom(x, y):
            """The water, one deep place in its middle, or the mud."""
            if look == "dry":
                return "h" if soft_noise(x, y * 1.4, 8, 2) > 0.45 else "V"
            deep = 1 - abs((x + 0.5 - 45) / 25) ** 2.6 - abs((y + 0.5 - 48) / 9) ** 2.6 + (soft_noise(x, y, 6, 4) - 0.5) * 0.3
            return "J" if deep > 0 else "K"

        def ledge(x, y):
            return "E" if noise(x // 6, y // 4, 7) > 0.2 else "F"
        _pit(image, outer, 10, cut(10, 3), ledge)
        for y in range(68):
            for x in range(88):
                if not inner(x, y) and outer(x, y) and (inner(x, y + 1) or inner(x + 1, y)) and key_at(image, x, y) in "EF":
                    dot(image, x, y, "W")
        _pit(image, inner, 6, cut(6, 5), bottom)
        if look == "dry":
            for points in (((18, 41), (26, 44), (31, 40), (40, 45), (47, 42), (58, 47), (70, 43)), ((26, 44), (24, 51), (28, 57)), ((40, 45), (42, 52), (38, 57)),
                           ((58, 47), (55, 53), (60, 57)), ((31, 40), (33, 36)), ((47, 42), (50, 36)), ((42, 52), (55, 53)), ((24, 51), (18, 53))):
                for (x0, y0), (x1, y1) in zip(points, points[1:]):
                    line(image, x0, y0, x1, y1, "p")
            stamp(image, ("8M8..", "KLMLK", ".KJK."), 44, 49)
        else:
            # its shallow edges, the light on it
            for y in range(68):
                for x in range(88):
                    if key_at(image, x, y) == "K" and (not inner(x, y + 2) or key_at(image, x - 1, y) in "dD" or key_at(image, x + 1, y) in "EF"):
                        dot(image, x, y, "L")
            _ripples(image, 19, 38, 50, 18, "JK", "M", 31 if look == "up" else 37, 0.07)
            if look == "up":
                stamp(image, ("www...", ".wwwww", "...ww."), 23, 40)
                stamp(image, ("xx.", ".xx"), 61, 53)
            else:
                for rx, ry, key in ((12, 5, "M"), (8, 3.4, "z"), (4, 1.6, "w")):
                    for step in range(80):
                        angle = step / 80 * math.tau
                        dot(image, round(44 + math.cos(angle) * rx), round(48 + math.sin(angle) * ry), key)
        # the blocks nobody took away, and what broke off them
        _cut_block(image, 7, 8, 18, 6, 9, 1)
        _cut_block(image, 58, 5, 19, 6, 10, 3)
        _cut_block(image, 10, 1, 14, 5, 7, 4)
        for x, y in ((50, 63), (76, 60), (80, 55), (2, 20), (2, 44), (28, 7)):
            stamp(image, ("WE.", "EFa"), x, y)
        stamp(image, (".g..", "gG.G", "GeG."), 3, 59)
        stamp(image, ("..g.", "G.Gg", ".GeG"), 80, 22)
        over(sheet, image, index * 88, 0)
    return sheet


def pocetas():
    """The rock pools: hollows the sea wore in the limestone, each with its lit lip and the sky in it."""
    image = canvas(80, 52)
    pools = ((26, 15, 21, 10), (64, 17, 13, 9), (50, 37, 20, 10), (17, 37, 11, 7), (71, 38, 6, 4.5), (5, 26, 3.5, 2.5))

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
            elif depth(x + 1, y + 1) < 0.0:
                key = "W"
            elif down_right < 0.08:
                key = "E"
            elif here < 0.36:
                key = "L" if x + y > 40 else "K"
            elif here < 0.62:
                key = "K"
            else:
                key = "J"
            dot(image, x, y, key)
    for x, y, rows in ((17, 9, ("wwww..", ".wwwww", "...ww.")), (57, 12, ("www.", ".www")), (40, 32, ("wwwww..", "..wwwww")), (12, 34, ("ww.", ".ww"))):
        stamp(image, rows, x, y)
    _ripples(image, 6, 8, 68, 38, "JK", "M", 41, 0.09)
    # what lives in them: weed, a snail, a sprig of green on the rock
    stamp(image, ("G.G", "eGe", ".e."), 33, 20)
    stamp(image, ("o.", "3o"), 66, 22)
    stamp(image, ("eG.G", ".eGe"), 58, 41)
    return image


def tide_pool():
    """The pools the tide leaves full, a tile each: a dip in the sand with a wet lip and three stones, then the
    reef's, still water in a ring of uneven stones, for a pool that lies in the shallows against rock."""
    image = canvas(32, 16)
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
    stamp(image, (
        "......EE........",
        "...EEEFFE.EEE...",
        "..EFFFFFDEFFFE..",
        ".EFFFFDDXDFFFFE.",
        ".FFFDaXXXXDDFFD.",
        ".DFDXXQQQXXXaDD.",
        "..DXXQQQQQXXXEE.",
        ".EEXQQQxQQQXEFFE",
        "EFFXQQQQxQQXFFFD",
        "FFFaXQQQQQQXDFFD",
        "DFFDXXQQQQXXaDD.",
        ".DDDaGXQQXXX.x..",
        "..EEeGXXXXEE.Y..",
        ".EFFFEE.EEFFE...",
        ".DFFFFDEFFFFD...",
        "..DDDD.DDDDD...."), 16, 0)
    return image


CHAMBER_WET = (((3, 6, "M"), (4, 6, "M"), (5, 6, "M"), (10, 11, "L"), (11, 11, "L")), ((9, 9, "M"), (10, 9, "M"), (11, 9, "M"), (4, 12, "L"), (5, 12, "L")),
               ((6, 10, "M"), (7, 10, "M"), (11, 6, "L"), (12, 6, "L")))
# A puddle with the light in it, a loose stone, weed, a star nobody took.
def tide_chamber():
    """The cave's chamber: a hollow in the rock that the tide fills. A column for each set of sides on which
    it goes on (north 1, east 2, south 4, west 8); the floor bare above, under water below. The bare floor is
    quiet: layers of darker rock that run on from cell to cell, what the tide left along the south wall, and a
    star only at a dead end."""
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
                        # layers a cell long that meet themselves, so no cell shows
                        layer = (y + 1.3 * math.sin(x * math.tau / 16)) % 16
                        key = "d" if 5 < layer < 6.6 and x not in (3, 4, 11) or 10.4 < layer < 11.6 and 5 < x < 13 else "a"
                        # the water it left, against the south wall
                        if south and y >= 12 - round(1.4 * math.sin(x * math.pi / 15) * noise(sides, 3) * 1.6):
                            key = "8" if key_at(sheet, sides * 16 + x, y - 1) not in "78" else "7"
                    dot(sheet, sides * 16 + x, wet * 16 + y, key)
            left, top = sides * 16, wet * 16
            if wet:
                for x, y, key in CHAMBER_WET[sides % 3]:
                    if edge(x, y) > 1 and key_at(sheet, left + x, top + y) in "JK":
                        dot(sheet, left + x, top + y, key)
            elif sides in (1, 2, 4, 8):
                stamp(sheet, ("..B..", "BBtBB", ".BBB.", ".B.B."), left + (6 if sides in (1, 4) else 5), top + 7)
            elif sides in (6, 9, 13):
                stamp(sheet, ("Fa.", "aDD"), left + 9, top + 8)
    return sheet


def trocha():
    """The trail cut through the mangrove: litter a stride wide, worn to paler mud down its middle
    where the feet fall, from cell to cell, and along it the chopped stalks. A column for each
    set of sides on which it goes on, two rows of marks; under them, first, the knot laid where four
    cells of it meet, so a patch cut two by two has no uncut square in its middle."""
    sheet = canvas(256, 48)
    for y in range(16):
        for x in range(16):
            # as wide as the gap the four lanes leave: litter to their edge, worn paler in the middle
            far = max(abs(x - 7.5), abs(y - 7.5)), abs(x - 7.5) + abs(y - 7.5)
            if far[0] < 5 and far[1] < 9:
                dot(sheet, x, 32 + y, "h" if far[1] < 4 + noise(x // 2, y // 2, 9) * 4 else "B")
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

            left, top, own = sides * 16, row * 16, sides * 2 + row
            for y in range(16):
                for x in range(16):
                    if not trodden(x, y):
                        continue
                    # worn paler where the feet fall: a lane from side to side that meets the next cell's
                    lane = (x - 7.5) ** 2 + (y - 7.5) ** 2 < 11
                    for open_, along, aside in ((north, 7.5 - y, x), (south, y - 7.5, x), (west, 7.5 - x, y), (east, x - 7.5, y)):
                        if open_ and along > 0:
                            bend = 0 if along > 6 else noise(own, int(along) // 2, open_) * 2 - 1
                            lane = lane or abs(aside - 7.5 - bend) < 3.4
                    key = "h" if lane else "B"
                    if y > 0 and not trodden(x, y - 1) or x > 0 and not trodden(x - 1, y):
                        key = "b"
                    dot(sheet, left + x, top + y, key)
            # two or three stems cut flush, lying where they fell
            for index in range(2 + own % 2):
                x, y = 4 + int(noise(own, index, 1) * 7), 4 + int(noise(own, index, 2) * 8)
                stamp(sheet, (("t", "6"), ("tt6",), ("t.", ".6"))[int(noise(own, index, 3) * 3)], left + x, top + y)
            # the stalks along each closed side, cut a hand high, never evenly
            spots = []
            for closed, fixed, down in ((not north, 0, False), (not south, 13, False), (not west, 0, True), (not east, 14, True)):
                along = 2 + int(noise(own, fixed, down, 5) * 5)
                while closed and along < 14:
                    spots.append((fixed + int(noise(own, along, 6) * 2), along - 1) if down else (along, fixed + int(noise(own, along, 6) * 1.6)))
                    along += 3 + int(noise(own, fixed, along, 7) * 6)
            for x, y in sorted(spots, key=lambda spot: spot[1]):
                stamp(sheet, (("5", "6", "b"), ("O", "v", "q"), ("t", "B", "b"))[int(noise(x, y, own) * 3)], left + min(x, 15), top + min(y, 13))
    return sheet


GULL = ("..www.......", ".wwkww......", "oyCwww......", "...wwwssss..", "..wwwsssssan", "..Cwwssssaan", "...CCwssss..", "....CCCC....")
NEST = (".tt.6t.tb.", "t6bb6bb6tb", ".b6t6b6bb.", "..bbpbpb..")


def _gull(image, x, y, flip=False):
    piece = canvas(12, 8)
    stamp(piece, GULL, 0, 0)
    over(image, mirrored(piece) if flip else piece, x, y)


def boulder(image, x, y, width, height, lean=0.24, ramp="DdaFE", crack=None):
    """One boulder in three planes: a lit top at the left, a front, a side in shade at the right. `lean` is the
    share of its width that its top is cut in at each end, `crack` a list of points across its front."""
    dark, side, front, lip, top = ramp
    piece = canvas(image.width, image.height)
    left, right, foot = x, x + width, y + height
    a, b = x + width * lean, right - width * lean * 0.8
    knee, brow = right - width * 0.27, y + height * 0.36
    polygon(piece, [(a, y), (b, y + 1), (right, y + height * 0.4), (right - 1, foot - 1), (right - 3, foot), (left + 2, foot), (left, foot - 2), (left, y + height * 0.46)], front)
    polygon(piece, [(a, y), (b, y + 1), (knee, brow), (x + width * 0.3, brow + 2), (left, y + height * 0.46)], top)
    polygon(piece, [(b, y + 1), (right, y + height * 0.4), (right - 1, foot - 1), (right - 3, foot), (knee + 1, foot), (knee, brow)], side)
    line(piece, left + 1, round(y + height * 0.46), round(x + width * 0.3), round(brow + 2), lip)
    line(piece, round(x + width * 0.3), round(brow + 2), round(knee) - 1, round(brow), lip)
    for xx in range(left, right + 1):
        for yy in (foot - 2, foot - 1):
            if key_at(piece, xx, yy) == front:
                dot(piece, xx, yy, side)
            elif key_at(piece, xx, yy) == side:
                dot(piece, xx, yy, dark)
    for (x0, y0), (x1, y1) in zip(crack or (), (crack or ())[1:]):
        line(piece, x0, y0, x1, y1, dark)
        line(piece, x0 + 1, y0 + 1, x1 + 1, y1, lip)
    over(image, outline(piece, "q"))


def colonia_de_aves():
    """The bird colony: a low ridge of five boulders with a nest on every ledge, streaked under each one. It
    comes to a person's chest, so whoever tends the birds from behind it is not lost."""
    image = canvas(92, 39)
    boulder(image, 29, 9, 36, 27, 0.2, crack=[(44, 21), (42, 26), (45, 31)])
    boulder(image, 3, 16, 32, 21, 0.22, crack=[(14, 28), (16, 32), (13, 35)])
    boulder(image, 57, 15, 32, 22, 0.2, crack=[(70, 26), (68, 30), (71, 34)])
    boulder(image, 17, 26, 27, 12, 0.18)
    boulder(image, 47, 27, 27, 11, 0.18)
    # what the birds left: a thin streak or two under each nest, a spot here and there
    for x, y, long in ((40, 13, 9), (43, 13, 5), (48, 12, 14), (9, 19, 11), (12, 19, 5), (17, 20, 7), (74, 18, 12), (78, 18, 6), (81, 19, 4), (25, 28, 7), (30, 28, 4), (54, 29, 6), (60, 29, 4)):
        for row in range(long):
            for wide in range(2 if row < long * 0.45 else 1):
                if key_at(image, x + wide, y + row) not in ".q":
                    dot(image, x + wide, y + row, "W" if row < long * 0.7 else "E")
        dot(image, x, y, "w")
    for x, y in ((35, 15), (53, 13), (57, 15), (22, 19), (27, 21), (64, 19), (68, 20), (36, 30), (67, 31)):
        rect(image, x, y, 2, 1, "W")
    # nests, eggs, and who sits on them
    for x, y in ((40, 8), (8, 15), (72, 14), (24, 24), (53, 25)):
        stamp(image, NEST, x, y)
    for x, y in ((55, 23), (58, 23), (26, 22), (29, 22)):
        stamp(image, ("ww", "wC", "Cs"), x, y)
    _gull(image, 39, 1)
    _gull(image, 6, 8)
    _gull(image, 72, 7, True)
    stamp(image, (".G.g.", "GgeGe", ".eGe."), 44, 35)
    return outline(image, "n")


def cueva_radio():
    """The radio's cave: a low mouth in a heap of boulders, a set with no batteries on a crate inside, and an
    aerial wire that goes up to a stick."""
    image = canvas(92, 72)
    boulder(image, 18, 13, 46, 34, 0.24, crack=[(44, 27), (41, 31), (43, 36)])
    boulder(image, 5, 25, 32, 38, 0.24, crack=[(14, 44), (17, 48), (14, 53)])
    boulder(image, 48, 23, 34, 40, 0.24, crack=[(71, 40), (68, 45), (70, 51)])
    boulder(image, 23, 31, 42, 32, 0.2)
    # the mouth, its far wall lost in the dark, its floor
    for y in range(39, 69):
        for x in range(22, 67):
            t = (y + 0.5 - 69) / 30.0
            reach = 19 * math.sqrt(max(0.0, 1 - t * t)) + (noise(y // 3, 4) - 0.5) * 2
            if abs(x + 0.5 - 44) <= reach:
                dot(image, x, y, "n" if y < 63 else "p")
                if abs(x + 0.5 - 44) > reach - 2.4 and y < 63:
                    dot(image, x, y, "q" if x > 44 else "D")
    for x in range(24, 65):
        for y in (67, 68):
            dot(image, x, y, "D" if noise(x // 3, y) < 0.6 else "d")
    # a sack for a curtain, pulled aside
    for col in range(9):
        for row in range(20 - (col // 3) * 4):
            fold = (col + row // 6) % 4
            dot(image, 28 + col, 43 + row, ("t", "6", "h", "V")[fold])
    rope(image, 27, 42, 44, 40)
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
    # its dial, unlit: the game lights it when there is power (RadioSet.DIAL_AT)
    rect(image, 53, 49, 5, 3, "b")
    line(image, 55, 49, 55, 51, "t")
    stamp(image, ("ss.ss", "aa.aa"), 53, 54)
    line(image, 57, 46, 60, 41, "s")
    # the wire's stick, stood behind the last boulder
    plank(image, 78, 4, 50, 3, ("p", "b", "6", "t"), 7, upright=True)
    plank(image, 71, 8, 18, 3, ("p", "b", "6", "t"), 9)
    for x in (72, 87):
        rect(image, x, 5, 2, 3, "C")
    # the boulders at each side of the mouth, and the rubble that joins them, all on one line
    boulder(image, 2, 47, 23, 22, 0.22)
    boulder(image, 65, 49, 24, 20, 0.22)
    boulder(image, 21, 60, 10, 9, 0.24)
    boulder(image, 61, 61, 10, 8, 0.24)
    # a tin of his coffee, grass
    piece = canvas(92, 72)
    stamp(piece, ("sCs", "rrp", "wwC", "rrp"), 36, 64)
    over(image, outline(piece, "n"))
    stamp(image, (".g...G", "gGgeG.", "GeGGeG"), 1, 67)
    stamp(image, ("G..g..", "eG.GgG", "GeGeGe"), 84, 67)
    outline(image, "n")
    sag(image, 73, 5, 59, 38, 6, "n")
    sag(image, 73, 5, 87, 5, 2, "n")
    return image


def cueva_caliza():
    """The reef's limestone cave: a wide low mouth under a ledge of dogtooth rock, stone teeth along its lip, two
    bats asleep in the dark and the drip that falls to the floor before it (suelo_cueva)."""
    image = canvas(96, 72)
    boulder(image, 25, 3, 44, 32, 0.26, crack=[(48, 17), (45, 21), (47, 26)])
    boulder(image, 4, 15, 36, 40, 0.24, crack=[(14, 36), (17, 40), (13, 46)])
    boulder(image, 55, 13, 37, 42, 0.24, crack=[(80, 32), (77, 37), (80, 43)])
    # the ledge over the mouth, one long slab
    boulder(image, 13, 24, 70, 30, 0.14, crack=[(62, 40), (59, 43)])
    # the mouth, its far wall lost in the dark, its floor
    for y in range(37, 71):
        for x in range(16, 81):
            t = (y + 0.5 - 71) / 34.0
            reach = 28 * max(0.0, 1 - abs(t) ** 2.6) ** 0.5 + (noise(y // 3, 7) - 0.5) * 2
            far = abs(x + 0.5 - 48)
            if far <= reach:
                key = "n" if y < 62 else "p"
                if far > reach - 2.6 and y < 64:
                    key = "q" if x > 48 else "D"
                dot(image, x, y, key)
    for x in range(20, 77):
        for y in (69, 70, 71):
            if key_at(image, x, y) in "np":
                dot(image, x, y, "D" if noise(x // 3, y) < 0.6 else "d")
    # what the water left in a thousand years: teeth along the lip, two stumps on the floor
    for x, long, wide in ((27, 6, 3), (32, 9, 3), (38, 5, 2), (43, 12, 4), (50, 6, 3), (55, 10, 3), (61, 5, 2), (66, 8, 3)):
        top = next(y for y in range(30, 60) if key_at(image, x + 1, y) in "npDq")
        for row in range(long):
            left = max(1, round(wide * (1 - row / long)))
            for col in range(left):
                dot(image, x + (wide - left) // 2 + col, top + row, "E" if col == 0 and row < long - 2 else "F" if col < left - 1 or left == 1 else "a")
    for x, y, tall in ((25, 68, 6), (69, 68, 8)):
        for row in range(tall):
            half = 1 + row // 3
            for col in range(-half, half + 1):
                dot(image, x + col, y - tall + row, "F" if col < 0 else "a" if col < half else "d")
    # two bats, folded, that see whoever comes in
    for x, y in ((37, 47), (62, 49)):
        stamp(image, ("i.i", "iii", "ypy", ".i."), x, y)
    # the drip off the longest tooth, and the thread it runs out by
    for y, key in ((53, "c"), (57, "C"), (58, "c"), (63, "l")):
        dot(image, 45, y, key)
    for x, y, wide in ((42, 66, 7), (43, 67, 5), (44, 68, 3), (44, 69, 3), (45, 70, 2), (45, 71, 2)):
        rect(image, x, y, wide, 1, "u")
        dot(image, x + 1, y, "c" if y == 66 else "9")
    # the boulders at each side of the mouth, and the rubble that joins them, all on one line
    boulder(image, 1, 46, 20, 25, 0.22, crack=[(8, 60), (10, 64)])
    boulder(image, 76, 48, 19, 23, 0.22)
    boulder(image, 17, 61, 9, 10, 0.24)
    boulder(image, 71, 62, 9, 9, 0.24)
    # the sharp little holes of the dogtooth, on what the sun lights
    for x, y in ((36, 7), (43, 10), (51, 7), (57, 11), (17, 20), (23, 24), (68, 18), (75, 22), (27, 28), (39, 30), (58, 28), (69, 30)):
        if key_at(image, x, y) == "E":
            rect(image, x, y, 2, 1, "a")
            dot(image, x, y + 1, "F")
    # what grows where a little earth stays
    for x, y, rows in (
        (28, 20, (".G..g.", "GgG.Ge", ".eGGe.", "..ee..")), (64, 10, (".g.G..", "GeGgG.", ".GeGe.", "..e...")),
        (20, 23, ("G.g", "eGe", ".e.")), (77, 11, ("g.G", "GeG", ".e.")),
    ):
        stamp(image, rows, x, y)
    for x, y, long in ((22, 34, 7), (25, 34, 4), (73, 33, 8), (70, 34, 5)):
        for row in range(long):
            dot(image, x + (row // 3) % 2, y + row, "e" if row % 3 else "G")
    stamp(image, (".g...G", "gGgeG.", "GeGGeG"), 0, 69)
    stamp(image, ("G..g..", "eG.GgG", "GeGeGe"), 89, 69)
    return outline(image, "n")


def suelo_cueva():
    """The cave's floor, three tiles by three: damp stone worn smooth, dark at the back, with the thread of water
    out of the mouth and the hollow it fills."""
    image = canvas(48, 48)
    for y in range(48):
        for x in range(48):
            aside, down = abs(x + 0.5 - 24) / 23.5, max(0.0, y - 20) / 27.0
            if (aside ** 4 + down ** 4) ** 0.25 > 0.99 - soft_noise(x, y, 5, 31) * 0.15:
                continue
            tone = soft_noise(x, y, 8, 12) * 0.8 + (0.42 if y < 6 else 0.22 if y < 14 else 0.0)
            dot(image, x, y, "D" if tone > 0.94 else "d" if tone > 0.56 else "a")
    # the joints of the rock
    for points in (((2, 17), (13, 14), (20, 17), (31, 12), (46, 15)), ((9, 46), (12, 34), (7, 24), (13, 14)), ((31, 12), (37, 24), (34, 37), (39, 46)), ((12, 34), (22, 38), (34, 37))):
        for (x0, y0), (x1, y1) in zip(points, points[1:]):
            for i in range(17):
                x, y = round(x0 + (x1 - x0) * i / 16), round(y0 + (y1 - y0) * i / 16)
                if key_at(image, x, y) != ".":
                    dot(image, x, y, "D")
                    if key_at(image, x, y + 1) in "ad":
                        dot(image, x, y + 1, "F" if y > 17 else "a")
    # the thread of water, and the hollow where a cup fits
    for y in range(20):
        x = 21 + round(math.sin(y / 3.1) * 1.4 + y / 9)
        rect(image, x - 1, y, 4, 1, "D")
        rect(image, x, y, 2, 1, "u")
        if y % 5 < 2:
            dot(image, x, y, "9")
    ellipse(image, 24, 27, 10, 6, "D")
    ellipse(image, 24, 27.5, 8.6, 4.8, "u")
    ellipse(image, 23, 28, 6.4, 3.2, "8")
    for x, y, wide, key in ((19, 26, 4, "9"), (24, 29, 5, "9"), (20, 27, 2, "c"), (27, 30, 2, "c")):
        rect(image, x, y, wide, 1, key)
    return image


PINE_POST = ("p", "b", "6", "t")
RUST_POST = ("p", "b", "B", "3")


def pozo_faro():
    """The lighthouse's well: up, down and broken, and the bucket on its way: over the water and going under."""
    sheet = canvas(240, 60)
    for index, look in enumerate(("up", "down", "broken", "hangs", "dips")):
        over(sheet, _well(look, STONE, ("K", "M"), PINE_POST, 4), index * 48, 0)
    return sheet


def pozo_oxidado():
    """The village's old well: its frame gone to rust at the straps, its water green, moss down its stones."""
    return _well("broken", OLD_STONE, ("v", "e"), RUST_POST, 9, rusty=True, moss=True)


PINCER = ("oy.oo", "oo.oo", "ooooB", ".ooB.")


def _burrow(image, x, y, wide, tall, lip, dark):
    """The mouth of a burrow in a slope: a rounded hole under a lip, the sand carried out before it."""
    for row in range(tall):
        t = 1 - (row + 0.5) / tall
        half = wide / 2 * math.sqrt(max(0.0, 1 - t * t * 0.9))
        for col in range(wide):
            if abs(col + 0.5 - wide / 2) <= half:
                dot(image, x + col, y + row, "n")
        if row < tall - 1:
            dot(image, round(x + wide / 2 - half) - 1, y + row, lip)
            dot(image, round(x + wide / 2 + half), y + row, dark)
    top = [col for col in range(wide) if key_at(image, x + col, y) == "n"]
    for col in top:
        dot(image, x + col, y - 1, lip)


def crab_nest():
    """The land crabs' nest: a low heap of dug sand with three burrows. Quiet, eyes out, a crab climbing out
    with both pincers up, kicked in."""
    sheet = canvas(112, 20)
    for index in range(4):
        image = canvas(28, 20)
        kicked = index == 3
        for x in range(1, 27):
            t = (x + 0.5 - 14.5) / 12.8
            if kicked:
                height = 5.2 * max(0.0, 1 - t * t) ** 0.6 + (soft_noise(x, 0, 4, 21) - 0.5) * 4
            else:
                height = 12.4 * max(0.0, 1 - abs(t) ** 2.4) ** 0.8 + (soft_noise(x, 0, 4, 11) - 0.5) * 2.4
            top = 18 - max(1, round(height))
            for y in range(top, 19):
                deep, side = y - top, t + (y - 12) * 0.05
                tone = soft_noise(x, y * 1.3, 4, 5)
                if deep == 0:
                    key = "T" if t < 0.35 else "t"
                elif side < -0.15 and deep < 5:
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
            _burrow(image, 5, 11, 9, 6, "T", "B")
            _burrow(image, 19, 13, 5, 4, "T", "B")
            _burrow(image, 17, 8, 4, 3, "T", "B")
            # the sand they carried out, in balls
            stamp(image, ("TttT5T", ".5T55."), 6, 17)
            for x, y in ((15, 15), (17, 17), (24, 16)):
                stamp(image, ("T6", "6B"), x, y)
        if index in (1, 2):
            stamp(image, ("w.w", "a.a"), 20, 14)
            stamp(image, ("w.w",), 17, 9)
        if index == 1:
            stamp(image, ("ww.ww", "wk.wk", "a...a", "a...a"), 7, 12)
        outline(image, "k")
        if index == 2:
            crab = canvas(28, 20)
            for x0, x1 in ((5, 4), (13, 14)):
                line(crab, x0, 12, x1, 8, "r")
                line(crab, x0 + 1, 12, x1 + 1, 8, "R" if x0 < 9 else "r")
            stamp(crab, PINCER, 1, 3)
            stamp(crab, tuple(row[::-1] for row in PINCER), 14, 3)
            stamp(crab, ("ww..ww", "wk..wk", ".r..r."), 7, 7)
            stamp(crab, (".RRRRRr.", "RRmmRRrr", "RRmRRrrr", ".RRRrrr."), 6, 10)
            over(image, outline(crab, "k"))
            stamp(image, ("nnnnnnnn",), 6, 15)
            stamp(image, ("TttT5T", ".5T55."), 6, 17)
        over(sheet, image, index * 28, 0)
    return sheet


# name -> (the folder under fixes/, the painter)
THINGS = {paint.__name__: ("structures", paint) for paint in (
    car, parada, valla, antena, faro_muerto, palo_de_los_nombres, planta_electrica, comite_post, pozo_faro, pozo_oxidado,
    colonia_de_aves, cueva_radio, cueva_caliza, cangrejal, escondite, red_fantasma, boda_arco, boda_mesa, boda_radio, cola_lista, animo_places, ahogado)}
# What lies in the ground has no line round it: the ground ends where it begins.
THINGS.update({paint.__name__: ("terrain", paint) for paint in (
    piscina, cantera, pocetas, turtle_nest, tide_pool, tide_chamber, trocha, suelo_cueva)})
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
