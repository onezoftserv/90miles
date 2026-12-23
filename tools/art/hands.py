"""Build what the hands leave in the air and on the water (las-manos-en-la-obra) from tools/art/hands.txt.

The recipe draws, frame by frame, a blade's sweep, a jab, a spear thrust, the fishing float, its ripples and
splashes, and the cast net. This writes

- game/assets/art/fx/hands.png: every frame in a 40x40 cell, eight to a row, its anchor at the cell's middle;
- game/assets/art/fx/hands_frames.tres: the SpriteFrames, one animation a name.

Whole pixels and master palette colours only, no pack and no hand source; the same recipe gives the same bytes.
`python -I tools/art/hands.py --check` fails when the two files are not what the recipe gives.

Usage: python -I tools/art/hands.py [--recipe tools/art/hands.txt] [--out game/assets/art/fx] [--check]
"""
import argparse
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "hands.txt"
DEFAULT_OUT = palette.ART / "fx"
CELL = 40
MIDDLE = CELL // 2
COLUMNS = 8
MAX_FRAMES = 6
MAX_FPS = 12
NAME = re.compile(r"^[a-z][a-z_]*$")
## The letters of the drawings, master palette colours all.
LEGEND = {
    "#": "#222034", "f": "#ffffff", "g": "#cbdbfc", "G": "#9badb7", "b": "#8fe0f0",
    "r": "#ac3232", "R": "#d95763", "o": "#663931", "w": "#8f563b", "O": "#b57251", "p": "#d9a066",
    "m": "#c08a5a",
}


class HandsError(ValueError):
    """A recipe line the builder refuses."""


def _pair(text, line):
    try:
        x, y = (int(part) for part in text.split(","))
    except ValueError:
        raise HandsError(f"line {line}: {text!r} is not two whole numbers") from None
    return x, y


def _whole(text, line):
    try:
        return int(text)
    except ValueError:
        raise HandsError(f"line {line}: {text!r} is not a whole number") from None


def _letter(text, line):
    if text not in LEGEND:
        raise HandsError(f"line {line}: {text!r} is not in the legend")
    return text


def _put(frame, x, y, letter, line):
    if not (-MIDDLE <= x < MIDDLE and -MIDDLE <= y < MIDDLE):
        raise HandsError(f"line {line}: pixel ({x}, {y}) is off the cell")
    frame[(x, y)] = letter


def _pixels():
    return ((x, y) for y in range(-MIDDLE, MIDDLE) for x in range(-MIDDLE, MIDDLE))


def _in_disc(x, y, centre, radius):
    # By the pixel's middle, in half pixels so every number is whole.
    dx, dy = 2 * x + 1 - 2 * centre[0], 2 * y + 1 - 2 * centre[1]
    return dx * dx + dy * dy <= 4 * radius * radius


def _in_oval(x, y, centre, radii):
    dx, dy = 2 * x + 1 - 2 * centre[0], 2 * y + 1 - 2 * centre[1]
    rx, ry = 2 * radii[0], 2 * radii[1]
    return dx * dx * ry * ry + dy * dy * rx * rx <= rx * rx * ry * ry


def _crescent(frame, words, line):
    """( k c r c2 r2: the disc of radius r about c, less the one of radius r2 about c2."""
    if len(words) != 5:
        raise HandsError(f"line {line}: a crescent is '( k x,y r x,y r'")
    letter, outer, r, inner, r2 = _letter(words[0], line), _pair(words[1], line), _whole(words[2], line), _pair(words[3], line), _whole(words[4], line)
    for x, y in _pixels():
        if _in_disc(x, y, outer, r) and not _in_disc(x, y, inner, r2):
            _put(frame, x, y, letter, line)


def _turn(at, centre):
    """Whole-number order of a pixel round an oval: the half it is in, then along it."""
    x, y = at
    below = 2 * y + 1 > 2 * centre[1]
    return (1, -x) if below else (0, x)


