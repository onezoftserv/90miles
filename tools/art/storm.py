"""Build the storm's moving art (el-tiempo-se-ve-venir): the rain's planes, where a drop lands, what the
wind carries and the edge of a cloud's shadow. Drawn from numbers here, in master palette colours, with no
pack and no hand source; every "roll" is a hash of its place, so the same script gives the same bytes.

It writes to <--out> (game/assets/art/fx):
- rain_drizzle.png, rain_far.png, rain_near.png, rain_gale_far.png, rain_gale_near.png: one seamless tile
  each, 1 px streaks that all run one way. The three winds have three slants: a drizzle falls steep (2 rows
  down for 1 pixel to the left), a squall at 45 degrees, a hurricane flat (1 row down for 2 to the left).
  A plane slides along its own slant, so a streak follows its own line. A streak is grey at its tail and
  pale at its head. A far plane is short and all grey, a near one long and pale: that is the depth.
- rain_splash.png: 3 frames of 7x5 a row: a crown on the ground, a ring on the water, a bounce on a roof.
- wind_litter.png: 4 frames of 16x16 a row, a full tumble: a leaf, the dry sheath of a palm, a whole frond.
- cloud_edge.png: three masks, 128 high and tiling downwards, that cut the view along the lobed edge of a
  cloud's shadow going west: what is ahead of it, its rim, and what is behind.
- bolt_scorch.png: 4 frames of 12x8 a row: three burnt spots of ground and the embers a fresh one glows
  with; then a puff of smoke that opens, thins and goes.

`python -I tools/art/storm.py --check` fails when the tracked files are not what the script gives.
Usage: python -I tools/art/storm.py [--out game/assets/art/fx] [--check]
"""
import argparse
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

DEFAULT_OUT = palette.ART / "fx"
WHITE = "#ffffff"
PALE = "#cbdbfc"
GREY = "#9badb7"


class Plane:
    """One tile of rain: `slant` is a streak's step (pixels left, rows down), `length` its steps from and to,
    `count` how many streaks, `tail` the share of a streak that is grey, `gap` the clear pixels round it."""

    def __init__(self, size, slant, length, count, tail, gap, seed):
        self.size, self.slant, self.length, self.count = size, slant, length, count
        self.tail, self.gap, self.seed = tail, gap, seed


PLANES = {
    "rain_drizzle": Plane(96, (1, 2), (2, 3), 44, 0.4, 3, 11),
    "rain_far": Plane(96, (1, 1), (3, 5), 80, 1.0, 2, 23),
    "rain_near": Plane(160, (1, 1), (7, 12), 88, 0.3, 4, 37),
    "rain_gale_far": Plane(96, (2, 1), (3, 5), 64, 1.0, 2, 53),
    "rain_gale_near": Plane(192, (2, 1), (7, 12), 96, 0.3, 4, 71),
}

SPLASH_CELL = (7, 5)
## Letters: . clear, w white, p pale, g grey. Three frames a row, side by side.
SPLASHES = [
    # On the ground: the drop, the crown it throws up, its last two drops.
    ["....... .p...p. p.....p",
     "....... ..p.p.. .......",
     "...w... ..p.p.. g.....g",
     "..pwp.. ...w... .......",
     "...p... ..ggg.. ..g.g.."],
    # On the water: a dimple, a ring, a wider ring that breaks.
    ["....... ....... .pp.gg.",
     "....... ..ppp.. p.....g",
     "...w... .p...p. .......",
     "..pwp.. ..ppp.. p.....g",
     "....... ....... .gg.pp."],
    # On a roof: a hard tick and two beads that jump off it.
    ["....... ..p.... p......",
     "....... .....p. ......p",
     "..ww... ..p.... .......",
     "..pp... ....p.. .g.....",
     "....... ....... ....g.."],
]
SPLASH_FRAMES = 3

LITTER_CELL = 16
## Letters: the light greens and straws of the palette, for the wind carries them over dark ground, and k
## for their dark side. Four frames a row, a tumble.
LITTER_COLOURS = {"c": "#99e550", "a": "#6abe30", "b": "#4b692f", "w": "#f6dcb4", "s": "#d9a066", "k": "#8a6f30"}
LEAF = [
    "................ ................ ................ ................",
    "................ ................ ................ ................",
    "................ ................ ................ ................",
    "................ ........cc...... ................ .......bb.......",
    "................ .......ccca..... ................ ......bbaa......",
    ".....cccc....... .......ccaa..... ................ .....bbaacc.....",
    "....cccaaa...... ......cccaa..... ...cccccccc..... .....baacca.....",
    "....ccaaaab..... ......ccaab..... ..aaccaaaaaab... .....baccaa.....",
    "....caaaabb..... ......ccab...... ...bbaabbbbb.... ......aacca.....",
    ".....aaabbbs.... ......caab...... .....bbb...ss... ......bacc......",
    "......bbb..s.... ......aab....... ................ .......aa.......",
    "................ .......bs....... ................ .......s........",
    "................ ........s....... ................ ......s.........",
    "................ ................ ................ ................",
    "................ ................ ................ ................",
    "................ ................ ................ ................"]
