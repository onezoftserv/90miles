"""Build the body's gestures (la-gente-se-mueve; art-pass "Body gestures") from tools/art/gestures.txt.

The recipe says, for each frame of each gesture, which cell of the frame layout (poses.py) it is made of, how
its head, torso and legs move in whole pixels, and what its arms look like as a text drawing. This writes

- game/assets/art/characters/gestures.png: the arm drawings, one 32x32 cell each, ten to a row, in key colours
  (the clothing key ramp, skin row 0, the outline, wood and foam, and ERASE for a pixel to rub out);
- game/assets/art/characters/gestures.tres: the GestureArt resource, every animation and its frames.

LookComposer lays them over each look at load time, in the look's own skin and cloth. The same recipe gives the
same bytes. `python -I tools/art/gestures.py --check` fails when the two files are not what the recipe gives.

Usage: python -I tools/art/gestures.py [--recipe tools/art/gestures.txt] [--out game/assets/art/characters] [--check]
"""
import argparse
import pathlib
import re
import sys
from dataclasses import dataclass, field

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "gestures.txt"
DEFAULT_OUT = palette.ART / "characters"
CELL = poses.CELL
COLUMNS = 10
FACINGS = poses.FACINGS
## A pixel of an arm drawing that rubs out what is under it. A palette green nothing on a body uses.
ERASE = "#6abe30"
## The drawing's letters. Cloth is row 0 of player_ramps.png (the clothing key ramp), skin row 0 of
## skin_ramps.png; the composer swaps the skin to the look's row.
LEGEND = {
    "x": ERASE, "#": "#000000",
    "1": "#b4ffe8", "2": "#5ef0bc", "3": "#2bb88a", "4": "#157a5c",
    "W": "#ffedde", "X": "#eec39a", "Y": "#dca68d", "Z": "#8f563b",
    "o": "#663931", "O": "#b57251", "p": "#d9a066", "f": "#ffffff", "g": "#cbdbfc", "c": "#639bff", "t": "#d95763",
}
MOVES = ("head", "torso", "legs", "all")
NAME = re.compile(r"^[a-z]+$")


class GestureError(ValueError):
    """A recipe line the builder refuses."""


@dataclass
class Frame:
    source: tuple
    head: tuple = (0, 0)
    torso: tuple = (0, 0)
    legs: tuple = (0, 0)
    head_from: tuple = None
    head_flip: bool = False
    legs_from: tuple = None
    behind: bool = False
    mirror: bool = False
    eyes_shut: bool = False
    wet: bool = False
    like: str = ""
    pixels: dict = field(default_factory=dict)
    arms: int = -1


@dataclass
class Gesture:
    name: str
    facing: str
    fps: float
    loop: bool
    frames: list


def _pair(text, line):
    parts = text.split(",")
    try:
        if len(parts) != 2:
            raise ValueError
        return (int(parts[0]), int(parts[1]))
    except ValueError:
        raise GestureError(f"line {line}: {text!r} is not two whole numbers") from None


def _cell(text, line):
    column, row = _pair(text, line)
    if not (0 <= column < poses.COLUMNS and 0 <= row < poses.ROWS):
        raise GestureError(f"line {line}: cell {text} is off the frame layout")
    return (column, row)


def _frame(words, facing, line):
    frame = Frame(source=(0, FACINGS.index(facing)))
    whole = (0, 0)
    for word in words:
        key, _, value = word.partition("=")
        if key == "from":
            frame.source = _cell(value, line)
        elif key == "all":
            whole = _pair(value, line)
        elif key in MOVES:
            setattr(frame, key, _pair(value, line))
        elif key == "headfrom":
            parts = value.split(",")
            frame.head_from = _cell(",".join(parts[:2]), line)
            frame.head_flip = parts[2:] == ["flip"]
        elif key == "legsfrom":
            frame.legs_from = _cell(value, line)
        elif word == "behind":
            frame.behind = True
        elif word == "mirror":
            frame.mirror = True
        elif word == "eyes=shut":
            frame.eyes_shut = True
        elif word == "wet":
            frame.wet = True
        elif key == "like":
            frame.like = value
        else:
            raise GestureError(f"line {line}: {word!r} is not a frame setting")
    for part in ("head", "torso", "legs"):
        moved = getattr(frame, part)
        setattr(frame, part, (moved[0] + whole[0], moved[1] + whole[1]))
    return frame


