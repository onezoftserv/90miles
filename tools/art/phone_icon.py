"""Draw the phone's icon and its first picture (OpenSpec change la-cara-del-telefono).

Android cuts an icon into the shape each phone likes (a circle, a drop, a square), and only the middle 72 of
its 108 units are sure to be seen; Godot's own icon would fill all 108 and lose the raft's ends. From
game/assets/art/ui/app_icon.png, 64x64, this writes into game/assets/phone/, which Godot neither imports nor packs
(.gdignore), because the phone itself shows them and the game never does:

- icon_back.png, 432x432: the sky, the sun and the sea, carried on past the icon's edges;
- icon_fore.png, 432x432: the raft and its people alone, so that a phone may move the two apart;
- icon_mono.png, 432x432: their shape, for phones that paint every icon in one colour;
- icon_whole.png, 192x192: the icon as it is, for the oldest phones;
- first.png, 1152x1152: the icon in the middle, inside the circle that Android shows while the game starts.

Every pixel of the drawing stays a whole square. Two runs give the same files byte for byte.
Usage: python3 -I tools/art/phone_icon.py [--out game/assets/phone]
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402

ROOT = pathlib.Path(__file__).resolve().parents[2]
SOURCE = ROOT / "game" / "assets" / "art" / "ui" / "app_icon.png"
OUT = ROOT / "game" / "assets" / "phone"
SIDE = 64
# An adaptive icon: 108 units of 4 pixels, one unit a pixel of the drawing, which is in the middle.
CANVAS = 108
SCALE = 4
EDGE = (CANVAS - SIDE) // 2
WHOLE_SCALE = 3
FIRST_SCALE = 9
FIRST = 1152
# The people and the raft, and the mend in its sail.
INK = ((34, 32, 52, 255), (69, 40, 60, 255))
SUN = (251, 242, 54, 255)
SUN_AT = (45.5, 22.5)
SUN_RADIUS = 13.1
WHITE = (255, 255, 255, 255)
# The first row of the sea, and the rows of its waves: the drawing's first three, and four that come nearer,
# further apart. Every wave is five dots, WAVE_X from the next, and each row stands between those before it.
SEA_Y = 51
SEA = (48, 96, 130, 255)
FOAM = (99, 155, 255, 255)
SHADE = (63, 63, 116, 255)
SHADE_Y = 55
WAVES = (53, 56, 60, 65, 70, 76, 82)
WAVE_X = 14
WAVE_WIDE = 10
# The deck goes this far past the drawing's edges, or the raft would have no ends.
DECK = (48, 49, 50)
DECK_OUT = 3


def read(path=SOURCE):
    image = png.read_png(path)
    if (image.width, image.height) != (SIDE, SIDE):
        raise ValueError(f"{path} is {image.width}x{image.height} and not {SIDE}x{SIDE}")
    return image


def is_ink(pixel):
    return pixel in INK


def _behind(icon, x, y):
    """The sky, the sun or the sea at `x`, `y`, which may be outside the drawing or under the raft."""
    if y >= SEA_Y:
        return _sea(x, y)
    if (x - SUN_AT[0]) ** 2 + (y - SUN_AT[1]) ** 2 <= SUN_RADIUS ** 2:
        return SUN
    # The sky's rows are one colour, or two that take turns; the right edge has nothing before it.
    return icon.get(SIDE - 2 + x % 2, min(max(y, 8), 40))


def _sea(x, y):
    if y == SHADE_Y and x % 4 < 2:
        return SHADE
    if y in WAVES:
        along = (x + WAVES.index(y) % 2 * WAVE_X // 2) % WAVE_X
        if along < WAVE_WIDE and along % 2 == 0:
            return FOAM
    return SEA


def back(icon):
    return _canvas(lambda x, y: _behind(icon, x, y))


def fore(icon):
    return _canvas(lambda x, y: _ink(icon, x, y))


def mono(icon):
    return _canvas(lambda x, y: WHITE if _ink(icon, x, y) == INK[0] else None)


def _ink(icon, x, y):
    if y in DECK and (-DECK_OUT <= x < 0 or SIDE <= x < SIDE + DECK_OUT):
        return INK[0]
    if 0 <= x < SIDE and 0 <= y < SIDE and is_ink(icon.get(x, y)):
        return icon.get(x, y)
    return None


def _canvas(colour):
    small = png.blank(CANVAS, CANVAS)
    for y in range(CANVAS):
        for x in range(CANVAS):
            found = colour(x - EDGE, y - EDGE)
            if found is not None:
                small.set(x, y, found)
    return larger(small, SCALE)


def larger(image, times):
    out = png.blank(image.width * times, image.height * times)
    for y in range(out.height):
        for x in range(out.width):
            out.set(x, y, image.get(x // times, y // times))
    return out


def first(icon):
    out = png.blank(FIRST, FIRST)
    picture = larger(icon, FIRST_SCALE)
    edge = (FIRST - picture.width) // 2
    out.paste(picture, edge, edge)
    return out


def draw(icon):
    return {"icon_back.png": back(icon), "icon_fore.png": fore(icon), "icon_mono.png": mono(icon),
            "icon_whole.png": larger(icon, WHOLE_SCALE), "first.png": first(icon)}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    out = parser.parse_args(argv).out
    out.mkdir(parents=True, exist_ok=True)
    for name, image in draw(read()).items():
        png.write_png(out / name, image)
    return 0


if __name__ == "__main__":
    sys.exit(main())
