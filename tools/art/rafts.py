"""Paints the raft and what floats like it (la-balsa-de-verdad, docs/ART_RULES.md): the hero object of the
game, a home-made balsa of truck inner tubes, oil drums, planks and a house door lashed under two poles.

A deck is seen from above with its near side toward the viewer, its bow north, the way it sails. The deck
the rules know is 64x32 px (4x2 tiles); it lies in the middle of every frame, and the picture reaches past
it: a few px north, so a swimmer's head still shows there, 10 px to the sides and 16 px south, where the
drums stand. Light from the top left. Colours are the letters of paint.KEYS. The pictures go whole in
fixes/structures/ and structures.py copies them; the same run always gives the same bytes. No packs,
standard library only.

Usage: python -I tools/art/rafts.py [names] [--out tools/art/fixes]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import canvas, dot, key_at, line, noise, outline, over, rect, stamp  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
OUT = HERE / "fixes"

# Ramps, dark to light: seam, shade, body, light, edge.
PINE = "bB6tT"
DRIFT = "b3654"
GREY = "DaFEW"
BROWN = "pbB6t"
SEA_BLUE = "78 9zC".replace(" ", "")
TURQUOISE = "uNXxx"
RUBBER = "nqDds"
RED_RUBBER = "npb32"
BLUE_RUBBER = "niUlC"
BLUE_DRUM = "niUlC"
RUST_DRUM = "pb3ot"

# --- materials ------------------------------------------------------------------------------------

def plank(image, x, y, width, length, ramp, salt, thick=3, nails=()):
    """A deck plank running north to south: lit along its west edge, a dark seam on its east one, a few
    long strokes of grain, and `thick` rows of its sawn end facing the viewer."""
    seam, shade, body, light, edge = ramp
    rect(image, x, y, width, length, body)
    for col in range(1, width - 1):
        at = y - int(noise(col, salt) * 9)
        turn = 0
        while at < y + length:
            tone = noise(col, turn, salt + 1)
            run = 4 + int(noise(col, turn, salt + 2) * 9)
            key = shade if tone < 0.24 else light if tone > 0.80 else None
            if key:
                line(image, x + col, max(y, at), x + col, min(y + length, at + run) - 1, key)
            at += run + 2
            turn += 1
    line(image, x, y, x, y + length - 1, light)
    line(image, x + width - 1, y, x + width - 1, y + length - 1, seam)
    line(image, x, y, x + width - 2, y, edge)
    for row in range(thick):
        for col in range(width):
            key = (light, shade, seam)[min(row, 2)]
            if row == 0 and col in (width // 3, width - 3):
                key = body
            if col == width - 1:
                key = seam
            dot(image, x + col, y + length + row, key)
    for at in nails:
        dot(image, x + 2, y + at, seam)
        dot(image, x + width - 3, y + at, seam)


def door(image, x, y, width, length, ramp, thick=3):
    """A house door laid flat, its two panels and its knob still on it."""
    seam, shade, body, light, edge = ramp
    rect(image, x, y, width, length, body)
    line(image, x, y, x + width - 1, y, edge)
    line(image, x, y, x, y + length - 1, light)
    line(image, x + width - 1, y, x + width - 1, y + length - 1, seam)
    tall = (length - 9) // 2
    for top in (y + 3, y + 6 + tall):
        rect(image, x + 3, top, width - 7, tall, shade)
        line(image, x + 3, top, x + width - 5, top, seam)
        line(image, x + 3, top, x + 3, top + tall - 1, seam)
        line(image, x + 4, top + tall - 1, x + width - 5, top + tall - 1, light)
        line(image, x + width - 5, top + 1, x + width - 5, top + tall - 1, light)
    mid = y + length // 2
    stamp(image, ("tT", "ot"), x + width - 4, mid - 1)
    for row in range(thick):
        rect(image, x, y + length + row, width, 1, shade if row == 0 else seam)


def tube(image, cx, cy, rx, ry, ramp=RUBBER, hole=0.40, flat=False):
    """A truck's inner tube lying flat: a dark ring, its shine a short arc on the north-west shoulder.
    `flat`: it lost its air and lies in folds."""
    seam, shade, body, light, edge = ramp
    middle, half = (1 + hole) / 2, (1 - hole) / 2
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            nx, ny = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            r = math.sqrt(nx * nx + ny * ny)
            if r > 0.99:
                continue
            if r < hole:
                image_clear(image, x, y)
                continue
            u = (r - middle) / half
            up = math.sqrt(max(0.0, 1 - u * u))
            side = (-0.60 * nx - 0.72 * ny) / max(r, 0.01)
            lit = side * u * 0.75 + 0.62 * up + 0.16 * side
            if flat:
                fold = int((math.atan2(ny, nx) + 4) * 4.4) % 3
                lit = lit * 0.6 + (0.0, 0.10, 0.26)[fold]
            key = seam if lit < 0.12 else shade if lit < 0.42 else body if lit < 0.68 else light if lit < 0.86 else edge
            dot(image, x, y, key)


def drum(image, x, y, width, height, ramp, salt=0, rust=0.0):
    """An oil drum on its side, seen along its length: a rim at each end and two pressed ribs."""
    seam, shade, body, light, edge = ramp
    lower = {edge: light, light: body, body: shade, shade: seam, seam: seam}
    for row in range(height):
        share = (row + 0.5) / height
        base = light if share < 0.10 else edge if share < 0.22 else light if share < 0.42 else body if share < 0.68 else shade if share < 0.90 else seam
        for col in range(width):
            if (row == 0 or row == height - 1) and (col == 0 or col == width - 1):
                continue
            key = base
            third = width // 3
            if col in (1, third + 1, width - third, width - 1):
                key = lower[base]
            elif rust and noise(col // 3, row // 2, salt) < rust and base != seam:
                key = "o" if noise(col // 2, row, salt + 1) < 0.3 else "3" if share < 0.6 else "b"
            dot(image, x + col, y + row, key)


def pole(image, x, y, width, ramp="pbB6t"):
    """A round pole lying east to west over the planks."""
    seam, shade, body, light, edge = ramp
    for col in range(width):
        for row, key in enumerate((light, body, shade, seam)):
            if row == 0 and noise(col // 4, x, y) < 0.35:
                key = edge
            elif row == 1 and noise(col // 5, x, y + 1) < 0.25:
                key = shade
            dot(image, x + col, y + row, key)
    for end in (x, x + width - 1):
        stamp(image, ("5", "T", "5", "6"), end, y)


def lashing(image, x, y, wraps=2):
    """Turns of rope round a pole, `wraps` turns wide."""
    for turn in range(wraps):
        for row, key in enumerate("WTT66b"):
            dot(image, x + turn * 3, y + row, key)
            dot(image, x + turn * 3 + 1, y + row, "T" if row in (1, 2) else "6" if row < 5 else "b")
        for row in range(1, 5):
            dot(image, x + turn * 3 + 2, y + row, "b")


def rope(image, points):
    """A rope lying slack along `points`: two strands of light and shade."""
    step = 0
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        count = max(abs(x1 - x0), abs(y1 - y0), 1)
        for i in range(count):
            x, y = round(x0 + (x1 - x0) * i / count), round(y0 + (y1 - y0) * i / count)
            dot(image, x, y, "T" if step % 3 else "W")
            dot(image, x, y + 1, "6" if step % 3 else "h")
            step += 1


COIL = ("..bbbb...", ".bTTTTb..", "bT6666Tb.", "bWbbbb6b.", "bTb66b6b.", "bT6bb66b.", "b6TTTT6bb", ".b6666bT6", "..bbbbb6b")

DOWN = {"t": "6", "6": "B", "B": "b", "b": "p", "5": "6", "T": "5", "1": "T", "3": "b", "w": "C", "C": "s", "s": "a", "a": "d", "d": "D", "D": "q",
        "E": "F", "F": "a", "Y": "e", "x": "Y", "z": "9", "9": "8", "8": "7", "7": "n", "e": "u", "u": "n", "W": "T", "o": "3", "M": "L", "L": "K", "K": "J", "J": "n"}


def shade_under(image, x, y, width, rows, table=DOWN):
    for row in range(rows):
        for col in range(width):
            key = key_at(image, x + col, y + row)
            if key in table:
                dot(image, x + col, y + row, table[key])


def broken_end(image, x, y, width, ramp, salt, down=True, deep=6):
    """The end of a snapped plank from row `y` on: splinters of unlike length, their raw wood light."""
    step = 1 if down else -1
    for col in range(width):
        keep = int(noise(col // 2, salt) * deep)
        for row in range(deep + 4):
            yy = y + step * row
            if row > keep:
                image_clear(image, x + col, yy)
            elif row == keep:
                dot(image, x + col, yy, "T" if col % 2 else "4")


def image_clear(image, x, y):
    if 0 <= x < image.width and 0 <= y < image.height:
        image.set(x, y, (0, 0, 0, 0))


def chips(image, x, y, width, height, salt, share=0.05, table=None):
    """Patches where the paint is gone to the wood."""
    table = table or {"X": "5", "x": "T", "N": "6", "w": "T", "u": "b"}
    for row in range(height):
        for col in range(width):
            if noise((x + col) // 3, (y + row) // 2, salt) < share and noise(col, row, salt + 1) < 0.8:
                key = key_at(image, x + col, y + row)
                if key in table:
                    dot(image, x + col, y + row, table[key])


def crack(image, points, key="n"):
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        line(image, x0, y0, x1, y1, key)


# --- the raft -------------------------------------------------------------------------------------

# The deck's boards, west to east: x, y, width, length, wood, salt, rows with nails. The door goes between.
BOARDS = (
    (16, 13, 7, 35, DRIFT, 11, (3, 30)), (23, 10, 7, 41, PINE, 12, (6, 33)), (30, 14, 7, 34, GREY, 13, (2, 29)),
    (37, 11, 6, 39, BROWN, 14, (5, 32)), (61, 13, 7, 37, PINE, 15, (3, 30)), (68, 9, 6, 41, SEA_BLUE, 16, (7, 34)),
    (74, 12, 7, 36, DRIFT, 18, (4, 31)))
DOOR = (43, 11, 18, 39)
TUBES = ((15.5, 20), (80.5, 20), (15.5, 41), (80.5, 41))
POLES = (15, 42)
LASHED = (11, 27, 62, 79)


def raft_whole():
    image = canvas(96, 64)
    # What floats, under the deck: four tubes past the sides, drums along the near edge.
    for cx, cy in TUBES:
        tube(image, cx, cy, 11.5, 11.5)
    drum(image, 19, 49, 28, 14, BLUE_DRUM)
    drum(image, 49, 49, 28, 14, RUST_DRUM)
    deck = canvas(96, 64)
    for x, y, width, length, ramp, salt, nails in BOARDS:
        plank(deck, x, y, width, length, ramp, salt, nails=nails)
    door(deck, *DOOR, TURQUOISE)
    chips(deck, 44, 40, 16, 9, 3, 0.10)
    over(image, deck)
    shade_under(image, 15, 52, 67, 2)
    stamp(image, COIL, 17, 26)
    # Two poles across, lashed down to the tubes.
    for y in POLES:
        shade_under(image, 15, y + 4, 67, 1)
        pole(image, 7, y, 82, BROWN)
        for x in LASHED:
            lashing(image, x, y - 1)
    return outline(image, "n")


def raft_worn():
    """A board gone, two snapped, the paint going, a tube out of air, a lashing undone. The boards under the
    four riders' feet hold to the end."""
    image = canvas(96, 64)
    for at, (cx, cy) in enumerate(TUBES):
        tube(image, cx + (1 if at == 1 else 0), cy + (2 if at == 1 else 0), 9.5 if at == 1 else 11.5, 8.5 if at == 1 else 11.5, flat=at == 1)
    drum(image, 19, 49, 28, 14, BLUE_DRUM, 5, 0.16)
    drum(image, 49, 50, 28, 13, RUST_DRUM, 6, 0.3)
    deck = canvas(96, 64)
    for at, (x, y, width, length, ramp, salt, nails) in enumerate(BOARDS):
        if at == 1:
            continue
        plank(deck, x, y + (1 if at in (0, 5) else 0), width, length, ramp, salt, nails=nails)
        if at == 0:
            broken_end(deck, x, 34, width, ramp, 4)
            rect_clear(deck, x, 40, width, 14)
        if at == 5:
            broken_end(deck, x, 24, width, ramp, 5, down=False)
    door(deck, *DOOR, TURQUOISE)
    chips(deck, 44, 12, 16, 37, 3, 0.20)
    crack(deck, ((57, 12), (54, 18), (56, 23), (52, 29)))
    over(image, deck)
    shade_under(image, 15, 52, 67, 2)
    for y in POLES:
        shade_under(image, 15, y + 4, 67, 1)
        pole(image, 7, y, 82, BROWN)
        for x in LASHED:
            if (x, y) != (27, 42):
                lashing(image, x, y - 1)
    rope(image, ((28, 46), (26, 49), (28, 53), (25, 56)))
    return outline(image, "n")


