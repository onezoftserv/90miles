"""Draw the animals' beats (los-bichos-vivos; art-pass "Animals move like animals").

From the text drawings of tools/art/beats.txt and the lists below this writes

- game/assets/art/creatures/<sheet>.png for each sheet of beats.txt, and <sheet>_frames.tres for one that
  names its animations there (the land crab's warning and pinch; the small crab of the beaches);
- game/assets/art/creatures/mosquitos.png and jejenes.png: the two clouds, each insect going round its own
  short curve, four pictures of the cloud in the air and two of it packed on whoever it bites;
- game/assets/art/fx/beast_fx.png and beast_fx_frames.tres: what an animal leaves when it moves: a puff of
  dust, a splash, a ring on the water and the skid of a stop, four 24x16 pictures each.

Every colour is the master palette's, every pixel whole. The same sources give the same bytes, and
`python -I tools/art/beats.py --check` fails when a tracked file is not what they give.

Usage: python -I tools/art/beats.py [--recipe tools/art/beats.txt] [--out game/assets/art] [--check]
"""
import argparse
import math
import pathlib
import re
import sys
from dataclasses import dataclass, field

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import fx  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "beats.txt"
DEFAULT_OUT = palette.ART
LEGEND = {"#": "#000000", "w": "#ffffff", "r": "#d95763", "R": "#ac3232", "o": "#df7126", "l": "#663931"}
SHEET = re.compile(r"^= ([a-z_]+) (\d+)x(\d+)$")
CELL = re.compile(r"^- ([a-z0-9]+)$")
MAX_FPS = 12.0
MAX_PICTURES = 4

## A cloud's insects: (x, y) it flies round, the curve's half width and height, where on it the insect
## starts (in quarter turns) and whether it is one of the big ones, whose wings show.
MOSQUITOS = [
    (4, 4, 2, 1, 0, True), (8, 2, 1, 2, 2, False), (12, 5, 2, 1, 1, True), (6, 7, 1, 1, 3, False),
    (10, 8, 2, 1, 2, False), (3, 9, 1, 2, 1, False), (13, 9, 1, 1, 0, False), (7, 11, 2, 1, 3, False),
]
JEJENES = [
    (2, 10, 1, 1, 0, False), (4, 7, 1, 2, 2, False), (5, 12, 2, 1, 1, False), (7, 9, 1, 1, 3, False),
    (8, 6, 2, 1, 0, False), (9, 12, 1, 1, 2, False), (10, 9, 1, 2, 1, False), (12, 7, 1, 1, 3, False),
    (12, 11, 2, 1, 2, False), (13, 9, 1, 1, 1, False), (6, 4, 1, 1, 1, False), (11, 4, 1, 1, 0, False),
]
CLOUDS = {"mosquitos": MOSQUITOS, "jejenes": JEJENES}
CLOUD_CELL = 16
CLOUD_SLOTS = "0 1 2 3 2 1"
## The biting cloud: every insect this much of the way in to the cloud's middle.
PACKED = 0.5
WING = "#45283c"

