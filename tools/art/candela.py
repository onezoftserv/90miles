"""Build the flames and the smoke (la-candela-viva) from tools/art/candela.txt.

The recipe draws, frame by frame, a camp fire's low, leaping and dying flames, the flames of a torch and a
chismosa with what holds them, the licks under a pot, a burnt place on the sand, and the puffs all the smoke of
the game is made of. This writes

- game/assets/art/fx/candela.png: every frame in a 40x40 cell, eight to a row, its anchor at the cell's middle;
- game/assets/art/fx/candela_frames.tres: the SpriteFrames, one animation a name.

Whole pixels and master palette colours only, no pack and no hand source; the same recipe gives the same bytes.
`python -I tools/art/candela.py --check` fails when the two files are not what the recipe gives.

Usage: python -I tools/art/candela.py [--recipe tools/art/candela.txt] [--out game/assets/art/fx] [--check]
"""
import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "candela.txt"
DEFAULT_OUT = palette.ART / "fx"
CELL = 40
MIDDLE = CELL // 2
COLUMNS = 8
MAX_FRAMES = 6
MAX_FPS = 12
NAME = re.compile(r"^[a-z][a-z_]*$")
## The letters of the drawings, master palette colours all. # is the dark tone the fire's own sheet is
## outlined in.
LEGEND = {
    "#": "#45283c", "a": "#df7126", "b": "#fbf236", "c": "#ffffff", "d": "#ac3232", "R": "#d95763",
    "g": "#cbdbfc", "G": "#9badb7", "e": "#696a6a", "E": "#595652", "k": "#222034", "w": "#b57251", "W": "#8f563b",
}


class CandelaError(ValueError):
    """A recipe line the builder refuses."""


def _put(frame, x, y, letter, line):
    if letter not in LEGEND:
        raise CandelaError(f"line {line}: {letter!r} is not in the legend")
    if not (-MIDDLE <= x < MIDDLE and -MIDDLE <= y < MIDDLE):
        raise CandelaError(f"line {line}: pixel ({x}, {y}) is off the cell")
    frame[(x, y)] = letter


def _corner(text, line):
    try:
        x, y = (int(part) for part in text.split(","))
    except ValueError:
        raise CandelaError(f"line {line}: {text!r} is not two whole numbers") from None
    return x, y


def _name(text, pieces, line):
    if not NAME.match(text):
        raise CandelaError(f"line {line}: {text!r} is no name")
    if any(name == text for name, _, _ in pieces):
        raise CandelaError(f"line {line}: {text} is drawn twice")
    return text


def _recoloured(words, pieces, line):
    """~ name from ab cd: the frames of `from`, letter a drawn as b, c as d."""
    if len(words) < 3 or any(len(pair) != 2 for pair in words[2:]):
        raise CandelaError(f"line {line}: a copy is '~ <name> <from> ab cd'")
    source = next((piece for piece in pieces if piece[0] == words[1]), None)
    if source is None:
        raise CandelaError(f"line {line}: nothing named {words[1]} is drawn above")
    swaps = {pair[0]: pair[1] for pair in words[2:]}
    frames = []
    for drawn in source[2]:
        frame = {}
        for (x, y), letter in drawn.items():
            _put(frame, x, y, swaps.get(letter, letter), line)
        frames.append(frame)
    return _name(words[0], pieces, line), source[1], frames


def parse(text):
    """[(name, fps, [{(x, y): letter}, ...]), ...] in the recipe's order."""
    pieces, at, row = [], None, 0
    for number, raw in enumerate(text.splitlines(), 1):
        line = raw.rstrip()
        if line.startswith(";") or not line:
            at = None
            continue
        words = line[2:].split()
        if line.startswith("= "):
            at = None
            if len(words) != 2 or not words[1].isdigit() or not 0 < int(words[1]) <= MAX_FPS:
                raise CandelaError(f"line {number}: {line!r} is not '= <name> <fps up to {MAX_FPS}>'")
            pieces.append((_name(words[0], pieces, number), int(words[1]), []))
        elif line.startswith("~ "):
            at = None
            pieces.append(_recoloured(words, pieces, number))
        elif line == "-":
            at = None
            if not pieces:
                raise CandelaError(f"line {number}: a frame before any name")
            pieces[-1][2].append({})
        elif not pieces or not pieces[-1][2]:
            raise CandelaError(f"line {number}: a drawing before any frame")
        elif line.startswith("@ "):
            at, row = _corner(words[0], number), 0
        elif at is not None:
            for column, letter in enumerate(line):
                if letter != ".":
                    _put(pieces[-1][2][-1], at[0] + column, at[1] + row, letter, number)
            row += 1
        else:
            raise CandelaError(f"line {number}: {line!r} is not understood")
    for name, _, frames in pieces:
        if not frames or len(frames) > MAX_FRAMES or not all(frames):
            raise CandelaError(f"{name} needs 1 to {MAX_FRAMES} frames, none of them empty")
    return pieces


def build(text, allowed):
    """The sheet and the resource's text."""
    off = sorted({colour for colour in LEGEND.values() if png.parse_colour(colour) not in {tuple(c[:3]) for c in allowed}})
    if off:
        raise CandelaError("colours not in the master palette: " + ", ".join(off))
    pieces = parse(text)
    count = sum(len(frames) for _, _, frames in pieces)
    sheet = png.blank(COLUMNS * CELL, -(-count // COLUMNS) * CELL)
    textures, animations, index = [], [], 0
    for name, fps, frames in pieces:
        shown = []
        for frame in frames:
            ox, oy = index % COLUMNS * CELL, index // COLUMNS * CELL
            for (x, y), letter in frame.items():
                sheet.set(ox + MIDDLE + x, oy + MIDDLE + y, (*png.parse_colour(LEGEND[letter]), 255))
            textures.append(f'[sub_resource type="AtlasTexture" id="Frame_{index}"]\natlas = ExtResource("1_sheet")\nregion = Rect2({ox}, {oy}, {CELL}, {CELL})\n')
            shown.append(f'{{\n"duration": 1.0,\n"texture": SubResource("Frame_{index}")\n}}')
            index += 1
        animations.append(f'{{\n"frames": [{", ".join(shown)}],\n"loop": true,\n"name": &"{name}",\n"speed": {fps}.0\n}}')
    text = '[gd_resource type="SpriteFrames" format=3]\n\n[ext_resource type="Texture2D" path="res://assets/art/fx/candela.png" id="1_sheet"]\n\n'
    text += "\n".join(textures) + f'\n[resource]\nanimations = [{", ".join(animations)}]\n'
    return sheet, text


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--recipe", type=pathlib.Path, default=DEFAULT_RECIPE)
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    try:
        sheet, text = build(args.recipe.read_text(encoding="utf-8"), palette.load_palette(palette.MASTER_PALETTE))
    except (OSError, CandelaError) as error:
        print(f"candela: {error}", file=sys.stderr)
        return 1
    picture, frames = args.out / "candela.png", args.out / "candela_frames.tres"
    if args.check:
        if png.read_png(picture) != sheet or frames.read_text(encoding="utf-8") != text:
            print("candela: candela.png or candela_frames.tres is not what candela.txt gives; run tools/art/candela.py", file=sys.stderr)
            return 1
        return 0
    png.write_png(picture, sheet)
    frames.write_text(text, encoding="utf-8", newline="\n")
    print(f"candela: {sheet.width}x{sheet.height}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
