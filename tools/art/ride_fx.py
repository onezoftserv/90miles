"""Build what the sea does to a vessel (la-balsa-se-mece; art-pass "Blows, wreckage and what they throw up")
from tools/art/ride_fx.txt: the splashes, the splinters, the wreckage and the bubbles, each picture's frames side
by side in game/assets/art/sea/<picture>.png. The recipe's head says how a drawing is written. The same recipe
gives the same bytes.

Usage: python -I tools/art/ride_fx.py [--recipe tools/art/ride_fx.txt] [--out game/assets/art/sea] [--check]
"""
import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "ride_fx.txt"
DEFAULT_OUT = palette.ART / "sea"
## The drawing's letters, every one a colour of the master palette.
LEGEND = {
    "#": "#000000", "f": "#ffffff", "g": "#cbdbfc", "c": "#8fe0f0", "s": "#9badb7",
    "o": "#663931", "O": "#8f563b", "p": "#d9a066", "q": "#eec39a",
    "k": "#3f3f74", "b": "#306082", "B": "#5b6ee1", "l": "#639bff",
    "r": "#595652", "R": "#847e87",
    "m": "#524b24", "n": "#8a6f30", "y": "#fbf236", "u": "#2a5578",
}
PICTURE = re.compile(r"^= ([a-z_]+) (\d+)x(\d+)$")


class RecipeError(ValueError):
    """A recipe line the builder refuses."""


def parse(text):
    """{picture: (width, height, [frame rows, ...])}, in the recipe's order."""
    made = {}
    rows = None
    for number, line in enumerate(text.splitlines(), 1):
        line = line.rstrip()
        if not line or line.startswith("# "):
            continue
        if line == "#":
            continue
        head = PICTURE.match(line)
        if head:
            name = head.group(1)
            if name in made:
                raise RecipeError(f"line {number}: {name} is drawn twice")
            size = (int(head.group(2)), int(head.group(3)))
            made[name] = (*size, [])
            rows = None
        elif line.startswith("= "):
            raise RecipeError(f"line {number}: a picture is '= <name> <width>x<height>'")
        elif line == "-" or line.startswith("- "):
            if not made:
                raise RecipeError(f"line {number}: a frame before any picture")
            rows = []
            made[name][2].append(rows)
        else:
            if rows is None:
                raise RecipeError(f"line {number}: a row before any frame")
            wrong = sorted(set(line) - set(LEGEND) - {"."})
            if wrong:
                raise RecipeError(f"line {number}: no colour for {' '.join(wrong)}")
            if len(line) > size[0] or len(rows) >= size[1]:
                raise RecipeError(f"line {number}: outside the {size[0]}x{size[1]} frame")
            rows.append(line)
    return made


def draw(picture):
    """The picture's sheet, its frames side by side."""
    width, height, frames = picture
    sheet = png.Image(width * len(frames), height)
    for index, rows in enumerate(frames):
        for y, row in enumerate(rows):
            for x, letter in enumerate(row):
                if letter != ".":
                    value = LEGEND[letter]
                    sheet.set(index * width + x, y, tuple(int(value[at:at + 2], 16) for at in (1, 3, 5)) + (255,))
    return sheet


def main(argv=None):
    parser = argparse.ArgumentParser(description="Build the sea's splashes, splinters and wreckage.")
    parser.add_argument("--recipe", type=pathlib.Path, default=DEFAULT_RECIPE)
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--check", action="store_true", help="fail when the files are not what the recipe gives")
    args = parser.parse_args(argv)
    try:
        made = parse(args.recipe.read_text(encoding="utf-8"))
    except RecipeError as error:
        print(f"ride_fx: {args.recipe}: {error}", file=sys.stderr)
        return 1
    stale = 0
    for name, picture in made.items():
        path = args.out / f"{name}.png"
        sheet = draw(picture)
        if args.check:
            same = path.is_file() and _pixels(png.read_png(path)) == _pixels(sheet)
            if not same:
                print(f"ride_fx: {path} is not what the recipe gives", file=sys.stderr)
                stale += 1
        else:
            png.write_png(path, sheet)
            print(f"ride_fx: {path} ({sheet.width}x{sheet.height})")
    return 1 if stale else 0


def _pixels(image):
    return (image.width, image.height, [image.get(x, y) for y in range(image.height) for x in range(image.width)])


if __name__ == "__main__":
    sys.exit(main())
