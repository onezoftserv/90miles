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

mono-y-pomo: a part may also be an item ("item_..."), drawn like a head: Papo's flask hangs at his
belt, and the belt rises with the step on the same frames as the head, so its walk is its frame 0
raised by the same bob. The recipe's "recolours" are parts made from a tracked outfit sheet by a
colour map ("from", "map"): every mapped colour is swapped, every other colour is kept, so the
alpha mask, the poses and the rim are the source's (El Chino's tracksuit is the soldiers' uniform
in the clothing key ramp, with white trim and sneakers). A map key must be a colour of the source
and a value a master palette colour, and the result must keep the pose invariant over its body.

el-chama: the recipe's "figures" are parts of another figure than the MetroCity one (poses.py's
boy, Yunior's): a tracked sheet ("from") with three torso rows taken out of each walk frame
(poses.shrink_walk), every pose made by that figure's rules, the hand fix tools/art/fixes/<id>.png
laid on as compose.py lays one, and the rim, over the figure's body for an overlay; it must keep
the pose invariant by its figure's rules. A part whose "over" is a body of another figure (hair_yunior
over body_boy) is drawn on that figure's rows and made by its rules.

la-panza: a "figures" entry of the panza figure (Marisol's, seven months pregnant) has a "bump" in
place of the shrink: per facing, a "mode" (poses.BUMP_MODES) and frame 0's belly drawn like a facing
of a part ("legend", "rows"), laid on each walk frame raised by the bob (poses.bump_walk). "around"
lays a pixel only where the grown body the figure comes from and the part's own frame have room, so
an arm swung forward stays in front of the belly; "over" lays it on the shirt. The grown body is the
entry's "from" for a body and its body's "from" for an outfit.

cada-cual-con-lo-suyo: the recipe's "clothes" are outfits cut from a tracked one ("from"), so an
NPC can wear a housecoat, a guayabera or a baseball uniform and still walk, crouch and lie by the
rules every outfit follows. On each of the source's walk frames, in this order: "map" swaps colours
from the shoulders to the belt and "legs" from the first row under it (LEGS_ROW), "cut" takes pixels
away so the skin shows (a vest's sleeves), and each "lay" draws a piece like a facing of a part,
its first row at "top". A piece laid "on" stays on the cloth of the frame (a print, a tie), one laid
"over" goes anywhere (a skirt). All of it is raised by the walk's bob. The shades at SLEEVE_CELLS of
the standing front frame are the ones the drawn arms of a gesture take, so they stay the source's.

Recipe: {"parts": [{"id": "hair_papo", "over": "body_man", "outline": "#000000",
"legend": {"K": "#000000", ...}, "down": [rows], "side": [rows], "up": [rows]}],
"recolours": [{"id": "outfit_tracksuit", "from": "outfit_uniform", "over": "body_man",
"map": {"#8f974a": "#ffffff", ...}}],
"clothes": [{"id": "outfit_bata", "from": "outfit_tee_shorts", "over": "body_woman",
"outline": "#000000", "map": {...}, "legs": {...}, "cut": {"down": {"top": 18, "rows": [rows]}},
"lay": {"down": [{"mode": "over", "top": 25, "legend": {...}, "rows": [rows]}]}}],
"overlays": [{"id": "splint_dayana", "legend": {...}, "rows": [rows]}],
"figures": [{"id": "body_boy", "from": "body_man", "figure": "boy", "outline": "#000000"},
{"id": "outfit_tee_shorts_boy", "from": "outfit_tee_shorts", "figure": "boy", "over": "body_boy",
"outline": "#000000"}, {"id": "body_woman_panza", "from": "body_woman", "figure": "panza",
"outline": "#000000", "bump": {"side": {"mode": "around", "legend": {...}, "rows": [rows]}}}]}. Each facing
holds 1 to 32 rows of exactly 32 characters, top row first; missing rows are empty. Row 0 stays
empty (the bob would raise it out of the cell), and every legend key is drawn somewhere.

Usage: python -I tools/art/companions.py [part, recolour, clothes, overlay or figure ids] [--recipe tools/art/companions.json]
       [--parts game/assets/art/characters/parts] [--out game/assets/art/characters/parts] [--fixes tools/art/fixes]
       [--status-out game/assets/art/characters/status]
       [--palette game/assets/art/palette/master_palette.png] [--tuning game/resources/art_tuning.tres]
"""
import argparse
import json
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import compose  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import poses  # noqa: E402
import rim  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "companions.json"
DEFAULT_PARTS = palette.ART / "characters" / "parts"
DEFAULT_STATUS = palette.ART / "characters" / "status"
DEFAULT_FIXES = HERE / "fixes"
## How far each of the six walk frames is raised against frame 0 (a hair rises with the body's
## step on frames 1, 2, 4 and 5).
BOB = (0, -1, -1, 0, -1, -1)
PART_ID = re.compile(r"^(hair|item)_[a-z0-9_]+$")
RECOLOUR_ID = re.compile(r"^outfit_[a-z0-9_]+$")
BODY_ID = re.compile(r"^body_[a-z0-9_]+$")
FIGURE_PART_ID = re.compile(r"^(body|outfit)_[a-z0-9_]+$")
OVERLAY_ID = re.compile(r"^[a-z][a-z0-9_]*$")
## cada-cual-con-lo-suyo: a frame at rest's first row under the belt, and how a piece of clothing lies.
LEGS_ROW = 25
LAY_MODES = ("on", "over")
CUT_KEY = "x"
## The standing front frame's cells a gesture's arms take their four shades from (GesturePainter).
SLEEVE_CELLS = ((13, 22), (15, 22), (14, 22), (12, 22))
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


def sheet_of(frames, part_id, body, outline_colours, outline, figure=""):
    """The part's sheet from its frame 0 per facing: walk by the bob, the made cells by its
    figure's pose rules, then the rim over `body`; raises CompanionError when it breaks the
    invariant."""
    sheet = poses.build_sheet(walk_of(frames), part_id, figure)
    sheet = rim.rim(sheet, outline_colours, cell=poses.CELL, over=body, outline=outline)
    problems = poses.invariant_problems(sheet, part_id, outline_colours, over=body, figure=figure)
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


def _body(entry, entry_id, parts_dir):
    """The body sheet an entry's "over" names, which it is rimmed and checked over."""
    if not BODY_ID.match(str(entry["over"])):
        raise CompanionError(f"{entry_id}: \"over\" must name a body part")
    body_path = pathlib.Path(parts_dir) / f"{entry['over']}.png"
    if not body_path.is_file():
        raise CompanionError(f"{entry_id}: its body {body_path} is not built")
    return png.read_png(body_path)


def _figure(entry, entry_id):
    """The figure the body an entry's "over" names is drawn on (el-chama)."""
    over = str(entry["over"])
    if over not in poses.BODY_FIGURES:
        raise CompanionError(f"{entry_id}: its body {over} has no figure in poses.BODY_FIGURES")
    return poses.BODY_FIGURES[over]


def build_part(part, parts_dir, palette_colours, outline_colours, built=None):
    """One part's sheet from its recipe entry (over a body from `built` when it was just made)."""
    for key in ("id", "over", "outline", "legend", *poses.FACINGS):
        if key not in part:
            raise CompanionError(f"part {part.get('id', '?')} has no \"{key}\"")
    part_id = str(part["id"])
    if not PART_ID.match(part_id):
        raise CompanionError(f"part id {part_id!r} is not hair_ or item_ followed by lower-case letters, digits and _")
    outline = png.parse_colour(part["outline"])
    if outline not in [tuple(c[:3]) for c in outline_colours]:
        raise CompanionError(f"{part_id}: outline {part['outline']} is not in the outline set")
    body = (built or {}).get(str(part["over"])) or _body(part, part_id, parts_dir)
    colours = _legend(part, palette_colours)
    frames = {facing: frame_of(part, facing, colours) for facing in poses.FACINGS}
    drawn = {key for facing in poses.FACINGS for row in part[facing] for key in row}
    unused = sorted(set(colours) - drawn)
    if unused:
        raise CompanionError(f"{part_id}: legend {', '.join(unused)} is never drawn")
    try:
        return sheet_of(frames, part_id, body, outline_colours, outline, _figure(part, part_id))
    except poses.PoseError as error:
        raise CompanionError(str(error)) from error


def _colour_map(entry, recolour_id, source_colours, palette_colours):
    """The entry's "map" as RGB pairs: each key a colour of the source, each value a palette colour."""
    raw = entry.get("map")
    if not isinstance(raw, dict) or not raw:
        raise CompanionError(f"{recolour_id}: no \"map\"")
    mapping = {}
    for key, value in raw.items():
        try:
            source, target = png.parse_colour(key), png.parse_colour(value)
        except (ValueError, png.PngError) as error:
            raise CompanionError(f"{recolour_id}: map {key!r} -> {value!r} is not #rrggbb to #rrggbb") from error
        if source not in source_colours:
            raise CompanionError(f"{recolour_id}: map {key} is not a colour of {entry['from']}")
        if target not in palette_colours:
            raise CompanionError(f"{recolour_id}: map {key} -> {value} is not a master palette colour")
        if target == source:
            raise CompanionError(f"{recolour_id}: map {key} -> {value} maps a colour to itself")
        mapping[source] = target
    return mapping


def build_recolour(entry, parts_dir, palette_colours, outline_colours):
    """One recoloured part (mono-y-pomo): the tracked sheet "from" names with the map's colours
    swapped and every other colour kept; raises CompanionError when it breaks the invariant."""
    for key in ("id", "from", "over", "map"):
        if key not in entry:
            raise CompanionError(f"recolour {entry.get('id', '?')} has no \"{key}\"")
    recolour_id, source_id = str(entry["id"]), str(entry["from"])
    if not RECOLOUR_ID.match(recolour_id):
        raise CompanionError(f"recolour id {recolour_id!r} is not outfit_ followed by lower-case letters, digits and _")
    if not RECOLOUR_ID.match(source_id) or source_id == recolour_id:
        raise CompanionError(f"{recolour_id}: \"from\" must name another outfit part")
    source_path = pathlib.Path(parts_dir) / f"{source_id}.png"
    if not source_path.is_file():
        raise CompanionError(f"{recolour_id}: its source {source_path} is not built")
    body = _body(entry, recolour_id, parts_dir)
    source = png.read_png(source_path)
    mapping = _colour_map(entry, recolour_id, source.colours(), palette_colours)
    sheet = source.copy()
    for y in range(source.height):
        for x in range(source.width):
            pixel = source.get(x, y)
            if pixel[3] and pixel[:3] in mapping:
                sheet.set(x, y, mapping[pixel[:3]] + (pixel[3],))
    problems = poses.invariant_problems(sheet, recolour_id, outline_colours, over=body, figure=_figure(entry, recolour_id))
    if problems:
        raise CompanionError("\n".join(problems))
    return sheet


def _swap_of(entry, key, source_colours, palette_colours):
    """cada-cual-con-lo-suyo: an entry's "map" or "legs" as RGB pairs, empty when it has none."""
    if key not in entry:
        return {}
    return _colour_map({"from": entry["from"], "map": entry[key]}, str(entry["id"]), source_colours, palette_colours)


def _from_top(entry_id, piece, facing):
    """A piece's rows with the empty ones above its "top" put back."""
    top, rows = piece.get("top", 0), piece.get("rows")
    if not isinstance(top, int) or not 0 <= top < poses.CELL or not isinstance(rows, list):
        raise CompanionError(f"{entry_id}: a {facing} piece needs \"rows\" and a \"top\" from 0 to {poses.CELL - 1}")
    return [EMPTY * poses.CELL] * top + rows


def _cuts(entry_id, cut):
    """Per facing, the pixels of frame 0 taken away."""
    found = {}
    for facing, piece in cut.items():
        if facing not in poses.FACINGS:
            raise CompanionError(f"{entry_id}: cut facing {facing!r} is not one of {', '.join(poses.FACINGS)}")
        drawing = {"id": f"{entry_id} cut", facing: _from_top(entry_id, piece, facing)}
        frame = frame_of(drawing, facing, {CUT_KEY: (0, 0, 0)})
        found[facing] = [(x, y) for y in range(poses.CELL) for x in range(poses.CELL) if frame.get(x, y)[3]]
    return found


def _lays(entry_id, lay, palette_colours):
    """Per facing, the pieces laid on frame 0 in order, each (mode, pixels)."""
    found = {}
    for facing, pieces in lay.items():
        if facing not in poses.FACINGS:
            raise CompanionError(f"{entry_id}: lay facing {facing!r} is not one of {', '.join(poses.FACINGS)}")
        found[facing] = []
        for piece in pieces:
            if piece.get("mode") not in LAY_MODES:
                raise CompanionError(f"{entry_id}: a {facing} piece's \"mode\" must be one of {', '.join(LAY_MODES)}")
            drawing = {"id": f"{entry_id} {facing}", "legend": piece.get("legend"), facing: _from_top(entry_id, piece, facing)}
            colours = _legend(drawing, palette_colours)
            frame = frame_of(drawing, facing, colours)
            unused = sorted(set(colours) - {key for row in piece["rows"] for key in row})
            if unused:
                raise CompanionError(f"{entry_id}: a {facing} piece's legend {', '.join(unused)} is never drawn")
            pixels = [(x, y, frame.get(x, y)) for y in range(poses.CELL) for x in range(poses.CELL) if frame.get(x, y)[3]]
            found[facing].append((piece["mode"], pixels))
    return found


def _dressed(source, bob, maps, cuts, lays, outline):
    """One walk frame of the source outfit, recoloured, cut and laid on."""
    upper, legs = maps
    frame = source.copy()
    for y in range(poses.CELL):
        mapping = legs if y >= LEGS_ROW + bob else upper
        for x in range(poses.CELL):
            pixel = source.get(x, y)
            if pixel[3] and pixel[:3] in mapping:
                frame.set(x, y, mapping[pixel[:3]] + (pixel[3],))
    for x, y in cuts:
        if 0 <= y + bob:
            frame.set(x, y + bob, (0, 0, 0, 0))
    for mode, pixels in lays:
        cloth = frame.copy()
        for x, y, rgba in pixels:
            at = cloth.get(x, y + bob)
            if mode == "on" and (at[3] == 0 or at[:3] in outline):
                continue
            frame.set(x, y + bob, rgba)
    return frame


def build_clothes(entry, parts_dir, palette_colours, outline_colours):
    """cada-cual-con-lo-suyo: one outfit cut from the tracked one "from" names; raises CompanionError
    when it breaks the invariant or changes a shade the arms of a gesture take."""
    for key in ("id", "from", "over", "outline"):
        if key not in entry:
            raise CompanionError(f"clothes {entry.get('id', '?')} has no \"{key}\"")
    entry_id, source_id = str(entry["id"]), str(entry["from"])
    if not RECOLOUR_ID.match(entry_id) or not RECOLOUR_ID.match(source_id) or source_id == entry_id:
        raise CompanionError(f"clothes {entry_id!r} and their \"from\" must be two outfit_ parts")
    outline = png.parse_colour(entry["outline"])
    rims = {tuple(c[:3]) for c in outline_colours}
    if outline not in rims:
        raise CompanionError(f"{entry_id}: outline {entry['outline']} is not in the outline set")
    source_path = pathlib.Path(parts_dir) / f"{source_id}.png"
    if not source_path.is_file():
        raise CompanionError(f"{entry_id}: its source {source_path} is not built")
    body = _body(entry, entry_id, parts_dir)
    source = png.read_png(source_path)
    maps = tuple(_swap_of(entry, key, source.colours(), palette_colours) for key in ("map", "legs"))
    cuts = _cuts(entry_id, entry.get("cut", {}))
    lays = _lays(entry_id, entry.get("lay", {}), palette_colours)
    walk = {}
    for facing, frames in poses.walk_cells(source).items():
        walk[facing] = [_dressed(frame, BOB[i], maps, cuts.get(facing, ()), lays.get(facing, ()), {outline})
                        for i, frame in enumerate(frames)]
    standing = poses.cell(source, 0, 0)
    for x, y in SLEEVE_CELLS:
        shade = standing.get(x, y)[:3]
        if walk["down"][0].get(x, y)[:3] != maps[0].get(shade, shade):
            raise CompanionError(f"{entry_id}: the sleeve shade at ({x}, {y}) is covered; the arms of a gesture take it")
    try:
        sheet = poses.build_sheet(walk, entry_id, _figure(entry, entry_id))
    except poses.PoseError as error:
        raise CompanionError(str(error)) from error
    sheet = rim.rim(sheet, outline_colours, cell=poses.CELL, over=body, outline=outline)
    problems = poses.invariant_problems(sheet, entry_id, outline_colours, over=body, figure=_figure(entry, entry_id))
    if problems:
        raise CompanionError("\n".join(problems))
    return sheet


def _bumps(entry_id, bump, palette_colours):
    """la-panza: an entry's "bump" as poses.bump_walk takes it, {facing: (mode, pixels)}."""
    if not isinstance(bump, dict) or not bump:
        raise CompanionError(f"{entry_id}: the panza figure needs a \"bump\" of one facing or more")
    found = {}
    for facing, drawing in bump.items():
        if facing not in poses.FACINGS:
            raise CompanionError(f"{entry_id}: bump facing {facing!r} is not one of {', '.join(poses.FACINGS)}")
        if not isinstance(drawing, dict) or drawing.get("mode") not in poses.BUMP_MODES:
            raise CompanionError(f"{entry_id}: the {facing} bump's \"mode\" must be one of {', '.join(poses.BUMP_MODES)}")
        piece = {"id": f"{entry_id} bump", "legend": drawing.get("legend"), facing: drawing.get("rows")}
        colours = _legend(piece, palette_colours)
        frame = frame_of(piece, facing, colours)
        drawn = {key for row in drawing["rows"] for key in row}
        unused = sorted(set(colours) - drawn)
        if unused:
            raise CompanionError(f"{entry_id}: the {facing} bump's legend {', '.join(unused)} is never drawn")
        pixels = [(x, y, frame.get(x, y)) for y in range(poses.CELL) for x in range(poses.CELL) if frame.get(x, y)[3]]
        found[facing] = (drawing["mode"], pixels)
    return found


def build_figure(entry, parts_dir, outline_colours, built=None, fixes=DEFAULT_FIXES, palette_colours=None, sources=None):
    """One part of another figure (el-chama): the tracked sheet "from" names, its walk frames
    shrunk to the figure (the boy) or with its belly laid on (la-panza: `sources` maps each figure
    body of the recipe to its grown "from"), every pose made by the figure's rules, the hand fix laid
    on, then the rim, over the figure's body for an overlay (from `built` when it was just made);
    raises CompanionError when it breaks the invariant by its figure's rules."""
    for key in ("id", "from", "figure", "outline"):
        if key not in entry:
            raise CompanionError(f"figure part {entry.get('id', '?')} has no \"{key}\"")
    entry_id, source_id, figure = str(entry["id"]), str(entry["from"]), str(entry["figure"])
    if not FIGURE_PART_ID.match(entry_id) or not FIGURE_PART_ID.match(source_id) or source_id == entry_id:
        raise CompanionError(f"figure part {entry_id!r} and its \"from\" must be two body_ or outfit_ parts")
    if figure not in poses.FIGURES or figure == "":
        raise CompanionError(f"{entry_id}: figure {figure!r} is not one of poses.FIGURES' other figures")
    outline = png.parse_colour(entry["outline"])
    if outline not in [tuple(c[:3]) for c in outline_colours]:
        raise CompanionError(f"{entry_id}: outline {entry['outline']} is not in the outline set")
    body = None
    if BODY_ID.match(entry_id):
        if poses.BODY_FIGURES.get(entry_id) != figure:
            raise CompanionError(f"{entry_id}: poses.BODY_FIGURES does not give it the {figure} figure")
        if "over" in entry:
            raise CompanionError(f"{entry_id}: a body is drawn over nothing")
    else:
        if "over" not in entry or _figure(entry, entry_id) != figure:
            raise CompanionError(f"{entry_id}: \"over\" must name a body of the {figure} figure")
        over_id = str(entry["over"])
        body = (built or {}).get(over_id) or _body(entry, entry_id, parts_dir)
    source_path = pathlib.Path(parts_dir) / f"{source_id}.png"
    if not source_path.is_file():
        raise CompanionError(f"{entry_id}: its source {source_path} is not built")
    try:
        source = poses.walk_cells(png.read_png(source_path))
        if figure == poses.PANZA:
            bumps = _bumps(entry_id, entry.get("bump"), palette.load_palette() if palette_colours is None else palette_colours)
            grown_id = source_id if body is None else (sources or {}).get(str(entry["over"]))
            grown_path = pathlib.Path(parts_dir) / f"{grown_id}.png"
            if grown_id is None or not BODY_ID.match(grown_id) or not grown_path.is_file():
                raise CompanionError(f"{entry_id}: the grown body of {entry.get('over', entry_id)} is no built body of the recipe's figures")
            walk = poses.bump_walk(source, entry_id, bumps, poses.walk_cells(png.read_png(grown_path)), outline_colours)
        else:
            if "bump" in entry:
                raise CompanionError(f"{entry_id}: only a panza figure part takes a \"bump\"")
            walk = poses.shrink_walk(source, entry_id)
        sheet = poses.build_sheet(walk, entry_id, figure)
    except poses.PoseError as error:
        raise CompanionError(str(error)) from error
    exempt = frozenset()
    fix_path = pathlib.Path(fixes) / f"{entry_id}.png"
    if fix_path.is_file():
        fix = png.read_png(fix_path)
        try:
            sheet = compose.apply_fix(sheet, fix)
        except compose.PartError as error:
            raise CompanionError(f"{entry_id}: {error}") from error
        exempt = compose.fix_pixels(fix)
    sheet = rim.rim(sheet, outline_colours, cell=poses.CELL, over=body, outline=outline)
    problems = poses.invariant_problems(sheet, entry_id, outline_colours, over=body, exempt=exempt, figure=figure)
    if problems:
        raise CompanionError("\n".join(problems))
    return sheet


def build_recolours(entries, parts_dir, out, palette_colours, outline_colours, log=print):
    """Builds every recolour first, then writes them all, so a refused one leaves none behind."""
    built = {}
    for entry in entries:
        built[str(entry.get("id"))] = build_recolour(entry, parts_dir, palette_colours, outline_colours)
    _write(built, out, log)
    return built


def _write(built, out, log):
    out = pathlib.Path(out)
    out.mkdir(parents=True, exist_ok=True)
    for entry_id, image in built.items():
        png.write_png(out / f"{entry_id}.png", image)
        log(f"companions: {entry_id} -> {out / (entry_id + '.png')}")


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
    _write(built, out, log)
    return built


def build_parts(parts, parts_dir, out, palette_colours, outline_colours, log=print):
    """Builds every part first, then writes them all, so a refused part leaves none behind."""
    built = {}
    for part in parts:
        built[str(part.get("id"))] = build_part(part, parts_dir, palette_colours, outline_colours, built)
    _write(built, out, log)
    return built


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("ids", nargs="*", help="the parts, recolours, clothes and overlays to build (default: all, in file order)")
    parser.add_argument("--recipe", default=str(DEFAULT_RECIPE))
    parser.add_argument("--parts", default=str(DEFAULT_PARTS), help="the folder holding the body sheets")
    parser.add_argument("--out", default=str(DEFAULT_PARTS))
    parser.add_argument("--status-out", default=str(DEFAULT_STATUS), help="where status overlays are written")
    parser.add_argument("--fixes", default=str(DEFAULT_FIXES), help="the hand fixes of the figure parts")
    parser.add_argument("--palette", default=str(palette.MASTER_PALETTE))
    parser.add_argument("--tuning", default=str(palette.TUNING))
    args = parser.parse_args(argv)
    try:
        recipe = load_recipe(args.recipe)
        parts = recipe["parts"]
        overlays = recipe.get("overlays", [])
        recolours = recipe.get("recolours", [])
        clothes = recipe.get("clothes", [])
        figures = recipe.get("figures", [])
        for name, entries in (("overlays", overlays), ("recolours", recolours), ("clothes", clothes), ("figures", figures)):
            if not isinstance(entries, list):
                raise CompanionError(f"{args.recipe}: \"{name}\" is not a list")
        sources = {str(f.get("id")): str(f.get("from")) for f in figures if isinstance(f, dict)}
        if args.ids:
            known = {e.get("id") for e in (*parts, *recolours, *clothes, *overlays, *figures)}
            unknown = set(args.ids) - known
            if unknown:
                raise CompanionError(f"no such part, recolour, clothes, overlay or figure part: {', '.join(sorted(unknown))}")
            parts = [p for p in parts if p.get("id") in args.ids]
            recolours = [r for r in recolours if r.get("id") in args.ids]
            clothes = [c for c in clothes if c.get("id") in args.ids]
            overlays = [o for o in overlays if o.get("id") in args.ids]
            figures = [f for f in figures if f.get("id") in args.ids]
        colours = palette.load_palette(args.palette)
        outline = palette.outline_set(args.tuning)
        # Every entry is built before anything is written, so a refused one leaves no file behind.
        # The figure parts come first: a part drawn over one of their bodies reads it from them.
        built_parts = {}
        for entry in figures:
            built_parts[str(entry.get("id"))] = build_figure(entry, args.parts, outline, built_parts, args.fixes, colours, sources)
        built_parts.update({str(p.get("id")): build_part(p, args.parts, colours, outline, built_parts) for p in parts})
        built_parts.update({str(r.get("id")): build_recolour(r, args.parts, colours, outline) for r in recolours})
        built_parts.update({str(c.get("id")): build_clothes(c, args.parts, colours, outline) for c in clothes})
        built_overlays = {str(o.get("id")): build_overlay(o, colours) for o in overlays}
        if built_parts:
            _write(built_parts, args.out, print)
        if built_overlays:
            _write(built_overlays, args.status_out, print)
    except (CompanionError, png.PngError, OSError, json.JSONDecodeError) as error:
        print(f"companions: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
