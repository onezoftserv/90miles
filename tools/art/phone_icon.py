"""Draw the phone's icon and its first picture (OpenSpec change la-cara-del-telefono).

Android cuts an icon into the shape each phone likes (a circle, a drop, a square), and only the middle 72 of
its 108 units are sure to be seen; Godot's own icon would fill all 108 and lose the raft's ends. From the game's
icon (game/assets/art/ui/app_icon.png, 64x64) and the two layers its painter makes it of (app_icon.py), this writes
into game/assets/phone/, which Godot neither imports nor packs (.gdignore), because the phone itself shows them and
the game never does:

- icon_back.png, 432x432: the sky, the sun and the sea, carried on past the icon's edges;
- icon_fore.png, 432x432: the raft, its balsero and the fin alone, so that a phone may move the two apart;
- icon_mono.png, 432x432: their shape with its lines and the 90 left open, for phones that paint every icon in
  one colour;
- icon_whole.png, 192x192: the icon as it is, for the oldest phones;
- first.png, 1152x1152: the icon in the middle, inside the circle that Android shows while the game starts.

Every pixel of the drawing stays a whole square. Two runs give the same files byte for byte.
Usage: python3 -I tools/art/phone_icon.py [--out game/assets/phone]
       python3 -I tools/art/phone_icon.py --store build/page/covers/play-icon.png

The second writes one picture and nothing else: the 512x512 icon that Google Play asks for its listing.
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import app_icon  # noqa: E402
import paint  # noqa: E402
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
STORE_SCALE = 8
WHITE = (255, 255, 255, 255)
# The outline and the numbers on the sail: what the icon of one colour leaves open.
LINES = tuple(paint.RGBA[key] for key in "kp")
# The water that breaks round what floats, which is no part of its shape.
WATER = tuple(paint.RGBA[key] for key in "xzJ")


def read(path=SOURCE):
    image = png.read_png(path)
    if (image.width, image.height) != (SIDE, SIDE):
        raise ValueError(f"{path} is {image.width}x{image.height} and not {SIDE}x{SIDE}")
    return image


def back():
    return larger(app_icon.behind(EDGE), SCALE)


def fore():
    small = png.blank(CANVAS, CANVAS)
    small.paste(app_icon.afloat(), EDGE, EDGE)
    return larger(small, SCALE)


def mono():
    small = png.blank(CANVAS, CANVAS)
    floats = app_icon.afloat()
    for y in range(SIDE):
        for x in range(SIDE):
            if floats.get(x, y)[3] and floats.get(x, y) not in LINES + WATER:
                small.set(x + EDGE, y + EDGE, WHITE)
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
    return {"icon_back.png": back(), "icon_fore.png": fore(), "icon_mono.png": mono(),
            "icon_whole.png": larger(icon, WHOLE_SCALE), "first.png": first(icon)}


def store():
    """The icon with its corners whole: Google Play cuts its own."""
    full = app_icon.behind()
    app_icon.over(full, app_icon.afloat())
    return larger(full, STORE_SCALE)


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    parser.add_argument("--store", type=pathlib.Path, help="write only Google Play's icon, here")
    asked = parser.parse_args(argv)
    if asked.store:
        asked.store.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(asked.store, store())
        return 0
    out = asked.out
    out.mkdir(parents=True, exist_ok=True)
    for name, image in draw(read()).items():
        png.write_png(out / name, image)
    return 0


if __name__ == "__main__":
    sys.exit(main())
