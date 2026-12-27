"""sin-fiarse-del-color: what the game looks like to somebody who cannot tell some colours.

Three kinds of sight are drawn beside the common one: `protan` (no red), `deutan` (no green) and
`tritan` (no blue), each whole, with the matrices of Machado, Oliveira and Fernandes (2009) in linear
light. `apart` says how far two colours stand from each other for one of them (CIEDE2000: under 10 is
the same colour at a glance, over 20 is told at a glance), and `unlike` how much there is to tell two
pictures of one size by.

Usage: python -I tools/art/sights.py <picture.png> <out.png> [--box x,y,width,height] [--scale N]
writes the picture four times, the common sight and the three, two by two. Any screenshot will do.
"""
import argparse
import functools
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402

COMMON = "common"
MATRICES = {
    "protan": ((0.152286, 1.052583, -0.204868), (0.114503, 0.786281, 0.099216), (-0.003882, -0.048116, 1.051998)),
    "deutan": ((0.367322, 0.860646, -0.227968), (0.280085, 0.672501, 0.047413), (-0.011820, 0.042940, 0.968881)),
    "tritan": ((1.255528, -0.076749, -0.178779), (-0.078411, 0.930809, 0.147602), (0.004733, 0.691367, 0.303900)),
}
SIGHTS = (COMMON, *MATRICES)
# Two colours this far apart are told at a glance.
CLEAR = 20.0
# Two 16x16 pictures with less than this to tell them by are one picture (`unlike`).
ENOUGH = 20
BLACK = (0, 0, 0)
GAP = 6


def _linear(channel):
    value = channel / 255.0
    return value / 12.92 if value <= 0.04045 else ((value + 0.055) / 1.055) ** 2.4


def _display(value):
    value = min(1.0, max(0.0, value))
    return round((value * 12.92 if value <= 0.0031308 else 1.055 * value ** (1 / 2.4) - 0.055) * 255)


@functools.lru_cache(maxsize=None)
def seen(colour, sight):
    """`colour` (red, green, blue in 0..255) as `sight` sees it."""
    if sight == COMMON:
        return tuple(colour[:3])
    light = [_linear(channel) for channel in colour[:3]]
    return tuple(_display(sum(weight * channel for weight, channel in zip(row, light))) for row in MATRICES[sight])


@functools.lru_cache(maxsize=None)
def _lab(colour):
    red, green, blue = (_linear(channel) for channel in colour)
    x = (0.4124 * red + 0.3576 * green + 0.1805 * blue) / 0.95047
    y = 0.2126 * red + 0.7152 * green + 0.0722 * blue
    z = (0.0193 * red + 0.1192 * green + 0.9505 * blue) / 1.08883
    fx, fy, fz = (v ** (1 / 3) if v > 0.008856 else 7.787 * v + 16 / 116 for v in (x, y, z))
    return 116 * fy - 16, 500 * (fx - fy), 200 * (fy - fz)


@functools.lru_cache(maxsize=None)
def apart(one, other, sight=COMMON):
    """How far `one` stands from `other` for `sight`, in CIEDE2000."""
    l1, a1, b1 = _lab(seen(one, sight))
    l2, a2, b2 = _lab(seen(other, sight))
    chroma = (math.hypot(a1, b1) + math.hypot(a2, b2)) / 2
    stretch = 1.5 - 0.5 * math.sqrt(chroma ** 7 / (chroma ** 7 + 25 ** 7))
    a1, a2 = a1 * stretch, a2 * stretch
    c1, c2 = math.hypot(a1, b1), math.hypot(a2, b2)
    h1, h2 = math.degrees(math.atan2(b1, a1)) % 360, math.degrees(math.atan2(b2, a2)) % 360
    turn, mean = 0.0, h1 + h2
    if c1 * c2 > 0:
        turn = (h2 - h1 + 180) % 360 - 180
        mean = (h1 + turn / 2) % 360
    light, deep = (l1 + l2) / 2, (c1 + c2) / 2
    tint = (1 - 0.17 * math.cos(math.radians(mean - 30)) + 0.24 * math.cos(math.radians(2 * mean))
            + 0.32 * math.cos(math.radians(3 * mean + 6)) - 0.20 * math.cos(math.radians(4 * mean - 63)))
    by_light = (l2 - l1) / (1 + 0.015 * (light - 50) ** 2 / math.sqrt(20 + (light - 50) ** 2))
    by_chroma = (c2 - c1) / (1 + 0.045 * deep)
    by_tint = 2 * math.sqrt(c1 * c2) * math.sin(math.radians(turn / 2)) / (1 + 0.015 * deep * tint)
    twist = (-2 * math.sqrt(deep ** 7 / (deep ** 7 + 25 ** 7))
             * math.sin(math.radians(60 * math.exp(-(((mean - 275) / 25) ** 2)))))
    return math.sqrt(max(0.0, by_light ** 2 + by_chroma ** 2 + by_tint ** 2 + twist * by_chroma * by_tint))


