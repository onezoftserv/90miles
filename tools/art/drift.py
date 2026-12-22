"""Paints what a raft meets adrift on the crossing (lo-que-faltaba), each as big as the people who reach
for it: the castaway in his inner tube, the tangled turtle, the dolphins and the mats of sargassum.

The turtle and the dolphins are the first frames of the creatures' own sheets, so what swims beside the
raft is what swims off a beach: run this again when one of those is redrawn. The castaway is the players' own body with a head of the tracked parts, set down in a truck tube; the
sargassum is two mats of 80x24 with two beats each, fronds over a dark tangle with a few air bladders.
The pictures go in fixes/mood/ and mood.py checks and copies them. The same run always gives the same
bytes. No packs, standard library only.

Usage: python -I tools/art/drift.py [--out tools/art/fixes/mood]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402
from paint import canvas, dot, key_at, noise, outline, over, stamp  # noqa: E402
import palette  # noqa: E402

OUT = pathlib.Path(__file__).resolve().parent / "fixes" / "mood"
PARTS = palette.ART / "characters" / "parts"
CREATURES = palette.ART / "creatures"
CELL = 32
# The body's skin in the middle one of the players' three tones (palette/skin_ramps.png).
SKIN = {"#ffedde": "#d9a066", "#eec39a": "#b57251", "#dca68d": "#8f563b", "#8f563b": "#45283c"}

MAT = (80, 24)
BEATS = 2


def clamp(value, low=0.0, high=1.0):
    return max(low, min(high, value))


def _person(rows):
    """The front of a bearded man in the players' own drawing, his first `rows` rows."""
    out = png.blank(CELL, CELL)
    swap = {png.parse_colour(old): png.parse_colour(new) + (255,) for old, new in SKIN.items()}
    for name in ("body_man", "hair_barba"):
        part = png.read_png(PARTS / f"{name}.png")
        for y in range(rows):
            for x in range(CELL):
                pixel = part.get(x, y)
                if pixel[3]:
                    out.set(x, y, swap.get(pixel[:3], pixel) if name == "body_man" else pixel)
    return out


RAISED_ARM = (
    ".......kk...",
    "......kttk..",
    "......kttk..",
    ".....kt3k...",
    ".....kt3k...",
    "....kt3k....",
    "....kt3k....",
    "...kt3Bk....",
    "..kt3Bk.....",
    ".kt3Bk......",
    ".k33k.......",
)
RAG = (
    ".kkkkk....kk",
    "kCCCCCkkkkCk",
    "kCCsCCCCCCCk",
    "kCsCCCsCCCsk",
    "kCCCCsCCCsCk",
    "kCsCCCCCsCCk",
    "ksCCskksCCsk",
    ".kkkk..kkkk.",
)


def _tube(image, cx, cy, front):
    """A truck tube on the water, seen a little from above: all of it, or only the half nearest."""
    for y in range(image.height):
        for x in range(image.width):
            dx, dy = (x + 0.5 - cx) / 15.0, (y + 0.5 - cy) / 7.5
            hx, hy = (x + 0.5 - cx) / 9.0, (y + 0.5 - cy + 1.5) / 3.6
            if dx * dx + dy * dy > 1 or hx * hx + hy * hy < 1:
                continue
            if front and y + 0.5 < cy - 1.5:
                continue
            lit = -0.55 * dx - 0.75 * dy
            key = "s" if lit > 0.62 else ("a" if lit > 0.42 else ("D" if lit > -0.25 else "q"))
            if hx * hx + hy * hy < 1.5 and dy > 0:
                key = "a" if dx < 0.3 else "D"
            dot(image, x, y, key)


