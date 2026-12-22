"""Draw the touch buttons' pictures (OpenSpec change con-los-dedos).

From tools/art/touch_icons.json it writes, in cream from the master palette on nothing:

- art/touch/touch_icons.png: one 16x16 picture a button, side by side in the recipe's order;
- fonts/touch_symbols.png and .fnt: the same pictures at 8x8 as letters (U+E100 on), so a prompt
  can name a button by the picture that is on it: "[hand] Recoger";
- fonts/touch_symbols_large.png and .fnt: at 12x12, for the large letters.

Two runs give the same files byte for byte. Usage: python3 -I tools/art/touch.py [--out game/assets]
"""
import argparse
import json
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = HERE / "touch_icons.json"
OUT = HERE.parents[1] / "game" / "assets"
FIRST_LETTER = 0xE100
CREAM = (255, 237, 222, 255)
WHITE = (255, 255, 255, 255)
BIG = 16
LARGE = 12
SMALL = 8
# A letter's size, the height of its row, its foot and how far down its picture begins: the small ones fill
# the row, the large ones stand between the large font's brackets (its foot is the bottom of the row).
FONTS = {"small": ("touch_symbols", "TouchSymbols", SMALL, 8, 8, 0), "large": ("touch_symbols_large", "TouchSymbolsLarge", LARGE, 16, 16, 2)}


class RecipeError(ValueError):
    pass


def read(path=RECIPE):
    """[(name, 16 rows of 16, 12 rows of 12, 8 rows of 8)] in the recipe's order."""
    icons = []
    for entry in json.loads(pathlib.Path(path).read_text(encoding="utf-8"))["icons"]:
        for key, side in (("big", BIG), ("large", LARGE), ("small", SMALL)):
            rows = entry[key]
            if len(rows) != side or any(len(row) != side or set(row) - {"#", "."} for row in rows):
                raise RecipeError(f"{entry['name']}: {key} must be {side} rows of {side}, '#' or '.'")
        icons.append((entry["name"], entry["big"], entry["large"], entry["small"]))
    if len({name for name, *_rows in icons}) != len(icons):
        raise RecipeError("two icons have one name")
    return icons


def strip(rows_of_each, side, colour):
    image = png.Image(side * len(rows_of_each), side)
    for index, rows in enumerate(rows_of_each):
        for y, row in enumerate(rows):
            for x, mark in enumerate(row):
                if mark == "#":
                    image.set(index * side + x, y, colour)
    return image


def font(count, size):
    file, face, side, row, foot, down = FONTS[size]
    lines = [
        f'info face="{face}" size={row} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0',
        f'common lineHeight={row} base={foot} scaleW={side * count} scaleH={side} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4',
        f'page id=0 file="{file}.png"',
        f"chars count={count}",
    ]
    for index in range(count):
        lines.append(f"char id={FIRST_LETTER + index} x={index * side} y=0 width={side} height={side} xoffset=0 yoffset={down} xadvance={side} page=0 chnl=15")
    return "\n".join(lines) + "\n"


def main(argv=None):
    parser = argparse.ArgumentParser(description="Draw the touch buttons' pictures.")
    parser.add_argument("--recipe", type=pathlib.Path, default=RECIPE)
    parser.add_argument("--out", type=pathlib.Path, default=OUT)
    asked = parser.parse_args(argv)
    try:
        icons = read(asked.recipe)
    except (OSError, KeyError, ValueError) as error:
        print(f"touch: {error}", file=sys.stderr)
        return 1
    (asked.out / "art/touch").mkdir(parents=True, exist_ok=True)
    (asked.out / "fonts").mkdir(parents=True, exist_ok=True)
    png.write_png(asked.out / "art/touch/touch_icons.png", strip([big for _name, big, _large, _small in icons], BIG, CREAM))
    for size, drawn in (("small", [small for _name, _big, _large, small in icons]), ("large", [large for _name, _big, large, _small in icons])):
        file, _face, side, *_row = FONTS[size]
        png.write_png(asked.out / f"fonts/{file}.png", strip(drawn, side, WHITE))
        (asked.out / f"fonts/{file}.fnt").write_text(font(len(icons), size), encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
