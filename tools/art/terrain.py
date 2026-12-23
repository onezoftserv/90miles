"""Build the terrain art (design.md D11 to D13, T13, T14 and K35 to K39).

From the recipe tools/art/terrain_tiles.json and the packs under --packs it makes, in
game/assets/art/:

- terrain/<set>.png, a 64x80 corner set: the tile of corner mask m (NW 1, NE 2, SW 4, SE 8; a
  corner counts when it is land) at column m % 4, row m // 4, and up to four variants on row 4.
  A set is cut tile by tile from a pack sheet, with the colours of "erase" keyed out (the baked
  water strip and foam rim) and every other colour sent through "map"; the tiles of "quadrants"
  (the islet and the two diagonals) are put together from quarters of the cut tiles. A "stamp"
  set draws one pack tile on the cell and a quarter of it on each land corner (the brush); its
  "canopy" colour fills the ground left between the lobes on an edge whose two corners are land,
  and its "full_variants" are whole-cell picks on a row 5 (art-terrain-polish D5).
- terrain/plain.png: one row per plain terrain, the tile cut by the sand tile of mask m at
  column m (column 15 is the whole tile), with an optional rim colour on the cut edge, and the
  row's full-tile "variants" (a pack tile through the row's map, or "15", the full tile for hand
  pixels) from column 16 on; the sheet is as wide as the row with the most variants needs.
  A plain row's "lip" colour lights the row under a north-facing rim, and its "face" colours
  (top row first) draw a low face over a south-facing rim that meets the water, in
  plain_shore.png only (art-terrain-polish D6).
- terrain/<set>_shore.png and terrain/plain_shore.png, for a set or the plain rows with a
  "shore" entry: the upper layers' tiles for shore cells, where the sand under them is cut. The
  tile of the layer's own corner mask d, kept only on the sand tile of the cell's sand mask s
  (and "inset" pixels inside its edge, with an optional rim colour on the cut), sits at column s,
  row d (plain: row 16 * terrain row + d). Only a d whose corners are all corners of s can
  occur, and s 15 has no shore, so those cells are the only ones drawn. A stamp set's shore may
  "fit" instead of cut (art-coast-pass D1): on sand masks 1 to 14 the centre stamp gives way to
  a whole piece, its row-4 "pick" or else a hand-drawn "tuft", moved by the smallest shift that
  keeps it on the sand at the inset (or at "fallback_inset"), with no cut and no rim.
- a set with "slopes" has its slope pieces on rows 5 and 6 (art-rampas), and one with "thin" (a painted
  sheet) the thin pieces of THINS on the rows after them: the tiles of ground one cell wide, with an arm to each
  neighbour the corner masks leave it cut from (el-hilo-de-arena). The foam sheets have a row for each.
- terrain/<ground>_thin.png, for each plain row with "thin": thin piece k of that ground at column k, on a cell
  of sand mask s at row s.
- sea/water.png, a rect of a pack sheet through its map, and sea/water_ramps.png, one row of
  colours per depth.
- sea/foam.png: frame f of the shoreline strip wrapped round the sand tile of mask m, at column
  f, row m. A pixel n steps out from the sand edge takes row land_rows - 1 + n of the frame, so
  the foam starts on the pixel after the sand ends. With "corners" the foam is lighter where the
  shore turns, on every mask but the four straight edges (art-coast-pass D5): the wash keeps
  only the last "keep" sand steps there, and the water from its second step takes "colour".
  A cut plain tile's rim marks only pixels 4-adjacent to the sea, one pixel on a diagonal.
- decals/shade.png, a 64x80 corner set of soft shadow in the sand set's outline, laid out like
  a set (a corner counts when the four cells round it are shaded), in the darkest colour at
  partial alpha and thinner on its edge pixels; row 4 holds the hand-drawn spot shades (a foot
  shade, and the two halves of a wide one) of the "spots" strip in the fixes folder. With "hut"
  (art-prop-polish D5) the sheet grows by one corner set per depth band, from row 5: the shade
  under a shelter, its alpha falling row by row from "north" on the hut's north edge to "south"
  at the last band's last row, in the mask's straight quadrants, softened on their open sides.
- "copies": hand-drawn sources of the fixes folder, checked and copied (--only <target> ... writes the
  named ones alone, and reads no pack).

Each set, the plain sheet and the foam take a hand-fix overlay <name>.png from --fixes, blended
last (an opaque pixel replaces, #ff00ff erases); the plain tiles and the foam follow the fixed
sand. The plain overlay may touch only the full tiles and the variants (column 15 on): the cut
tiles are made from the fixed full tile. Every colour
must be in the master palette. Nothing is written inside a download folder, and nothing at all
when a sheet is refused.

Usage: python -I tools/art/terrain.py [--packs <dir>] [--recipe tools/art/terrain_tiles.json]
       [--fixes tools/art/fixes/terrain] [--out game/assets/art] [--only <copy> ...]
"""
import argparse
import json
import math
import pathlib
import re
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import compose  # noqa: E402
import guard  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402

HERE = pathlib.Path(__file__).resolve().parent
DEFAULT_RECIPE = HERE / "terrain_tiles.json"
DEFAULT_FIXES = HERE / "fixes" / "terrain"
DEFAULT_OUT = palette.ART
DOWNLOAD_FOLDERS = guard.DOWNLOAD_FOLDERS
NAME = re.compile(r"^[a-z0-9_]+$")
HAND = "hand"
HAND_SOURCE = re.compile(r"^[a-z0-9_]+\.png$")
COPY_TARGET = re.compile(r"^[a-z0-9_]+/[a-z0-9_]+\.png$")
TILE = 16
HALF = TILE // 2
MASKS = 16
SET_COLUMNS = 4
VARIANT_ROW = MASKS // SET_COLUMNS
FULL = MASKS - 1
PLAIN_VARIANTS = 4
NW, NE, SW, SE = 1, 2, 4, 8
## The four straight edges: two land corners on one side. Their shore never turns, so the foam's
## corner damping leaves them as they are (a wavy pack edge is not a corner).
STRAIGHT = (NW | NE, SW | SE, NW | SW, NE | SE)
CLEAR = (0, 0, 0, 0)
## art-rampas (C5 of the 2026-11-14 design pass): eight slope pieces, on rows SLOPE_ROW and
## SLOPE_ROW + 1 of a set with "slopes": piece k cuts a straight 45-degree line where the corner
## SLOPE_CORNERS[k % 4] turns, outer (k 0 to 3: that corner alone is land) or inner (k 4 to 7: that
## corner alone is water). Its two ends are the points where the set's own tile of SLOPE_MASKS[k]
## crosses the cell's edges, so a slope piece meets every neighbour as that tile does.
SLOPE_ROW = VARIANT_ROW + 1
SLOPES = 8
SLOPE_CORNERS = (NW, NE, SW, SE)
SLOPE_MASKS = SLOPE_CORNERS + tuple(FULL ^ corner for corner in SLOPE_CORNERS)
## el-hilo-de-arena: a strip of land one cell wide has no land corner, so the masks draw it as a row of
## islets. A cell whose neighbour across a side is land while both corners of that side are water is linked
## to it there. One thin piece for each way that can happen: the tile of its mask with an arm to each linked
## side, on the rows after the slopes of a set with "thin".
LINK_N, LINK_E, LINK_S, LINK_W = 1, 2, 4, 8
SIDE_CORNERS = {LINK_N: NW | NE, LINK_E: NE | SE, LINK_S: SW | SE, LINK_W: NW | SW}
THINS = tuple((mask, links) for mask in range(MASKS) for links in range(1, 16)
              if all(not mask & corners for side, corners in SIDE_CORNERS.items() if links & side))
