"""The frame layout and the pose rules of design.md C1, applied with the same constants to every
layer of a look (body, outfit, hair, item).

The frame layout is a 320x128 sheet of 10x4 cells of 32x32. Rows 0-2 are the down, side (facing
right) and up facings, with walk in columns 0-5 (idle is column 0), crouch in 6-7 and swim in 8-9;
row 3 holds downed in columns 0-1 and dead in column 2. Every rule is a pure pixel remap, so
applying it per layer and compositing equals compositing and applying it. Downed, its breath frame
and dead lie along the ground (art-sprite-polish D8): the rows below the shoulders turn clockwise
as the old TURN_DOWN did, the head block (the head and its neck row) moves to their end unturned,
so the face stays upright with the eyes side by side and the neck, not the eye row, is its outlined
bottom edge, and the shoulder rows between are left out (long hair hanging there would otherwise
turn with the body, away from the head).
"""
from dataclasses import dataclass
from typing import Callable

import png

CELL = 32
COLUMNS, ROWS = 10, 4
SHEET_WIDTH, SHEET_HEIGHT = COLUMNS * CELL, ROWS * CELL
FACINGS = ("down", "side", "up")
WALK_FRAMES = 6
## The MetroCity columns of each facing's first walk frame; the left facing (18-23) is a mirror.
SOURCE_COLUMNS = {"down": 0, "side": 6, "up": 12}
CROUCH_FROM, CROUCH_COLUMNS = (0, 1), (6, 7)
SWIM_FROM, SWIM_COLUMNS = (1, 3), (8, 9)
DOWNED_ROW, DOWNED_COLUMNS, DEAD_COLUMN = 3, (0, 1), 2
CROUCH_DELETED_ROWS = frozenset({21, 22, 23, 27, 28, 29})
DOWNED_DROP = 8
## The first row below the head block on a MetroCity walk frame: rows 0 to NECK_ROW - 1 are the
## head and its neck row (17), which lie upright.
NECK_ROW = 18
## The shoulders' top, left out when lying.
LIE_DELETED_ROWS = frozenset({18, 19})
## Where the head block moves when lying: against the turned body (whose columns end at
## 31 - 20 = 11), its bottom on the feet row 30. se-te-ve-en-el-cuerpo: the widest row of the head itself starts
## at HEAD_LEFT, and it is the head, not the hair round it, that meets the shoulders; hair or a hat wider than
## that lies over them.
HEAD_LEFT = 9
HEAD_SHIFT = (CELL - 1 - max(LIE_DELETED_ROWS) - HEAD_LEFT, 13)
## The lying body's chest (its shirt), which the breath frame lifts 1 px.
CHEST_COLUMNS = range(7, 12)
NEIGHBOURS = ((1, 0), (-1, 0), (0, 1), (0, -1))


class PoseError(ValueError):
    """A rule that would push an opaque pixel out of its cell or drop one it does not delete."""


@dataclass(frozen=True)
class Rule:
    """Where each source pixel of a 32x32 cell goes: (x, y), or None for a deleted row."""

    name: str
    mapping: Callable[[int, int], "tuple[int, int] | None"]
    deleted_rows: frozenset = frozenset()


def _crouch(x, y):
    if y in CROUCH_DELETED_ROWS:
        return None
    if y < 21:
        return (x, y + 6)
    if y < 27:
        return (x, y + 3)
    return (x, y)


CROUCH = Rule("crouch", _crouch, CROUCH_DELETED_ROWS)
TURN_DOWN = Rule("downed", lambda x, y: (CELL - 1 - y, x + DOWNED_DROP))


def _lie(x, y):
    if y in LIE_DELETED_ROWS:
        return None
    if y < NECK_ROW:
        return (x + HEAD_SHIFT[0], y + HEAD_SHIFT[1])
    return (CELL - 1 - y, x + DOWNED_DROP)


LIE = Rule("lying", _lie, LIE_DELETED_ROWS)


def _breath_of(lie, neck_row, chest):
    """The lying rule `lie` with the chest 1 px up. se-te-ve-en-el-cuerpo: the chest alone: a hat's brim or long
    hair that lies over it belongs to the head and stays."""
    def mapping(x, y):
        target = lie(x, y)
        if target is None or y < neck_row or target[0] not in chest:
            return target
        return (target[0], target[1] - 1)

    return mapping


LIE_BREATH = Rule("lying breath", _breath_of(_lie, NECK_ROW, CHEST_COLUMNS), LIE_DELETED_ROWS)

