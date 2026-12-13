"""fruta-roja: the identify game's look icons (game/assets/art/items/looks/), own work.

Each look is drawn from a few primitives (a shaded disc, a berry cluster, a mushroom, a leaf, grass
blades) in master palette colours, then outlined in black on the four sides of every filled pixel,
so the item rim rule holds (check.py: actors are outlined in black). Looks of one shape share their
silhouette on purpose: the colour is the look, and nothing else may tell two plants apart.

Usage: python -I tools/art/plant_looks.py [--out <folder>] [--check]
--check writes nothing and exits 1 when a tracked icon differs from what this script draws.
"""
import argparse
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

SIZE = 16
OUT = palette.ART / "items" / "looks"
BLACK = (0, 0, 0)

# Master palette colours by name (game/assets/art/palette/master_palette.png).
C = {
    "red": (0xAC, 0x32, 0x32), "red_light": (0xD9, 0x57, 0x63), "plum": (0x45, 0x28, 0x3C),
    "green": (0x6A, 0xBE, 0x30), "green_light": (0x99, 0xE5, 0x50), "green_dark": (0x4B, 0x69, 0x2F),
    "yellow": (0xFB, 0xF2, 0x36), "cream": (0xFF, 0xED, 0xDE), "tan": (0xD9, 0xA0, 0x66),
    "orange": (0xDF, 0x71, 0x26), "peach": (0xE4, 0xB4, 0x88), "brown": (0x8F, 0x56, 0x3B),
    "purple": (0x76, 0x42, 0x8A), "pink": (0xD7, 0x7B, 0xBA), "night": (0x22, 0x20, 0x34),
    "indigo": (0x3F, 0x3F, 0x74), "blue": (0x5B, 0x6E, 0xE1),
    "fawn": (0xC0, 0x8A, 0x5A), "sienna": (0xB5, 0x72, 0x51), "skin": (0xEE, 0xC3, 0x9A),
    "white": (0xFF, 0xFF, 0xFF), "grey": (0x9B, 0xAD, 0xB7), "bark": (0x66, 0x39, 0x31),
    "sea": (0x37, 0x94, 0x6E), "jade": (0x2B, 0xB8, 0x8A), "mint": (0x5E, 0xF0, 0xBC),
    "pine": (0x15, 0x7A, 0x5C), "olive": (0x8F, 0x97, 0x4A),
}


def _canvas():
    return [[None] * SIZE for _ in range(SIZE)]


def _put(canvas, x, y, colour):
    if 0 <= x < SIZE and 0 <= y < SIZE:
        canvas[y][x] = colour


def disc(canvas, cx, cy, r, main, light, dark):
    """A shaded disc: light up and left, dark down and right, one highlight pixel."""
    for y in range(SIZE):
        for x in range(SIZE):
            dx, dy = x - cx, y - cy
            if dx * dx + dy * dy > r * r + r * 0.6:
                continue
            side = dx + dy
            colour = main
            if side >= r * 0.9:
                colour = dark
            elif side <= -r * 1.0:
                colour = light
            _put(canvas, x, y, colour)
    _put(canvas, round(cx - r * 0.45), round(cy - r * 0.45), light)


def stem_and_leaf(canvas, x, y):
    """A stem rising from (x, y) with a leaf to its right."""
    _put(canvas, x, y, C["brown"])
    _put(canvas, x, y - 1, C["brown"])
    _put(canvas, x + 1, y - 1, C["green"])
    _put(canvas, x + 2, y - 1, C["green"])
    _put(canvas, x + 2, y - 2, C["sea"])


def round_fruit(main, light, dark, spots=None, hairs=None):
    canvas = _canvas()
    disc(canvas, 7.5, 8.5, 4.6, main, light, dark)
    stem_and_leaf(canvas, 7, 4)
    for x, y in spots or ():
        _put(canvas, x, y, dark)
    for x, y in hairs or ():
        _put(canvas, x, y, dark)
    return canvas


def berries(main, light, dark):
    canvas = _canvas()
    for cx, cy in ((5.5, 6.5), (10.0, 7.0), (7.5, 10.5)):
        disc(canvas, cx, cy, 2.4, main, light, dark)
    _put(canvas, 7, 4, C["brown"])
    _put(canvas, 8, 3, C["brown"])
    _put(canvas, 9, 3, C["green"])
    return canvas


def mushroom(cap, cap_light, cap_dark, dots=None):
    canvas = _canvas()
    for y in range(SIZE):
        for x in range(SIZE):
            dx, dy = (x - 7.5) / 5.6, (y - 8.0) / 4.4
            if dy <= 0.15 and dx * dx + dy * dy <= 1.0:
                colour = cap_dark if (y >= 7 and x >= 9) or y >= 8 else cap
                if dx < -0.35 and dy < -0.35:
                    colour = cap_light
                _put(canvas, x, y, colour)
    for y in range(9, 13):
        for x in range(6, 10):
            _put(canvas, x, y, C["grey"] if x == 9 else C["cream"])
    for x, y in dots or ():
        _put(canvas, x, y, C["white"])
    return canvas


