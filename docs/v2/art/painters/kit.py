"""What the painters of v2's drawings share (docs/v2/art/README.md): people put together from the game's own
parts, the grounds they stand on, the hours, and the boards that show a drawing beside a person.

Nothing here writes into game/: a painter of this folder writes its sheets in docs/v2/art/sheets/, at the size
the game will draw them, and its boards in docs/v2/art/boards/. Whoever builds a change of v2 copies the sheet
to where the change's page says. Standard library only; the same run always writes the same bytes. The painters
live beside the pages and not in tools/art because nothing here is part of the game before its change is built.

A picture is a png.Image; the brush box is tools/art/paint.py, one letter a palette colour.
"""
import json
import os
import pathlib
import re
import sys

HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[3]
sys.path.insert(0, str(ROOT / "tools" / "art"))
sys.path.insert(0, str(HERE))

import companions  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402
from paint import KEY_OF, RGBA, canvas, over  # noqa: E402

GAME = ROOT / "game"
ART = palette.ART
PARTS = ART / "characters" / "parts"
LOOKS = GAME / "scenes" / "npc" / "looks"
## Where the painters write; a test sends them elsewhere to compare.
OUT = pathlib.Path(os.environ.get("V2_ART_OUT") or HERE.parent)
SHEETS = OUT / "sheets"
BOARDS = OUT / "boards"
## Pictures of the game of 2026-12-22 the whole-screen boards are laid on: whole islands, screens (_frame) and the
## same by night (night/).
CAPTURES = HERE.parent / "captures"
CELL = 32
## The clothing key ramp every outfit is drawn in, light to dark, and the players' five colours in its place.
CLOTH = ("#b4ffe8", "#5ef0bc", "#2bb88a", "#157a5c")
PLAYERS = {
    "blue": ("#639bff", "#5b6ee1", "#3f3f74", "#222034"),
    "red": ("#d95763", "#ac3232", "#663931", "#45283c"),
    "yellow": ("#ffffff", "#fbf236", "#d9a066", "#8a6f30"),
    "green": ("#99e550", "#6abe30", "#37946e", "#4b692f"),
}
GROUNDS = ("beach", "dune", "canopy", "meadow", "hammock", "litter", "mud", "rock", "shingle", "cliff", "needles",
           "reef", "coral", "planks", "steel")
## The game's own tints (resources/day_cycle.tres), and the fog's grey laid half over (scenes/art FogOverlay).
HOURS = {"day": (1.0, 1.0, 1.0), "dawn": (0.95, 0.8, 0.75), "night": (0.42, 0.47, 0.72)}
FOG = (189, 201, 209)


# ---- people

def _swap(image, table):
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            pixel = image.get(x, y)
            if pixel[3] and pixel[:3] in table:
                out.set(x, y, table[pixel[:3]] + (255,))
    return out


def part(name, folder=None):
    """A look part's sheet (320x128): one of v2's own in `folder` first, then the game's."""
    for place in ([pathlib.Path(folder)] if folder else []) + [PARTS]:
        if (place / f"{name}.png").is_file():
            return png.read_png(place / f"{name}.png")
    raise SystemExit(f"no part {name}")


def person(body="body_man", skin=1, outfit="outfit_tee_shorts", hair="", item="", cloth=PLAYERS["blue"], folder=None):
    """The whole 320x128 sheet of somebody: poses.py says which cell is which pose."""
    ramps = png.read_png(ART / "palette" / "skin_ramps.png")
    skins = {ramps.get(x, 0)[:3]: ramps.get(x, skin)[:3] for x in range(4)}
    sheet = _swap(part(body, folder), skins)
    for name in (outfit, hair, item):
        if name:
            over(sheet, part(name, folder))
    return _swap(sheet, {png.parse_colour(key): png.parse_colour(colour) for key, colour in zip(CLOTH, cloth)})


def somebody(npc, looks=LOOKS, folder=None):
    """One of the game's own people by id, from their look file (scenes/npc/looks). Somebody of v2: `looks` is this
    folder's data/ and `folder` its sheets/people/."""
    text = (pathlib.Path(looks) / f"{npc}.tres").read_text(encoding="utf-8")

    def field(name, default=""):
        found = re.search(rf'^{name} = &?"?([^"\n]*)"?$', text, re.M)
        return found.group(1) if found else default
    ramp = CLOTH
    found = re.search(r"^clothing = PackedColorArray\(([^)]*)\)", text, re.M)
    if found:
        values = [float(v) for v in found.group(1).split(",")]
        ramp = ["#%02x%02x%02x" % tuple(round(v * 255) for v in values[i:i + 3]) for i in range(0, 16, 4)]
    return person(field("body_id", "body_man"), int(field("skin_row", "0")), field("outfit_id"), field("hair_id"),
                  field("item_id"), ramp, folder)


POSES = {"down": (0, 0), "side": (0, 1), "up": (0, 2), "crouch": (6, 0), "swim": (8, 0), "swim_up": (8, 2),
         "swim_side": (8, 1), "downed": (0, 3), "dead": (2, 3)}


LIES, LIE_DROP = ("downed", "dead"), 3  # PlayerPose.LIE_DROP_PX: the game draws whoever lies this much lower


