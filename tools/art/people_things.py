"""Draw the things people sit round (la-gente-tambien; art-pass "The dominoes have a table").

From the text drawings of tools/art/people_things.txt this writes game/assets/art/fx/<name>.png for each
picture: today the dominoes' table, three planks over a fish crate. The tiles on it are laid by the game
(game/scenes/art/domino_table.gd), because each hand is played.

Every colour is the master palette's, every pixel whole. The same source gives the same bytes, and
`python -I tools/art/people_things.py --check` fails when a tracked picture is not what it gives.

Usage: python -I tools/art/people_things.py [--recipe tools/art/people_things.txt] [--out game/assets/art/fx] [--check]
"""
import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

DEFAULT_RECIPE = pathlib.Path(__file__).resolve().parent / "people_things.txt"
DEFAULT_OUT = palette.ART / "fx"
LEGEND = {"#": "222034", "a": "eec39a", "b": "d9a066", "s": "b57251", "c": "8f563b", "d": "663931"}
PICTURE = re.compile(r"^= ([a-z_]+) (\d+)x(\d+)$")


class ThingError(ValueError):
    """A line of the recipe that is not a drawing's."""


def rgba(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4)) + (255,)


def parse(text):
    """The recipe's pictures: name -> png.Image."""
    drawn, name, size, rows = {}, None, (0, 0), []

    def close(number):
        if name is None:
            return
        if len(rows) != size[1]:
            raise ThingError(f"line {number}: {name} has {len(rows)} rows, not {size[1]}")
        image = png.Image(*size)
        for y, row in enumerate(rows):
            for x, mark in enumerate(row):
                if mark != ".":
                    image.set(x, y, rgba(LEGEND[mark]))
        drawn[name] = image

    number = 0
    for number, line in enumerate(text.splitlines(), 1):
        line = line.rstrip()
        # A row of pixels may start with the outline's own mark, so notes are only read before the first.
        if not line or (name is None and line.startswith("#")):
            continue
        found = PICTURE.match(line)
        if found:
            close(number)
            name, size, rows = found.group(1), (int(found.group(2)), int(found.group(3))), []
            if name in drawn:
                raise ThingError(f"line {number}: {name} is drawn twice")
            continue
        if name is None:
            raise ThingError(f"line {number}: pixels before a picture's name")
        if len(line) != size[0]:
            raise ThingError(f"line {number}: {len(line)} pixels, not {size[0]}")
        for mark in line:
            if mark != "." and mark not in LEGEND:
                raise ThingError(f"line {number}: no colour {mark!r}")
        rows.append(line)
    close(number + 1)
    return drawn


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--recipe", type=pathlib.Path, default=DEFAULT_RECIPE)
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--check", action="store_true", help="compare with the tracked pictures, write nothing")
    args = parser.parse_args(argv)
    wrong = []
    for name, image in parse(args.recipe.read_text(encoding="utf-8")).items():
        path = args.out / f"{name}.png"
        if args.check:
            if not path.exists() or bytes(png.read_png(path).pixels) != bytes(image.pixels):
                wrong.append(f"{path}: not what the recipe gives")
            continue
        path.parent.mkdir(parents=True, exist_ok=True)
        png.write_png(path, image)
    for line in wrong:
        print(line, file=sys.stderr)
    return 1 if wrong else 0


if __name__ == "__main__":
    sys.exit(main())
