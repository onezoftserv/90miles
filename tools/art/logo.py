#!/usr/bin/env python3
"""Draws the title's logo (a-la-entrada): "90 Millas" in the leaning letters of a Cuban baseball shirt, the
stroke under the word gone to sea with a raft on it.

`title_logo.png` holds the letters at the screen's own pixels, in the master palette with whole alpha:
each letter is built of straight bars and rounds (`GLYPHS`, from the baseline up, before the lean), cut
to whole pixels, filled with the light of the sundown behind it, lit along its top edge and set on a
thick dark side. The stroke under them (`WAVE`) is a wave with its foam. No font and no outside pack.

Usage: python3 -I tools/art/logo.py [--out FOLDER]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import palette  # noqa: E402
import png  # noqa: E402

OUT = palette.ART / "ui"
NAME = "title_logo.png"
SIZE = (320, 82)
# Where the letters stand, how far they lean for each pixel up, and how thick their bars are.
BASE, LEFT, LEAN = 60, 14, 0.18
BAR = 10.0
CORNER = 1.6
SAMPLES = 4

INK = "#222034"
SIDE = ("#663931", "#45283c")
# The letters' fill, from the top of a capital down: a colour and the share of the height it starts at.
LIGHT = (("#ffedde", 0.0), ("#fbf236", 0.34), ("#df7126", 0.72), ("#d95763", 0.93))
GLINT = "#ffffff"
WAVE = {"body": "#2670a8", "lit": "#45a9cf", "foam": "#ffedde"}
# The raft on the wave, past the last letter: its place, and its colours by key.
RAFT_AT = (285, 54)
RAFT = (
    "....k.......",
    "....kC......",
    "....kCC.....",
    "....kCCC....",
    "....kCCCc...",
    "....kCCCcc..",
    "....kCCCcccc",
    "....k.......",
    ".hh.k..h....",
    ".rr.k..b....",
    "wWwWwWwWwWw.",
    ".kk..kk..kk.",
)
RAFT_KEYS = {"k": "#222034", "C": "#ffedde", "c": "#eec39a", "h": "#b57251", "r": "#ac3232", "b": "#639bff", "w": "#8f563b", "W": "#d9a066"}
BAYER = ((0, 8, 2, 10), (12, 4, 14, 6), (3, 11, 1, 9), (15, 7, 13, 5))
CAP = 46.0
# The largest hole between two dark edges that is filled.
HOLE = 12

# A letter: how much room it takes, and its parts. ("bar", x0, y0, x1, y1): a bar between two points.
# ("round", cx, cy, rx, ry, from, to): an ellipse's line, from one angle to another (0 to 360 whole).
GLYPHS = {
    "9": (38, [("round", 17, 31, 12, 10.5, 0, 360), ("round", 9, 28, 20, 24, -78, 12)]),
    "0": (40, [("round", 18, 23, 13, 18.5, 0, 360)]),
    "M": (47, [("bar", 5, 0, 5, 46), ("bar", 7, 42, 21, 15), ("bar", 21, 15, 35, 42), ("bar", 37, 0, 37, 46)]),
    "i": (16, [("bar", 6, 0, 6, 30), ("bar", 6, 36.5, 6, 46)]),
    "l": (16, [("bar", 6, 0, 6, 46)]),
    "a": (36, [("round", 15.5, 15, 10.5, 10.5, 0, 360), ("bar", 27, 0, 27, 30)]),
    "s": (30, [("round", 14, 21.6, 8.6, 6.2, 12, 270), ("round", 14, 9.2, 9.4, 6.2, -168, 90)]),
    " ": (17, []),
}
WORD = "90 Millas"


def _bar(x, y, part):
    """How far inside a square-ended bar the point is (negative outside)."""
    _, x0, y0, x1, y1 = part
    length = math.hypot(x1 - x0, y1 - y0)
    ux, uy = (x1 - x0) / length, (y1 - y0) / length
    along = (x - x0) * ux + (y - y0) * uy
    aside = abs((y - y0) * ux - (x - x0) * uy)
    dx = max(abs(along - length / 2) - length / 2 + CORNER, 0.0)
    dy = max(aside - BAR / 2 + CORNER, 0.0)
    return CORNER - math.hypot(dx, dy)


def _round(x, y, part):
    _, cx, cy, rx, ry, start, end = part
    dx, dy = x - cx, y - cy
    if end - start < 360:
        angle = math.degrees(math.atan2(dy / ry, dx / rx))
        while angle < start:
            angle += 360
        if angle > end:
            return -1.0
    # The distance to an ellipse, near enough for a line this thick: scaled by the way it grows there.
    level = math.hypot(dx / rx, dy / ry)
    if level == 0:
        return -1.0
    grow = math.hypot(dx / (rx * rx), dy / (ry * ry)) / level
    return BAR / 2 - abs(level - 1) / grow


def inside(x, y, parts):
    return any((_bar if part[0] == "bar" else _round)(x, y, part) >= 0 for part in parts)


def letters():
    """The set of pixels the letters cover."""
    covered = set()
    left = LEFT
    for glyph in WORD:
        room, parts = GLYPHS[glyph]
        if parts:
            for py in range(BASE - 52, BASE + 2):
                shift = left + (BASE - py) * LEAN
                for px in range(int(shift) - 4, int(shift) + room + 6):
                    hits = 0
                    for i in range(SAMPLES * SAMPLES):
                        sx = px + (i % SAMPLES + 0.5) / SAMPLES
                        up = BASE - (py + (i // SAMPLES + 0.5) / SAMPLES)
                        hits += inside(sx - left - up * LEAN, up, parts)
                    if hits * 2 >= SAMPLES * SAMPLES:
                        covered.add((px, py))
        left += room
    return covered


def wave():
    """The stroke under the word: (pixel, how deep under its top) for each of its pixels."""
    covered = {}
    first, last = 26, SIZE[0] - 4
    for x in range(first, last):
        along = (x - first) / (last - first)
        # Thin where it starts, full under the raft, a point where it ends, and its top rolls.
        thick = 1.5 + 7.5 * math.sin(min(along * 1.2, 1.0) * math.pi / 2)
        thick *= min((1.0 - along) / 0.14, 1.0) ** 0.7
        top = BASE + 9 + 2.2 * math.sin(along * math.pi * 7) - 3.0 * along
        for y in range(round(top), round(top + thick)):
            covered[(x, y)] = y - round(top)
    return covered


def grown(cells, by):
    """`cells` and every pixel within `by` of them, by the steps of a rounded brush."""
    brush = [(dx, dy) for dx in range(-by, by + 1) for dy in range(-by, by + 1) if dx * dx + dy * dy <= by * by + 1]
    return {(x + dx, y + dy) for x, y in cells for dx, dy in brush}


def holes(cells):
    """The parts of what is not in `cells` that they close off, each a set of pixels."""
    left, right = min(x for x, _ in cells) - 1, max(x for x, _ in cells) + 1
    top, low = min(y for _, y in cells) - 1, max(y for _, y in cells) + 1
    rest = {(x, y) for x in range(left, right + 1) for y in range(top, low + 1)} - cells
    found = []
    while rest:
        hole, edge = set(), [rest.pop()]
        while edge:
            x, y = edge.pop()
            hole.add((x, y))
            for step in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if step in rest:
                    rest.remove(step)
                    edge.append(step)
        if (left, top) not in hole:
            found.append(hole)
    return found


def specks(edged, face):
    """The small holes where two dark edges do not quite meet: the sky would show through them as specks of
    light. The eye of a letter is not one, however small: the letter's own face closes it."""
    eyes = set().union(*holes(face))
    return set().union(*(hole for hole in holes(edged) if len(hole) <= HOLE and not hole & eyes))