## el-chama (caras-propias 5.1): the boy's figure, Yunior's. It is the MetroCity figure with three
## torso rows taken out of every walk frame (BOY_SHRINK_ROWS of a frame at rest; on a raised walk
## frame the same body rows sit one higher, WALK_BOBS), so his head sits BOY_DROP px lower over the
## same feet and the same footprint. His pose rules are the MetroCity rules moved to his rows: the
## crouch takes out his lower torso row and the same shorts and leg rows, the lying head block is
## his head with its neck row, and his shorter body turns to lie the same way, its feet 2 px nearer
## the head. A part drawn for him names the figure (`over` body_boy, LookPart.figure "boy").
WALK_BOBS = (0, -1, -1, 0, -1, -1)
BOY_SHRINK_ROWS = frozenset({19, 21, 23})
BOY_DROP = len(BOY_SHRINK_ROWS)
BOY_CROUCH_DELETED_ROWS = frozenset({23, 27, 28, 29})
BOY_NECK_ROW = NECK_ROW + BOY_DROP
BOY_LIE_DELETED_ROWS = frozenset({BOY_NECK_ROW})
BOY_HEAD_SHIFT = (HEAD_SHIFT[0], HEAD_SHIFT[1] - BOY_DROP)
## A boy row y below his neck row lies at column BOY_TURN_END - y (the MetroCity 31 - y, 2 columns
## on, so his shoulders meet the head block where a grown body's do).
BOY_TURN_END = CELL + 1
BOY_CHEST_COLUMNS = range(9, 12)


def _shrink_rule(bob):
    rows = frozenset(r + bob for r in BOY_SHRINK_ROWS)

    def mapping(x, y):
        if y in rows:
            return None
        return (x, y + sum(1 for r in rows if r > y))

    return Rule("boy shrink", mapping, rows)


## The shrink of a walk frame at rest and of a raised one.
SHRINKS = {bob: _shrink_rule(bob) for bob in sorted(set(WALK_BOBS))}


def _crouch_boy(x, y):
    if y in BOY_CROUCH_DELETED_ROWS:
        return None
    if y < 23:
        return (x, y + 4)
    if y < 27:
        return (x, y + 3)
    return (x, y)


def _lie_boy(x, y):
    if y in BOY_LIE_DELETED_ROWS:
        return None
    if y < BOY_NECK_ROW:
        return (x + BOY_HEAD_SHIFT[0], y + BOY_HEAD_SHIFT[1])
    return (BOY_TURN_END - y, x + DOWNED_DROP)


CROUCH_BOY = Rule("boy crouch", _crouch_boy, BOY_CROUCH_DELETED_ROWS)
LIE_BOY = Rule("boy lying", _lie_boy, BOY_LIE_DELETED_ROWS)
LIE_BREATH_BOY = Rule("boy lying breath", _breath_of(_lie_boy, BOY_NECK_ROW, BOY_CHEST_COLUMNS), BOY_LIE_DELETED_ROWS)

## la-panza (caras-propias 5.2): the figure of a woman seven months pregnant, Marisol's. It is the
## MetroCity figure with a belly laid on every walk frame (the recipe's `bump` drawing of frame 0,
## moved by the frame's bob): in profile it stands out in front of the torso, laid only where the
## grown body and the part leave room, so an arm swung forward stays in front of it; from the front
## it is drawn on the shirt. Its rules are the MetroCity rules but for the crouch, which takes out
## the chest rows above the belly instead of the waist rows, so she sits with her belly on her lap.
PANZA = "panza"
PANZA_CROUCH_DELETED_ROWS = frozenset({19, 20, 21, 27, 28, 29})
## How a bump pixel lies: "around" only where the grown body's frame and the part's own frame are
## transparent or outline (in front of the torso, behind a swung arm), "over" anywhere (on the shirt).
BUMP_MODES = ("around", "over")


def _crouch_panza(x, y):
    if y in PANZA_CROUCH_DELETED_ROWS:
        return None
    if y < 19:
        return (x, y + 6)
    if y < 27:
        return (x, y + 3)
    return (x, y)


CROUCH_PANZA = Rule("panza crouch", _crouch_panza, PANZA_CROUCH_DELETED_ROWS)


@dataclass(frozen=True)
class MadeCell:
    """A rule-made cell of the layout and the walk cell it is made from."""

    column: int
    row: int
    source_column: int
    source_row: int
    rules: tuple


def _made_cells(crouch=CROUCH, lie=LIE, breath=LIE_BREATH):
    cells = []
    for row in range(len(FACINGS)):
        for column, source in zip(CROUCH_COLUMNS, CROUCH_FROM):
            cells.append(MadeCell(column, row, source, row, (crouch,)))
        for column, source in zip(SWIM_COLUMNS, SWIM_FROM):
            cells.append(MadeCell(column, row, source, row, ()))
    cells.append(MadeCell(DOWNED_COLUMNS[0], DOWNED_ROW, 0, 0, (lie,)))
    cells.append(MadeCell(DOWNED_COLUMNS[1], DOWNED_ROW, 0, 0, (breath,)))
    cells.append(MadeCell(DEAD_COLUMN, DOWNED_ROW, 0, 0, (lie,)))
    return tuple(cells)