## Effect cells, and the line an effect stands on, from the cell's top.
FX_CELL = (24, 16)
FX_GROUND = 13
DUST = ("#f6dcb4", "#e4b488", "#c08a5a")
FOAM, PALE = "#ffffff", "#cbdbfc"
## Dust as clods (x from the middle, y over the ground, radius), a picture a list.
PUFF = [
    [(-4, 1, 2), (0, 2, 3), (4, 1, 2)],
    [(-7, 2, 2), (-3, 4, 3), (3, 4, 3), (7, 2, 2), (0, 1, 1)],
    [(-9, 3, 1), (-6, 6, 2), (0, 7, 1), (6, 6, 2), (9, 3, 1)],
    [(-10, 4, 0), (-7, 8, 0), (0, 10, 0), (7, 8, 0), (10, 4, 0)],
]
SKID = [
    [(-2, 0, 1), (1, 0, 0)],
    [(-3, 1, 1), (1, 1, 0)],
    [(-4, 2, 0), (0, 2, 0)],
    [(-4, 3, 0)],
]
## A splash: drops as (x, y over the water, height), over the ring's own pictures.
SPLASH = [
    [(-2, 1, 2), (0, 1, 4), (2, 1, 2)],
    [(-5, 2, 4), (-3, 1, 3), (0, 4, 2), (3, 1, 3), (5, 2, 4)],
    [(-7, 5, 2), (-4, 8, 1), (0, 7, 1), (4, 8, 1), (7, 5, 2)],
    [(-8, 2, 1), (-4, 4, 1), (5, 3, 1), (8, 2, 1)],
]
SPLASH_RINGS = [(8, 3, 9, 0), (13, 5, 3, 1), (18, 6, 2, 2), (22, 7, 1, 3)]
RINGS = [(6, 3, 9, 0), (12, 4, 3, 1), (17, 6, 2, 2), (21, 7, 1, 3)]
FX_ROWS = ("puff", "splash", "ring", "skid")
FX_FPS = 12


class BeatError(ValueError):
    """A line of the recipe the builder refuses."""


@dataclass
class Sheet:
    name: str
    size: tuple
    cells: dict = field(default_factory=dict)
    animations: list = field(default_factory=list)


def rgba(text):
    return png.parse_colour(text) + (255,)


def parse(text):
    """The sheets of a recipe, in its order."""
    sheets = []
    rows = None
    for number, raw in enumerate(text.splitlines(), 1):
        line = raw.rstrip()
        if not line or line.startswith("# ") or line == "#":
            continue
        if line.startswith("="):
            found = SHEET.match(line)
            if not found:
                raise BeatError(f"line {number}: {line!r} is not '= name WxH'")
            sheets.append(Sheet(found[1], (int(found[2]), int(found[3]))))
            rows = None
        elif not sheets:
            raise BeatError(f"line {number}: no sheet yet")
        elif line.startswith("- "):
            found = CELL.match(line)
            if not found or found[1] in sheets[-1].cells:
                raise BeatError(f"line {number}: {line!r} is not a new cell")
            rows = sheets[-1].cells[found[1]] = []
        elif line.startswith("> "):
            sheets[-1].animations.append(animation(line[2:].split(), sheets[-1], number))
            rows = None
        else:
            if rows is None or len(line) != sheets[-1].size[0] or set(line) - set(LEGEND) - {"."}:
                raise BeatError(f"line {number}: {line!r} is not a row of the cell")
            rows.append(line)
    for sheet in sheets:
        for name, drawn in sheet.cells.items():
            if len(drawn) != sheet.size[1]:
                raise BeatError(f"{sheet.name} {name}: {len(drawn)} rows, not {sheet.size[1]}")
    return sheets


def animation(words, sheet, number):
    """(name, fps, [(cell, beats)], loops) of an animation line."""
    try:
        name, fps, beats = words[0], float(words[1]), words[2:]
    except (IndexError, ValueError):
        raise BeatError(f"line {number}: an animation is '> name fps cell ...'") from None
    once = beats[-1:] == ["once"]
    frames = []
    for word in beats[:-1] if once else beats:
        cell, _, held = word.partition("*")
        if cell not in sheet.cells or (held and not held.isdigit()):
            raise BeatError(f"line {number}: {word!r} is no cell of {sheet.name}")
        frames.append((cell, int(held or 1)))
    if not frames or fps > MAX_FPS or len({cell for cell, _ in frames}) > MAX_PICTURES:
        raise BeatError(f"line {number}: 1 to {MAX_PICTURES} pictures at no more than {MAX_FPS:g} fps")
    return (name, fps, frames, not once)