## The sheath of a palm's leaf, a curled dry sheet as long as an arm.
SHEATH = [
    "................ .........ww..... ................ .....ss.........",
    "................ ........wwws.... ................ .....kss........",
    "................ .......wwwss.... ................ .....kkss.......",
    "................ .......wwss..... ................ ......kssw......",
    "................ ......wwwsk..... ................ ......kksw......",
    ".......wwww..... ......wwssk..... ................ .......ksww.....",
    "...wwwwwwwwww... .....wwwsk...... ..ss............ .......kssw.....",
    "..wwwsssssswww.. .....wwssk...... ..ssssssssssss.. ........ksww....",
    "..wsskkkkkssssw. .....wwsk....... ...kkkssssssss.. ........kssw....",
    "..kkk......kkss. ....wwssk....... ......kkkkkk.... .........ksw....",
    "............kk.. ....wwsk........ ................ .........ksww...",
    "................ ....wssk........ ................ ..........kss...",
    "................ ....ssk......... ................ ..........kks...",
    "................ .....k.......... ................ ............k...",
    "................ ................ ................ ................",
    "................ ................ ................ ................"]
## A palm frond: how long half of its rib is, and which way it lies in each frame.
FROND_RIB = 6
FROND_WAYS = [(1.0, 0.0), (0.75, -0.75), (0.0, -1.0), (-0.75, -0.75)]
LITTER_FRAMES = 4

SCORCH_CELL = (12, 8)
## Letters: k burnt black, d its grey edge, o ember, y its heart, s smoke, l its light side.
SCORCH_COLOURS = {"k": "#323c39", "d": "#595652", "o": "#df7126", "y": "#fbf236", "s": "#847e87", "l": "#9badb7"}
SCORCH = [
    # Three burnt spots, and the embers of a fresh one.
    ["............ ............ ............ ............",
     "....dd..d... ..d...dd.... ...d..d..... ............",
     "..ddkkdd.... ...ddkkdd... ..ddkkkdd.d. .....o......",
     ".dkkkkkkdd.. .ddkkkkkkd.. ..dkkkkkkd.. ....y..o....",
     "..dkkkkkkkd. ..dkkkkkkkd. .dkkkkkkdd.. ...o..y.....",
     ".d.ddkkkdd.. ...ddkkkdd.. ..ddkkkdd... .....o......",
     "....d.dd..d. .d...dd...d. .d...d..d... ............",
     "............ ............ ............ ............"],
    # The puff.
    ["............ ............ ............ ............",
     "............ .....ll..... ....lll..... ............",
     "............ ....llss.... ...llss.ss.. ....ll......",
     ".....ll..... ...llssss... ..lssss.ss.. ...lss..s...",
     "....llss.... ...lsssss... ..ss.sssss.. ....s..ss...",
     "....ssss.... ....sssss... ...s..sss... .......s....",
     ".....ss..... .....ss..... .....ss..... ............",
     "............ ............ ............ ............"],
]
SCORCH_FRAMES = 4

EDGE_SIZE = (64, 128)
RIM = 40
## The edge's lobes: centre and radius.
LOBES = [(30, 10, 22), (40, 38, 17), (26, 64, 24), (42, 88, 15), (34, 110, 20), (18, 70, 9), (22, 4, 9),
         (28, 100, 8), (24, 40, 7)]


def roll(*parts):
    """A whole number from 0 to 2^32 - 1, the same for the same parts."""
    value = 0x9e3779b9
    for part in parts:
        value = (value ^ (part & 0xffffffff)) & 0xffffffff
        value = (value ^ (value >> 16)) * 0x45d9f3b & 0xffffffff
        value = (value ^ (value >> 16)) * 0x45d9f3b & 0xffffffff
        value ^= value >> 16
    return value


def _rgba(colour):
    return png.parse_colour(colour) + (255,)


def streak(slant, steps):
    """The pixels of a streak of `steps` steps from its tail at (0, 0), down and to the left, tail first."""
    across, down = slant
    pixels = []
    x, y = 0, 0
    for _ in range(steps):
        for _ in range(max(across, down)):
            pixels.append((x, y))
            if across >= down:
                x -= 1
            else:
                y += 1
        if across >= down:
            y += 1
        else:
            x -= 1
    return pixels


def rain(plane):
    """The plane's tile: streaks dropped one at a time where nothing is within the plane's gap, wrapping."""
    size = plane.size
    tile = png.blank(size, size)
    taken = set()
    placed, tried = 0, 0
    while placed < plane.count:
        tried += 1
        if tried > plane.count * 400:
            raise ValueError(f"no room for {plane.count} streaks in a {size} px tile")
        low, high = plane.length
        steps = low + roll(plane.seed, tried, 1) % (high - low + 1)
        at = (roll(plane.seed, tried, 2) % size, roll(plane.seed, tried, 3) % size)
        pixels = [((at[0] + x) % size, (at[1] + y) % size) for x, y in streak(plane.slant, steps)]
        if any(pixel in taken for pixel in pixels):
            continue
        for index, (x, y) in enumerate(pixels):
            grey = index < round(len(pixels) * plane.tail)
            tile.set(x, y, _rgba(GREY if grey else PALE))
            for dy in range(-plane.gap, plane.gap + 1):
                for dx in range(-plane.gap, plane.gap + 1):
                    taken.add(((x + dx) % size, (y + dy) % size))
        placed += 1
    return tile


