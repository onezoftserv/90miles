"""Build the companions' own look parts (openspec change caras-conocidas).

Papo, Dayana and El Chino are composed like the players (LookComposer) from the people parts in
game/assets/art/characters/parts/. Each one's head (the hair, Papo's moustache, El Chino's cap and
glasses) is a hair-layer part of its own, drawn here from the recipe tools/art/companions.json and
never from a pack file, so it rebuilds anywhere (CI has no packs).

A part in the recipe is its frame 0 for each facing ("down", "side", "up"), written as rows of
characters, each character a master palette colour of the part's "legend" and "." for none. The
rest of the part's sheet follows the rules every hair part already follows:
- a walk frame is frame 0 raised by the walk's bob (BOB): the tracked hair_1, hair_2, hair_4,
  hair_6, hair_7 and hair_cap rebuild that way pixel for pixel (`rebuild`, tested);
- the crouch, swim, downed and dead cells come from poses.build_sheet, like compose.py's parts;
- the sheet is rimmed in the part's outline colour over its body sheet (rim.py --over), so an
  edge the body covers keeps its colour, and it must keep poses.invariant_problems' invariant.

Writes game/assets/art/characters/parts/<id>.png; the part's LookPart .tres beside it is data
written by hand. Nothing is written when any part is refused, and a second run writes the same
bytes.

la-tablilla: the recipe's "overlays" are status overlays, 32x32 stills laid over a companion's
standing frame while a status holds (Dayana's splint). Each is drawn from its "rows" with its
"legend" like a facing's frame 0, with no walk, pose or rim, and written to
game/assets/art/characters/status/<id>.png; the status that shows it names the PNG in its NPC file.

Recipe: {"parts": [{"id": "hair_papo", "over": "body_man", "outline": "#000000",
"legend": {"K": "#000000", ...}, "down": [rows], "side": [rows], "up": [rows]}],
"overlays": [{"id": "splint_dayana", "legend": {...}, "rows": [rows]}]}. Each facing
holds 1 to 32 rows of exactly 32 characters, top row first; missing rows are empty. Row 0 stays
empty (the bob would raise it out of the cell), and every legend key is drawn somewhere.

Usage: python -I tools/art/companions.py [part or overlay ids] [--recipe tools/art/companions.json]
       [--parts game/assets/art/characters/parts] [--out game/assets/art/characters/parts]
       [--status-out game/assets/art/characters/status]
       [--palette game/assets/art/palette/master_palette.png] [--tuning game/resources/art_tuning.tres]
"""
import argparse
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import palette  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402
import rim  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "companions.json"
DEFAULT_PARTS = palette.ART / "characters" / "parts"
DEFAULT_STATUS = palette.ART / "characters" / "status"
## How far each of the six walk frames is raised against frame 0 (a hair rises with the body's
## step on frames 1, 2, 4 and 5).
BOB = (0, -1, -1, 0, -1, -1)
PART_ID = re.compile(r"^hair_[a-z0-9_]+$")
OVERLAY_ID = re.compile(r"^[a-z][a-z0-9_]*$")
LEGEND_KEY = re.compile(r"^[A-Za-z0-9]$")
EMPTY = "."


class CompanionError(ValueError):
    """A recipe entry the builder refuses."""


def load_recipe(path=DEFAULT_RECIPE):
    data = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    parts = data.get("parts")
    if not isinstance(parts, list) or not parts:
        raise CompanionError(f"{path} has no \"parts\" list")
    return data


def bobbed(frame, dy):
    """`frame` moved `dy` pixels down (up when negative); what leaves the cell is refused."""
    out = png.blank(poses.CELL, poses.CELL)
    for y in range(poses.CELL):
        for x in range(poses.CELL):
            pixel = frame.get(x, y)
            if pixel[3] == 0:
                continue
            if not 0 <= y + dy < poses.CELL:
                raise CompanionError(f"the walk's bob pushes the pixel ({x}, {y}) out of its cell")
            out.set(x, y + dy, pixel)
    return out