def _lines(image, sight, clear):
    """The places inside `image` where `sight` sees one colour end and another begin; its black outline is no line."""
    found = set()
    for y in range(image.height):
        for x in range(image.width):
            here = image.get(x, y)
            for dx, dy in ((1, 0), (0, 1)):
                if x + dx >= image.width or y + dy >= image.height:
                    continue
                there = image.get(x + dx, y + dy)
                if here[3] == 0 or there[3] == 0 or here[:3] == BLACK or there[:3] == BLACK or here == there:
                    continue
                if apart(here[:3], there[:3], sight) >= clear:
                    found.add((x, y, dx))
    return found


def unlike(one, other, sight=COMMON, clear=CLEAR):
    """How much `sight` has to tell two pictures of one size by: every pixel drawn in only one of them or in
    two colours at least `clear` apart, and every line inside one that the other has not got (a rib, a vein,
    a spot, which is seen whatever its colour). Under ENOUGH they are one picture to whoever sees so."""
    if (one.width, one.height) != (other.width, other.height):
        raise ValueError("two pictures of one size")
    count = len(_lines(one, sight, clear) ^ _lines(other, sight, clear))
    for i in range(0, len(one.pixels), 4):
        first, second = one.pixels[i + 3] > 0, other.pixels[i + 3] > 0
        if first != second:
            count += 1
        elif first and one.pixels[i:i + 3] != other.pixels[i:i + 3]:
            count += apart(tuple(one.pixels[i:i + 3]), tuple(other.pixels[i:i + 3]), sight) >= clear
    return count


def through(image, sight):
    """`image` as `sight` sees it."""
    out = image.copy()
    for i in range(0, len(out.pixels), 4):
        out.pixels[i:i + 3] = bytes(seen(tuple(out.pixels[i:i + 3]), sight))
    return out


def sheet(image, scale=1):
    """`image`, `scale` times larger, as the four sights see it, two by two."""
    large = png.blank(image.width * scale, image.height * scale)
    for y in range(large.height):
        for x in range(large.width):
            large.set(x, y, image.get(x // scale, y // scale))
    out = png.blank(large.width * 2 + GAP, large.height * 2 + GAP)
    for i, sight in enumerate(SIGHTS):
        out.paste(through(large, sight), (i % 2) * (large.width + GAP), (i // 2) * (large.height + GAP))
    return out


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("picture", type=pathlib.Path)
    parser.add_argument("out", type=pathlib.Path)
    parser.add_argument("--box", help="x,y,width,height of the part to look at")
    parser.add_argument("--scale", type=int, default=1)
    args = parser.parse_args(argv)
    image = png.read_png(args.picture)
    if args.box:
        image = image.crop(*(int(value) for value in args.box.split(",")))
    png.write_png(args.out, sheet(image, args.scale))
    print(f"wrote {args.out}: common | protan / deutan | tritan")
    return 0


if __name__ == "__main__":
    sys.exit(main())