def _sheet(rows, frames, cell, colours):
    width, height = cell
    sheet = png.blank(width * frames, height * len(rows))
    for row, lines in enumerate(rows):
        if len(lines) != height:
            raise ValueError(f"row {row} has {len(lines)} lines, not {height}")
        for y, line in enumerate(lines):
            cells = line.split(" ")
            if len(cells) != frames or any(len(part) != width for part in cells):
                raise ValueError(f"row {row} line {y} is not {frames} cells of {width}")
            for frame, part in enumerate(cells):
                for x, letter in enumerate(part):
                    if letter != ".":
                        sheet.set(frame * width + x, row * height + y, _rgba(colours[letter]))
    return sheet


def splashes():
    return _sheet(SPLASHES, SPLASH_FRAMES, SPLASH_CELL, {"w": WHITE, "p": PALE, "g": GREY})


def _frond(sheet, corner, way):
    """One frame of the frond: a straw rib with a comb of leaflets on both sides that sweep back, the ones
    on its upper side light and the ones below dark."""
    long = math.hypot(*way)
    ahead = (way[0] / long, way[1] / long)
    aside = (-ahead[1], ahead[0])
    middle = LITTER_CELL / 2
    dots = {}
    for along in range(-FROND_RIB, FROND_RIB + 1):
        reach = 1 + round(3 * math.sin(math.pi * (along + FROND_RIB + 1) / (2 * FROND_RIB + 3)))
        for side in (-1, 1):
            for out in range(1, reach + 1 if along % 2 == 0 else 1):
                x = middle + ahead[0] * (along - out * 0.7) + aside[0] * side * out
                y = middle + ahead[1] * (along - out * 0.7) + aside[1] * side * out
                up = aside[1] * side < 0
                dots[(math.floor(x), math.floor(y))] = ("c" if out > 1 else "a") if up else ("a" if out > 1 else "b")
    for along in range(-FROND_RIB, FROND_RIB + 1):
        dots[(math.floor(middle + ahead[0] * along), math.floor(middle + ahead[1] * along))] = "s"
    for (x, y), letter in dots.items():
        if 0 <= x < LITTER_CELL and 0 <= y < LITTER_CELL:
            sheet.set(corner[0] + x, corner[1] + y, _rgba(LITTER_COLOURS[letter]))


def litter():
    """Leaf, sheath and frond, four frames each."""
    drawn = _sheet([LEAF, SHEATH], LITTER_FRAMES, (LITTER_CELL, LITTER_CELL), LITTER_COLOURS)
    sheet = png.blank(drawn.width, drawn.height + LITTER_CELL)
    sheet.paste(drawn, 0, 0)
    for frame, way in enumerate(FROND_WAYS):
        _frond(sheet, (frame * LITTER_CELL, drawn.height), way)
    return sheet


def scorch():
    return _sheet(SCORCH, SCORCH_FRAMES, SCORCH_CELL, SCORCH_COLOURS)


def _behind(x, y):
    """Whether (x, y) of the edge is behind it: right of a line made of round lobes, big and small."""
    width, height = EDGE_SIZE
    if x < 0 or x >= width:
        return x >= width
    return x >= 46 or any(math.hypot(x - cx, min(abs(y - cy), height - abs(y - cy))) <= radius for cx, cy, radius in LOBES)


def cloud_edge():
    """Three masks side by side that fit together with no gap and no overlap: what is ahead of the edge
    (64 wide), its rim (from the edge to the same edge RIM pixels on, 104 wide), and what is behind the rim
    (64). White, tinted when drawn."""
    width, height = EDGE_SIZE
    sheet = png.blank(width * 2 + width + RIM, height)
    for y in range(height):
        for x in range(width):
            if not _behind(x, y):
                sheet.set(x, y, _rgba(WHITE))
            if _behind(x, y):
                sheet.set(width * 2 + RIM + x, y, _rgba(WHITE))
        for x in range(width + RIM):
            if _behind(x, y) and not _behind(x - RIM, y):
                sheet.set(width + x, y, _rgba(WHITE))
    return sheet


def build():
    """{file name: image} for everything the script draws."""
    images = {f"{name}.png": rain(plane) for name, plane in PLANES.items()}
    images["rain_splash.png"] = splashes()
    images["wind_litter.png"] = litter()
    images["cloud_edge.png"] = cloud_edge()
    images["bolt_scorch.png"] = scorch()
    return images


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
            print(f"storm.py: not what the script gives: {', '.join(stale)}", file=sys.stderr)
            return 1
        print(f"storm.py: {len(images)} files are the script's")
        return 0
    out.mkdir(parents=True, exist_ok=True)
    for name, image in images.items():
        png.write_png(out / name, image)
    print(f"storm.py: wrote {len(images)} files to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