def _oval(frame, words, line):
    """o k c radii [on off]: a 1 px oval outline, dashed when on and off are given."""
    if len(words) not in (3, 5):
        raise HandsError(f"line {line}: an oval is 'o k x,y rx,ry [on off]'")
    letter, centre, radii = _letter(words[0], line), _pair(words[1], line), _pair(words[2], line)
    on, off = (_whole(words[3], line), _whole(words[4], line)) if len(words) == 5 else (1, 0)
    edge = [at for at in _pixels() if _in_oval(*at, centre, radii)
            and not all(_in_oval(at[0] + dx, at[1] + dy, centre, radii) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))]
    for index, (x, y) in enumerate(sorted(edge, key=lambda at: (_turn(at, centre), at))):
        if index % (on + off) < on:
            _put(frame, x, y, letter, line)


def _mesh(frame, words, line):
    """% k c radii step: a net's mesh inside an oval, its strands `step` px apart both ways."""
    if len(words) != 4:
        raise HandsError(f"line {line}: a mesh is '% k x,y rx,ry step'")
    letter, centre, radii, step = _letter(words[0], line), _pair(words[1], line), _pair(words[2], line), _whole(words[3], line)
    if step < 2:
        raise HandsError(f"line {line}: strands {step} px apart are no net")
    for x, y in _pixels():
        if _in_oval(x, y, centre, radii) and ((x + y) % step == 0 or (x - y) % step == 0):
            _put(frame, x, y, letter, line)


SHAPES = {"(": _crescent, "o": _oval, "%": _mesh}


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
            if len(words) != 2 or not NAME.match(words[0]) or not words[1].isdigit() or not 0 < int(words[1]) <= MAX_FPS:
                raise HandsError(f"line {number}: {line!r} is not '= <name> <fps up to {MAX_FPS}>'")
            if any(name == words[0] for name, _, _ in pieces):
                raise HandsError(f"line {number}: {words[0]} is drawn twice")
            pieces.append((words[0], int(words[1]), []))
        elif line == "-":
            at = None
            if not pieces:
                raise HandsError(f"line {number}: a frame before any name")
            pieces[-1][2].append({})
        elif not pieces or not pieces[-1][2]:
            raise HandsError(f"line {number}: a drawing before any frame")
        elif line.startswith("@ "):
            at, row = _pair(words[0], number), 0
        elif at is not None:
            for column, letter in enumerate(line):
                if letter != ".":
                    _put(pieces[-1][2][-1], at[0] + column, at[1] + row, _letter(letter, number), number)
            row += 1
        elif line[:2] in ("( ", "o ", "% "):
            SHAPES[line[0]](pieces[-1][2][-1], words, number)
        else:
            raise HandsError(f"line {number}: {line!r} is not understood")
    for name, _, frames in pieces:
        if not frames or len(frames) > MAX_FRAMES or not all(frames):
            raise HandsError(f"{name} needs 1 to {MAX_FRAMES} frames, none of them empty")
    return pieces


def build(text, allowed):
    """The sheet and the resource's text."""
    off = sorted({colour for colour in LEGEND.values() if png.parse_colour(colour) not in {tuple(c[:3]) for c in allowed}})
    if off:
        raise HandsError("colours not in the master palette: " + ", ".join(off))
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
        animations.append(f'{{\n"frames": [{", ".join(shown)}],\n"loop": false,\n"name": &"{name}",\n"speed": {fps}.0\n}}')
    text = '[gd_resource type="SpriteFrames" format=3]\n\n[ext_resource type="Texture2D" path="res://assets/art/fx/hands.png" id="1_sheet"]\n\n'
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
    except (OSError, HandsError) as error:
        print(f"hands: {error}", file=sys.stderr)
        return 1
    picture, frames = args.out / "hands.png", args.out / "hands_frames.tres"
    if args.check:
        if png.read_png(picture) != sheet or frames.read_text(encoding="utf-8") != text:
            print("hands: hands.png or hands_frames.tres is not what hands.txt gives; run tools/art/hands.py", file=sys.stderr)
            return 1
        return 0
    png.write_png(picture, sheet)
    frames.write_text(text, encoding="utf-8", newline="\n")
    print(f"hands: {sheet.width}x{sheet.height}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