def _line_points(start, end):
    (x0, y0), (x1, y1) = start, end
    steps = max(abs(x1 - x0), abs(y1 - y0))
    if steps == 0:
        return [start]
    # Whole numbers only, halves rounded up, so every machine draws the same line.
    return [((2 * x0 * steps + 2 * (x1 - x0) * i + steps) // (2 * steps), (2 * y0 * steps + 2 * (y1 - y0) * i + steps) // (2 * steps)) for i in range(steps + 1)]


def parse(text):
    """The recipe's gestures, in order, every `like` still to be settled."""
    gestures, at, row = [], None, 0
    for number, raw in enumerate(text.splitlines(), 1):
        line = raw.rstrip()
        if at is not None and line and line[0] not in "=-@|" and not (line.startswith("# ") or line == "#"):
            frame = gestures[-1].frames[-1]
            for column, letter in enumerate(line):
                if letter == ".":
                    continue
                if letter not in LEGEND:
                    raise GestureError(f"line {number}: {letter!r} is not in the legend")
                _put(frame, at[0] + column, at[1] + row, letter, number)
            row += 1
            continue
        if not line or line.startswith("#"):
            at = None
            continue
        words = line[1:].split()
        if line[0] == "=":
            at = None
            if len(words) not in (3, 4) or not NAME.match(words[0]) or words[1] not in FACINGS or words[3:] not in ([], ["once"]):
                raise GestureError(f"line {number}: {line!r} is not '= <gesture> <facing> <fps> [once]'")
            if any(g.name == words[0] and g.facing == words[1] for g in gestures):
                raise GestureError(f"line {number}: {words[0]}_{words[1]} is drawn twice")
            gestures.append(Gesture(words[0], words[1], float(words[2]), not words[3:], []))
        elif not gestures:
            raise GestureError(f"line {number}: a frame before any gesture")
        elif line[0] == "-":
            at = None
            gestures[-1].frames.append(_frame(words, gestures[-1].facing, number))
        elif not gestures[-1].frames:
            raise GestureError(f"line {number}: a drawing before any frame")
        elif line[0] == "@":
            at, row = _pair(words[0], number), 0
        elif line[0] == "|":
            if len(words) != 3 or words[2] not in LEGEND:
                raise GestureError(f"line {number}: {line!r} is not '| x0,y0 x1,y1 k'")
            for x, y in _line_points(_pair(words[0], number), _pair(words[1], number)):
                _put(gestures[-1].frames[-1], x, y, words[2], number)
        else:
            raise GestureError(f"line {number}: {line!r} is not understood")
    for gesture in gestures:
        if not gesture.frames:
            raise GestureError(f"{gesture.name}_{gesture.facing} has no frame")
    return gestures


def _put(frame, x, y, letter, number):
    if not (0 <= x < CELL and 0 <= y < CELL):
        raise GestureError(f"line {number}: pixel ({x}, {y}) is off the frame")
    frame.pixels[(x, y)] = letter


def settle(gestures):
    """Every frame's arms: its own drawing, or the one it is `like` with its own laid over, mirrored if it says so."""
    named = {f"{g.name}_{g.facing}_{i}": f for g in gestures for i, f in enumerate(g.frames)}
    for key, frame in named.items():
        if not frame.like:
            continue
        other = named.get(frame.like)
        if other is None or other.like:
            raise GestureError(f"{key} is like {frame.like}, which has no drawing of its own")
        borrowed = {((CELL - 1 - x) if frame.mirror else x, y): k for (x, y), k in other.pixels.items()}
        borrowed.update(frame.pixels)
        frame.pixels = borrowed
    return gestures


def lay_out(gestures):
    """The arm drawings as one sheet, each different drawing once, and every frame's cell on it."""
    cells = []
    for gesture in gestures:
        for frame in gesture.frames:
            if not frame.pixels:
                frame.arms = -1
                continue
            key = tuple(sorted(frame.pixels.items()))
            if key not in cells:
                cells.append(key)
            frame.arms = cells.index(key)
    rows = max(1, -(-len(cells) // COLUMNS))
    sheet = png.blank(COLUMNS * CELL, rows * CELL)
    for index, cell in enumerate(cells):
        ox, oy = index % COLUMNS * CELL, index // COLUMNS * CELL
        for (x, y), letter in cell:
            sheet.set(ox + x, oy + y, (*png.parse_colour(LEGEND[letter])[:3], 255))
    return sheet


def resource(gestures):
    """gestures.tres as text: one PackedInt32Array a frame, in GestureArt.FIELDS order."""
    out = ['[gd_resource type="Resource" script_class="GestureArt" format=3]', "",
           '[ext_resource type="Script" path="res://scripts/art/gesture_art.gd" id="1_script"]',
           '[ext_resource type="Texture2D" path="res://assets/art/characters/gestures.png" id="2_arms"]', "",
           "[resource]", 'script = ExtResource("1_script")', 'arms = ExtResource("2_arms")',
           "gestures = Dictionary[StringName, Array]({"]
    rows = []
    for gesture in gestures:
        frames = []
        for frame in gesture.frames:
            head_from = frame.head_from or frame.source
            legs_from = frame.legs_from or frame.source
            numbers = [*frame.source, *head_from, int(frame.head_flip), *legs_from, *frame.head, *frame.torso, *frame.legs,
                       frame.arms, int(frame.behind), int(frame.eyes_shut), int(frame.wet)]
            frames.append(f"PackedInt32Array({', '.join(str(n) for n in numbers)})")
        rows.append(f'&"{gesture.name}_{gesture.facing}": [{gesture.fps:g}, {"true" if gesture.loop else "false"}, {", ".join(frames)}]')
    out.append(",\n".join(rows))
    out.append("})")
    return "\n".join(out) + "\n"


def build(text):
    gestures = settle(parse(text))
    sheet = lay_out(gestures)
    return sheet, resource(gestures), gestures


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--recipe", type=pathlib.Path, default=DEFAULT_RECIPE)
    parser.add_argument("--out", type=pathlib.Path, default=DEFAULT_OUT)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    try:
        sheet, text, gestures = build(args.recipe.read_text(encoding="utf-8"))
    except (OSError, GestureError) as error:
        print(f"gestures: {error}", file=sys.stderr)
        return 1
    picture, data = args.out / "gestures.png", args.out / "gestures.tres"
    if args.check:
        made = png.read_png(picture)
        same = (made.width, made.height) == (sheet.width, sheet.height) and all(
            made.get(x, y) == sheet.get(x, y) for y in range(sheet.height) for x in range(sheet.width))
        if not same or data.read_text(encoding="utf-8") != text:
            print("gestures: gestures.png or gestures.tres is not what gestures.txt gives; run tools/art/gestures.py", file=sys.stderr)
            return 1
        return 0
    png.write_png(picture, sheet)
    data.write_text(text, encoding="utf-8", newline="\n")
    print(f"gestures: {len(gestures)} animations, {sum(len(g.frames) for g in gestures)} frames, {sheet.width}x{sheet.height} arms")
    return 0


if __name__ == "__main__":
    sys.exit(main())