MADE_CELLS = _made_cells()
## el-chama: each figure's made cells. "" is the MetroCity figure every grown body shares.
FIGURES = {"": MADE_CELLS, "boy": _made_cells(CROUCH_BOY, LIE_BOY, LIE_BREATH_BOY), PANZA: _made_cells(CROUCH_PANZA)}
## The figure each body sheet is drawn on; an overlay takes its body's.
BODY_FIGURES = {"body_man": "", "body_woman": "", "body_boy": "boy", "body_woman_panza": PANZA}


def made_cells(figure=""):
    if figure not in FIGURES:
        raise PoseError(f"no such figure: {figure!r}")
    return FIGURES[figure]


def cell_rect(column, row):
    return (column * CELL, row * CELL, CELL, CELL)


def cell(sheet, column, row):
    x, y, w, h = cell_rect(column, row)
    return sheet.crop(x, y, w, h)


def apply_rule(rule, frame, part, at):
    """`rule` applied to a 32x32 frame; raises PoseError naming `part` and the cell `at`."""
    out = png.blank(CELL, CELL)
    for y in range(CELL):
        for x in range(CELL):
            pixel = frame.get(x, y)
            if pixel[3] == 0:
                continue
            target = rule.mapping(x, y)
            if target is None:
                if y in rule.deleted_rows:
                    continue
                raise PoseError(f"{part}: the {rule.name} rule drops the opaque pixel ({x}, {y}) outside the rows it deletes, in cell {at}")
            tx, ty = target
            if not (0 <= tx < CELL and 0 <= ty < CELL):
                raise PoseError(f"{part}: the {rule.name} rule pushes the opaque pixel ({x}, {y}) out of cell {at}, to ({tx}, {ty})")
            if out.get(tx, ty)[3] != 0:
                raise PoseError(f"{part}: the {rule.name} rule drops an opaque pixel under ({tx}, {ty}) in cell {at}")
            out.set(tx, ty, pixel)
    return out


def apply_rules(rules, frame, part, at):
    for rule in rules:
        frame = apply_rule(rule, frame, part, at)
    return frame


def cut_walk_frames(source, band, part):
    """The 18 walk frames (down, side, up) of a MetroCity band: row `band` of 32x32 cells."""
    needed = (max(SOURCE_COLUMNS.values()) + WALK_FRAMES) * CELL
    if source.width < needed or source.height < (band + 1) * CELL:
        raise PoseError(f"{part}: band {band} is outside the {source.width}x{source.height} source")
    return {facing: [source.crop((SOURCE_COLUMNS[facing] + i) * CELL, band * CELL, CELL, CELL) for i in range(WALK_FRAMES)] for facing in FACINGS}


def build_sheet(walk, part, figure=""):
    """The frame layout from six walk frames per facing, every pose made by its figure's rule."""
    sheet = png.blank(SHEET_WIDTH, SHEET_HEIGHT)
    for row, facing in enumerate(FACINGS):
        for index in range(WALK_FRAMES):
            sheet.paste(walk[facing][index], index * CELL, row * CELL)
    for made in made_cells(figure):
        source = walk[FACINGS[made.source_row]][made.source_column]
        sheet.paste(apply_rules(made.rules, source, part, (made.column, made.row)), made.column * CELL, made.row * CELL)
    return sheet


def walk_cells(sheet):
    """A built sheet's six walk frames per facing."""
    return {facing: [cell(sheet, index, row) for index in range(WALK_FRAMES)] for row, facing in enumerate(FACINGS)}


def shrink_walk(walk, part):
    """el-chama: the boy's walk frames from a MetroCity part's, three torso rows out of each (one
    row higher on a raised frame), everything above them moved down."""
    return {facing: [apply_rule(SHRINKS[WALK_BOBS[index]], frame, part, (index, row)) for index, frame in enumerate(walk[facing])]
            for row, facing in enumerate(FACINGS)}


def _room(frame, x, y, outline):
    pixel = frame.get(x, y)
    return pixel[3] == 0 or tuple(pixel[:3]) in outline