def fill_at(x, y):
    share = 1 - (BASE - y) / CAP
    for (one, top), (two, low) in zip(LIGHT, LIGHT[1:]):
        if share < low:
            step = (share - top) / (low - top)
            step = (step - 0.55) / 0.45
            return two if step > 0 and step * 16 > BAYER[y % 4][x % 4] + 0.5 else one
    return LIGHT[-1][0]


def draw():
    image = png.blank(*SIZE)

    def dot(x, y, colour):
        if 0 <= x < SIZE[0] and 0 <= y < SIZE[1]:
            image.set(x, y, png.parse_colour(colour) + (255,))

    face = letters()
    sea = wave()
    raft = {(RAFT_AT[0] + x, RAFT_AT[1] + y): RAFT_KEYS[key] for y, row in enumerate(RAFT) for x, key in enumerate(row) if key != "."}
    side = {}
    for depth in range(4, 0, -1):
        for x, y in face:
            side[(x - depth // 2, y + depth)] = SIDE[0] if depth <= 2 else SIDE[1]
    edged = grown(set(side) | face, 2) | grown(set(sea), 2) | grown(set(raft), 1)
    for x, y in edged | specks(edged, face):
        dot(x, y, INK)
    for (x, y), colour in raft.items():
        dot(x, y, colour)
    for (x, y), depth in sea.items():
        dot(x, y, WAVE["foam"] if depth == 0 else WAVE["lit"] if depth <= 2 else WAVE["body"])
    # The letters stand in front of the wave, their dark edge with them.
    for x, y in grown(set(side) | face, 1):
        dot(x, y, INK)
    for (x, y), colour in side.items():
        dot(x, y, colour)
    for x, y in face:
        lit = (x, y - 1) not in face
        dot(x, y, GLINT if lit else fill_at(x, y))
    return image


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", default=str(OUT))
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    out.mkdir(parents=True, exist_ok=True)
    image = draw()
    strange = {png.colour_hex(c) for c in image.colours()} - {png.colour_hex(c) for c in palette.load_palette()}
    if strange:
        print(f"logo.py: colours not in the master palette: {', '.join(sorted(strange))}", file=sys.stderr)
        return 1
    png.write_png(out / NAME, image)
    print(f"logo.py: wrote {out / NAME}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