def drawn_sheet(sheet):
    width, height = sheet.size
    image = png.blank(width * len(sheet.cells), height)
    for index, rows in enumerate(sheet.cells.values()):
        for y, row in enumerate(rows):
            for x, letter in enumerate(row):
                if letter != ".":
                    image.set(index * width + x, y, rgba(LEGEND[letter]))
    return image


def cloud(insects):
    """Six pictures of a cloud: four in the air, then two packed on whoever it bites."""
    image = png.blank(CLOUD_CELL * 6, CLOUD_CELL)
    middle = (CLOUD_CELL / 2.0, sum(at[1] for at in insects) / len(insects))
    for picture in range(6):
        biting = picture >= 4
        step = (picture - 4) * 2 if biting else picture
        for index, (x, y, wide, tall, turn, big) in enumerate(insects):
            angle = (turn + step * 0.75) * math.pi / 2.0
            at_x = x + wide * math.cos(angle)
            at_y = y + tall * math.sin(angle)
            if biting:
                at_x = middle[0] + (at_x - middle[0]) * PACKED
                at_y = middle[1] + (at_y - middle[1]) * PACKED
            px = min(max(int(math.floor(at_x + 0.5)), 1), CLOUD_CELL - 2)
            py = min(max(int(math.floor(at_y + 0.5)), 1), CLOUD_CELL - 2)
            left = picture * CLOUD_CELL
            image.set(left + px, py, rgba("#000000"))
            if big and (step + index) % 2 == 0:
                # Its wings, up at every other picture: a dark smudge over the body.
                image.set(left + px, py - 1, rgba("#000000"))
    return image


def clod(image, left, x, y, radius):
    """A hard-edged clod of dust: light from the top left, its rim round it."""
    ground = FX_GROUND
    middle = left + FX_CELL[0] // 2 + x
    top = ground - y - radius
    light, mid, rim = (rgba(c) for c in DUST)
    if radius == 0:
        image.set(middle, ground - y, rim)
        image.set(middle, ground - y - 1, light)
        return
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            if dx * dx + dy * dy > radius * radius + 1:
                continue
            at_x, at_y = middle + dx, top + dy
            if not (left <= at_x < left + FX_CELL[0] and 0 <= at_y <= ground):
                continue
            edge = (dx + 1) ** 2 + dy * dy > radius * radius + 1 or dx * dx + (dy + 1) ** 2 > radius * radius + 1
            image.set(at_x, at_y, rim if edge else light if dx + dy < 0 else mid)


def ripple(image, left, ring):
    """An oval on the water: (width, height, dash, gap); the near half white, the far half pale."""
    wide, tall, dash, gap = ring
    x0 = left + (FX_CELL[0] - wide) // 2
    y0 = FX_GROUND - tall // 2 - 1
    for index, (x, y) in enumerate(fx.oval_outline(wide, tall)):
        if gap == 0 or index % (dash + gap) < dash:
            image.set(x0 + x, y0 + y, rgba(FOAM if y + 0.5 > tall / 2.0 else PALE))