def rect_clear(image, x, y, width, height):
    for yy in range(y, y + height):
        for xx in range(x, x + width):
            image_clear(image, xx, yy)


def raft_breaking():
    """Coming apart: the deck in two, the near pole snapped, a drum lost, two tubes flat."""
    image = canvas(96, 64)
    tube(image, 17, 20, 11.5, 11.5)
    tube(image, 80, 24, 9.5, 8, flat=True)
    tube(image, 18, 43, 10.5, 8.5, flat=True)
    drum(image, 17, 50, 28, 13, BLUE_DRUM, 5, 0.3)
    deck = canvas(96, 64)
    for at, (x, y, width, length, ramp, salt, nails) in enumerate(BOARDS):
        if at in (1, 5):
            continue
        low = 4 if at > 3 else 0
        plank(deck, x, y + low, width, length - low, ramp, salt, nails=nails)
        if at == 0:
            broken_end(deck, x, 27, width, ramp, 5, down=False)
        if at == 2:
            broken_end(deck, x, 21, width, ramp, 5, down=False)
        if at == 6:
            broken_end(deck, x, 38, width, ramp, 6)
            rect_clear(deck, x, 44, width, 14)
    slid = canvas(96, 64)
    door(slid, 44, 15, 18, 36, TURQUOISE)
    chips(slid, 45, 15, 16, 34, 8, 0.32)
    crack(slid, ((61, 24), (55, 27), (52, 31), (44, 34)))
    crack(slid, ((55, 27), (56, 34), (53, 40)))
    # The door has slid askew: a row of its rows steps west every so often.
    for yy in range(64):
        for xx in range(96):
            pixel = slid.get(xx, yy)
            if pixel[3]:
                dx = (yy - 15) // 9
                if 0 <= xx - dx < 96:
                    deck.set(xx - dx, yy, pixel)
    over(image, deck)
    shade_under(image, 15, 52, 30, 2)
    pole(image, 8, 15, 34, BROWN)
    pole(image, 41, 18, 46, BROWN)
    for x, y in ((12, 14), (27, 14), (62, 17), (78, 17), (12, 41)):
        lashing(image, x, y)
    pole(image, 8, 42, 26, BROWN)
    broken_end_east(image, 31, 42)
    pole(image, 58, 47, 29, BROWN)
    lashing(image, 76, 46)
    rope(image, ((62, 23), (59, 28), (62, 33), (58, 37)))
    rope(image, ((33, 47), (37, 50), (36, 55), (41, 58)))
    return outline(image, "n")