THIN_ROW = SLOPE_ROW + SLOPES // SET_COLUMNS
THIN_ROWS = -(-len(THINS) // SET_COLUMNS)


class TerrainError(ValueError):
    """A recipe, a source or a made sheet the builder refuses."""


def load_recipe(path=DEFAULT_RECIPE):
    try:
        data = json.loads(pathlib.Path(path).read_text(encoding="utf-8"))
    except (OSError, ValueError) as error:
        raise TerrainError(f"{path}: {error}") from error
    if not isinstance(data, dict) or not isinstance(data.get("sources"), dict):
        raise TerrainError(f"{path} has no \"sources\" table")
    return data


def need(entry, key, where):
    if not isinstance(entry, dict) or key not in entry:
        raise TerrainError(f"{where} has no \"{key}\"")
    return entry[key]


def section(recipe, key, kind):
    """The recipe's `key` section, which is a `kind` (dict or list); empty when it has none."""
    value = recipe.get(key, kind())
    if not isinstance(value, kind):
        raise TerrainError(f"the recipe: \"{key}\" is a {'table' if kind is dict else 'list'}, not {value!r}")
    return value


def member(entry, key, kind, where):
    """entry[key] when it is a `kind` (dict or list), else an empty one; the entry is a table."""
    value = entry.get(key, kind())
    if not isinstance(value, kind):
        raise TerrainError(f"{where}: \"{key}\" is a {'table' if kind is dict else 'list'}, not {value!r}")
    return value


def whole(value, where, key, low=None, high=None):
    """A whole number (never a bool) from `low` to `high`."""
    if not isinstance(value, int) or isinstance(value, bool) or (low is not None and value < low) or (high is not None and value > high):
        span = "" if low is None else f" from {low}" + ("" if high is None else f" to {high}")
        raise TerrainError(f"{where}: \"{key}\" is a whole number{span}, not {value!r}")
    return value


def whole_list(value, count, where, key):
    if not isinstance(value, list) or len(value) != count:
        raise TerrainError(f"{where}: \"{key}\" is {count} whole numbers, not {value!r}")
    return [whole(item, where, key) for item in value]


def mask_of(value, where):
    """A corner mask from 0 to 15, as a whole number or as digits."""
    if isinstance(value, str) and value.isdigit() and value.isascii():
        value = int(value)
    if not isinstance(value, int) or isinstance(value, bool) or not 0 <= value < MASKS:
        raise TerrainError(f"{where}: \"{value}\" is not a mask from 0 to {MASKS - 1}")
    return value


def tile_spec(spec, where):
    """(column, row) of a [column, row] tile spec."""
    if not isinstance(spec, list) or len(spec) != 2 or not all(isinstance(n, int) and not isinstance(n, bool) for n in spec):
        raise TerrainError(f"{where}: a tile is \"#rrggbb\" or [column, row], not {spec!r}")
    return spec[0], spec[1]


def read_image(path):
    """A PNG of the packs or the fixes folder; a refusal names the file."""
    try:
        return png.read_png(path)
    except (png.PngError, OSError) as error:
        raise TerrainError(f"{path}: {error}") from error


def colour(text, where):
    try:
        return png.parse_colour(text)
    except (AttributeError, ValueError) as error:
        raise TerrainError(f"{where}: {text!r} is not a #rrggbb colour") from error


def colour_map(entry, where):
    """The colours of the entry's "map" table, source to target."""
    table = member(entry, "map", dict, where)
    return {colour(source, where): colour(target, where) for source, target in table.items()}


def cut(sheet, tx, ty, name="tile"):
    """The 16 px tile at column tx, row ty of a pack sheet."""
    x, y = tx * TILE, ty * TILE
    if tx < 0 or ty < 0 or x + TILE > sheet.width or y + TILE > sheet.height:
        raise TerrainError(f"{name}: tile ({tx}, {ty}) is off the {sheet.width}x{sheet.height} sheet")
    return sheet.crop(x, y, TILE, TILE)


def recolour(tile, mapping, erase=(), name="tile"):
    """A new tile: `erase` colours and half-transparent pixels keyed out, the rest through `mapping`."""
    out = png.blank(tile.width, tile.height)
    for y in range(tile.height):
        for x in range(tile.width):
            pixel = tile.get(x, y)
            rgb = pixel[:3]
            if pixel[3] < 255 or rgb in erase:
                continue
            if rgb not in mapping:
                raise TerrainError(f"{name}: the recipe does not name {png.colour_hex(rgb)}, at ({x}, {y})")
            out.set(x, y, mapping[rgb] + (255,))
    return out


def quadrants(north_west, north_east, south_west, south_east):
    """A tile whose four quarters come from the same quarter of four tiles."""
    out = png.blank(TILE, TILE)
    for tile, (x, y) in ((north_west, (0, 0)), (north_east, (HALF, 0)), (south_west, (0, HALF)), (south_east, (HALF, HALF))):
        out.paste(tile.crop(x, y, HALF, HALF), x, y)
    return out


def _stamp(out, stamp, dx, dy):
    for y in range(stamp.height):
        for x in range(stamp.width):
            pixel = stamp.get(x, y)
            if pixel[3] and 0 <= x + dx < out.width and 0 <= y + dy < out.height:
                out.set(x + dx, y + dy, pixel)


# The sand left between the lobes of a stamp set where an edge's two corners are both land: the
# corner bits of the edge and the pixels within three of the edge's middle (art-terrain-polish D5).
CANOPY_GAPS = (
    (NW | NE, [(x, y) for y in range(0, 3) for x in range(4, 12)]),
    (SW | SE, [(x, y) for y in range(13, 16) for x in range(4, 12)]),
    (NW | SW, [(x, y) for x in range(0, 3) for y in range(4, 12)]),
    (NE | SE, [(x, y) for x in range(13, 16) for y in range(4, 12)]),
)


def stamped(stamp, mask, canopy=None):
    """The stamp on the cell, with a stamp centred on each land corner: north ones behind, south ones
    in front. With a `canopy` colour, the gaps between the lobes on an edge whose two corners are
    land are filled with it, so no ground shows inside a thicket and both sides of the edge match."""
    out = png.blank(TILE, TILE)
    for bit, offset in ((NW, (-HALF, -HALF)), (NE, (HALF, -HALF)), (0, (0, 0)), (SW, (-HALF, HALF)), (SE, (HALF, HALF))):
        if bit == 0 or mask & bit:
            _stamp(out, stamp, *offset)
    if canopy is not None:
        for corners, band in CANOPY_GAPS:
            if mask & corners == corners:
                for x, y in band:
                    if not out.alpha(x, y):
                        out.set(x, y, canopy + (255,))
    return out


def mirrored(tile):
    out = png.blank(tile.width, tile.height)
    for y in range(tile.height):
        for x in range(tile.width):
            out.set(tile.width - 1 - x, y, tile.get(x, y))
    return out


def set_sheet(tiles, variants, full_variants=()):
    """The 64x80 sheet of a corner set: mask m at (m % 4, m // 4), the variants on row 4; with
    `full_variants`, a 64x96 sheet with those on row 5 (art-terrain-polish D5)."""
    if len(variants) > SET_COLUMNS:
        raise TerrainError(f"{len(variants)} variants, and row {VARIANT_ROW} holds {SET_COLUMNS}")
    if len(full_variants) > SET_COLUMNS:
        raise TerrainError(f"{len(full_variants)} full variants, and row {VARIANT_ROW + 1} holds {SET_COLUMNS}")
    sheet = png.blank(SET_COLUMNS * TILE, (VARIANT_ROW + (2 if full_variants else 1)) * TILE)
    for mask in range(MASKS):
        if mask not in tiles:
            raise TerrainError(f"no tile for mask {mask}")
        sheet.paste(tiles[mask], (mask % SET_COLUMNS) * TILE, (mask // SET_COLUMNS) * TILE)
    for column, tile in enumerate(variants):
        sheet.paste(tile, column * TILE, VARIANT_ROW * TILE)
    for column, tile in enumerate(full_variants):
        sheet.paste(tile, column * TILE, (VARIANT_ROW + 1) * TILE)
    return sheet


def sheet_tile(sheet, mask):
    return sheet.crop((mask % SET_COLUMNS) * TILE, (mask // SET_COLUMNS) * TILE, TILE, TILE)


def masked(tile, shape):
    """The tile, kept only where `shape` is drawn."""
    out = tile.copy()
    for y in range(tile.height):
        for x in range(tile.width):
            if not shape.alpha(x, y):
                out.set(x, y, CLEAR)
    return out


def _shore_point(x, y, others, on_land):
    dx, dy = min(((ox - x, oy - y) for ox, oy in others), key=lambda d: (d[0] * d[0] + d[1] * d[1], abs(d[0])))
    steps = int(math.sqrt(dx * dx + dy * dy) + 0.5)
    return (x, y, 1 - steps if on_land else steps, x if abs(dy) >= abs(dx) else y)


def shore_field(sand):
    """(x, y, steps, along) for each pixel of a sand tile: steps from the sand edge (1 on the first
    water pixel, 0 on the last sand pixel) and the place along the shore; empty with no shore."""
    cells = [(x, y) for y in range(sand.height) for x in range(sand.width)]
    land = [cell for cell in cells if sand.alpha(*cell)]
    water = [cell for cell in cells if not sand.alpha(*cell)]
    if not land or not water:
        return []
    return [_shore_point(x, y, land, False) for x, y in water] + [_shore_point(x, y, water, True) for x, y in land]


def turning(shape):
    """The pixels of a sand tile where its shore turns (art-coast-pass D5): those whose nearest
    pixels of the other kind (water for sand, sand for water, inside the tile) all lie off their
    row and off their column. A straight run of shore has none; the sand and water round a
    rounded corner or a bite do."""
    cells = [(x, y) for y in range(shape.height) for x in range(shape.width)]
    sides = {True: [c for c in cells if shape.alpha(*c)], False: [c for c in cells if not shape.alpha(*c)]}
    if not sides[True] or not sides[False]:
        return set()
    found = set()
    for x, y in cells:
        others = sides[not shape.alpha(x, y)]
        nearest = min((ox - x) ** 2 + (oy - y) ** 2 for ox, oy in others)
        if all(ox != x and oy != y for ox, oy in others if (ox - x) ** 2 + (oy - y) ** 2 == nearest):
            found.add((x, y))
    return found


def foam_piece(field, frame, land_rows, white, tint, fade=None, corners=None, keep_colours=False):
    """One frame of a straight shoreline strip wrapped round a sand tile's edge; with `fade`
    (steps, colour) the foam takes that colour from that many steps out. With `corners` (the
    pixels where the shore turns, how many sand steps keep their wash, and a colour),
    those pixels are lighter (art-coast-pass D5): on the sand the wash stays only on the last
    `keep` steps, and on the water the foam takes the colour from its second step out, so a corner
    is no whiter than a straight run; the first water step is never touched. With `keep_colours` the
    strip's other colours are drawn too, as they are."""
    piece = png.blank(TILE, TILE)
    turning, keep, corner_colour = corners if corners else (set(), 0, None)
    for x, y, steps, along in field:
        row = land_rows - 1 + steps
        if not 0 <= row < frame.height:
            continue
        pixel = frame.get(along % frame.width, row)
        if pixel[3] and (keep_colours or pixel[:3] == white):
            colour = pixel[:3] if pixel[:3] != white else (fade[1] if fade and steps >= fade[0] else tint)
            if (x, y) in turning:
                if steps <= -keep:
                    continue
                if steps >= 2:
                    colour = corner_colour
            piece.set(x, y, colour + (255,))
    return piece


def edge_pixels(tile, shape):
    """The drawn pixels of `tile` with a 4-neighbour inside the tile that `shape` leaves clear: one
    pixel per row and column on a diagonal, never a two-pixel stair (art-coast-pass D4)."""
    found = set()
    for y in range(tile.height):
        for x in range(tile.width):
            if tile.alpha(x, y) and any(0 <= x + dx < shape.width and 0 <= y + dy < shape.height and not shape.alpha(x + dx, y + dy)
                                        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                found.add((x, y))
    return found


def rimmed(tile, shape, rim):
    """The tile with the rim colour on its pixels 4-adjacent to the pixels `shape` leaves clear."""
    out = tile.copy()
    for x, y in edge_pixels(tile, shape):
        out.set(x, y, rim + (255,))
    return out


def lipped(tile, rim, lip):
    """The tile with the pixel under each rim pixel of a north-facing edge (clear just above the rim)
    in the `lip` colour, so the top of a plain terrain catches the light (art-terrain-polish D6)."""
    out = tile.copy()
    for y in range(2, tile.height):
        for x in range(tile.width):
            if (tile.alpha(x, y) and tile.get(x, y)[:3] != rim and tile.alpha(x, y - 1)
                    and tile.get(x, y - 1)[:3] == rim and not tile.alpha(x, y - 2)):
                out.set(x, y, lip + (255,))
    return out


def faced(tile, edge, rim, colours):
    """The tile with a low face over each south-facing rim pixel whose pixel below is water (clear in
    the shape `edge` too, not a land seam): `colours` from the top row down, the last just above the
    rim (art-terrain-polish D6). A face with none beside it is left out: that is a rim that steps in by a pixel
    on its way down a side."""
    faces = {}
    for y in range(tile.height - 1):
        for x in range(tile.width):
            if tile.alpha(x, y) and tile.get(x, y)[:3] == rim and not tile.alpha(x, y + 1) and not edge.alpha(x, y + 1):
                rows = []
                for above in range(y - 1, max(y - 1 - len(colours), -1), -1):
                    if not tile.alpha(x, above) or tile.get(x, above)[:3] == rim:
                        break
                    rows.append(above)
                if rows:
                    faces[(x, y)] = rows
    out = tile.copy()
    for (x, y), rows in faces.items():
        if 0 < x < tile.width - 1 and not any((x + dx, y + dy) in faces for dx in (-1, 1) for dy in range(-2, 3)):
            continue
        for k, above in enumerate(rows):
            out.set(x, above, colours[len(colours) - 1 - k] + (255,))
    return out


def shore_cut(tile, shape, field, inset=0, rim=None):
    """The tile kept only where `shape` is drawn and at least `inset` pixels inside its edge
    (`field` is the shape's shore field), with the rim colour on the kept pixels on that cut: at
    inset 0 those 4-adjacent to the shape's clear pixels, deeper in those `inset` steps in."""
    depth = {(x, y): -steps for x, y, steps, _along in field}
    edge = edge_pixels(tile, shape) if rim is not None and inset == 0 else set()
    out = png.blank(tile.width, tile.height)
    for y in range(tile.height):
        for x in range(tile.width):
            if not tile.alpha(x, y) or not shape.alpha(x, y):
                continue
            inside = depth.get((x, y), TILE)
            if inside < inset:
                continue
            on_rim = rim is not None and ((x, y) in edge if inset == 0 else inside == inset)
            out.set(x, y, rim + (255,) if on_rim else tile.get(x, y))
    return out


def fit_shift(edge, field, piece, inset):
    """The shift (dx, dy), each from -8 to 8, that puts every pixel of `piece` inside the tile, on
    the drawn pixels of `edge` and at least `inset` steps inside its edge (`field` is the edge's
    shore field); the smallest by (|dx| + |dy|, |dy|, dx, dy), or None when none does."""
    depth = {(x, y): -steps for x, y, steps, _along in field}
    pixels = [(x, y) for y in range(piece.height) for x in range(piece.width) if piece.alpha(x, y)]
    best = None
    for dx in range(-HALF, HALF + 1):
        for dy in range(-HALF, HALF + 1):
            key = (abs(dx) + abs(dy), abs(dy), dx, dy)
            if best is not None and key >= best:
                continue
            if all(0 <= x + dx < TILE and 0 <= y + dy < TILE and edge.alpha(x + dx, y + dy)
                   and depth.get((x + dx, y + dy), TILE) >= inset for x, y in pixels):
                best = key
    return None if best is None else best[2:]


def shifted(piece, dx, dy):
    """A blank tile with `piece` drawn on it moved by (dx, dy); pixels moved off the tile are lost."""
    out = png.blank(TILE, TILE)
    _stamp(out, piece, dx, dy)
    return out


def fitted(edge, field, pieces, insets):
    """The first piece of `pieces` and inset of `insets` (pieces first, then insets) that fits on
    `edge`, as (piece index, inset, the piece moved there); None when nothing fits."""
    for index, piece in enumerate(pieces):
        for inset in insets:
            shift = fit_shift(edge, field, piece, inset)
            if shift is not None:
                return index, inset, shifted(piece, *shift)
    return None


def quarters(stamp, mask, bits):
    """Only the quarter stamps of `stamped(stamp, mask)` whose corner is one of `bits`."""
    out = png.blank(TILE, TILE)
    for bit, offset in ((NW, (-HALF, -HALF)), (NE, (HALF, -HALF)), (SW, (-HALF, HALF)), (SE, (HALF, HALF))):
        if mask & bits & bit:
            _stamp(out, stamp, *offset)
    return out


def fit_tile(stamp, mask, edge, field, centre, canopy=None):
    """A stamp set's shore tile with its centre stamp replaced by `centre` (a whole piece, already
    fitted on the sand): the north quarter stamps of `mask`, the piece, then the south ones; the
    quarters are kept on the sand with no rim (they lie on its land corners). With a `canopy`
    colour, the pixels the inland tile of `mask` fills between its lobes are filled here too, where
    they are still clear and on the sand, so a shore tile meets its inland neighbour exactly."""
    out = shore_cut(quarters(stamp, mask, NW | NE), edge, field)
    _stamp(out, centre, 0, 0)
    _stamp(out, shore_cut(quarters(stamp, mask, SW | SE), edge, field), 0, 0)
    if canopy is not None:
        bare = stamped(stamp, mask)
        filled_in = stamped(stamp, mask, canopy)
        for y in range(TILE):
            for x in range(TILE):
                if filled_in.alpha(x, y) and not bare.alpha(x, y) and not out.alpha(x, y) and edge.alpha(x, y):
                    out.set(x, y, canopy + (255,))
    return out


def shore_sheet(rows, shape, inset=0, rims=None, fit=None, lips=None, faces=None):
    """Column s, row 16 * r + d: tile d of `rows[r]` (16 tiles by own corner mask) cut by the
    shape set's tile of mask s, for every d whose corners are all corners of s, s below 15.
    With `fit` ({"stamp", "pieces", "insets"}, for a one-row stamp set) a sand mask s from 1 to
    14 takes instead the first of the pieces that fits whole on its sand tile, at the first of the
    insets it fits at, under and over the tile's quarter stamps, never cut and never rimmed."""
    variants = fit.get("variants", [fit["pieces"]]) if fit else [None]
    blocks = len(variants) if fit else len(rows)
    sheet = png.blank(MASKS * TILE, blocks * MASKS * TILE)
    for s in range(MASKS - 1):
        edge = sheet_tile(shape, s)
        field = shore_field(edge)
        for v, pieces in enumerate(variants):
            centre = None
            if fit and s:
                found = fitted(edge, field, pieces, fit["insets"])
                if found is None:
                    what = "the fit" if v == 0 else f"the fit's variant {v}"
                    raise TerrainError(f"nothing of {what} fits whole on the sand tile of mask {s}, at insets {fit['insets']}")
                centre = found[2]
            for r, tiles in enumerate(rows):
                if fit and r:
                    break
                for d in range(MASKS):
                    if d & ~s == 0:
                        if centre is not None:
                            tile = fit_tile(fit["stamp"], d, edge, field, centre, fit.get("canopy"))
                        else:
                            rim = rims[r] if rims else None
                            tile = shore_cut(tiles[d], edge, field, inset, rim)
                            if rim is not None and lips and lips[r] is not None:
                                tile = lipped(tile, rim, lips[r])
                            if rim is not None and faces and faces[r]:
                                tile = faced(tile, edge, rim, faces[r])
                        sheet.paste(tile, s * TILE, ((v if fit else r) * MASKS + d) * TILE)
    return sheet


def _shore_spec(spec, sets, where):
    if not isinstance(spec, dict):
        raise TerrainError(f"{where}: \"shore\" is a table, not {spec!r}")
    inset = spec.get("inset", 0)
    if not isinstance(inset, int) or isinstance(inset, bool) or not 0 <= inset < HALF:
        raise TerrainError(f"{where}: \"inset\" is a whole number of pixels from 0 to {HALF - 1}")
    return _shape(spec, sets, where), inset


def _fit_spec(entry, sheet, inset, fixes, where):
    """The shore "fit" of a stamp set as shore_sheet's `fit`: its stamp (the set's islet tile, the
    stamp itself), its pieces (the row-4 pick "pick", then the hand-drawn "tuft" when given) and
    its insets (the shore's inset, then "fallback_inset")."""
    spec = entry["shore"]["fit"]
    if not isinstance(spec, dict):
        raise TerrainError(f"{where}: \"fit\" is a table, not {spec!r}")
    if "stamp" not in entry:
        raise TerrainError(f"{where}: \"fit\" needs a stamp set, whose quarter stamps it keeps")
    pick = whole(need(spec, "pick", f"{where} fit"), f"{where} fit", "pick", low=0, high=SET_COLUMNS - 1)
    piece = sheet.crop(pick * TILE, VARIANT_ROW * TILE, TILE, TILE)
    if piece.is_empty():
        raise TerrainError(f"{where} fit: pick {pick} is not drawn on the set's row {VARIANT_ROW}")
    fallback = whole(spec.get("fallback_inset", inset), f"{where} fit", "fallback_inset", low=0, high=inset)
    pieces = [piece]
    tuft = None
    if "tuft" in spec:
        tuft = _hand_piece(spec["tuft"], fixes, "a tuft")
        pieces.append(tuft)
    # art-terrain-polish D5: more whole shore bushes, each placed by the same search and falling
    # back to the tuft; the sheet holds one block of 16 rows per piece, the pick's first.
    variants = [pieces]
    for name in member(spec, "variants", list, f"{where} fit"):
        variants.append([_hand_piece(name, fixes, "a shore variant")] + ([tuft] if tuft is not None else []))
    if len(variants) > SET_COLUMNS - 1:
        raise TerrainError(f"{where} fit: {len(variants) - 1} variants; at most {SET_COLUMNS - 2} beside the pick")
    insets = [inset] if fallback == inset else [inset, fallback]
    canopy = colour(entry["canopy"], f"{where} canopy") if "canopy" in entry else None
    return {"stamp": sheet_tile(sheet, 0), "pieces": pieces, "variants": variants, "insets": insets, "canopy": canopy}


def _hand_piece(name, fixes, what):
    """A hand-drawn whole piece of a shore fit: a drawn 16x16 tile of the fixes folder."""
    piece = read_image(hand_source(name, fixes))
    if (piece.width, piece.height) != (TILE, TILE) or piece.is_empty():
        raise TerrainError(f"{name}: {what} is a drawn {TILE}x{TILE} tile, not {piece.width}x{piece.height}{' and empty' if piece.is_empty() else ''}")
    return piece


class Sources:
    """The pack sheets of the recipe, read on first use and only from under the packs root."""

    def __init__(self, table, packs):
        self._table = table
        self._root = pathlib.Path(packs).resolve()
        self._sheets = {}

    def sheet(self, key, name):
        if key not in self._table:
            raise TerrainError(f"{name}: no source named {key!r}")
        if key not in self._sheets:
            relative = str(self._table[key])
            path = (self._root / relative).resolve()
            if not path.is_relative_to(self._root):
                raise TerrainError(f"{name}: {relative} is outside the packs root")
            if not path.is_file():
                raise TerrainError(f"{name}: {path} not found (is --packs the folder holding itch/ and oga/?)")
            self._sheets[key] = read_image(path)
        return self._sheets[key]


def _variant(tiles, spec, name):
    text = str(spec)
    try:
        tile = tiles[int(text.rstrip("h"))]
    except (KeyError, ValueError) as error:
        raise TerrainError(f"{name}: variant {spec!r} is not a mask of the set (an h after it mirrors it)") from error
    return mirrored(tile) if text.endswith("h") else tile


def _set_tiles(entry, made, name):
    if "stamp" in entry:
        stamp = made(entry["stamp"], "stamp")
        canopy = colour(entry["canopy"], f"{name} canopy") if "canopy" in entry else None
        return {mask: stamped(stamp, mask, canopy) for mask in range(MASKS)}
    listed = need(entry, "tiles", name)
    if not isinstance(listed, dict):
        raise TerrainError(f"{name}: \"tiles\" is a table of masks, not {listed!r}")
    tiles = {mask_of(key, f"{name} tiles"): made(spec, f"mask {key}") for key, spec in listed.items()}
    for key, parts in member(entry, "quadrants", dict, name).items():
        mask = mask_of(key, f"{name} quadrants")
        if not isinstance(parts, list) or len(parts) != 4:
            raise TerrainError(f"{name} quadrants: \"{key}\" needs four cut masks (NW, NE, SW, SE), not {parts}")
        cut_masks = [mask_of(part, f"{name} quadrants") for part in parts]
        if any(part not in tiles for part in cut_masks):
            raise TerrainError(f"{name} quadrants: \"{key}\" needs four cut masks (NW, NE, SW, SE), not {parts}")
        tiles[mask] = quadrants(*(tiles[part] for part in cut_masks))
    return tiles


def slope_cell(k):
    """The (column, row) of slope piece k on a set's sheet."""
    return (k % SET_COLUMNS, SLOPE_ROW + k // SET_COLUMNS)


def slope_tile(sheet, k):
    column, row = slope_cell(k)
    return sheet.crop(column * TILE, row * TILE, TILE, TILE)


def _corner_axes(corner):
    """The corner's pixel (x, y) and the steps (dx, dy) away from it along its two edges."""
    x = 0 if corner in (NW, SW) else TILE - 1
    y = 0 if corner in (NW, NE) else TILE - 1
    return x, y, (1 if x == 0 else -1), (1 if y == 0 else -1)


def _run(tile, corner, land):
    """How far the pixels from the corner along its row and along its column stay land (or water,
    with land False): the two crossing points of the tile's shore on the corner's edges."""
    x0, y0, dx, dy = _corner_axes(corner)
    along_row = next((n for n in range(TILE) if bool(tile.alpha(x0 + n * dx, y0)) != land), TILE)
    along_column = next((n for n in range(TILE) if bool(tile.alpha(x0, y0 + n * dy)) != land), TILE)
    return along_row, along_column


def slope_shape(sheet, k):
    """The drawn pixels of slope piece k, from the crossing points of the sheet's own tile of
    SLOPE_MASKS[k]: in the corner's own axes, a pixel (u, v) whose near corner lies inside the
    triangle u / a + v / b < 1 is land for an outer piece and water for an inner one, so each edge
    keeps the tile's run exactly and the line between is one pixel per row and column at 45 degrees."""
    corner = SLOPE_CORNERS[k % SET_COLUMNS]
    outer = k < SET_COLUMNS
    a, b = _run(sheet_tile(sheet, SLOPE_MASKS[k]), corner, outer)
    if not 0 < a < TILE or not 0 < b < TILE:
        raise TerrainError(f"slope {k}: the tile of mask {SLOPE_MASKS[k]} crosses its edges at {a} and {b}, not inside the cell")
    x0, y0, dx, dy = _corner_axes(corner)
    shape = set()
    for v in range(TILE):
        for u in range(TILE):
            inside = u * b + v * a < a * b
            if inside == outer:
                shape.add((x0 + u * dx, y0 + v * dy))
    return shape


# How many pixels in from each cell edge a fringed slope piece keeps its square tile's own pixels,
# so the seams with its neighbours stay as they are.
FRINGE_BORDER = 2


def _median_run(tile, from_top):
    """The median, over the tile's columns, of how many pixels from its top (or bottom) are land."""
    runs = []
    for x in range(TILE):
        ys = range(TILE) if from_top else range(TILE - 1, -1, -1)
        runs.append(next((n for n, y in enumerate(ys) if not tile.alpha(x, y)), TILE))
    return sorted(runs)[TILE // 2]


def fringed(sheet, k):
    """Slope piece k drawn with the set's own ragged edge (art-rampas D2): each pixel takes the pixel
    of the straight edge tile that faces the same way (mask 3 for a shore to the south, 12 for one to
    the north) at the same height above or below its edge, so the lip, the speckles and the ragged
    rim follow the 45 degree line; deep land is the full tile and the outer FRINGE_BORDER pixels are
    the square tile's own, so every seam with a neighbour is unchanged."""
    corner = SLOPE_CORNERS[k % SET_COLUMNS]
    outer = k < SET_COLUMNS
    square = sheet_tile(sheet, SLOPE_MASKS[k])
    a, b = _run(square, corner, outer)
    slope_shape(sheet, k)  # refuses a tile that crosses no edge
    south = (corner in (NW, NE)) == outer
    straight = sheet_tile(sheet, NW | NE if south else SW | SE)
    edge = _median_run(straight, from_top=south)
    full = sheet_tile(sheet, FULL)
    x0, y0, dx, dy = _corner_axes(corner)
    piece = png.blank(TILE, TILE)
    for v in range(TILE):
        for u in range(TILE):
            x, y = x0 + u * dx, y0 + v * dy
            if min(x, y, TILE - 1 - x, TILE - 1 - y) < FRINGE_BORDER:
                piece.set(x, y, square.get(x, y))
                continue
            above = (a * b - u * b - v * a) / max(a, b)
            depth = math.ceil(above if outer else -above) - 1  # 0 on the land's last pixel
            row = edge - 1 - depth if south else TILE - edge + depth
            if row < 0 or row >= TILE:
                if depth >= 0:
                    piece.set(x, y, full.get(x, y))
                continue
            piece.set(x, y, straight.get(x, row))
    return piece


def with_slopes(sheet, spec, name):
    """The set's sheet with its eight slope pieces on rows SLOPE_ROW and SLOPE_ROW + 1: the full
    tile kept on the slope's shape, with the "lip" colour, when given, on its pixels 4-adjacent to
    the cut (art-rampas D1). Built from the fixed sheet, so the pieces follow the hand fixes."""
    if not isinstance(spec, dict):
        raise TerrainError(f"{name}: \"slopes\" is a table, not {spec!r}")
    lip = colour(spec["lip"], f"{name} slopes") if "lip" in spec else None
    if sheet.height > SLOPE_ROW * TILE:
        raise TerrainError(f"{name}: row {SLOPE_ROW} already holds tiles, so it has no room for slopes")
    out = png.blank(sheet.width, (SLOPE_ROW + SLOPES // SET_COLUMNS) * TILE)
    out.paste(sheet, 0, 0)
    fringe = spec.get("fringe", False)
    if not isinstance(fringe, bool):
        raise TerrainError(f"{name} slopes: \"fringe\" is true or false, not {fringe!r}")
    full = sheet_tile(sheet, FULL)
    for k in range(SLOPES):
        if fringe:
            piece = fringed(sheet, k)
        else:
            piece = png.blank(TILE, TILE)
            for x, y in slope_shape(sheet, k):
                piece.set(x, y, full.get(x, y))
        if lip:
            piece = rimmed(piece, piece, lip)
        column, row = slope_cell(k)
        out.paste(piece, column * TILE, row * TILE)
    return out


def thin_tile(sheet, k):
    """Thin piece k of a set's sheet: THINS[k] in reading order, from row THIN_ROW."""
    return sheet.crop(k % SET_COLUMNS * TILE, (THIN_ROW + k // SET_COLUMNS) * TILE, TILE, TILE)


def with_thins(sheet, name, fixes):
    """The set's sheet with its thin pieces under the slopes, from a sheet of their own (4 tiles wide, one a
    piece in THINS' order). A piece holds the whole tile of its mask, and on a linked side it ends as the
    strip that goes on in the next cell begins."""
    if not has_slopes(sheet) or sheet.height != THIN_ROW * TILE:
        raise TerrainError(f"{name}: the thin pieces go on the rows after the slopes")
    pieces = own_sheet(name, fixes, "the sheet of thin pieces", SET_COLUMNS * TILE, [THIN_ROWS])
    out = png.blank(sheet.width, (THIN_ROW + THIN_ROWS) * TILE)
    out.paste(sheet, 0, 0)
    out.paste(pieces, 0, THIN_ROW * TILE)
    for k, (mask, links) in enumerate(THINS):
        piece, whole_mask = thin_tile(out, k), sheet_tile(sheet, mask)
        for y in range(TILE):
            for x in range(TILE):
                if whole_mask.alpha(x, y) and not piece.alpha(x, y):
                    raise TerrainError(f"{name}: thin piece {k} leaves out the pixel ({x}, {y}) of mask {mask}")
        for side in SIDE_CORNERS:
            run = _side_run(piece, side)
            if links & side and run != _side_run(thin_tile(out, THINS.index((0, 15))), _across(side)):
                raise TerrainError(f"{name}: thin piece {k} does not meet the next cell on side {side}")
            if not links & side and run != _side_run(whole_mask, side):
                raise TerrainError(f"{name}: thin piece {k} runs out on side {side}, where nothing joins it")
    return out


def _side_run(tile, side):
    """Which pixels of the tile's edge on `side` are drawn, west to east or north to south."""
    last = TILE - 1
    at = {LINK_N: lambda n: (n, 0), LINK_E: lambda n: (last, n), LINK_S: lambda n: (n, last), LINK_W: lambda n: (0, n)}[side]
    return [bool(tile.alpha(*at(n))) for n in range(TILE)]


def _across(side):
    return {LINK_N: LINK_S, LINK_S: LINK_N, LINK_E: LINK_W, LINK_W: LINK_E}[side]


def has_thins(sheet):
    """True when a set's sheet holds the thin pieces (el-hilo-de-arena)."""
    return sheet.height == (THIN_ROW + THIN_ROWS) * TILE and sheet.width == SET_COLUMNS * TILE


def shore_tiles(sheet):
    """The tiles of a set's sheet that have a shore of their own, in the order of the foam's rows: the
    masks, then the slopes, then the thin pieces, as far as the sheet has them."""
    found = [sheet_tile(sheet, mask) for mask in range(MASKS)]
    found += [slope_tile(sheet, k) for k in range(SLOPES)] if has_slopes(sheet) else []
    return found + ([thin_tile(sheet, k) for k in range(len(THINS))] if has_thins(sheet) else [])


def build_set(entry, sources, fixes=DEFAULT_FIXES):
    """The sheet of one corner set, before its fix overlay; an "own" sheet is taken as it is drawn."""
    name = str(need(entry, "id", "a set"))
    if not NAME.match(name):
        raise TerrainError(f"set id {name!r} is not lower-case letters, digits and _")
    if "own" in entry:
        return own_sheet(entry["own"], fixes, f"the set {name}", SET_COLUMNS * TILE, [VARIANT_ROW + 1, VARIANT_ROW + 2])
    sheet = sources.sheet(need(entry, "source", name), name)
    mapping = colour_map(entry, name)
    erase = {colour(text, name) for text in member(entry, "erase", list, name)}

    def made(spec, label):
        if spec == HAND:
            return png.blank(TILE, TILE)
        if isinstance(spec, str):
            tile = png.Image(TILE, TILE, bytes(colour(spec, name) + (255,)) * (TILE * TILE))
        else:
            tile = cut(sheet, *tile_spec(spec, f"{name} {label}"), f"{name} {label}")
        return recolour(tile, mapping, erase, f"{name} {label}")

    tiles = _set_tiles(entry, made, name)
    try:
        return set_sheet(tiles, [_variant(tiles, spec, name) for spec in member(entry, "variants", list, name)],
                         [_variant(tiles, spec, name) for spec in member(entry, "full_variants", list, name)])
    except TerrainError as error:
        raise TerrainError(f"{name}: {error}") from error


def hand_cells(entry):
    """The (column, row) cells of a set's sheet whose tile is "hand": blank, drawn whole by its overlay."""
    tiles = entry.get("tiles")
    if not isinstance(tiles, dict):
        return set()
    return {(mask % SET_COLUMNS, mask // SET_COLUMNS) for mask in (mask_of(key, "tiles") for key, spec in tiles.items() if spec == HAND)}


def fixed(sheet, fixes, file_name, hand=(), first_column=0):
    """The sheet with its hand-fix overlay from the fixes folder, when there is one. The overlay
    holds hand pixels only: one equal to the built pixel under it is refused, except in a `hand`
    cell, which the overlay must cover whole; a pixel left of `first_column` is refused."""
    path = pathlib.Path(fixes) / file_name
    if not path.is_file():
        return sheet
    overlay = read_image(path)
    try:
        out = compose.apply_fix(sheet, overlay)
    except compose.PartError as error:
        raise TerrainError(f"{path}: {error}") from error
    covered = {}
    for y in range(overlay.height):
        for x in range(overlay.width):
            cell = (x // TILE, y // TILE)
            if not overlay.alpha(x, y):
                continue
            covered[cell] = covered.get(cell, 0) + 1
            if cell[0] < first_column:
                raise TerrainError(f"{file_name}: the overlay pixel ({x}, {y}) is on a cut tile; only column {first_column} and after take hand pixels (the cut tiles follow the full tile)")
            if cell not in hand and (out.get(x, y) == sheet.get(x, y) or not (out.alpha(x, y) or sheet.alpha(x, y))):
                raise TerrainError(f"{file_name}: the overlay pixel ({x}, {y}) in cell {cell} is what the tool already builds, so it is not a hand pixel")
    for cell in sorted(hand):
        missing = TILE * TILE - covered.get(cell, 0)
        if missing:
            raise TerrainError(f"{file_name}: hand cell {cell} is not drawn whole by the overlay ({missing} of {TILE * TILE} pixels missing)")
    return out


def own_sheet(name, fixes, what, width=None, rows=None):
    """la-isla-de-nuevo: a sheet drawn whole by hand or by tools/art/ground.py, from the fixes folder, in
    place of one cut from a pack: `width` px wide and one of `rows` tiles tall, when given."""
    sheet = read_image(hand_source(name, fixes))
    if width is not None and sheet.width != width:
        raise TerrainError(f"{name}: {what} is {width} px wide, not {sheet.width}")
    if rows is not None and sheet.height not in [row * TILE for row in rows]:
        raise TerrainError(f"{name}: {what} is {' or '.join(str(row * TILE) for row in rows)} px tall, not {sheet.height}")
    return sheet


def own_shore(name, fixes, shape, what):
    """An own shore sheet: one or more blocks of 16 rows, laid out as shore_sheet's, never a pixel off the
    sand tile of its column nor a tile whose corners are not all corners of the sand's."""
    sheet = own_sheet(name, fixes, what, MASKS * TILE, [MASKS, 2 * MASKS, 3 * MASKS, 4 * MASKS])
    for y in range(sheet.height):
        for x in range(sheet.width):
            if not sheet.alpha(x, y):
                continue
            s, d = x // TILE, y // TILE % MASKS
            if s == FULL or d & ~s or not sheet_tile(shape, s).alpha(x % TILE, y % TILE):
                raise TerrainError(f"{name}: the pixel ({x}, {y}) of sand mask {s}, own mask {d} is off the sand")
    return sheet


def _shape(spec, sets, where):
    key = need(spec, "shape", where)
    if key not in sets:
        raise TerrainError(f"{where}: its shape set {key!r} is not built")
    return sets[key]


def _plain_variants(entry, full, made, name):
    """The row's full-tile variants: "15" is the full tile (for hand pixels), [column, row] a pack tile."""
    specs = member(entry, "variants", list, name)
    if len(specs) > PLAIN_VARIANTS:
        raise TerrainError(f"{name}: {len(specs)} variants, and a plain row holds {PLAIN_VARIANTS}")
    tiles = []
    for spec in specs:
        if spec == str(FULL):
            tiles.append(full.copy())
        elif isinstance(spec, list):
            tiles.append(made(spec, f"{name} variant"))
        else:
            raise TerrainError(f"{name}: a variant is \"{FULL}\" (the full tile, for hand pixels) or a [column, row] pack tile, not {spec!r}")
    return tiles


def build_plain(spec, sources, sets, fixes):
    """One row per plain terrain: the full tile at column 15 and its variants after it, fixed by the
    plain overlay, then the full tile cut by the shape set's tile of mask m at column m."""
    rows = need(spec, "rows", "plain")
    if not isinstance(rows, list) or not rows:
        raise TerrainError(f"plain: \"rows\" is a list of at least one row, not {rows!r}")
    shape = _shape(spec, sets, "plain")
    edges = [sheet_tile(shape, mask) for mask in range(MASKS)]
    # la-isla-de-nuevo: with "own", row r of that sheet is plain row r: its full tile, then its variants
    own = own_sheet(spec["own"], fixes, "the plain sheet", None, [len(rows)]) if "own" in spec else None
    wholes = []
    for row, entry in enumerate(rows):
        if not isinstance(entry, dict):
            raise TerrainError(f"plain row {row} is not a table: {entry!r}")
        name = f"plain {entry.get('id', row)}"
        if own is not None:
            wholes.append([own.crop(x, row * TILE, TILE, TILE) for x in range(0, own.width, TILE)])
            continue
        mapping = colour_map(entry, name)

        def made(tile, label, mapping=mapping):
            tx, ty = tile_spec(tile, label)
            return recolour(cut(sources.sheet(need(spec, "source", "plain"), label), tx, ty, label), mapping, (), label)

        full = made(need(entry, "tile", name), name)
        wholes.append([full] + _plain_variants(entry, full, made, name))
    sheet = png.blank((FULL + max(len(tiles) for tiles in wholes)) * TILE, len(rows) * TILE)
    for row, tiles in enumerate(wholes):
        for index, tile in enumerate(tiles):
            sheet.paste(tile, (FULL + index) * TILE, row * TILE)
    sheet = fixed(sheet, fixes, "plain.png", first_column=FULL)
    for row, entry in enumerate(rows):
        full = sheet.crop(FULL * TILE, row * TILE, TILE, TILE)
        for mask in range(FULL):
            tile = masked(full, edges[mask])
            if "rim" in entry:
                rim = colour(entry["rim"], f"plain {entry.get('id', row)}")
                tile = rimmed(tile, edges[mask], rim)
                if "lip" in entry:
                    tile = lipped(tile, rim, colour(entry["lip"], f"plain {entry.get('id', row)} lip"))
            sheet.paste(tile, mask * TILE, row * TILE)
    return sheet


def thin_ground(shape, k, sand):
    """The tile of the shape set that lies under thin piece k of an upper ground on a cell of corner mask
    `sand`: a side the piece has an arm to is land there too, by its corners or by an arm of the sand's own."""
    mask, links = THINS[k]
    if mask & ~sand:
        return None
    arms = sum(side for side, corners in SIDE_CORNERS.items() if links & side and not sand & corners)
    return thin_tile(shape, THINS.index((sand, arms))) if arms else sheet_tile(shape, sand)


def tip_tiles(spec, shape, fixes):
    """The tile of each single link from the plain spec's "tips" (4 tiles in LINK order), by its place in THINS:
    where a painted ground ends on whole sand it draws in to a nose. A tip lies on the shape's own end piece and leaves the
    cell on the same pixels."""
    sheet = own_sheet(need(spec, "tips", "plain"), fixes, "the sheet of tips", len(SIDE_CORNERS) * TILE, [1])
    found = {}
    for column, link in enumerate(SIDE_CORNERS):
        k = THINS.index((0, link))
        tip, end = sheet.crop(column * TILE, 0, TILE, TILE), thin_tile(shape, k)
        if any(tip.alpha(x, y) and not end.alpha(x, y) for y in range(TILE) for x in range(TILE)):
            raise TerrainError(f"{spec['tips']}: the tip of side {link} is off the end piece under it")
        if _side_run(tip, link) != _side_run(end, link):
            raise TerrainError(f"{spec['tips']}: the tip of side {link} does not meet the next cell")
        found[k] = tip
    return found


def build_plain_thins(spec, plain, sets, fixes=DEFAULT_FIXES):
    """el-hilo-de-arena: a sheet for each plain ground with "thin", by its id, for where it is one cell wide.
    Column k is the ground's full tile cut to thin piece k of the shape set, with its rim and lip; row s is a cell
    whose sand has corner mask s, cut to that sand and faced over the water as its shore tiles are (s 15: whole
    sand, where the ground ends in the spec's "tips", but for a "sawn" row, a deck)."""
    shape = _shape(spec, sets, "plain thin")
    if not has_thins(shape):
        raise TerrainError("plain thin: the shape set has no thin pieces")
    rows = [(row, entry) for row, entry in enumerate(need(spec, "rows", "plain")) if entry.get("thin") is True]
    sheets = {}
    tips = tip_tiles(spec, shape, fixes)
    under = {(k, s): thin_ground(shape, k, s) for k in range(len(THINS)) for s in range(MASKS)}
    fields = {}
    for (k, s), edge in under.items():
        if edge is not None and s != FULL:
            key = bytes(edge.pixels)
            fields[key] = fields.get(key) or shore_field(edge)
    for row, entry in rows:
        name = f"plain thin {need(entry, 'id', f'plain row {row}')}"
        sheet = sheets[entry["id"]] = png.blank(len(THINS) * TILE, MASKS * TILE)
        full = plain.crop(FULL * TILE, row * TILE, TILE, TILE)
        rim = colour(entry["rim"], name) if "rim" in entry else None
        lip = colour(entry["lip"], f"{name} lip") if rim is not None and "lip" in entry else None
        face = [colour(c, f"{name} face") for c in member(entry, "face", list, name)] if rim is not None else []
        for k in range(len(THINS)):
            piece = thin_tile(shape, k)
            inland = tips.get(k, piece) if entry.get("sawn") is not True else piece
            whole_tile, inland_tile = masked(full, piece), masked(full, inland)
            if rim is not None:
                whole_tile, inland_tile = rimmed(whole_tile, piece, rim), rimmed(inland_tile, inland, rim)
            for s in range(MASKS):
                edge = under[(k, s)]
                if edge is None:
                    continue
                tile = inland_tile if s == FULL else shore_cut(whole_tile, edge, fields[bytes(edge.pixels)], 0, rim)
                if lip is not None:
                    tile = lipped(tile, rim, lip)
                if face and s != FULL:
                    tile = faced(tile, edge, rim, face)
                sheet.paste(tile, k * TILE, s * TILE)
    return sheets


def build_water(spec, sources, fixes=DEFAULT_FIXES):
    if "own" in spec:
        return own_sheet(spec["own"], fixes, "the water")
    sheet = sources.sheet(need(spec, "source", "water"), "water")
    x, y, width, height = whole_list(need(spec, "rect", "water"), 4, "water", "rect")
    if min(x, y) < 0 or min(width, height) < 1 or x + width > sheet.width or y + height > sheet.height:
        raise TerrainError(f"water: the rect {[x, y, width, height]} is off the {sheet.width}x{sheet.height} sheet")
    return recolour(sheet.crop(x, y, width, height), colour_map(spec, "water"), (), "water")


def build_ramps(rows):
    """One row of colours per depth, dark to light."""
    if not isinstance(rows, list) or not rows or any(not isinstance(row, list) or not row or len(row) != len(rows[0]) for row in rows):
        raise TerrainError(f"water ramps: not rows of colours of one length, {rows!r}")
    image = png.blank(len(rows[0]), len(rows))
    for y, row in enumerate(rows):
        for x, text in enumerate(row):
            image.set(x, y, colour(text, "water ramps") + (255,))
    return image


def build_foam(spec, sources, sets, fixes=DEFAULT_FIXES):
    """Frame f of the shoreline strip round the shape set's tile of mask m, at column f, row m. A pixel
    of an "own" strip that is not the "white" keeps its colour."""
    strip = own_sheet(spec["own"], fixes, "the foam strip") if "own" in spec else sources.sheet(need(spec, "source", "foam"), "foam")
    keep_colours = "own" in spec
    x0, y0 = whole_list(need(spec, "origin", "foam"), 2, "foam", "origin")
    count = whole(need(spec, "frames", "foam"), "foam", "frames", low=1)
    step = whole(need(spec, "step", "foam"), "foam", "step", low=1)
    land_rows = whole(need(spec, "land_rows", "foam"), "foam", "land_rows", low=0)
    frames = []
    for index in range(count):
        x = x0 + index * step
        if min(x, y0) < 0 or x + TILE > strip.width or y0 + TILE > strip.height:
            raise TerrainError(f"foam: frame {index} is off the {strip.width}x{strip.height} sheet")
        frames.append(strip.crop(x, y0, TILE, TILE))
    white = colour(need(spec, "white", "foam"), "foam")
    tint = colour(need(spec, "colour", "foam"), "foam")
    fade = None
    if "fade" in spec:
        if not isinstance(spec["fade"], dict):
            raise TerrainError(f"foam: \"fade\" is a table, not {spec['fade']!r}")
        fade = (whole(need(spec["fade"], "from", "foam fade"), "foam fade", "from", low=0), colour(need(spec["fade"], "colour", "foam fade"), "foam"))
    corners = None
    if "corners" in spec:
        table = spec["corners"]
        if not isinstance(table, dict):
            raise TerrainError(f"foam: \"corners\" is a table, not {table!r}")
        corners = (whole(need(table, "keep", "foam corners"), "foam corners", "keep", low=1, high=HALF),
                   colour(need(table, "colour", "foam corners"), "foam corners"))
    bare = set()
    for index in member(spec, "bare", list, "foam"):
        bare.add(whole(index, "foam", "bare", low=0, high=count - 1))
    shape = _shape(spec, sets, "foam")
    # el-hilo-de-arena: on ground one cell wide the wash keeps to the last steps of each bank, or it meets itself
    narrow = [washed(frame, land_rows - corners[0]) if corners else frame for frame in frames]
    # art-rampas D3: a slope is a straight run of shore, so its foam keeps the full wash
    edges = [(tile, corners and (row not in STRAIGHT if row < MASKS else row >= MASKS + SLOPES)) for row, tile in enumerate(shore_tiles(shape))]
    sheet = png.blank(count * TILE, len(edges) * TILE)
    for row, (edge, bends_here) in enumerate(edges):
        field = shore_field(edge)
        bends = (turning(edge),) + corners if bends_here else None
        for index, frame in enumerate(narrow if row >= MASKS + SLOPES else frames):
            piece = foam_piece(field, frame, land_rows, white, tint, fade, bends, keep_colours)
            if index in bare:
                # art-terrain-polish D7: the wave has drawn back, so the sand's wet lip shows
                for x, y, steps, _along in field:
                    if steps <= 0:
                        piece.set(x, y, CLEAR)
            sheet.paste(piece, index * TILE, row * TILE)
    return sheet


def washed(frame, rows):
    """A frame of the foam strip without its first `rows` rows, the farthest up the sand."""
    out = png.blank(frame.width, frame.height)
    out.paste(frame.crop(0, rows, frame.width, frame.height - rows), 0, rows)
    return out


def has_slopes(sheet):
    """True when a set's sheet holds the slope rows (art-rampas)."""
    return sheet.height >= (SLOPE_ROW + SLOPES // SET_COLUMNS) * TILE and sheet.width == SET_COLUMNS * TILE


def build_foam_still(spec, sets, frames):
    """The still piece of each mask (art-terrain-polish D2): a 1 px line of `colour` on the first water
    step round the shape set's tile of mask m, the same in all `frames` columns, so the shore
    shader's frame steps change nothing."""
    if not isinstance(spec, dict):
        raise TerrainError(f"foam: \"still\" is a table, not {spec!r}")
    line = colour(need(spec, "colour", "foam still"), "foam still")
    edges = shore_tiles(sets)
    sheet = png.blank(frames * TILE, len(edges) * TILE)
    for row, edge in enumerate(edges):
        piece = png.blank(TILE, TILE)
        for x, y, steps, _along in shore_field(edge):
            if steps == 1:
                piece.set(x, y, line + (255,))
        for index in range(frames):
            sheet.paste(piece, index * TILE, row * TILE)
    return sheet


def hand_source(source, fixes):
    """The path of a hand-drawn source: a bare lower-case .png name, a file of the fixes folder."""
    if not isinstance(source, str) or not HAND_SOURCE.match(source):
        raise TerrainError(f"{source!r}: a hand-drawn source is a lower-case name ending in .png, in {fixes}")
    path = pathlib.Path(fixes) / source
    if not path.is_file():
        raise TerrainError(f"{source}: no such hand-drawn source in {fixes}")
    return path


def shade_tile(shape, tint, alpha, edge):
    """A shadow in the shape of a tile: the tint at `alpha`, and at the alphas of `edge` on the
    pixels nearest the shape's edge (the outermost first), so it ends softly."""
    depth = {(x, y): -steps for x, y, steps, _along in shore_field(shape)}
    out = png.blank(shape.width, shape.height)
    for y in range(shape.height):
        for x in range(shape.width):
            if shape.alpha(x, y):
                inside = depth.get((x, y), len(edge))
                out.set(x, y, tint + (edge[inside] if inside < len(edge) else alpha,))
    return out


def build_shade(spec, sets, fixes):
    """The shade decals as a corner set in the shape set's outline (mask m at column m % 4, row
    m // 4), for a block of shaded cells, with the hand-drawn spot shades of "spots" on row 4."""
    shape = _shape(spec, sets, "shade")
    tint = colour(need(spec, "colour", "shade"), "shade")
    alpha = whole(need(spec, "alpha", "shade"), "shade", "alpha", low=1, high=255)
    edge = [whole(step, "shade", "edge", low=1, high=255) for step in member(spec, "edge", list, "shade")]
    sheet = set_sheet({mask: shade_tile(sheet_tile(shape, mask), tint, alpha, edge) for mask in range(MASKS)}, [])
    if "spots" in spec:
        source = spec["spots"]
        spots = read_image(hand_source(source, fixes))
        if (spots.width, spots.height) != (SET_COLUMNS * TILE, TILE):
            raise TerrainError(f"{source} is {spots.width}x{spots.height}, and the spot row is {SET_COLUMNS * TILE}x{TILE}")
        sheet.paste(spots, 0, VARIANT_ROW * TILE)
    if "hut" in spec:
        sheet = with_hut_shade(sheet, member(spec, "hut", dict, "shade"), tint, edge)
    return sheet


def hut_ramp(north, south, rows):
    """The hut shade's alpha on each of `rows` pixel rows: `north` on the first, `south` on the last."""
    return [round(north - (north - south) * row / (rows - 1)) for row in range(rows)]


def with_hut_shade(sheet, hut, tint, edge):
    """`sheet` with one corner set per depth band below it (art-prop-polish D5): mask m of band b at
    (m % 4, 5 + 4 * b + m // 4), the alpha of the ramp's row, and no more than `edge` on the pixels
    nearest an open side. A hut is a rectangle, so its shade takes the straight quadrants of the
    mask, not the sand outline, and any column of it only fades going south."""
    north = whole(need(hut, "north", "shade hut"), "shade hut", "north", low=1, high=255)
    south = whole(need(hut, "south", "shade hut"), "shade hut", "south", low=1, high=255)
    bands = whole(need(hut, "bands", "shade hut"), "shade hut", "bands", low=1, high=8)
    if north <= south:
        raise TerrainError(f"shade hut: \"north\" {north} must be darker than \"south\" {south}")
    ramp = hut_ramp(north, south, bands * TILE)
    grown = png.blank(sheet.width, sheet.height + bands * SET_COLUMNS * TILE)
    grown.paste(sheet, 0, 0)
    for band in range(bands):
        for mask in range(MASKS):
            tile = hut_shade_tile(mask, ramp[band * TILE:(band + 1) * TILE], tint, edge)
            row = VARIANT_ROW + 1 + band * SET_COLUMNS + mask // SET_COLUMNS
            grown.paste(tile, (mask % SET_COLUMNS) * TILE, row * TILE)
    return grown


def hut_shade_tile(mask, ramp, tint, edge):
    """One hut-shade tile: the quadrants whose corner `mask` holds, at the ramp's alpha per row, and
    at most `edge[d]` d pixels in from the nearest uncovered pixel of the tile."""
    def covered(x, y):
        return bool(mask & ((NW if x < HALF else NE) if y < HALF else (SW if x < HALF else SE)))
    open_pixels = [(x, y) for y in range(TILE) for x in range(TILE) if not covered(x, y)]
    tile = png.blank(TILE, TILE)
    for y in range(TILE):
        for x in range(TILE):
            if not covered(x, y):
                continue
            alpha = ramp[y]
            if open_pixels:
                inside = min(max(abs(x - ox), abs(y - oy)) for ox, oy in open_pixels) - 1
                if inside < len(edge):
                    alpha = min(alpha, edge[inside])
            tile.set(x, y, tint + (alpha,))
    return tile


def checked(image, name, palette_colours, partial_alpha=False):
    """Raises unless every pixel is whole (or, with `partial_alpha`, the darkest colour) and in the palette."""
    allowed = {tuple(entry[:3]) for entry in palette_colours}
    shadow = palette.darkest(sorted(allowed))
    for y in range(image.height):
        for x in range(image.width):
            pixel = image.get(x, y)
            if pixel[3] == 0:
                continue
            if pixel[3] < 255 and not (partial_alpha and pixel[:3] == tuple(shadow[:3])):
                raise TerrainError(f"{name}: a half-transparent pixel at ({x}, {y})")
            if pixel[:3] not in allowed:
                raise TerrainError(f"{name}: {png.colour_hex(pixel[:3])} at ({x}, {y}) is not in the master palette")
    return image


def _copies(entries, fixes):
    """{target: image} for the hand-drawn sources of the fixes folder."""
    copies = {}
    for entry in entries:
        source = need(entry, "from", "a copy")
        target = need(entry, "to", "a copy")
        path = hand_source(source, fixes)
        if not isinstance(target, str) or not COPY_TARGET.match(target):
            raise TerrainError(f"{target!r}: a copy goes to <folder>/<name>.png, in lower case")
        if target in copies:
            raise TerrainError(f"{target} is made twice")
        copies[target] = read_image(path)
    return copies


def copy_only(recipe, names, packs, fixes, out, palette_colours, log=print):
    """Checks and writes the copies of `names` alone (terrain/trocha.png, as its "to" has it), with no pack read."""
    copies = _copies([entry for entry in section(recipe, "copies", list) if entry.get("to") in names], fixes)
    missing = set(names) - set(copies)
    if missing:
        raise TerrainError(f"no copy named {', '.join(sorted(missing))} in the recipe")
    out = _out_folder(out, packs)
    _refuse_final_paths(copies, out, packs, fixes)
    for name, image in copies.items():
        checked(image, name, palette_colours)
    for name, image in copies.items():
        (out / name).parent.mkdir(parents=True, exist_ok=True)
        png.write_png(out / name, image)
        log(f"terrain: {name} ({image.width}x{image.height})")
    return copies


def _out_folder(out, packs):
    return guard.out_folder(out, packs, TerrainError)


def _refuse_unread_fixes(recipe, fixes):
    """Raises on a PNG of the fixes folder that no step reads: an overlay is read by a set, the plain
    sheet and the foam, a hand source by a copy, the shade spots or a shore fit's tuft; shade,
    water and the shore sheets take no overlay."""
    read = {f"{entry['id']}.png" for entry in recipe.get("sets", [])}
    parts = recipe.get("sets", []) + [entry.get("shore") for entry in recipe.get("sets", [])] + [recipe.get(key) for key in ("plain", "water", "foam")]
    read |= {part[key] for part in parts if isinstance(part, dict) for key in ("own", "thin", "tips") if isinstance(part.get(key), str)}
    for entry in recipe.get("sets", []):
        shore = entry.get("shore") if isinstance(entry, dict) else None
        fit = shore.get("fit") if isinstance(shore, dict) else None
        if isinstance(fit, dict) and isinstance(fit.get("tuft"), str):
            read.add(fit["tuft"])
        if isinstance(fit, dict) and isinstance(fit.get("variants"), list):
            read |= {name for name in fit["variants"] if isinstance(name, str)}
    read |= {"foam.png"} if "foam" in recipe else set()
    read |= {"plain.png"} if "plain" in recipe else set()
    read |= {recipe["shade"]["spots"]} if "spots" in recipe.get("shade", {}) else set()
    read |= {entry["from"] for entry in recipe.get("copies", [])}
    folder = pathlib.Path(fixes)
    for path in sorted(folder.iterdir()) if folder.is_dir() else []:
        if path.is_file() and path.suffix.lower() == ".png" and path.name not in read:
            raise TerrainError(f"{path.name}: no step of the recipe reads it (only the sets, the plain sheet and the foam take an overlay) in {folder}")


def _refuse_final_paths(names, out, packs, fixes):
    """Raises when a sheet's final path is under a download folder of the packs root or the fixes folder."""
    fixes = pathlib.Path(fixes).resolve()
    for name in names:
        path = (out / name).resolve()
        for folder in DOWNLOAD_FOLDERS:
            if path.is_relative_to(pathlib.Path(packs).resolve() / folder):
                raise TerrainError(f"{name}: would be written inside the download folder {folder}/, where nothing is written")
        if path.is_relative_to(fixes):
            raise TerrainError(f"{name}: would be written inside the fixes folder {fixes}, which holds hand sources")


def build(recipe, packs, fixes, out, palette_colours, log=print):
    """Builds every sheet of the recipe, checks them all, then writes them under `out`."""
    out = _out_folder(out, packs)
    sources = Sources(need(recipe, "sources", "the recipe"), packs)
    sheets = {}

    def add(name, image, partial_alpha=False):
        if name in sheets:
            raise TerrainError(f"{name} is made twice")
        sheets[name] = (image, partial_alpha)

    sets = {}
    entries = section(recipe, "sets", list)
    for entry in entries:
        sheet = build_set(entry, sources, fixes)
        sets[entry["id"]] = fixed(sheet, fixes, f"{entry['id']}.png", hand_cells(entry))
        if "slopes" in entry:
            sets[entry["id"]] = with_slopes(sets[entry["id"]], entry["slopes"], entry["id"])
        if "thin" in entry:
            sets[entry["id"]] = with_thins(sets[entry["id"]], entry["thin"], fixes)
        add(f"terrain/{entry['id']}.png", sets[entry["id"]])
    for entry in entries:
        if "shore" in entry:
            name = f"{entry['id']} shore"
            shape, inset = _shore_spec(entry["shore"], sets, name)
            if "own" in entry["shore"]:
                add(f"terrain/{entry['id']}_shore.png", own_shore(entry["shore"]["own"], fixes, shape, name))
                continue
            rim = colour(entry["shore"]["rim"], name) if "rim" in entry["shore"] else None
            tiles = [sheet_tile(sets[entry["id"]], mask) for mask in range(MASKS)]
            fit = _fit_spec(entry, sets[entry["id"]], inset, fixes, name) if "fit" in entry["shore"] else None
            try:
                add(f"terrain/{entry['id']}_shore.png", shore_sheet([tiles], shape, inset, [rim], fit))
            except TerrainError as error:
                raise TerrainError(f"{name}: {error}") from error
    for key, kind in (("plain", dict), ("water", dict), ("foam", dict), ("shade", dict)):
        if key in recipe:
            section(recipe, key, kind)
    if "plain" in recipe:
        plain = build_plain(recipe["plain"], sources, sets, fixes)
        add("terrain/plain.png", plain)
        if any(entry.get("thin") is True for entry in recipe["plain"]["rows"]):
            for ground, sheet in build_plain_thins(recipe["plain"], plain, sets, fixes).items():
                add(f"terrain/{ground}_thin.png", sheet)
        if "shore" in recipe["plain"]:
            spec = dict(recipe["plain"]["shore"]) if isinstance(recipe["plain"]["shore"], dict) else recipe["plain"]["shore"]
            if isinstance(spec, dict):
                spec.setdefault("shape", recipe["plain"].get("shape"))
            shape, inset = _shore_spec(spec, sets, "plain shore")
            entries = recipe["plain"]["rows"]
            rows = [[plain.crop(mask * TILE, row * TILE, TILE, TILE) for mask in range(MASKS)] for row in range(len(entries))]
            rims = [colour(entry["rim"], "plain shore") if "rim" in entry else None for entry in entries]
            lips = [colour(entry["lip"], "plain shore lip") if "lip" in entry else None for entry in entries]
            faces = [[colour(c, "plain shore face") for c in member(entry, "face", list, "plain shore")] for entry in entries]
            add("terrain/plain_shore.png", shore_sheet(rows, shape, inset, rims, lips=lips, faces=faces))
    if "water" in recipe:
        add("sea/water.png", build_water(recipe["water"], sources, fixes))
        if "ramps" in recipe["water"]:
            add("sea/water_ramps.png", build_ramps(recipe["water"]["ramps"]))
    if "foam" in recipe:
        foam = build_foam(recipe["foam"], sources, sets, fixes)
        # the hand overlay covers the sixteen masks; the slope rows after them follow the slopes
        foam.paste(fixed(foam.crop(0, 0, foam.width, MASKS * TILE), fixes, "foam.png"), 0, 0)
        if foam.is_empty():
            raise TerrainError("foam: no pixel at all (is \"white\" a colour of the strip?)")
        add("sea/foam.png", foam)
        if "still" in recipe["foam"]:
            frames = whole(need(recipe["foam"], "frames", "foam"), "foam", "frames", low=1)
            add("sea/foam_still.png", build_foam_still(recipe["foam"]["still"], _shape(recipe["foam"], sets, "foam"), frames))
    if "shade" in recipe:
        add("decals/shade.png", build_shade(recipe["shade"], sets, fixes), True)
    for target, image in _copies(section(recipe, "copies", list), fixes).items():
        add(target, image)
    _refuse_unread_fixes(recipe, fixes)
    _refuse_final_paths(sheets, out, packs, fixes)
    for name, (image, partial_alpha) in sheets.items():
        checked(image, name, palette_colours, partial_alpha)
    for name, (image, _partial) in sheets.items():
        (out / name).parent.mkdir(parents=True, exist_ok=True)
        png.write_png(out / name, image)
        log(f"terrain: {name} ({image.width}x{image.height})")
    return {name: image for name, (image, _partial) in sheets.items()}


def main(argv=None):
    parser = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    parser.add_argument("--packs", default=str(palette.DEFAULT_PACKS), help="the folder holding itch/ and oga/")
    parser.add_argument("--recipe", default=str(DEFAULT_RECIPE))
    parser.add_argument("--fixes", default=str(DEFAULT_FIXES))
    parser.add_argument("--out", default=str(DEFAULT_OUT))
    parser.add_argument("--palette", default=str(palette.MASTER_PALETTE))
    parser.add_argument("--only", nargs="+", metavar="NAME", help="write these copies of the recipe and leave the other sheets as they are")
    args = parser.parse_args(argv)
    try:
        if args.only:
            copy_only(load_recipe(args.recipe), args.only, args.packs, args.fixes, args.out, palette.load_palette(args.palette))
            return 0
        build(load_recipe(args.recipe), args.packs, args.fixes, args.out, palette.load_palette(args.palette))
    except (TerrainError, png.PngError, OSError) as error:
        print(f"terrain: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