def bump_walk(walk, part, bumps, body_walk, outline_set):
    """la-panza: the walk frames of a MetroCity part with a belly laid on. `bumps` maps a facing to
    (mode, pixels): frame 0's pixels as (x, y, rgba), moved by each frame's bob; "around" lays one
    only where `body_walk` (the grown body's walk frames) and the part's own frame have room
    (transparent or an outline colour of `outline_set`), "over" lays it anywhere."""
    outline = {tuple(c[:3]) for c in outline_set}
    made = {}
    for row, facing in enumerate(FACINGS):
        frames = []
        mode, pixels = bumps.get(facing, ("over", ()))
        if mode not in BUMP_MODES:
            raise PoseError(f"{part}: bump mode {mode!r} for {facing} is not one of {', '.join(BUMP_MODES)}")
        for index, source in enumerate(walk[facing]):
            frame = source.crop(0, 0, CELL, CELL)
            bob = WALK_BOBS[index]
            for x, y, rgba in pixels:
                ty = y + bob
                if not (0 <= x < CELL and 0 <= ty < CELL):
                    raise PoseError(f"{part}: a bump pixel ({x}, {y}) leaves walk frame {index} of {facing}")
                if mode == "around" and not (_room(body_walk[facing][index], x, ty, outline) and _room(source, x, ty, outline)):
                    continue
                frame.set(x, ty, rgba)
            frames.append(frame)
        made[facing] = frames
    return made


def edge_pixels(frame):
    """Opaque pixels of a 32x32 frame with a transparent 4-neighbour or one outside the frame."""
    return [(x, y) for y in range(frame.height) for x in range(frame.width) if frame.alpha(x, y) and _open_sides(frame, x, y)]


def _open_sides(frame, x, y):
    sides = []
    for dx, dy in NEIGHBOURS:
        nx, ny = x + dx, y + dy
        if not (0 <= nx < frame.width and 0 <= ny < frame.height) or frame.alpha(nx, ny) == 0:
            sides.append((nx, ny))
    return sides


def is_covered(frame, body, x, y):
    """An edge pixel of an overlay whose every open side is opaque in the body frame."""
    sides = _open_sides(frame, x, y)
    return bool(sides) and all(0 <= nx < body.width and 0 <= ny < body.height and body.alpha(nx, ny) for nx, ny in sides)


def invariant_problems(sheet, part, outline_set, over=None, exempt=frozenset(), figure=""):
    """design.md C1's invariant on a finished (ruled, remapped, rimmed) part sheet, by the rules of
    its `figure` (el-chama).

    Each made cell's alpha mask equals its rules applied to its walk cell's mask; a pixel interior
    both in its walk source and in the made cell keeps the rule's colour; every edge pixel is an
    outline colour, except, with `over` (the body sheet), one whose open sides the body covers.
    `exempt` holds (column, row, x, y) hand-fix pixels, skipped by every test.
    """
    outline = {tuple(c[:3]) for c in outline_set}
    problems = []
    for made in made_cells(figure):
        at = (made.column, made.row)
        walk = cell(sheet, made.source_column, made.source_row)
        expected = apply_rules(made.rules, walk, part, at)
        interior_source = _interior_map(walk, made.rules, part, at)
        actual = cell(sheet, made.column, made.row)
        body = cell(over, made.column, made.row) if over is not None else None
        edges = set(edge_pixels(actual))
        for y in range(CELL):
            for x in range(CELL):
                if (made.column, made.row, x, y) in exempt:
                    continue
                pixel = actual.get(x, y)
                ruled = expected.get(x, y)
                if (pixel[3] > 0) != (ruled[3] > 0):
                    problems.append(f"{part}: cell {at} pixel ({x}, {y}) differs from the {_names(made.rules)} rule's mask")
                    continue
                if pixel[3] == 0:
                    continue
                exposed = (x, y) in edges and not (body is not None and is_covered(actual, body, x, y))
                if exposed:
                    if pixel[:3] not in outline:
                        problems.append(f"{part}: cell {at} edge pixel ({x}, {y}) {png.colour_hex(pixel)} is not an outline colour")
                elif (x, y) in interior_source and pixel != ruled:
                    # Interior or covered here, interior in the walk source: the rule's colour.
                    # A pixel that was an edge in its source is exempt (its colour before the rim
                    # is not tracked).
                    problems.append(f"{part}: cell {at} pixel ({x}, {y}) is not the {_names(made.rules)} rule's colour")
    return problems


def _interior_map(walk, rules, part, at):
    """The made-cell positions whose source pixel is interior in the walk cell."""
    marker = png.blank(CELL, CELL)
    edges = set(edge_pixels(walk))
    for y in range(CELL):
        for x in range(CELL):
            if walk.alpha(x, y) and (x, y) not in edges:
                marker.set(x, y, (255, 255, 255, 255))
            elif walk.alpha(x, y):
                marker.set(x, y, (0, 0, 0, 1))
    moved = apply_rules(rules, marker, part, at)
    return {(x, y) for y in range(CELL) for x in range(CELL) if moved.get(x, y) == (255, 255, 255, 255)}


def _names(rules):
    return " then ".join(rule.name for rule in rules) or "copy"