def pose(sheet, name="down", frame=0):
    """One 32x32 cell of a person's sheet; the feet, or the head of whoever lies, are on its row 30."""
    column, row = POSES[name]
    cell = cut(sheet, (column + frame) * CELL, row * CELL, CELL, CELL)
    return cut(cell, 0, -LIE_DROP, CELL, CELL) if name in LIES else cell


def recipe_parts(recipe, out):
    """Builds the heads and clothes of a recipe written like tools/art/companions.json, into `out`."""
    pathlib.Path(out).mkdir(parents=True, exist_ok=True)
    data = json.loads(pathlib.Path(recipe).read_text(encoding="utf-8"))
    ids = [entry["id"] for group in ("parts", "recolours", "clothes") for entry in data.get(group, [])]
    code = companions.main(ids + ["--recipe", str(recipe), "--out", str(out)])
    if code:
        raise SystemExit(f"companions.py refused {recipe}")
    return ids


# ---- pictures

def cut(image, x, y, width, height):
    out = png.blank(width, height)
    for yy in range(height):
        for xx in range(width):
            if 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                out.set(xx, yy, image.get(x + xx, y + yy))
    return out


def side_by_side(images, gap=0):
    """The frames of a sheet in one row, tops level."""
    out = png.blank(sum(i.width for i in images) + gap * (len(images) - 1), max(i.height for i in images))
    x = 0
    for image in images:
        over(out, image, x, 0)
        x += image.width + gap
    return out


def write(image, name, folder=SHEETS):
    folder = pathlib.Path(folder)
    folder.mkdir(parents=True, exist_ok=True)
    png.write_png(folder / f"{name}.png", image)
    return folder / f"{name}.png"


def problems(image, outlined=("k", "n", "p", "q"), name="", open_edge=()):
    """What breaks docs/ART_RULES.md in a finished sheet: a colour out of the palette, a half-clear pixel, an
    edge pixel that is not one of the outline colours (`outlined`, () asks nothing) nor in `open_edge`."""
    found = []
    for y in range(image.height):
        for x in range(image.width):
            pixel = image.get(x, y)
            if not pixel[3]:
                continue
            if pixel[3] != 255:
                found.append(f"{name} ({x},{y}) is half clear")
            elif pixel[:3] not in KEY_OF:
                found.append(f"{name} ({x},{y}) is not a palette colour")
            elif outlined and KEY_OF[pixel[:3]] not in tuple(outlined) + tuple(open_edge):
                near = ((1, 0), (-1, 0), (0, 1), (0, -1))
                if any(not (0 <= x + dx < image.width and 0 <= y + dy < image.height) or not image.alpha(x + dx, y + dy)
                       for dx, dy in near):
                    found.append(f"{name} ({x},{y}) has no outline")
    return found


# ---- boards

def ground(name, width, height):
    """`width` x `height` px of a ground of the game (GROUNDS or "sea"), laid as the game lays it."""
    if name == "sea":
        tile = png.read_png(ART / "sea" / "water.png")
    else:
        tile = cut(png.read_png(ART / "terrain" / "fills.png"), GROUNDS.index(name) * 64, 0, 64, 64)
    out = png.blank(width, height)
    for y in range(height):
        for x in range(width):
            out.set(x, y, tile.get(x % tile.width, y % tile.height)[:3] + (255,))
    return out


def at_hour(image, hour):
    """The picture under the game's tint of an hour ("day", "dawn", "night"), or in "fog"."""
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = image.get(x, y)
            if hour == "fog":
                out.set(x, y, tuple((v + f) // 2 for v, f in zip((r, g, b), FOG)) + (a,))
            else:
                out.set(x, y, tuple(round(v * t) for v, t in zip((r, g, b), HOURS[hour])) + (a,))
    return out


def scaled(image, times):
    out = png.blank(image.width * times, image.height * times)
    for y in range(out.height):
        for x in range(out.width):
            out.set(x, y, image.get(x // times, y // times))
    return out


def shadow(image, foot_x, foot_y, width):
    """The flat shadow the game puts under what stands, `width` px wide."""
    from paint import ellipse
    ellipse(image, foot_x + 1, foot_y, width / 2, max(1.5, width / 9), "n")
    return image


def line_up(things, under="beach", hour="day", gap=10, margin=8, who=None, height=0):
    """Pictures on one ground with their feet on one line and a person first, for size. `things` are images
    whose lowest drawn row is the foot; `who` is a 32x32 person ("" for nobody)."""
    who = pose(person(hair="hair_1"), "down") if who is None else who
    row = ([who] if who else []) + list(things)
    tall = max(height, max(i.height for i in row)) + margin * 2
    out = ground(under, sum(i.width for i in row) + gap * (len(row) - 1) + margin * 2, tall)
    x = margin
    for image in row:
        foot = max((y for y in range(image.height) for xx in range(image.width) if image.alpha(xx, y)), default=0)
        over(out, image, x, tall - margin - 1 - foot)
        x += image.width + gap
    return at_hour(out, hour) if hour != "day" else out


def stacked(images, gap=4, key="n"):
    """Boards one under another on a dark sheet."""
    out = canvas(max(i.width for i in images), sum(i.height for i in images) + gap * (len(images) - 1), key)
    y = 0
    for image in images:
        over(out, image, 0, y)
        y += image.height + gap
    return out


__all__ = ["RGBA", "canvas", "over"]