def naufrago():
    """A bearded man up to his chest in a patched tube, waving his shirt at whoever comes."""
    image = canvas(48, 38)
    _tube(image, 20, 29, False)
    outline(image, "k")
    for y in range(26, 31):
        for x in range(12, 28):
            if key_at(image, x, y) in ".k":
                dot(image, x, y, "n")
    person = _person(24)
    # his left arm is up: the one that hangs there goes
    for y in range(19, 24):
        for x in range(20, CELL):
            person.set(x, y, (0, 0, 0, 0))
        dot(person, 20, y, "k")
    over(image, person, 4, 4)
    stamp(image, RAISED_ARM, 23, 14)
    stamp(image, RAG, 32, 7)
    near = canvas(image.width, image.height)
    _tube(near, 20, 29, True)
    stamp(near, ("RRRR", "RrRr", "rrrr"), 27, 31)
    return over(image, near)


def _mat(which, beat):
    """One mat on one beat: clumps of golden weed lying close, each lit from the top left and ragged with
    fronds, the nearer ones over the farther; on the second beat the swell lifts every other clump a pixel."""
    width, height = MAT
    image = canvas(width, height)
    clumps = []
    for at in range(30):
        t = (at + 0.5) / 30
        cx = 6 + t * (width - 12) + 5 * (noise(at, 401 + which) - 0.5)
        reach = 5.6 * math.sin(math.pi * clamp(t)) ** 0.5
        cy = height / 2 - 0.5 + reach * (2 * noise(at, 402 + which) - 1) + 1.5 * math.sin(cx * 0.12 + which * 2)
        clumps.append((cy, cx, 3.0 + 2.2 * noise(at, 403 + which), at))
    clumps.sort()
    weed = canvas(width, height)
    for cy, cx, wide, at in clumps:
        lift = beat if at % 2 else 0
        tall = wide * 0.72
        for y in range(math.floor(cy - tall) - 2, math.ceil(cy + tall) + 2):
            for x in range(math.floor(cx - wide) - 2, math.ceil(cx + wide) + 2):
                nx, ny = (x + 0.5 - cx) / wide, (y + 0.5 - cy) / tall
                far = math.hypot(nx, ny)
                # fronds: rays of the clump, every other one longer than the next
                ray = noise(round((math.atan2(ny, nx) + 4) * 2.4), at, 404)
                if far > 0.72 + 0.5 * ray or not (1 <= x < width - 1 and 1 <= y - lift < height - 3):
                    continue
                light = 0.36 - 0.26 * nx - 0.4 * ny + 0.8 * (noise(x, y, at) - 0.5)
                key = "V" if light < 0.2 else ("b" if light < 0.36 else ("h" if light < 0.66 else ("t" if light < 0.95 else "T")))
                dot(weed, x, y - lift, key)
        if noise(at, 405 + which) < 0.62:
            bx, by = round(cx - wide * 0.2), round(cy - tall * 0.2) - lift
            dot(weed, bx, by, "y")
            dot(weed, bx + 1, by + 1, "y")
            dot(weed, bx + 1, by, "t")
    for y in range(height - 2):
        for x in range(width):
            if weed.alpha(x, y) and not weed.alpha(x, y + 1):
                dot(image, x, y + 1, "7")
                if noise(x // 3, which, beat, 406) < 0.36:
                    dot(image, x, y + 2, "s")
    return over(image, weed)


def sargazo():
    out = canvas(MAT[0] * BEATS * 2, MAT[1])
    for which in range(2):
        for beat in range(BEATS):
            over(out, _mat(which, beat), (which * BEATS + beat) * MAT[0], 0)
    return out


def _creature(name, width):
    """The first frame of a creature's shipped sheet."""
    sheet = png.read_png(CREATURES / f"{name}.png")
    return sheet.crop(0, 0, width, sheet.height)


def tortuga_enredada():
    return _creature("turtle", 32)


def cardumen():
    """The pod that comes to say hello: two of them, one going up and one coming down."""
    return _creature("dolphin_pod", 64)


PICTURES = {"naufrago": naufrago, "tortuga_enredada": tortuga_enredada, "cardumen": cardumen, "sargazo": sargazo}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    args = parser.parse_args(argv)
    args.out.mkdir(parents=True, exist_ok=True)
    for name, painter in PICTURES.items():
        png.write_png(args.out / f"{name}.png", painter())
    print("drift:", ", ".join(PICTURES), "->", args.out)


if __name__ == "__main__":
    main()
