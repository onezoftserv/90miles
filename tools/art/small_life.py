"""Build the small life of an island (la-tierra-viva): what is drawn over the land and its shallows so that
something is always gently alive. Drawn from letters and numbers here, in master palette colours; every
"roll" is a hash of its place, so the same script gives the same bytes.

It writes to <--out> (game/assets/art/life):
- gull_peck.png: 2 frames of 16x16: the shore gull (creatures/seagull.png) bending to the sand, its beak in it.
- butterfly.png: 3 frames of 5x5 a row (wings open, half shut, shut at rest), a row a colour.
- dragonfly.png: 2 frames of 7x5: its wings out and swept.
- passing_bird.png: 3 frames of 9x7: a small white bird high up, flying east, its wings up, level and down.
- foot_ring.png: 4 frames of 14x5 a row: the ring round what stands in water, a thin pile and a thick one: it
  opens, widens, breaks and is gone.
- mud_bubble.png: 3 frames of 5x3: a bubble of the black water comes up, opens and breaks.
- item_sparkle.png: 3 frames of 5x5: a pick-up catches the light.
- cloud_shadow.png: 3 shadows of small clouds, 160x80 each, one flat colour with a hard edge.

`python -I tools/art/small_life.py --check` fails when the tracked files are not what the script gives.
Usage: python -I tools/art/small_life.py [--out game/assets/art/life] [--check]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
import storm  # noqa: E402

DEFAULT_OUT = palette.ART / "life"

GULL_COLOURS = {"#": "#000000", "a": "#cbdbfc", "b": "#ffffff", "c": "#fbf236", "d": "#847e87", "e": "#3f3f74"}
GULL_PECK = [[
    "................ ................",
    "................ ................",
    "................ ................",
    "................ ................",
    "................ ................",
    "................ ................",
    ".....####....... .....###........",
    "...##bbdd##..... ...##bbd##......",
    ".##abdddaaa##... .##abdddaa#.....",
    "#eeebdddaaaaa##. #eeebdddaaa##...",
    ".##eebbaaaa#ab#. .##eebbaaaaaa#..",
    "...##bbaaa##b#b# ...##bbaaaaaab#.",
    ".....#c#c#..#bac ....##c#c###b#b#",
    ".....#c#c#...##c .....#c#c#.#bac#",
    ".....#c#c#...... .....#c#c#..##c.",
    ".....#####...... .....#####....c.",
]]
BUTTERFLY_COLOURS = {"y": "#fbf236", "o": "#d9a066", "k": "#45283c", "p": "#d77bba", "v": "#76428a"}
BUTTERFLY = [
    ["y...y ..... .....",
     "yy.yy .y.y. ..y..",
     ".yky. .yky. .yy..",
     "yo.oy .o.o. .yok.",
     ".o.o. ..... ....."],
    ["p...p ..... .....",
     "pp.pp .p.p. ..p..",
     ".pkp. .pkp. .pp..",
     "pv.vp .v.v. .pvk.",
     ".v.v. ..... ....."],
]
DRAGONFLY = [[
    ".w..w.. .......",
    "..w.w.. ..www..",
    "bbbbbbk bbbbbbk",
    "..w.w.. ..www..",
    ".w..w.. .......",
]]
DRAGONFLY_COLOURS = {"w": "#cbdbfc", "b": "#3f3f74", "k": "#222034"}
BIRD = [[
    "...ww.... ......... .........",
    "...www... ......... .........",
    "....www.. ..wwww... .........",
    "wwwwwwwwk wwwwwwwwk wwwwwwwwk",
    ".aaaaaa.. .aaadda.. .aawwwa..",
    "......... ......... ..www....",
    "......... ......... ..ad.....",
]]
BIRD_COLOURS = {"w": "#ffffff", "a": "#9badb7", "d": "#847e87", "k": "#222034"}
RING = [
    [".............. .............. .............. ..............",
     ".....wwww..... ....wwwwww.... ...ww....ww... ..............",
     "....w....w.... ...w......w... ..p........p.. ..............",
     ".....pppp..... ....pppppp.... ...pp....pp... ..............",
     ".............. .............. .............. .............."],
    ["....wwwwww.... ...wwwwwwww... ..ww......ww.. ..............",
     "...w......w... ..w........w.. .w..........w. ..............",
     "..w........w.. .w..........w. .............. ..............",
     "...p......p... ..p........p.. .p..........p. ..............",
     "....pppppp.... ...pppppppp... ..pp......pp.. .............."],
]
RING_COLOURS = {"w": "#ffffff", "p": "#8fe0f0"}
BUBBLE = [[
    "..... .ggg. g...g",
    "..g.. g...g .....",
    "..... .ddd. d...d",
]]
BUBBLE_COLOURS = {"g": "#847e87", "d": "#595652"}
SPARKLE = [[
    "..... ..w.. .....",
    "..... ..w.. ..w..",
    "..w.. wwcww .wcw.",
    "..... ..w.. ..w..",
    "..... ..w.. .....",
]]
SPARKLE_COLOURS = {"w": "#ffffff", "c": "#ffedde"}

CLOUD_CELL = (160, 80)
CLOUD_COLOUR = "#222034"
## Each cloud: its round lobes as (x, y, radius across, radius down).
CLOUDS = [
    [(44, 46, 34, 20), (80, 34, 40, 25), (118, 44, 32, 18), (84, 54, 48, 14)],
    [(52, 40, 32, 17), (90, 44, 34, 20), (72, 32, 26, 15)],
    [(36, 40, 24, 14), (66, 48, 30, 15), (100, 38, 34, 20), (128, 46, 20, 11)],
]


def cloud_shadows():
    width, height = CLOUD_CELL
    sheet = png.blank(width * len(CLOUDS), height)
    colour = png.parse_colour(CLOUD_COLOUR) + (255,)
    for index, lobes in enumerate(CLOUDS):
        for y in range(height):
            for x in range(width):
                if min(math.hypot((x - cx) / rx, (y - cy) / ry) for cx, cy, rx, ry in lobes) < 1.0:
                    sheet.set(index * width + x, y, colour)
    return sheet


def build():
    """{file name: image} for everything the script draws."""
    return {
        "gull_peck.png": storm._sheet(GULL_PECK, 2, (16, 16), GULL_COLOURS),
        "butterfly.png": storm._sheet(BUTTERFLY, 3, (5, 5), BUTTERFLY_COLOURS),
        "dragonfly.png": storm._sheet(DRAGONFLY, 2, (7, 5), DRAGONFLY_COLOURS),
        "passing_bird.png": storm._sheet(BIRD, 3, (9, 7), BIRD_COLOURS),
        "foot_ring.png": storm._sheet(RING, 4, (14, 5), RING_COLOURS),
        "mud_bubble.png": storm._sheet(BUBBLE, 3, (5, 3), BUBBLE_COLOURS),
        "item_sparkle.png": storm._sheet(SPARKLE, 3, (5, 5), SPARKLE_COLOURS),
        "cloud_shadow.png": cloud_shadows(),
    }


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    out = pathlib.Path(args.out)
    images = build()
    if args.check:
        stale = [name for name, image in images.items() if not (out / name).is_file() or (out / name).read_bytes() != png.encode_png(image)]
        if stale:
            print(f"small_life.py: not what the script gives: {', '.join(stale)}", file=sys.stderr)
            return 1
        print(f"small_life.py: {len(images)} files are the script's")
        return 0
    out.mkdir(parents=True, exist_ok=True)
    for name, image in images.items():
        png.write_png(out / name, image)
    print(f"small_life.py: wrote {len(images)} files to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
