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
RUBBER = "DqDds"
BLUE_RUBBER = "UiUlC"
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
            top, low = max(y, at), min(y + length, at + run) - 1
            if key and low >= top:
                line(image, x + col, top, x + col, low, key)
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
    """A truck's inner tube lying flat: a dark ring, its shine a short arc on the north-west shoulder, its
    shade the rubber's own, with the light the ground throws back along its south-east edge (the ramp's
    first colour). `flat`: it lost its air and lies in folds."""
    bounce, shade, body, light, edge = ramp
    middle, half = (1 + hole) / 2, (1 - hole) / 2

    def far(x, y):
        return math.hypot((x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry)
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            nx, ny, r = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry, far(x, y)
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
            key = shade if lit < 0.40 else body if lit < 0.68 else light if lit < 0.86 else edge
            if side < -0.55 and (far(x + 1, y) > 0.99 or far(x, y + 1) > 0.99):
                key = bounce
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


# A rope's tones: its lit side, its body, its shade, the odd dark strand, the seams, the middle and the foot.
HAWSER = "1EFadqD"
# como-lo-traes: the rope a player finds, ties and carries (items/rope).
SOGA = "4Tt6BpB"


def rope_coil(image, cx, cy, rx=10.4, ry=8.4, turns=3, thick=4, tones=HAWSER):
    """A heavy old rope laid down in a ring, seen from above and a little in front: its turns one inside the
    other with a dark seam between them, the dark of the middle, and `thick` rows of the turns under it."""
    high, body, shade, strand, seam, middle, foot = tones
    band = 0.72 / turns

    def turn(x, y):
        r = math.hypot((x + 0.5) / rx, (y + 0.5) / ry)
        return -1 if r >= 1 else min(turns, int((1 - r) / band))
    for y in range(-math.ceil(ry), math.ceil(ry) + thick + 1):
        for x in range(-math.ceil(rx), math.ceil(rx)):
            here = turn(x, y)
            if here < 0:
                for down in range(1, thick + 1):
                    if turn(x, y - down) >= 0:
                        dot(image, cx + x, cy + y, foot if down == 1 else strand if (x + down) % 4 == 0 else shade)
                        break
                continue
            if here == turns:
                key = middle
            elif turn(x + 1, y) > here or turn(x, y + 1) > here or (turn(x - 1, y) > here and x > 0) or (turn(x, y - 1) > here and y > 0):
                key = seam
            else:
                lit = -(x + 0.5) * 0.7 / rx - (y + 0.5) * 0.9 / ry
                key = high if lit > 0.30 else body if lit > -0.45 else shade
                if (x + y + 40) % 5 == 0:
                    key = {high: body, body: shade, shade: strand}[key]
            dot(image, cx + x, cy + y, key)


DOWN = {"t": "6", "6": "B", "B": "b", "b": "p", "5": "6", "T": "5", "1": "T", "3": "b", "w": "C", "C": "s", "s": "a", "a": "d", "d": "D", "D": "q",
        "E": "F", "F": "a", "Y": "e", "x": "Y", "z": "9", "9": "8", "8": "7", "7": "n", "e": "u", "u": "n", "W": "T", "o": "3", "M": "L", "L": "K", "K": "J", "J": "n"}


def shade_under(image, x, y, width, rows, table=DOWN):
    for row in range(rows):
        for col in range(width):
            key = key_at(image, x + col, y + row)
            if key in table:
                dot(image, x + col, y + row, table[key])


def broken_end(image, x, y, width, salt, down=True, deep=6):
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


def close(image, key="n"):
    """The outer line of a picture whose parts have theirs already: only what is still open gets one."""
    source = image.copy()
    sides = (1, 0), (-1, 0), (0, 1), (0, -1)
    for y in range(image.height):
        for x in range(image.width):
            around = [key_at(source, x + dx, y + dy) for dx, dy in sides]
            if not source.alpha(x, y):
                if any(side not in ".npqk" for side in around):
                    dot(image, x, y, key)
            elif key_at(source, x, y) == "q" and "." in around:
                dot(image, x, y, key)
    return image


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
TUBES = ((15.5, 19), (80.5, 19), (15.5, 42), (80.5, 42))
TUBE = (11.5, 10)
POLES = (15, 42)
LASHED = (11, 27, 62, 79)


def raft_whole():
    image = canvas(96, 64)
    # What floats, under the deck: four tubes past the sides, drums along the near edge.
    for cx, cy in TUBES:
        tube(image, cx, cy, *TUBE)
    drum(image, 19, 49, 28, 14, BLUE_DRUM)
    drum(image, 49, 49, 28, 14, RUST_DRUM)
    deck = canvas(96, 64)
    for x, y, width, length, ramp, salt, nails in BOARDS:
        plank(deck, x, y, width, length, ramp, salt, nails=nails)
    door(deck, *DOOR, TURQUOISE)
    chips(deck, 44, 40, 16, 9, 3, 0.10)
    over(image, deck)
    shade_under(image, 15, 52, 67, 2)
    small = canvas(96, 64)
    rope_coil(small, 23, 28, 6.0, 4.6, 2, 2)
    stamp(small, ("EF.", "FEF", ".aE", "FEa", "Ea."), 24, 34)
    over(image, outline(small, "p"))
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
        tube(image, cx, cy + (2 if at == 1 else 0), *((9.5, 7.5) if at == 1 else TUBE), flat=at == 1)
    drum(image, 19, 49, 28, 14, BLUE_DRUM, 5, 0.16)
    drum(image, 49, 50, 28, 13, RUST_DRUM, 6, 0.3)
    deck = canvas(96, 64)
    for at, (x, y, width, length, ramp, salt, nails) in enumerate(BOARDS):
        if at == 1:
            continue
        plank(deck, x, y + (1 if at in (0, 5) else 0), width, length, ramp, salt, nails=nails)
        if at == 0:
            broken_end(deck, x, 34, width, 4)
            rect_clear(deck, x, 40, width, 14)
        if at == 5:
            broken_end(deck, x, 24, width, 5, down=False)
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
    tube(image, 16, 19, *TUBE)
    tube(image, 80, 24, 9.5, 7.5, flat=True)
    tube(image, 17, 43, 10.5, 7.5, flat=True)
    drum(image, 17, 50, 28, 13, BLUE_DRUM, 5, 0.3)
    deck = canvas(96, 64)
    for at, (x, y, width, length, ramp, salt, nails) in enumerate(BOARDS):
        if at in (1, 5):
            continue
        low = 4 if at > 3 else 0
        plank(deck, x, y + low, width, length - low, ramp, salt, nails=nails)
        if at == 0:
            broken_end(deck, x, 27, width, 5, down=False)
        if at == 2:
            broken_end(deck, x, 21, width, 5, down=False)
        if at == 6:
            broken_end(deck, x, 38, width, 6)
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


# ultima-vuelta: where each thing the raft asks for lies on the site, its middle in the frame: two tubes, six
# sticks of driftwood and three ropes from the south up (RaftPieces has the same places).
SITE_TUBES = ((23, 23), (23, 40))
SITE_WOOD = tuple((55, 43 - 5 * at) for at in range(6))
SITE_ROPES = ((79, 41), (79, 31), (79, 21))
SITE_TUBE = 10.5, 8.0
SITE_COIL = 6.4, 5.2, 2, 3
PLANK_LONG = 34


def scratch_ring(image, cx, cy, rx, ry):
    """A ring scratched in the sand with a stick, not quite closed, and the grains thrown up beside it."""
    steps = int(6.3 * rx)
    for at in range(steps):
        angle = at / steps * math.tau
        if noise(at // 5, int(cx), int(cy)) < 0.10:
            continue
        x, y = round(cx + rx * math.cos(angle) - 0.5), round(cy + ry * math.sin(angle) - 0.5)
        dot(image, x, y, "t")
        if math.sin(angle) > 0.2 and at % 3:
            dot(image, x, y + 1, "T")


def scratch_line(image, x, y, width):
    for col in range(width):
        if noise((x + col) // 6, y, 3) >= 0.12:
            dot(image, x + col, y, "t")
        if col % 4 != 1:
            dot(image, x + col, y + 1, "T")


def site_plan():
    """The raft drawn in the sand, a place for each thing it asks for: it lies flat, with no outline."""
    image = canvas(96, 64)
    for cx, cy in SITE_TUBES:
        scratch_ring(image, cx, cy, *SITE_TUBE)
        scratch_ring(image, cx, cy, 4.0, 3.0)
    for x, y in SITE_WOOD:
        scratch_line(image, x - PLANK_LONG // 2, y + 1, PLANK_LONG)
    for cx, cy in reversed(SITE_ROPES):
        scratch_ring(image, cx, cy + 1, 5.6, 4.6)
    return image


def site_marked():
    """Four stakes and the line round them; the plan and what has been put in lie inside (RaftPieces)."""
    image = canvas(96, 64)
    stakes(image)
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


PIECE = 40, 20


def site_piece(kind, at=0):
    """One thing that has been put in, in the middle of its own small frame."""
    image = canvas(*PIECE)
    if kind == "tube":
        tube(image, 20, 10, *SITE_TUBE)
    elif kind == "rope":
        rope_coil(image, 20, 8, *SITE_COIL, tones=SOGA)
    else:
        ramp = (BROWN, DRIFT, PINE, DRIFT, BROWN, PINE)[at]
        short = (0, 3, 1, 4, 2, 5)[at]
        lying_plank(image, 3 + short // 2, 7, PLANK_LONG - short, ramp, 31 + at)
    return outline(image, "n")


def site_half():
    """The floats lashed under their poles, the boards going on from the west."""
    image = canvas(96, 64)
    for cx, cy in TUBES + ((48, 21), (48, 41)):
        tube(image, cx, cy, *TUBE)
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
    """An old canvas tied by its four corners over sticks at the bow: its top is seen, sagging in the middle,
    and its near edge hangs just over everybody's head."""
    image = canvas(80, 48)
    for x, top in ((13, 4), (64, 4)):
        for row in range(top, 14):
            stamp(image, ("t6b",), x, row)
    for x in (4, 73):
        for row in range(19, 47):
            stamp(image, ("t6B",), x, row)
    tarp = canvas(80, 48)
    left, right = (12, 3), (67, 77)

    def back(share):
        return 7 + round(2.2 * math.sin(share * math.pi))

    def front(share):
        return 21 + round(5.4 * math.sin(share * math.pi))
    for x in range(3, 77):
        for y in range(5, 34):
            # Which row of the cloth this is, back (0) to front (1), on lines that lean out to the near corners.
            down = min(1.0, max(0.0, (y - 7) / 15))
            west, east = left[0] + (left[1] - left[0]) * down, right[0] + (right[1] - right[0]) * down
            if not west <= x < east:
                continue
            share = (x + 0.5 - west) / (east - west)
            top, low = back(share), front(share)
            if y < top:
                continue
            if y <= low:
                deep = (y - top) / max(1, low - top)
                # Pulled tight to its corners, slack in the middle: the far half of the dip faces us.
                sag = math.sin(share * math.pi)
                fold = abs(math.sin(share * 13 + deep * (share - 0.5) * 7))
                key = "W" if deep < 0.45 else "S" if sag > 0.35 else "W"
                if fold < 0.13 and sag < 0.95:
                    key = {"W": "S", "S": "Z"}[key]
                elif fold > 0.97 and deep < 0.7:
                    key = "1"
                if share > 0.86:
                    key = {"1": "W", "W": "S", "S": "Z", "Z": "Z"}[key]
                if y == top:
                    key = "1"
                dot(tarp, x, y, key)
            elif y <= low + 3 + (x // 9) % 2:
                dot(tarp, x, y, "t" if y == low + 1 else "6" if (x * 7) % 9 else "B")
    patch(tarp, 21, 12, 10, 7, "O", "V")
    patch(tarp, 51, 15, 8, 6, "R", "r")
    over(image, outline(tarp, "n"))
    # The corners, tied down with whatever there was.
    for x in (3, 73):
        stamp(image, ("tWT6", "6T6b", "tWT6", "6T6b"), x, 20)
    return close(image)


def fender():
    """An almendrón's old whitewall tyre hung over the side from the pole, its tread outboard."""
    image = canvas(80, 48)
    cx, cy, rx, ry = 39.5, 27, 7.5, 9.5
    for y in range(17, 38):
        for x in range(31, 49):
            u, v = (x + 0.5 - cx) / rx, (y + 0.5 - cy) / ry
            r = math.hypot(u, v)
            if r > 0.985:
                continue
            # The wall of it, a little to the inboard side of the tread.
            wall = math.hypot((x + 0.5 - cx - 1.3) / (rx - 1.6), v / 0.92)
            if wall > 1:
                key = "q" if u < 0.35 and y % 3 == 0 else "D" if u < 0.35 else "q"
            elif wall > 0.84:
                key = "d" if u + v < 0.2 else "q"
            elif wall > 0.64:
                key = "1" if u + v < -0.35 else "E" if u + v < 0.5 else "a"
            elif wall > 0.50:
                key = "D"
            elif wall > 0.40:
                key = "q"
            else:
                key = "n"
            dot(image, x, y, key)
    # The rope: twice round the pole, down through the tyre and back.
    for row in range(16, 24):
        stamp(image, ("T6b" if row % 3 else "W6b",), 41, row)
    stamp(image, ("WTWT", "T6T6", "T6T6", "6b6b", "bpbp"), 41, 11)
    return outline(image, "n")


def nailing():
    """Two new boards nailed over the old ones, no two ends alike: whoever did it was in a hurry."""
    image = canvas(80, 48)
    for x, y, rows in ((27, 13, ("ttttttttttt66tttttttt666..", "66666666666666666666666666", "66BB6666666666666BBBB66666", ".BBBBBBBBBBBBBBBBBBBBBBBB.")),
                       (30, 18, (".tttttttttttttt666tttttt", "666666666B66666666666666", "66666BBBB666666666BB6666", "BBBBBBBBBBBBBBBBBBBBBB.."))):
        board = canvas(80, 48)
        for dy, row in enumerate(rows):
            for dx, key in enumerate(row):
                if key != ".":
                    dot(board, x + dx, y + dy + (1 if y > 15 and dx > 12 else 0), key)
        over(image, outline(board, "p"))
    for x, y in ((29, 14), (30, 15), (50, 14), (32, 19), (50, 20), (51, 21)):
        dot(image, x, y, "p")
    return image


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
    """Somebody else's raft, with nobody on it: planks and half a sheet of plywood over two drums and three
    tubes, the mast snapped off at its foot and lying over the side with its rag, one flip-flop and a jug of
    water. `marked`: a patrol sprayed its orange cross on it."""
    image = canvas(96, 64)
    tube(image, 16, 19, *TUBE)
    tube(image, 80, 19, *TUBE)
    tube(image, 80, 42, 10.5, 8, flat=True)
    drum(image, 15, 47, 28, 14, "pbr3t", 7, 0.25)
    drum(image, 51, 48, 27, 13, "DdasC", 9, 0.22)
    deck = canvas(96, 64)
    boards = ((15, 13, 7, 36, GREY, 71), (22, 11, 7, 39, DRIFT, 72), (29, 14, 6, 35, GREY, 79), (61, 12, 7, 37, DRIFT, 78), (68, 10, 6, 40, GREY, 73), (74, 14, 7, 34, DRIFT, 74))
    for x, y, width, length, ramp, salt in boards:
        plank(deck, x, y, width, length, ramp, salt, nails=(3, length - 5))
    broken_end(deck, 74, 37, 7, 75)
    rect_clear(deck, 74, 45, 7, 12)
    # Half a sheet of plywood that was a white wall, one corner gone.
    ply = canvas(96, 64)
    for row in range(37):
        for col in range(25):
            if col - (row // 2 if row < 14 else 40) > 13 or (row > 31 and col < (row - 31) * 2 - noise(row, 80) * 3):
                continue
            wave = noise((col + 3) // 9, row // 2, 76)
            dot(ply, 36 + col, 12 + row, "E" if wave < 0.16 else "w" if wave > 0.80 else "1")
    for y in range(12, 49):
        for x in range(36, 61):
            if key_at(ply, x, y) == ".":
                continue
            if key_at(ply, x, y - 1) == "." or key_at(ply, x - 1, y) == ".":
                dot(ply, x, y, "w")
            elif key_at(ply, x, y + 1) == ".":
                dot(ply, x, y, "6")
    # Where the paint is off it shows its wood.
    for x, y, rows in ((37, 33, ("66.", "6366", ".66")), (51, 22, (".666", "636.")), (54, 45, ("..666", "66366"))):
        stamp(ply, rows, x, y)
    for x, y in ((38, 14), (38, 40), (58, 43), (58, 30)):
        dot(ply, x, y, "D")
    over(deck, outline(ply, "p"))
    over(image, deck)
    shade_under(image, 14, 52, 68, 1)
    pole(image, 8, 16, 80, BROWN)
    pole(image, 8, 42, 30, BROWN)
    broken_end_east(image, 35, 42)
    for x, y in ((12, 15), (25, 15), (63, 15), (78, 15), (12, 41), (25, 41)):
        lashing(image, x, y)
    if marked:
        # Two strokes of a spray can, the paint running from where it was thickest.
        cross = canvas(96, 64)
        for i in range(26):
            for wide in range(5):
                dot(cross, 34 + i + wide, 21 + i, "o")
                dot(cross, 59 - i + wide, 21 + i, "o")
        for y in range(63):
            for x in range(95):
                if key_at(cross, x, y) == "o" and (key_at(cross, x, y + 1) == "." or key_at(cross, x + 1, y) == "."):
                    dot(cross, x, y, "r")
        for x, long in ((37, 5), (45, 3), (60, 6)):
            for y in range(63, 0, -1):
                if key_at(cross, x, y) != ".":
                    line(cross, x, y, x, y + long, "o")
                    break
        over(image, cross)
    # The foot of the mast, still in its plate, and the length that snapped off it, across the bow.
    foot = canvas(96, 64)
    fx, fy = 26, 23
    rect(foot, fx - 3, fy + 6, 10, 3, "6")
    line(foot, fx - 3, fy + 6, fx + 6, fy + 6, "t")
    line(foot, fx - 3, fy + 8, fx + 6, fy + 8, "b")
    for row, cut in enumerate(("..T.", "4.TB", "T46B", "t66B", "t6BB", "t6Bb", "t6Bb", "t6Bb")):
        stamp(foot, (cut,), fx, fy - 1 + row)
    spar = canvas(96, 64)
    for i in range(38):
        x, y = 50 + i, 9 - round(i * 0.10) + round(i * i * 0.004)
        stamp(spar, ("t", "6", "B", "b"), x, y)
    stamp(spar, ("4", ".", "4", "."), 49, 9)
    stamp(spar, ("5", "T", "5", "6"), 87, 11)
    return finish_empty(image, foot, spar, marked)


def finish_empty(image, foot, spar, marked):
    """The small things on the empty raft, over its cross."""
    rag = canvas(96, 64)
    stamp(rag, ("CwwCwwwC.", "CwCwwwCws", "sCwwCwwCs", ".CwCwwCs.", ".sCwCCws.", "..CwsCs..", "..sC.sC..", "...s..s.."), 66, 11)
    over(image, outline(spar, "p"))
    over(image, outline(rag, "p"))
    over(image, outline(foot, "p"))
    rope(image, ((66, 45), (70, 49), (69, 53), (74, 57)))
    if not marked:
        things = canvas(96, 64)
        stamp(things, (".RRR.", "RRwRR", "RwRwr", "RwRwr", "RRRRr", ".RRr.", ".RRr.", ".Rrr."), 43, 30)
        stamp(things, (".CC..", ".ss..", "CwCs.", "CwCsa", "CzCsa", "9zz9a", "9zz9a", ".999."), 63, 27)
        over(image, outline(things, "p"))
    return close(image)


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
    outline(image, "n")
    # The stick with its flag stands behind the front wheel.
    stick = canvas(72, 56)
    for row in range(27):
        stamp(stick, ("t6B",), 58, 7 + row)
    stamp(stick, ("wwwwCCwwC.", "wwwCCwwwwC", "CwwCwwwwCs", "CwwCwwwCC.", "sCwwwwCCs.", ".sCCws.s.."), 61, 7)
    over(image, outline(stick, "n"))
    bike = canvas(72, 56)
    for cx, cy in ((20, 24), (48, 24)):
        for y in range(cy - 11, cy + 12):
            for x in range(cx - 11, cx + 12):
                r = math.hypot(x - cx, y - cy)
                if 8.5 < r <= 10.4:
                    dot(bike, x, y, "n" if r > 9.5 else "D" if x + y < cx + cy else "q")
                elif 7.5 < r <= 8.5:
                    dot(bike, x, y, "C" if x + y < cx + cy - 4 else "s" if x + y < cx + cy + 4 else "a")
                elif r <= 7.5 and ((x - cx) == 0 or (y - cy) == 0):
                    dot(bike, x, y, "a")
    # The paddles: tins cut open and bolted round the back wheel, one to each spoke.
    paddles = canvas(72, 56)
    for x, y, rows in ((19, 11, ("CCs", "CsD", "sDD")), (19, 34, ("CCs", "CsD", "sDD")), (7, 23, ("CCs", "CsD", "sDD")), (30, 23, ("CCs", "CsD", "sDD"))):
        stamp(paddles, rows, x, y)
    over(bike, outline(paddles, "n"))
    # The frame, lit from above, each tube two px: seat post, top tube, down tube, chain stay, seat stay, fork.
    for x0, y0, x1, y1 in ((20, 23, 27, 13), (27, 13, 43, 13), (31, 25, 43, 15), (27, 13, 31, 25), (20, 24, 31, 25), (43, 10, 48, 23)):
        line(bike, x0, y0, x1, y1, "R")
        line(bike, x0, y0 + 1, x1, y1 + 1, "r")
    for cx, cy in ((20, 24), (48, 24)):
        stamp(bike, ("CC", "sD"), cx, cy)
    stamp(bike, (".sC.", "sddD", "sdqD", ".DD."), 29, 23)
    line(bike, 32, 27, 34, 30, "s")
    stamp(bike, ("ppp",), 33, 31)
    line(bike, 27, 10, 27, 13, "s")
    saddle = canvas(72, 56)
    stamp(saddle, ("BBBB....", "bbbbbbbb", ".bbbb..."), 23, 7)
    for x0, y0, x1, y1 in ((43, 10, 42, 5), (42, 5, 47, 4), (47, 4, 49, 6)):
        line(saddle, x0, y0, x1, y1, "s")
    stamp(saddle, ("pp", "bp"), 48, 5)
    # A milk crate behind the saddle: three slats a side.
    for row, key in enumerate("ooopo3op33p"[:9]):
        rect(saddle, 9, 3 + row, 11, 1, key)
    line(saddle, 9, 3, 9, 11, "t")
    line(saddle, 19, 3, 19, 11, "3")
    over(bike, outline(saddle, "n"))
    over(image, bike)
    return close(image)


SHEETS = {
    "structures/raft": (raft_whole, raft_worn, raft_breaking),
    # With something in it the site is the same fence, and what is in it lies there (raft_site_pieces).
    "structures/raft_site": (site_marked, site_marked, site_half),
    "structures/raft_site_pieces": (lambda: site_piece("tube"), lambda: site_piece("rope"))
    + tuple((lambda at: lambda: site_piece("wood", at))(at) for at in range(6)),
    "structures/raft_fittings": (toldo, fender, nailing, float_drum, filler),
    "structures/raft_sail": (sail_set, sail_set, sail_set, lambda: outline(mast(True), "n"), cloth_set, cloth_furled, cloth_ripped, cloth_burnt),
    "structures/raft_locker": (lambda: locker("empty"), lambda: locker("stocked"), lambda: locker("full")),
    "structures/balsa_del_hijo": (son_raft,),
    "structures/balsa_vacia": (empty_raft,),
    "structures/balsa_marcada": (lambda: empty_raft(True),),
    "structures/ciclo_balsa": (sea_bicycle,),
}

# What lies flat on the ground: terrain.py copies it to decals/.
GROUND = {"terrain/raft_plan": (site_plan,)}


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
    sys.exit(painter({**SHEETS, **GROUND}, "rafts.py", __doc__))
