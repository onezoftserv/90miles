"""Draw the touch buttons' pictures (OpenSpec change con-los-dedos).

From tools/art/touch_icons.json it writes, in cream from the master palette on nothing:

- art/touch/touch_icons.png: one 16x16 picture a button, side by side in the recipe's order;
- fonts/touch_symbols.png and .fnt: the same pictures at 8x8 as letters (U+E100 on), so a prompt
  can name a button by the picture that is on it: "[hand] Recoger".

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
SMALL = 8


class RecipeError(ValueError):
    pass


def read(path=RECIPE):
    """[(name, 16 rows of 16, 8 rows of 8)] in the recipe's order."""
    icons = []
    for entry in json.loads(pathlib.Path(path).read_text(encoding="utf-8"))["icons"]:
        for key, side in (("big", BIG), ("small", SMALL)):
            rows = entry[key]
            if len(rows) != side or any(len(row) != side or set(row) - {"#", "."} for row in rows):
                raise RecipeError(f"{entry['name']}: {key} must be {side} rows of {side}, '#' or '.'")
        icons.append((entry["name"], entry["big"], entry["small"]))
    if len({name for name, _big, _small in icons}) != len(icons):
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


def font(count):
    lines = [
        f'info face="TouchSymbols" size={SMALL} bold=0 italic=0 charset="" unicode=1 stretchH=100 smooth=0 aa=1 padding=0,0,0,0 spacing=0,0 outline=0',
        f'common lineHeight={SMALL} base={SMALL} scaleW={SMALL * count} scaleH={SMALL} pages=1 packed=0 alphaChnl=0 redChnl=4 greenChnl=4 blueChnl=4',
        'page id=0 file="touch_symbols.png"',
        f"chars count={count}",
    ]
    for index in range(count):
        lines.append(f"char id={FIRST_LETTER + index} x={index * SMALL} y=0 width={SMALL} height={SMALL} xoffset=0 yoffset=0 xadvance={SMALL} page=0 chnl=15")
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
    png.write_png(asked.out / "art/touch/touch_icons.png", strip([big for _name, big, _small in icons], BIG, CREAM))
    png.write_png(asked.out / "fonts/touch_symbols.png", strip([small for _name, _big, small in icons], SMALL, WHITE))
    (asked.out / "fonts/touch_symbols.fnt").write_text(font(len(icons)), encoding="utf-8", newline="\n")
    return 0


if __name__ == "__main__":
    sys.exit(main())
