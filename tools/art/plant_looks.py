"""fruta-roja: the identify game's look icons (game/assets/art/items/looks/), own work.

Each look is one of five shapes (a round fruit, a bunch of berries, a mushroom, a leaf, a tuft of
grass) drawn by hand in rows of tones (lo-que-faltaba) and coloured from the master palette, then outlined
in black on the four sides of every filled pixel, so the item rim rule holds (check.py: actors are
outlined in black). Looks of one shape share their silhouette on purpose: the look is the colour and,
for whoever cannot tell some colours, the marks inside it (specks, down, ribs, crowns, veins), which say
nothing of what the plant does (sin-fiarse-del-color; sights.py measures them).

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
    "pine": (0x15, 0x7A, 0x5C), "olive": (0x8F, 0x97, 0x4A), "umber": (0x52, 0x4B, 0x24), "stone": (0x84, 0x7E, 0x87),
    "ice": (0xCB, 0xDB, 0xFC),
}


def _canvas():
    return [[None] * SIZE for _ in range(SIZE)]


def _put(canvas, x, y, colour):
    if 0 <= x < SIZE and 0 <= y < SIZE:
        canvas[y][x] = colour


# The five shapes, in tones: H the gleam, L lit, M the plain colour, D in shade, X the deepest line. The
# small letters are the same on every look: b a stalk, g G e a leaf, c s the pale foot of a mushroom.
FRUIT = (
    "......b.gg..",
    "......bgGGe.",
    "...LLMbMGe..",
    "..LLLMXMMM..",
    ".LLHLMMMMMM.",
    ".LHHLMMMMMD.",
    ".LLLMMMMMMD.",
    ".LMMMMMMMDD.",
    ".MMMMMMMMDD.",
    ".MMMMMMMDDD.",
    "..MMMMDDDD..",
    "...MDDDDD...",
)
BERRIES = (
    ".....bb.gg..",
    "......bgGGe.",
    "..LLM.bLLe..",
    ".LHMMXLHMMX.",
    ".LMMDXLMMMD.",
    ".MMDDXMMMDD.",
    "..XXLLMXDX..",
    ".LLXLHMMXMM.",
    "LHMMXMMDXMMD",
    "LMMDXDDXLMDD",
    ".MDDX.XMMDD.",
    "..DD...DDD..",
)
MUSHROOM = (
    "....LMMM....",
    "..LLLMMMMM..",
    ".LLHLMMMMMM.",
    ".LHLMMMMMMD.",
    "LLLMMMMMMMDD",
    "LMMMMMMMMDDD",
    "XDDDDDDDDDXX",
    "..scscscss..",
    "....cccs....",
    "....cccs....",
    "...ccccss...",
    "...cccsss...",
)
LEAF = (
    ".........LM.",
    ".......LLLM.",
    ".....LLLMXM.",
    "...LLLLMXMM.",
    "..LLHLMXMMD.",
    "..LHLXXMMMD.",
    ".LLLMXMMMD..",
    ".LLXXXMMMD..",
    ".LMXMMMMD...",
    "..XMMMDD....",
    ".bXDDD......",
    "b...........",
)
GRASS = (
    ".....L......",
    ".....LM.....",
    "L....LM....L",
    "LM...LM...LM",
    ".M...LM...M.",
    ".MM..LM..LM.",
    "..M..LM..M..",
    "..MM.MM.LM..",
    "...M.MM.M...",
    "...MMMMMD...",
    "....MMDD....",
    "....DDXD....",
)
SHARED = {"b": "bark", "g": "green_light", "G": "green", "e": "sea", "c": "cream", "s": "grey"}


def coloured(shape, gleam, light, main, dark, deep, marks=None):
    """`shape` in one look's colours; `marks` maps a tone's name to the cells of the shape it dots."""
    canvas = _canvas()
    names = dict(SHARED, H=gleam, L=light, M=main, D=dark, X=deep)
    for y, row in enumerate(shape):
        for x, key in enumerate(row):
            if key != ".":
                _put(canvas, x + 2, y + 2, C[names[key]])
    for name, cells in (marks or {}).items():
        for x, y in cells:
            _put(canvas, x + 2, y + 2, C[name])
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
        "fruta_roja": coloured(FRUIT, "cream", "red_light", "red", "bark", "plum"),
        "fruta_verde": coloured(FRUIT, "cream", "green_light", "green", "green_dark", "umber"),
        "fruta_amarilla": coloured(FRUIT, "white", "cream", "yellow", "tan", "brown"),
        "fruta_anaranjada": coloured(FRUIT, "cream", "tan", "orange", "brown", "bark", marks={"bark": ((5, 3), (4, 4), (3, 5), (3, 6), (3, 7), (3, 8), (4, 9), (5, 10), (6, 4), (6, 5), (6, 6), (6, 7), (6, 8), (6, 9), (6, 10), (8, 3), (9, 4), (9, 5), (9, 6), (9, 7), (9, 8), (8, 9), (7, 10))}),
        "fruta_pinta": coloured(FRUIT, "white", "cream", "skin", "peach", "brown", marks={"red": ((3, 7), (5, 5), (8, 5), (6, 8), (9, 8), (4, 9), (7, 10), (2, 5), (10, 6))}),
        "fruta_peluda": coloured(FRUIT, "skin", "peach", "fawn", "sienna", "bark", marks={"bark": ((2, 7), (4, 6), (6, 5), (8, 6), (5, 8), (7, 9), (9, 8), (3, 9), (5, 10)), "skin": ((3, 8), (6, 7), (8, 8))}),
        "baya_morada": coloured(BERRIES, "cream", "pink", "purple", "plum", "night"),
        "baya_negra": coloured(BERRIES, "ice", "blue", "indigo", "night", "night", marks={"ice": ((2, 3), (3, 4), (4, 3), (7, 3), (8, 4), (9, 3), (5, 7), (6, 8), (7, 7), (1, 8), (2, 9), (3, 8), (9, 8), (10, 9), (11, 8))}),
        "hongo_blanco": coloured(MUSHROOM, "white", "white", "cream", "grey", "stone"),
        "hongo_pardo": coloured(MUSHROOM, "skin", "peach", "fawn", "brown", "bark"),
        "hongo_rojo": coloured(MUSHROOM, "cream", "red_light", "red", "bark", "plum", marks={"white": ((3, 4), (4, 4), (6, 2), (7, 2), (8, 4), (9, 4), (6, 5), (1, 5))}),
        "hoja_ancha": coloured(LEAF, "cream", "green_light", "green", "sea", "green_dark", marks={"cream": ((7, 3), (7, 2), (5, 4), (5, 3), (3, 6), (3, 5), (9, 4), (10, 4), (7, 6), (8, 6), (6, 8), (7, 8))}),
        "hoja_brillosa": coloured(LEAF, "white", "mint", "jade", "pine", "pine", marks={"white": ((5, 3), (4, 4), (3, 5), (3, 6), (7, 2))}),
        "hoja_peluda": coloured(LEAF, "cream", "olive", "green_dark", "umber", "umber", marks={"cream": ((3, 4), (6, 3), (8, 2), (2, 6), (4, 6), (8, 5), (6, 7), (3, 8), (9, 3))}),
        "yerba_roja": coloured(GRASS, "cream", "red_light", "red", "bark", "plum"),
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