def walk_of(frames):
    """The six walk frames of each facing, from its frame 0."""
    return {facing: [bobbed(frames[facing], dy) for dy in BOB] for facing in poses.FACINGS}


def sheet_of(frames, part_id, body, outline_colours, outline):
    """The part's sheet from its frame 0 per facing: walk by the bob, the made cells by the pose
    rules, then the rim over `body`; raises CompanionError when it breaks the invariant."""
    sheet = poses.build_sheet(walk_of(frames), part_id)
    sheet = rim.rim(sheet, outline_colours, cell=poses.CELL, over=body, outline=outline)
    problems = poses.invariant_problems(sheet, part_id, outline_colours, over=body)
    if problems:
        raise CompanionError("\n".join(problems))
    return sheet


def rebuild(sheet, part_id, body, outline_colours, outline=(0, 0, 0)):
    """A shipped part's sheet made again from its own frame 0 cells (the method's proof)."""
    frames = {facing: poses.cell(sheet, 0, row) for row, facing in enumerate(poses.FACINGS)}
    return sheet_of(frames, part_id, body, outline_colours, outline)


def _legend(part, palette_colours):
    legend = part.get("legend")
    if not isinstance(legend, dict) or not legend:
        raise CompanionError(f"{part['id']}: no \"legend\"")
    colours = {}
    for key, text in legend.items():
        if not LEGEND_KEY.match(str(key)):
            raise CompanionError(f"{part['id']}: legend key {key!r} is not one letter or digit")
        try:
            colour = png.parse_colour(text)
        except (ValueError, png.PngError) as error:
            raise CompanionError(f"{part['id']}: legend {key} {text!r} is not #rrggbb") from error
        if colour not in palette_colours:
            raise CompanionError(f"{part['id']}: legend {key} {text} is not a master palette colour")
        colours[key] = colour
    return colours


def frame_of(part, facing, colours):
    """One facing's frame 0, drawn from its rows."""
    rows = part.get(facing)
    if not isinstance(rows, list) or not 1 <= len(rows) <= poses.CELL:
        raise CompanionError(f"{part['id']}: \"{facing}\" must hold 1 to {poses.CELL} rows")
    frame = png.blank(poses.CELL, poses.CELL)
    for y, row in enumerate(rows):
        if not isinstance(row, str) or len(row) != poses.CELL:
            raise CompanionError(f"{part['id']}: {facing} row {y} is not {poses.CELL} characters")
        for x, key in enumerate(row):
            if key == EMPTY:
                continue
            if key not in colours:
                raise CompanionError(f"{part['id']}: {facing} row {y} uses {key!r}, which the legend lacks")
            frame.set(x, y, colours[key] + (255,))
    if frame.is_empty():
        raise CompanionError(f"{part['id']}: {facing} draws nothing")
    return frame


def build_part(part, parts_dir, palette_colours, outline_colours):
    """One part's sheet from its recipe entry."""
    for key in ("id", "over", "outline", "legend", *poses.FACINGS):
        if key not in part:
            raise CompanionError(f"part {part.get('id', '?')} has no \"{key}\"")
    part_id = str(part["id"])
    if not PART_ID.match(part_id):
        raise CompanionError(f"part id {part_id!r} is not hair_ followed by lower-case letters, digits and _")
    outline = png.parse_colour(part["outline"])
    if outline not in [tuple(c[:3]) for c in outline_colours]:
        raise CompanionError(f"{part_id}: outline {part['outline']} is not in the outline set")
    if not re.match(r"^body_[a-z0-9_]+$", str(part["over"])):
        raise CompanionError(f"{part_id}: \"over\" must name a body part")
    body_path = pathlib.Path(parts_dir) / f"{part['over']}.png"
    if not body_path.is_file():
        raise CompanionError(f"{part_id}: its body {body_path} is not built")
    body = png.read_png(body_path)
    colours = _legend(part, palette_colours)
    frames = {facing: frame_of(part, facing, colours) for facing in poses.FACINGS}
    drawn = {key for facing in poses.FACINGS for row in part[facing] for key in row}
    unused = sorted(set(colours) - drawn)
    if unused:
        raise CompanionError(f"{part_id}: legend {', '.join(unused)} is never drawn")
    try:
        return sheet_of(frames, part_id, body, outline_colours, outline)
    except poses.PoseError as error:
        raise CompanionError(str(error)) from error