def broken_end_east(image, x, y):
    for row, keep in enumerate((3, 1, 2, 0)):
        for col in range(5):
            if col >= keep:
                image_clear(image, x + col, y + row)
        dot(image, x + keep, y + row, "4")


# --- the site -------------------------------------------------------------------------------------

STAKE = (".5T6.", ".t6B.", ".t6B.", ".t6B.", ".t6B.", ".t6B.", ".t6B.", ".t6B.", ".6Bb.", ".6Bb.", "..b..")


def stakes(image, rag=True):
    """Four stakes and the line stretched round them: this much raft."""
    corners = ((8, 10), (84, 9), (6, 47), (85, 46))
    middle = [(x + 2, y + 3) for x, y in corners]
    for a, b in ((0, 1), (0, 2), (1, 3), (2, 3)):
        (x0, y0), (x1, y1) = middle[a], middle[b]
        sag = 2 if a in (0, 2) and b in (1, 3) else 0
        half = ((x0 + x1) // 2, (y0 + y1) // 2 + sag)
        for (ax, ay), (bx, by) in (((x0, y0), half), (half, (x1, y1))):
            count = max(abs(bx - ax), abs(by - ay), 1)
            for i in range(count + 1):
                dot(image, round(ax + (bx - ax) * i / count), round(ay + (by - ay) * i / count), "T" if i % 4 else "6")
    for x, y in corners:
        stamp(image, STAKE, x, y)
        rect(image, x + 1, y + 3, 3, 1, "T")
    if rag:
        stamp(image, ("rRRRr..", "rRRrRRr", ".rrRRrR", "...rr.."), 87, 9)


def site_marked():
    image = canvas(96, 64)
    stakes(image)
    # Two rollers to push it down to the water on, and the first knot of rope.
    for y in (24, 35):
        pole(image, 24, y, 46, BROWN)
    stamp(image, COIL, 42, 26)
    return outline(image, "n")


def lying_plank(image, x, y, width, ramp, salt):
    """A board lying east to west in a pile, its long side facing the viewer."""
    seam, shade, body, light, edge = ramp
    for col in range(width):
        dot(image, x + col, y, edge if noise(col // 5, salt) < 0.5 else light)
        dot(image, x + col, y + 1, light if noise(col // 6, salt + 1) < 0.7 else body)
        dot(image, x + col, y + 2, body if noise(col // 5, salt + 2) < 0.75 else shade)
        dot(image, x + col, y + 3, shade)
        dot(image, x + col, y + 4, seam)
    for row, key in enumerate((edge, "T", "T", "6", seam)):
        dot(image, x, y + row, key)
        dot(image, x + width - 1, y + row, "6" if row < 4 else seam)


def site_materials():
    image = canvas(96, 64)
    stakes(image)
    pile = canvas(96, 64)
    tube(pile, 27, 27, 12.5, 11.5)
    tube(pile, 24, 23, 12.5, 11.5)
    drum(pile, 40, 40, 28, 13, BLUE_DRUM)
    for at, (x, y, width, ramp) in enumerate(((43, 30, 38, BROWN), (45, 25, 34, DRIFT), (42, 20, 37, PINE), (47, 15, 30, SEA_BLUE))):
        outlined = canvas(96, 64)
        lying_plank(outlined, x, y, width, ramp, 31 + at)
        over(pile, outlined)
    stamp(pile, COIL, 26, 41)
    over(image, outline(pile, "n"))
    return outline(image, "n")


def site_half():
    """The floats lashed under their poles, the boards going on from the west."""
    image = canvas(96, 64)
    for cx, cy in TUBES + ((48, 22), (48, 40)):
        tube(image, cx, cy, 11.5, 11.5)
    drum(image, 19, 49, 28, 14, BLUE_DRUM)
    drum(image, 49, 49, 28, 14, RUST_DRUM)
    for x in (29, 64):
        plank(image, x, 12, 5, 37, BROWN, 40 + x)
    for at in (0, 1, 2):
        x, y, width, length, ramp, salt, nails = BOARDS[at]
        plank(image, x, y, width, length, ramp, salt, nails=nails)
    shade_under(image, 16, 52, 21, 2)
    for y in POLES:
        shade_under(image, 15, y + 4, 67, 1)
        pole(image, 7, y, 82, BROWN)
        for x in LASHED:
            lashing(image, x, y - 1)
    return outline(image, "n")


# --- the fittings ---------------------------------------------------------------------------------

def cloth(image, x, y, width, height, ramp, salt, fold=9):
    """Canvas pulled tight between its ties: soft upright folds, the light coming over the west."""
    seam, shade, body, light, edge = ramp
    for row in range(height):
        for col in range(width):
            at = (col + int(noise(col // fold, salt) * 3)) % fold
            key = light if at in (1, 2) else shade if at == fold - 1 else body
            if at == 3 and noise(col // fold, row // 4, salt) < 0.4:
                key = light
            dot(image, x + col, y + row, key)
    line(image, x, y, x + width - 1, y, edge)


def patch(image, x, y, width, height, body, stitch):
    rect(image, x, y, width, height, body)
    for col in range(0, width, 2):
        dot(image, x + col, y, stitch)
        dot(image, x + col + 1, y + height - 1, stitch)
    for row in range(0, height, 2):
        dot(image, x, y + row, stitch)
        dot(image, x + width - 1, y + row + 1, stitch)


def toldo():
    """A tarp tied over four sticks at the bow: it stands behind the deck and over everybody's head."""
    image = canvas(80, 48)
    for x in (6, 28, 50, 71):
        for row in range(17, 47):
            stamp(image, ("t6B",), x, row)
    roof = canvas(80, 48)
    for row in range(12):
        lean = (11 - row) // 4
        for col in range(3 + lean, 77 - lean):
            # The cloth sags between the sticks: a soft fold runs down from each.
            at = abs((col - 7) % 22 - 11)
            key = "w" if at == 10 else "l" if at == 9 and row > 1 else "l" if row == 11 or (row > 8 and at < 4) else "C"
            dot(roof, col, 5 + row, key)
    line(roof, 6, 5, 73, 5, "w")
    # The hem hangs, scalloped, in shade.
    for col in range(74):
        drop = (2, 3, 4, 4, 4, 3, 2)[col % 7]
        for row in range(drop):
            dot(roof, 3 + col, 17 + row, "i" if col % 7 in (0, 6) else "U")
    patch(roof, 17, 7, 11, 8, "T", "6")
    patch(roof, 55, 8, 8, 6, "R", "r")
    for x in (7, 29, 51, 72):
        dot(roof, x, 6, "w")
        stamp(roof, ("T", "T", "6"), x, 15)
    over(image, roof)
    return outline(image, "n")


def fender():
    """A red inner tube hung on the rail in the gap between two black ones."""
    image = canvas(80, 48)
    tube(image, 40, 26, 7.5, 9.5, RED_RUBBER, 0.42)
    line(image, 40, 12, 40, 18, "T")
    line(image, 41, 12, 41, 18, "6")
    stamp(image, ("TW6", "6T6"), 39, 17)
    return outline(image, "n")


def nailing():
    """A new board nailed over the ends of the old ones, four nails to it."""
    image = canvas(80, 48)
    lying_plank(image, 28, 21, 24, "6tT4W", 51)
    for x in (31, 36, 43, 48):
        stamp(image, ("sd", "Dn"), x, 22)
    return outline(image, "p")


def float_drum():
    """An empty steel drum lashed under the stern, in front of the two that were there."""
    image = canvas(80, 48)
    drum(image, 27, 17, 26, 14, "DasCw")
    stamp(image, ("DD", "Dd"), 39, 20)
    for x in (31, 46):
        for row in range(13, 31):
            dot(image, x, row, "T" if row % 3 else "W")
            dot(image, x + 1, row, "6")
            dot(image, x + 2, row, "b")
    return outline(image, "n")


def filler():
    """One tube more, pushed in under the bow: its back shows, patched, behind the boards."""
    image = canvas(80, 48)
    tube(image, 40, 26, 25, 9.5, RUBBER, 0.5)
    patch(image, 24, 19, 6, 4, "o", "3")
    for x in (34, 51):
        lashing(image, x, 15, 1)
        rect(image, x, 20, 2, 4, "6")
    return outline(image, "n")


# --- the sail -------------------------------------------------------------------------------------

YARD = 8


def mast(charred=False):
    """The mast and its lines, in front of the cloth: its foot ends on the frame's bottom row."""
    image = canvas(64, 72)
    wood = "nqDd" if charred else "bB6t"
    for row in range(2, 71):
        stamp(image, (wood[2] + wood[1] + wood[0] if not charred or row > 40 else "qnn",), 31, row)
        if not charred and row % 13 == 4:
            dot(image, 31, row, "t")
    for row in range(YARD - 1, YARD + 5) if not charred else ():
        stamp(image, ("WT6" if row % 2 else "T66",), 31, row)
    rect(image, 28, 68, 9, 3, "B")
    line(image, 28, 68, 36, 68, "t")
    line(image, 28, 70, 36, 70, "b")
    return image


def yard(image, charred=False):
    if charred:
        rect(image, 8, YARD, 40, 3, "q")
        line(image, 8, YARD, 46, YARD, "D")
        return
    pole(image, 7, YARD, 50, "bB6tT")


def lines(image, y0, x_in=0):
    """The sheets: from the cloth's lower corners down to the deck's sides."""
    for x0, x1 in ((9 + x_in, 4), (54 - x_in, 59)):
        steps = 60 - y0
        for i in range(steps):
            dot(image, round(x0 + (x1 - x0) * i / steps), y0 + i, "T" if i % 3 else "6")


def sail_set():
    image = mast()
    return outline(image, "n")


def cloth_set():
    """The blue tarp full of wind, three widths of it, patched where it gave: it bellies over the bow."""
    image = canvas(64, 72)
    top, height = YARD + 3, 29
    for row in range(height):
        share = row / (height - 1)
        puff = math.sin(share * math.pi) * 2.4
        left, right = 10 - round(puff), 54 + round(puff)
        for x in range(left, right):
            across = (x - left) / (right - left)
            foot = top + height - 1 - round(math.sin(across * math.pi) * 4)
            y = top + row
            if y > foot:
                continue
            panel = across * 3 % 1
            key = "C" if panel < 0.07 else "l" if panel < 0.34 + 0.14 * share else "U" if panel < 0.90 else "i"
            if row < 3:
                key = {"C": "l", "l": "U", "U": "i", "i": "i"}[key]
            elif y >= foot - 1:
                key = "C" if y == foot else key
            dot(image, x, y, key)
    patch(image, 13, top + 5, 9, 8, "T", "6")
    patch(image, 43, top + 14, 8, 7, "R", "r")
    patch(image, 16, top + 18, 6, 5, "W", "6")
    yard(image)
    for x in (10, 17, 24, 39, 46, 53):
        stamp(image, ("WT", "T6", "66", "T6", "6b"), x, YARD - 1)
    lines(image, top + height - 3)
    return outline(image, "n")


def cloth_furled():
    image = canvas(64, 72)
    yard(image)
    for x in range(10, 55):
        sag = 2 if (x - 10) % 9 in (3, 4, 5, 6) else 1 if (x - 10) % 9 in (2, 7) else 0
        for row in range(4 + sag):
            key = "C" if row == 0 else "l" if row < 2 + sag // 2 else "U" if row < 3 + sag else "i"
            dot(image, x, YARD + 3 + row, key)
    for x in (11, 20, 29, 38, 47, 54):
        for row in range(8):
            dot(image, x, YARD + row - 1, "W" if row < 3 else "T")
            dot(image, x + 1, YARD + row - 1, "6")
    return outline(image, "n")


def cloth_ripped():
    image = canvas(64, 72)
    for start, width, length, salt in ((10, 7, 19, 1), (18, 4, 9, 2), (24, 5, 14, 3), (37, 4, 7, 4), (42, 6, 22, 5), (49, 5, 13, 6)):
        for col in range(width):
            tail = length - int(noise(col, salt) * 6) - abs(col - width // 2)
            for row in range(tail):
                sway = round(math.sin(row / 5 + salt) * 1.4 * row / 14)
                key = "l" if col == 0 else "i" if col == width - 1 or row > tail - 3 else "U"
                dot(image, start + col + sway, YARD + 3 + row, key)
    yard(image)
    for x in (10, 24, 44, 53):
        stamp(image, ("WT", "T6", "66", "T6"), x, YARD - 1)
    return outline(image, "n")


def cloth_burnt():
    image = canvas(64, 72)
    for start, width, length, salt in ((10, 5, 9, 1), (20, 3, 6, 2), (25, 5, 11, 3), (38, 6, 8, 4)):
        for col in range(width):
            tail = length - int(noise(col, salt, 9) * 5)
            for row in range(tail):
                key = "q" if (col + row) % 3 else "n"
                if row == tail - 1:
                    key = "o" if col % 3 == 1 else "D"
                dot(image, start + col, YARD + 3 + row, key)
    yard(image, True)
    return outline(image, "n")


# --- the cajón ------------------------------------------------------------------------------------

def locker(look):
    """A chest of boards with rope handles: shut, ajar over what is in it, or thrown open and heaped."""
    image = canvas(24, 24)
    x, y, width = 2, 12, 20
    for row, key in enumerate("t66Bb" "t66Bp"):
        rect(image, x, y + row, width, 1, key)
    for col, tone in ((7, "b"), (14, "b")):
        dot(image, x + col, y + 2, tone)
        dot(image, x + col - 3, y + 7, tone)
    for left in (x + 1, x + width - 4):
        rect(image, left, y, 3, 10, "d")
        line(image, left, y, left, y + 9, "s")
        dot(image, left + 1, y + 2, "n")
        dot(image, left + 1, y + 7, "n")
    if look == "empty":
        for row, key in enumerate("5tt6B"):
            rect(image, x - 1 if row else x, y - 5 + row, width + 2 if row else width, 1, key)
        line(image, x + 7, y - 4, x + 7, y - 2, "6")
        line(image, x + 14, y - 4, x + 14, y - 2, "6")
        stamp(image, ("ss", "sD", "dD"), x + 9, y - 1)
    else:
        # The lid stands open behind: its dark lining, then its top edge.
        lid = y - 7 if look == "stocked" else y - 10
        rect(image, x, lid, width, y - lid, "p")
        rect(image, x, lid, width, 1, "t")
        rect(image, x, lid + 1, width, 1, "6")
        for row in range(lid + 3, y, 3):
            rect(image, x + 1, row, width - 2, 1, "b")
        for left in (x + 1, x + width - 4):
            rect(image, left, lid, 3, y - lid, "D")
            line(image, left, lid, left, lid + 1, "s")
        rect(image, x + 1, y - 2, width - 2, 2, "n")
        if look == "stocked":
            stamp(image, ("..33.....CC.", ".3223...CwCs", ".2333b.GCCCs", "3333bbGGeCss"), x + 4, y - 4)
        else:
            stamp(image, ("......w..........", "..33..CC....GGe..", ".3223.CsC..GGGGe.", ".2333bCCsooGgGGee", "33333bCsCoyoGGGee", "3333bbCCsooooGGee"), x + 2, y - 6)
    return outline(image, "p")


# --- other people's rafts -------------------------------------------------------------------------

WHITE_DOOR = "dsCw1"
BLUE_PAINT = "78 9 l C".replace(" ", "")


def son_raft():
    """The blue raft of Ramón's son: six inner tubes painted blue, a house door for a deck, every lashing
    crossed and tight, and something nailed to the door."""
    image = canvas(96, 64)
    for cx, cy in ((17, 20), (80, 20), (17, 42), (80, 42), (35, 50), (62, 50)):
        tube(image, cx, cy, 12, 11.5, BLUE_RUBBER)
    deck = canvas(96, 64)
    for x, y, width, length, ramp, salt in ((16, 12, 6, 36, BLUE_PAINT, 61), (22, 10, 7, 40, PINE, 62), (68, 10, 6, 40, BLUE_PAINT, 63), (74, 12, 7, 36, PINE, 64)):
        plank(deck, x, y, width, length, ramp, salt, nails=(3, length - 5))
    door(deck, 30, 8, 37, 43, WHITE_DOOR)
    # The door is a wide one, two leaves: a dark line down the middle.
    line(deck, 48, 9, 48, 50, "a")
    line(deck, 49, 9, 49, 50, "w")
    over(image, deck)
    shade_under(image, 15, 54, 67, 1)
    for y in POLES:
        shade_under(image, 15, y + 4, 67, 1)
        pole(image, 7, y, 82, BROWN)
        for x in (10, 25, 46, 67, 80):
            lashing(image, x, y - 1)
            # Crossed over itself: whoever tied it knew how.
            stamp(image, ("W..W", ".TT.", ".TT.", "W..W"), x + 1, y)
    # The photo, a nail through it, one corner curled.
    stamp(image, ("...d...", "1111114", "1zzzzz4", "1z2z2z4", "1b3B3b4", "1eeeee4", "444444."), 54, 23)
    return outline(image, "n")


def empty_raft(marked=False):
    """Somebody else's raft, with nobody on it: a sheet of plywood over two drums and tubes, the stump of a
    mast with a rag still on it, a shoe and a water jug. `marked`: a patrol sprayed its orange cross on it."""
    image = canvas(96, 64)
    tube(image, 20, 19, 12, 11.5)
    tube(image, 75, 20, 12, 11.5)
    tube(image, 48, 17, 12, 10, flat=True)
    drum(image, 15, 46, 30, 14, "npr3t", 7, 0.25)
    drum(image, 53, 47, 28, 13, "DasCw", 9, 0.22)
    deck = canvas(96, 64)
    plank(deck, 15, 13, 7, 35, GREY, 71, nails=(3, 29))
    plank(deck, 22, 11, 6, 38, DRIFT, 72, nails=(4, 31))
    plank(deck, 70, 10, 6, 39, GREY, 73, nails=(4, 31))
    plank(deck, 76, 14, 7, 34, DRIFT, 74, nails=(3, 28))
    broken_end(deck, 76, 40, 7, DRIFT, 75)
    rect_clear(deck, 76, 47, 7, 10)
    # The plywood: one pale sheet, its corner lifting, the sea's stains on it.
    rect(deck, 29, 12, 40, 36, "5")
    for row in range(36):
        for col in range(40):
            wave = noise((col + row * 5) // 13, row, 76)
            if wave > 0.86:
                dot(deck, 29 + col, 12 + row, "4")
            elif wave < 0.12:
                dot(deck, 29 + col, 12 + row, "t")
    line(deck, 29, 12, 68, 12, "W")
    line(deck, 29, 12, 29, 47, "4")
    line(deck, 68, 13, 68, 47, "6")
    rect(deck, 29, 48, 40, 1, "6")
    rect(deck, 29, 49, 40, 2, "b")
    for x, y in ((32, 15), (65, 15), (32, 44), (65, 44), (48, 15), (48, 44)):
        dot(deck, x, y, "D")
    stamp(deck, ("..4W", ".6WW", "6bpp", "bpp."), 65, 45)
    over(image, deck)
    if marked:
        for i in range(27):
            for wide in range(4):
                dot(image, 35 + i + wide, 17 + i, "o")
                dot(image, 62 - i + wide, 17 + i, "o")
        for x, y, long in ((36, 21, 4), (60, 43, 4), (38, 43, 5), (62, 20, 3)):
            line(image, x, y, x, y + long, "o")
    shade_under(image, 14, 52, 70, 1)
    pole(image, 8, 15, 21, BROWN)
    pole(image, 70, 15, 18, BROWN)
    pole(image, 8, 41, 21, BROWN)
    for x, y in ((12, 14), (22, 14), (79, 14), (12, 40), (22, 40)):
        lashing(image, x, y)
    rope(image, ((29, 43), (34, 47), (33, 51), (38, 55)))
    if not marked:
        stamp(image, ("rrRRr.", "rwrrRR", ".pppww"), 36, 38)
        stamp(image, (".CC..", ".ss..", "CwCs.", "CwCsa", "CzCsa", "9zz9a", "9zz9a", ".999."), 57, 30)
    # The stump of the mast at the bow, its rag gone stiff with salt.
    for row in range(16):
        stamp(image, ("t6Bb",), 47 + (1 if row < 7 else 0), 2 + row)
    stamp(image, ("4.T.", "TT6T"), 48, 1)
    stamp(image, (".wCw....", "CwwCCw..", "sCCwCCw.", ".sCCCwCC", "..sCsCs.", "...s.s.."), 51, 3)
    lying_plank(image, 41, 15, 17, BROWN, 77)
    stamp(image, ("WT", "T6", "66", "6b"), 45, 15)
    stamp(image, ("WT", "T6", "66", "6b"), 52, 15)
    return outline(image, "n")


def sea_bicycle():
    """A Chinese bicycle bolted on two blue drums, paddles of flattened tin on its back wheel. The chain is
    nowhere to be found."""
    image = canvas(72, 56)
    drum(image, 3, 40, 31, 15, BLUE_DRUM, 81, 0.10)
    drum(image, 38, 40, 31, 15, BLUE_DRUM, 82, 0.14)
    for x in (9, 26, 44, 61):
        for row in range(38, 55):
            dot(image, x, row, "T" if row % 3 else "W")
            dot(image, x + 1, row, "6")
    lying_plank(image, 2, 36, 68, PINE, 83)
    lying_plank(image, 6, 33, 60, DRIFT, 84)
    bike = canvas(72, 56)
    wheels = ((20, 25), (52, 25))
    for at, (cx, cy) in enumerate(wheels):
        for y in range(cy - 11, cy + 12):
            for x in range(cx - 11, cx + 12):
                r = math.hypot(x - cx, y - cy)
                if 8.2 < r <= 10.4:
                    dot(bike, x, y, "d" if x < cx and y < cy else "D" if x < cx or y < cy else "q")
                elif 7.2 < r <= 8.2:
                    dot(bike, x, y, "s")
                elif r < 7.2 and ((x - cx) == 0 or (y - cy) == 0 or abs(x - cx) == abs(y - cy)):
                    dot(bike, x, y, "a")
        stamp(bike, (".C.", "CsD", ".D."), cx - 1, cy - 1)
    # The paddles: tins cut open and bolted round the back wheel.
    for x, y in ((8, 23), (18, 11), (30, 23), (10, 14), (28, 14)):
        stamp(bike, ("sCC", "asC", "Das"), x, y)
    # Frame, lit from above: seat post, two tubes to the head, the forks.
    for x0, y0, x1, y1 in ((20, 24, 28, 13), (28, 13, 47, 13), (34, 26, 46, 15), (29, 13, 34, 26), (20, 25, 34, 26), (47, 11, 52, 24)):
        line(bike, x0, y0, x1, y1, "R")
        line(bike, x0, y0 + 1, x1, y1 + 1, "r")
    stamp(bike, ("ppppppp.", "bppppppp", ".ppppp.."), 24, 8)
    line(bike, 28, 10, 28, 13, "s")
    for x0, y0, x1, y1 in ((47, 11, 46, 6), (46, 6, 52, 5), (52, 5, 54, 7)):
        line(bike, x0, y0, x1, y1, "s")
    stamp(bike, ("pp", "bp"), 53, 6)
    stamp(bike, (".ss.", "sddD", "sdqD", ".DD."), 32, 24)
    line(bike, 34, 27, 37, 31, "s")
    stamp(bike, ("ppp",), 36, 31)
    # A milk crate behind the saddle.
    stamp(bike, ("oooooooooo", "o3o3o3o3oo", "3o3o3o3o3o", "o3o3o3o3o3", "3333333333"), 11, 9)
    over(image, outline(bike, "n"))
    # A stick with a cloth for a flag.
    for row in range(30):
        stamp(image, ("t6B",), 63, 5 + row)
    stamp(image, ("CwwCCwww.", "CwwwCCwww", "sCwwwCCw.", "CwwwCCwww", "sCCwwsC..", ".sss....."), 54, 5)
    return outline(image, "n")


SHEETS = {
    "structures/raft": (raft_whole, raft_worn, raft_breaking),
    "structures/raft_site": (site_marked, site_materials, site_half),
    "structures/raft_fittings": (toldo, fender, nailing, float_drum, filler),
    "structures/raft_sail": (sail_set, sail_set, sail_set, lambda: outline(mast(True), "n"), cloth_set, cloth_furled, cloth_ripped, cloth_burnt),
    "structures/raft_locker": (lambda: locker("empty"), lambda: locker("stocked"), lambda: locker("full")),
    "structures/balsa_del_hijo": (son_raft,),
    "structures/balsa_vacia": (empty_raft,),
    "structures/balsa_marcada": (lambda: empty_raft(True),),
    "structures/ciclo_balsa": (sea_bicycle,),
}


def row_of(frames):
    """Pictures of one size side by side, the way the game's sheets hold frames."""
    made = [frame() for frame in frames]
    sheet = png.blank(sum(image.width for image in made), made[0].height)
    x = 0
    for image in made:
        over(sheet, image, x, 0)
        x += image.width
    return sheet


def painter(sheets, name, doc, argv=None):
    """The command line of a painter: writes the sheets of `sheets`, or only the ones asked for."""
    parser = argparse.ArgumentParser(description=doc.split("\n")[0])
    parser.add_argument("names", nargs="*", default=[])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    for sheet, frames in sheets.items():
        if args.names and sheet.split("/")[1] not in args.names:
            continue
        path = pathlib.Path(args.out) / (sheet + ".png")
        path.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(path, row_of(frames))
        print(f"{name}: {sheet}")
    return 0


if __name__ == "__main__":
    sys.exit(painter(SHEETS, "rafts.py", __doc__))