def effects():
    width, height = FX_CELL
    image = png.blank(width * 4, height * len(FX_ROWS))
    for row, name in enumerate(FX_ROWS):
        strip = png.blank(width * 4, height)
        for picture in range(4):
            left = picture * width
            if name in ("puff", "skid"):
                for x, y, radius in (PUFF if name == "puff" else SKID)[picture]:
                    clod(strip, left, x, y, radius)
            else:
                ripple(strip, left, (SPLASH_RINGS if name == "splash" else RINGS)[picture])
            if name == "splash":
                for x, y, tall in SPLASH[picture]:
                    for up in range(tall):
                        at_y = FX_GROUND - 1 - y - up
                        if at_y >= 0:
                            strip.set(left + width // 2 + x, at_y, rgba(PALE if up == 0 and tall > 1 else FOAM))
        image.paste(strip, 0, row * height)
    return image


def frames_file(picture, regions, animations):
    """A SpriteFrames resource: `regions` {cell: (x, y, w, h)}, `animations` (name, fps, [(cell, beats)], loops)."""
    lines = ['[gd_resource type="SpriteFrames" format=3]', "", f'[ext_resource type="Texture2D" path="{picture}" id="1_sheet"]', ""]
    for cell, region in regions.items():
        lines += [f'[sub_resource type="AtlasTexture" id="Cell_{cell}"]', 'atlas = ExtResource("1_sheet")',
                  f"region = Rect2({', '.join(map(str, region))})", ""]
    made = []
    for name, fps, frames, loops in animations:
        beats = ", ".join('{\n"duration": %s,\n"texture": SubResource("Cell_%s")\n}' % (float(beats), cell) for cell, beats in frames)
        made.append('{\n"frames": [%s],\n"loop": %s,\n"name": &"%s",\n"speed": %s\n}' % (beats, "true" if loops else "false", name, float(fps)))
    lines += ["[resource]", "animations = [%s]" % ", ".join(made), ""]
    return "\n".join(lines)


def build(text):
    """{path under the art folder: an image or a text} of everything the sources give."""
    made = {}
    for sheet in parse(text):
        made[f"creatures/{sheet.name}.png"] = drawn_sheet(sheet)
        if sheet.animations:
            width, height = sheet.size
            regions = {cell: (index * width, 0, width, height) for index, cell in enumerate(sheet.cells)}
            made[f"creatures/{sheet.name}_frames.tres"] = frames_file(f"res://assets/art/creatures/{sheet.name}.png", regions, sheet.animations)
    for name, insects in CLOUDS.items():
        made[f"creatures/{name}.png"] = cloud(insects)
        regions = {str(index): (index * CLOUD_CELL, 0, CLOUD_CELL, CLOUD_CELL) for index in range(6)}
        made[f"creatures/{name}_frames.tres"] = frames_file(f"res://assets/art/creatures/{name}.png", regions, [
            ("idle", 10, [(cell, 1) for cell in CLOUD_SLOTS.split()], True),
            ("prick", 12, [("4", 1), ("5", 1)], True),
        ])
    made["fx/beast_fx.png"] = effects()
    width, height = FX_CELL
    regions = {f"{name}_{index}": (index * width, row * height, width, height) for row, name in enumerate(FX_ROWS) for index in range(4)}
    made["fx/beast_fx_frames.tres"] = frames_file("res://assets/art/fx/beast_fx.png", regions,
                                                  [(name, FX_FPS, [(f"{name}_{index}", 1) for index in range(4)], False) for name in FX_ROWS])
    allowed = {tuple(c[:3]) for c in palette.load_palette()}
    for path, thing in made.items():
        if isinstance(thing, png.Image) and thing.colours() - allowed:
            raise BeatError(f"{path}: colours not in the master palette")
    return made


def same(path, thing):
    if not path.is_file():
        return False
    if isinstance(thing, png.Image):
        return png.read_png(path) == thing
    return path.read_text(encoding="utf-8") == thing


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    parser.add_argument("--recipe", default=str(DEFAULT_RECIPE))
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args(argv)
    try:
        made = build(pathlib.Path(args.recipe).read_text(encoding="utf-8"))
    except (BeatError, png.PngError, OSError) as error:
        print(f"beats.py: {error}", file=sys.stderr)
        return 1
    out = pathlib.Path(args.out)
    if args.check:
        stale = [path for path, thing in made.items() if not same(out / path, thing)]
        for path in stale:
            print(f"beats.py: {path} is not what the sources give", file=sys.stderr)
        return 1 if stale else 0
    for path, thing in made.items():
        target = out / path
        target.parent.mkdir(parents=True, exist_ok=True)
        if isinstance(thing, png.Image):
            png.write_png(target, thing)
        else:
            target.write_text(thing, encoding="utf-8")
    print(f"beats.py: wrote {len(made)} files to {out}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