def build_overlay(entry, palette_colours):
    """One status overlay (la-tablilla): its 32x32 still, drawn from its rows."""
    for key in ("id", "legend", "rows"):
        if key not in entry:
            raise CompanionError(f"overlay {entry.get('id', '?')} has no \"{key}\"")
    overlay_id = str(entry["id"])
    if not OVERLAY_ID.match(overlay_id):
        raise CompanionError(f"overlay id {overlay_id!r} is not lower-case letters, digits and _")
    colours = _legend(entry, palette_colours)
    frame = frame_of(entry, "rows", colours)
    drawn = {key for row in entry["rows"] for key in row}
    unused = sorted(set(colours) - drawn)
    if unused:
        raise CompanionError(f"{overlay_id}: legend {', '.join(unused)} is never drawn")
    return frame


def build_overlays(entries, out, palette_colours, log=print):
    """Builds every overlay first, then writes them all, so a refused one leaves none behind."""
    built = {}
    for entry in entries:
        built[str(entry.get("id"))] = build_overlay(entry, palette_colours)
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for overlay_id, frame in built.items():
        png.write_png(out / f"{overlay_id}.png", frame)
        log(f"companions: {overlay_id} -> {out / (overlay_id + '.png')}")
    return built


def build_parts(parts, parts_dir, out, palette_colours, outline_colours, log=print):
    """Builds every part first, then writes them all, so a refused part leaves none behind."""
    built = {}
    for part in parts:
        built[str(part.get("id"))] = build_part(part, parts_dir, palette_colours, outline_colours)
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for part_id, sheet in built.items():
        png.write_png(out / f"{part_id}.png", sheet)
        log(f"companions: {part_id} -> {out / (part_id + '.png')}")
    return built


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("ids", nargs="*", help="the parts and overlays to build (default: all, in file order)")
    parser.add_argument("--recipe", default=str(DEFAULT_RECIPE))
    parser.add_argument("--parts", default=str(DEFAULT_PARTS), help="the folder holding the body sheets")
    parser.add_argument("--out", default=str(DEFAULT_PARTS))
    parser.add_argument("--status-out", default=str(DEFAULT_STATUS), help="where status overlays are written")
    parser.add_argument("--palette", default=str(palette.MASTER_PALETTE))
    parser.add_argument("--tuning", default=str(palette.TUNING))
    args = parser.parse_args(argv)
    try:
        recipe = load_recipe(args.recipe)
        parts = recipe["parts"]
        overlays = recipe.get("overlays", [])
        if not isinstance(overlays, list):
            raise CompanionError(f"{args.recipe}: \"overlays\" is not a list")
        if args.ids:
            unknown = set(args.ids) - {p.get("id") for p in parts} - {o.get("id") for o in overlays}
            if unknown:
                raise CompanionError(f"no such part or overlay: {', '.join(sorted(unknown))}")
            parts = [p for p in parts if p.get("id") in args.ids]
            overlays = [o for o in overlays if o.get("id") in args.ids]
        colours = palette.load_palette(args.palette)
        # Every entry is built before anything is written, so a refused one leaves no file behind.
        for entry in overlays:
            build_overlay(entry, colours)
        build_parts(parts, args.parts, args.out, colours, palette.outline_set(args.tuning))
        build_overlays(overlays, args.status_out, colours)
    except (CompanionError, png.PngError, OSError, json.JSONDecodeError) as error:
        print(f"companions: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