def leaf(main, light, vein, hairs=None):
    canvas = _canvas()
    # A pointed leaf lying from the lower left to the upper right, its vein along the diagonal.
    for y in range(SIZE):
        for x in range(SIZE):
            u = (x - 7.5 + (y - 7.5)) / 2.0 ** 0.5   # across the leaf
            v = (x - 7.5 - (y - 7.5)) / 2.0 ** 0.5   # along the leaf
            if abs(v) > 6.2:
                continue
            width = 3.4 * (1.0 - (v / 6.4) ** 2)
            if abs(u) <= width:
                colour = light if u < -width * 0.35 else main
                if abs(u) < 0.5:
                    colour = vein
                _put(canvas, x, y, colour)
    _put(canvas, 3, 12, C["brown"])
    _put(canvas, 2, 13, C["brown"])
    for x, y in hairs or ():
        _put(canvas, x, y, C["white"])
    return canvas


def blades(main, light, dark):
    canvas = _canvas()
    for x0, lean, top in ((5, -1, 3), (8, 0, 2), (11, 1, 4)):
        for y in range(top, 13):
            x = x0 + round(lean * (12 - y) / 4.0)
            _put(canvas, x, y, light if y < top + 3 else (dark if y > 10 else main))
    return canvas


def outlined(canvas):
    """`canvas` as an RGBA image with a black pixel on the four sides of every filled one."""
    image = png.blank(SIZE, SIZE)
    for y in range(SIZE):
        for x in range(SIZE):
            if canvas[y][x] is not None:
                image.set(x, y, canvas[y][x] + (255,))
    for y in range(SIZE):
        for x in range(SIZE):
            if canvas[y][x] is not None:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < SIZE and 0 <= ny < SIZE and canvas[ny][nx] is not None:
                    image.set(x, y, BLACK + (255,))
                    break
    return image


def looks():
    """Look id -> its 16x16 image."""
    drawn = {
        "fruta_roja": round_fruit(C["red"], C["red_light"], C["plum"]),
        "fruta_verde": round_fruit(C["green"], C["green_light"], C["green_dark"]),
        "fruta_amarilla": round_fruit(C["yellow"], C["cream"], C["tan"]),
        "fruta_anaranjada": round_fruit(C["orange"], C["peach"], C["brown"]),
        "fruta_pinta": round_fruit(C["skin"], C["cream"], C["red"], spots=((6, 8), (9, 7), (8, 10), (5, 11), (10, 10))),
        "fruta_peluda": round_fruit(C["fawn"], C["peach"], C["sienna"], hairs=((5, 7), (7, 6), (9, 8), (6, 10), (8, 11), (10, 9), (4, 9))),
        "baya_morada": berries(C["purple"], C["pink"], C["plum"]),
        "baya_negra": berries(C["indigo"], C["blue"], C["night"]),
        "hongo_blanco": mushroom(C["white"], C["cream"], C["grey"]),
        "hongo_pardo": mushroom(C["fawn"], C["peach"], C["brown"]),
        "hongo_rojo": mushroom(C["red"], C["red_light"], C["plum"], dots=((5, 6), (8, 5), (10, 7))),
        "hoja_ancha": leaf(C["green"], C["green_light"], C["green_dark"]),
        "hoja_brillosa": leaf(C["jade"], C["mint"], C["pine"]),
        "hoja_peluda": leaf(C["olive"], C["green_light"], C["green_dark"], hairs=((6, 5), (11, 6), (4, 9), (9, 10))),
        "yerba_roja": blades(C["red"], C["red_light"], C["plum"]),
    }
    return {name: outlined(canvas) for name, canvas in drawn.items()}


def problems(images, colours):
    """What breaks the rules in `images`: off-palette pixels, a pixel outside 1..14, a bare edge."""
    found = []
    allowed = set(colours)
    for name, image in images.items():
        for y in range(SIZE):
            for x in range(SIZE):
                pixel = image.get(x, y)
                if pixel[3] == 0:
                    continue
                if pixel[:3] not in allowed:
                    found.append(f"{name}: ({x}, {y}) is off the palette")
                if not (1 <= x <= 14 and 1 <= y <= 14):
                    found.append(f"{name}: ({x}, {y}) is outside 1..14")
                if pixel[:3] != BLACK:
                    for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        nx, ny = x + dx, y + dy
                        if not (0 <= nx < SIZE and 0 <= ny < SIZE) or image.get(nx, ny)[3] == 0:
                            found.append(f"{name}: ({x}, {y}) is an edge pixel that is not black")
                            break
    return found


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    images = looks()
    issues = problems(images, palette.load_palette())
    if issues:
        print("\n".join(issues))
        return 1
    if args.check:
        stale = [name for name, image in images.items()
                 if not (args.out / f"{name}.png").exists() or png.read_png(args.out / f"{name}.png").pixels != image.pixels]
        if stale:
            print("differs from plant_looks.py: " + ", ".join(sorted(stale)))
            return 1
        return 0
    args.out.mkdir(parents=True, exist_ok=True)
    for name, image in images.items():
        png.write_png(args.out / f"{name}.png", image)
    print(f"wrote {len(images)} looks to {args.out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
