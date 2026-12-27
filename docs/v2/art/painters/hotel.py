"""The hotel of v2 as one place (docs/v2/art/hotel-piso.md and its five neighbours): its map, its ground as the game
lays it, and one call that puts everything every painter of the hotel has drawn where the map says, at an hour, for the
whole-screen boards.

The painters of the hotel are `hotel_piso`, `hotel_casas`, `hotel_playa`, `hotel_gente`, `hotel_huesped` and
`hotel_turno`. Each may give two functions, and `world` asks whichever of them exist, so a board of one has the
finished things of all the others on it:

    def things(state): -> list of Thing        what stands or lies on the island
    def lights(state): -> list of Light        what shines after dark
    def floor(image, corner, state)            hotel_piso only: paving, pool and stage painted on the ground

`state` is a dict: "hour" ("day", "dusk", "night"), and what a board changes: "taken" (cells whose thing is gone), "raft"
("hooked", "free", None), "show" (None, "trio", "mago", "conga"), "alone" (True when the stage is empty although it is
the show's hour: the board lays whoever is of the show itself), "guard" (feet px or None), "buffet_lit" and so on. Read
it with `state.get`, never expect a key.
"""
import importlib
import json
import math
import pathlib
import sys
import traceback

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (it puts tools/art on the path)
import amarillo  # noqa: E402
import balsa  # noqa: E402
import png  # noqa: E402
import venta  # noqa: E402
from paint import RGBA, over  # noqa: E402

TILE = 16
PAINTERS = ("hotel_piso", "hotel_casas", "hotel_playa", "hotel_gente", "hotel_huesped", "hotel_turno")
## The bare ground of the island (its sand, its rock, its hedges and the sea, with nothing on it), taken in the game on
## 2026-12-23 at noon, and the island's pixel its top left is. Past it there is only sea.
GROUND_AT = (64, 128)
## The game's tints of an hour (resources/day_cycle.tres).
DUSK = (0.95, 0.78, 0.74)
_ground = None


def rows():
    """The 76 rows of the island, as openspec/changes/veintiseis-palmas/map.md has them."""
    found = {}
    for line in (kit.HERE / "hotel_map.txt").read_text(encoding="utf-8").splitlines():
        number, row = line.split(" ", 1)
        found[int(number)] = row
    return [found.get(y, "~" * 112) for y in range(76)]


ROWS = rows()


def glyph(x, y):
    return ROWS[y][x] if 0 <= y < 76 and 0 <= x < 112 else "~"


def cells(glyphs):
    """Every cell of the map with one of `glyphs`, top to bottom, left to right."""
    return [(x, y) for y in range(76) for x in range(112) if ROWS[y][x] in glyphs]


def feet(x, y):
    """Where somebody who stands on a cell has their feet, in the island's pixels: the middle of the cell, as
    `amarillo.stand` and the game's own bodies take it (IslandLayout.cell_center)."""
    return x * TILE + 8, y * TILE + 8


## How far a tall picture opens round a player and round anybody else (GrowthView), before OPEN of it is taken.
PLAYER, SOMEBODY = 30, 20


class Thing:
    """A picture on the island: its top left in the island's pixels, the row `foot` it is sorted by (what has its foot
    lower on the screen is drawn over), `flat` for what lies on the ground under everybody, `z` 1 for what is over
    everybody whatever its foot. `lit` is a picture of the same size laid over it after dark (a lamp's glass, a window),
    behind whoever stands before it. `shade` is the shadow under it: ("12x7", x, y), the game's own by its size and its
    middle, or an ellipse (cx, cy, rx, ry).

    What stands 40 px tall or more opens round whoever and whatever is behind it, as SeeThrough does it. `who` says that
    this is somebody: (x, y, PLAYER or SOMEBODY), the feet, and a fourth number for how far over the feet they sit.
    `find` says that it is a find, a sign or the arrow post: True for a hole round what is drawn of it, or the hole's own
    (x0, y0, x1, y1) in the island's pixels. Neither of them opens for anybody. `opens` False is a tall picture that
    never does."""

    def __init__(self, image, x, y, foot=None, flat=False, lit=None, shade=None, z=0, who=None, find=None, opens=True):
        self.image, self.x, self.y, self.flat, self.lit, self.shade = image, x, y, flat, lit, shade
        self.foot = y + image.height if foot is None else foot
        self.z, self.who, self.find, self.opens = z, who, find, opens

    def box(self):
        """What a find is drawn on: x0, y0, x1, y1 in the island's pixels, the last ones past it."""
        if self.find is True:
            wide, tall = self.image.width, self.image.height
            there = [(x, y) for y in range(tall) for x in range(wide) if self.image.alpha(x, y)] or [(0, 0)]
            columns, lines = [x for x, _ in there], [y for _, y in there]
            self.find = (self.x + min(columns), self.y + min(lines), self.x + max(columns) + 1, self.y + max(lines) + 1)
        return self.find


class Light:
    """What shines after dark: a circle the night does not cover (`reach` px, 0 for none) and, with `pool`, the warm
    light the game's lamps throw on the ground in it. `clear` is the guard's lantern: a clear round edge and two flat
    tones inside it. `dusk` says whether it is lit at dusk too; a clear one is, unless told."""

    def __init__(self, x, y, reach, pool=True, clear=False, dusk=None):
        self.x, self.y, self.reach, self.pool, self.clear = x, y, reach, pool, clear
        self.dusk = clear if dusk is None else dusk


def person(figure, x, y, reach=PLAYER):
    """A 32x32 cell of somebody whose feet are at x, y: a player, or with `reach` SOMEBODY anybody else."""
    return Thing(figure, x - amarillo.FEET[0], y - amarillo.FEET[1], y, shade=("12x7", x, y + 1.5), who=(x, y, reach))


## Where the finished people of v2 are, and where a painter writes: the same folder, unless V2_ART_OUT says another.
FINISHED, PEOPLE = kit.HERE.parent / "sheets" / "people", kit.SHEETS / "people"
_settled = False


def people():
    """Paints the heads and clothes of the hotel's people that are not there yet: a board shows everybody, and whoever
    is painted first, in an empty folder, must not find the hotel with nobody in it."""
    global _settled
    for recipe in () if _settled else sorted(kit.HERE.glob("people_hotel_*.json")):
        data = json.loads(recipe.read_text(encoding="utf-8"))
        names = [entry["id"] for group in ("parts", "recolours", "clothes") for entry in data.get(group, [])]
        if any(not (PEOPLE / f"{name}.png").exists() for name in names):
            kit.recipe_parts(recipe, PEOPLE)
    _settled = True


def folder_of(name):
    """Where a head or some clothes of v2 are: painted with this run, or the finished ones."""
    return PEOPLE if (PEOPLE / f"{name}.png").exists() else FINISHED


def somebody(npc):
    """The sheet of one of the game's own people by id, or of one of v2's, whoever paints them."""
    if (kit.LOOKS / f"{npc}.tres").exists():
        return kit.somebody(npc)
    there = (kit.OUT / "data" / f"{npc}.tres").exists()
    return kit.somebody(npc, (kit.OUT if there else kit.HERE.parent) / "data", PEOPLE if there else FINISHED)


def ask(name, state):
    """What the painters that exist give for `things` or `lights`; one that breaks is told and left out."""
    people()
    found = []
    for painter in PAINTERS:
        if not (kit.HERE / f"{painter}.py").exists():
            continue
        # whoever is of the show left the stage, but the hour's lights are the show's
        left = state.get("alone") and name == "things" and painter == "hotel_gente"
        try:
            give = getattr(importlib.import_module(painter), name, None)
            found += give(dict(state, show=None) if left else state) if give else []
        except (Exception, SystemExit):  # a board of one must not wait for the others
            print(f"hotel: {painter}.{name} broke:\n{traceback.format_exc(limit=3)}", file=sys.stderr)
    return found


# ---- the ground

def bare(corner, width, height):
    """A window of the bare island, with the sea going on where the picture of its ground ends."""
    global _ground
    if _ground is None:
        _ground = png.read_png(kit.CAPTURES / "hotel_ground.png")
    left, top = corner[0] - GROUND_AT[0], corner[1] - GROUND_AT[1]
    image = kit.cut(_ground, left, top, width, height)
    if left >= 0 and top >= 0 and left + width <= _ground.width and top + height <= _ground.height:
        return image
    for y in range(height):
        # the shelf that reaches the picture's east edge ends in a slow curve half a cell further
        row, shelf = corner[1] + y, _ground.width - 3
        if GROUND_AT[1] <= row < 736:
            shelf = _ground.width + 7 + round(4 * math.sin(row / 15.0) + 2 * math.sin(row / 6.0 + 1))
        for x in range(width):
            column = left + x
            if _ground.width - 3 <= column < shelf:
                image.set(x, y, _ground.get(2 * _ground.width - 7 - column, top + y))
            elif not image.alpha(x, y):
                image.set(x, y, _ground.get((corner[0] + x) % 64, 768 + (row - GROUND_AT[1]) % 64))
    return image


# ---- what opens round whoever is behind it (game/scenes/art/see_through.gd and its shader)

TALL, LOW, BEHIND, BESIDE, ROUND = 40, 24, 7, 8, 12
WAIST, OPEN, LEFT_OVER, EDGE = 11, 0.7, 0.3, (34, 32, 52)


def holes(thing, everything):
    """The round holes (cx, cy, radius) and the finds' (x0, y0, x1, y1) that are open in a picture now."""
    tall, circles, boxes = thing.image.height, [], []
    if thing.flat or thing.who or thing.find or not thing.opens or tall < LOW:
        return circles, boxes
    left, right, top = thing.x - ROUND, thing.x + thing.image.width + ROUND, thing.y - ROUND
    for other in everything:
        if other.who and tall >= TALL:
            x, y, reach, up = (tuple(other.who) + (0,))[:4]
            if left <= x < right and top <= y and thing.foot > y + BEHIND:
                circles.append((math.floor(x), math.floor(y) - WAIST - up, reach * OPEN))
        elif other.find:
            box = other.box()
            x = (box[0] + box[2]) / 2
            aside = abs(x - thing.x - thing.image.width / 2)
            behind = left <= x < right and top <= other.foot and thing.foot > other.foot + BEHIND
            if behind or other.foot == thing.foot and BESIDE < aside < thing.image.width / 2 - BESIDE:
                boxes.append((box[0] - 1, box[1] - 1, box[2] + 1, box[3] + 1))
    return circles, boxes


def is_open(x, y, circles, boxes):
    x, y = x + 0.5, y + 0.5
    if any(math.hypot(x - cx, y - cy) < radius for cx, cy, radius in circles):
        return True
    for x0, y0, x1, y1 in boxes:
        across, down = min(x - x0, x1 - x), min(y - y0, y1 - y)
        if min(across, down) > 0 and across + down >= 3:
            return True
    return False


def lay(image, thing, corner, circles, boxes):
    """A picture on a view, open where it must be: three tenths of it are left inside, and a closed edge of a pixel."""
    x, y, top = thing.x - corner[0], thing.y - corner[1], thing.image
    if not circles and not boxes:
        return over(image, top, x, y)
    hole = {(xx, yy) for yy in range(-1, top.height + 1) for xx in range(-1, top.width + 1)
            if is_open(thing.x + xx, thing.y + yy, circles, boxes)}
    for yy in range(top.height):
        for xx in range(top.width):
            pixel, px, py = top.get(xx, yy), x + xx, y + yy
            if not pixel[3] or not (0 <= px < image.width and 0 <= py < image.height):
                continue
            if (xx, yy) in hole:
                if {(xx + 1, yy), (xx - 1, yy), (xx, yy + 1), (xx, yy - 1)} <= hole:
                    under = image.get(px, py)
                    pixel = tuple(round(LEFT_OVER * a + (1 - LEFT_OVER) * b) for a, b in zip(pixel[:3], under)) + (255,)
                else:
                    pixel = EDGE + (255,)
            image.set(px, py, pixel)
    return image


def shine(view, thing, before, corner):
    """The lit part of a thing over a finished view, but for what stands before it."""
    lit = thing.lit.copy()
    for other in before:
        dx, dy = other.x - thing.x, other.y - thing.y
        for y in range(max(0, dy), min(lit.height, dy + other.image.height)):
            for x in range(max(0, dx), min(lit.width, dx + other.image.width)):
                if other.image.alpha(x - dx, y - dy):
                    lit.set(x, y, (0, 0, 0, 0))
    over(view, lit, thing.x - corner[0], thing.y - corner[1])


# ---- the hours

## The guard's lantern: how much of the glow (amarillo.GLOW) it adds near it and out to its clear edge, the same at
## every hour he carries it, and the share of the reach that the nearer tone has. A lamp's at dusk is this much of its
## night's.
WARMTH, NEAR, AT_DUSK = (0.42, 0.27), 0.4, 0.36


def under_hour(image, corner, tint, lights, circles=None):
    """The picture in the tint of an hour with the lights' warmth added and, with `circles` (x, y, reach, clear), the
    night's dark over all but them: what amarillo.by_night does, with a clear edge for the lantern that has one."""
    out, wide, warm, seen = image.copy(), image.width, {}, {}

    def disc(cx, cy, reach):
        cx, cy = cx - corner[0], cy - corner[1]
        for y in range(max(0, math.floor(cy - reach)), min(image.height, math.ceil(cy + reach) + 1)):
            for x in range(max(0, math.floor(cx - reach)), min(wide, math.ceil(cx + reach) + 1)):
                far = math.hypot(x + 0.5 - cx, y + 0.5 - cy)
                if far < reach:
                    yield y * wide + x, far
    for light in lights:
        for at, far in disc(light.x, light.y, light.reach):
            if light.clear:
                share = WARMTH[far >= light.reach * NEAR]
            else:
                ring = amarillo.GLOW_RINGS[int(far / light.reach * len(amarillo.GLOW_RINGS))]
                share = amarillo.GLOW_ENERGY * ring * (AT_DUSK if circles is None else 1)
            warm[at] = [v + g * share for v, g in zip(warm.get(at, tint), amarillo.GLOW)]
    for x, y, reach, clear in circles or ():
        for at, far in disc(x, y, reach):
            seen[at] = max(seen.get(at, 0.0), 1.0 if clear else min(1.0, (reach - far) / amarillo.EDGE_PX))
    known, pixels = {}, out.pixels
    for at in range(wide * image.height):
        i = at * 4
        key = bytes(pixels[i:i + 3]), tuple(warm.get(at, tint)), math.ceil(seen.get(at, 0.0) * amarillo.EDGE_STEPS)
        if key not in known:
            dark = 0 if circles is None else amarillo.DARKNESS * (1 - key[2] / amarillo.EDGE_STEPS)
            r, g, b = [min(255.0, v * level) * (1 - dark) for v, level in zip(key[0], key[1])]
            known[key] = bytes((round(r), round(g), round(b + 7.65 * dark)))
        pixels[i:i + 3] = known[key]
    return out


_shadows = {}


def shadow(image, size, cx, cy):
    """The game's own shadow of a size ("12x7") with its middle at cx, cy; one that has only its row in fx.json yet is
    an ellipse as dark."""
    wide, tall = map(int, size.split("x"))
    file = kit.ART / "shadows" / f"shadow_{size}.png"
    if size not in _shadows:
        _shadows[size] = png.read_png(file) if file.exists() else None
    if _shadows[size] is None:
        return amarillo.shade(image, cx, cy, wide / 2, tall / 2, 1 - 78 / 255)
    return venta.blend(image, _shadows[size], math.floor(cx - wide / 2), math.floor(cy - tall / 2))


# ---- the hotel

def in_order(everything):
    return sorted(everything, key=lambda t: (not t.flat, t.z, t.foot))


def world(corner, width=640, height=360, state=None, extra=(), without=()):
    """The island by day from `corner` (island px): the ground, the paving, and everybody's things in the order the game
    draws them, the tall ones open round whoever is behind. `extra` are this board's own Things; `without` leaves
    painters out."""
    state = dict({"hour": "day"}, **(state or {}))
    image = bare(corner, width, height)
    if "hotel_piso" not in without and (kit.HERE / "hotel_piso.py").exists():
        try:
            importlib.import_module("hotel_piso").floor(image, corner, state)
        except (Exception, SystemExit):
            print(f"hotel: hotel_piso.floor broke:\n{traceback.format_exc(limit=3)}", file=sys.stderr)
    everything = [t for t in ask("things", state)] + list(extra)
    for thing in in_order(everything):
        if thing.x + thing.image.width < corner[0] or thing.x > corner[0] + width:
            continue
        if thing.y + thing.image.height < corner[1] or thing.y > corner[1] + height:
            continue
        if thing.shade and isinstance(thing.shade[0], str):
            shadow(image, thing.shade[0], thing.shade[1] - corner[0], thing.shade[2] - corner[1])
        elif thing.shade:
            cx, cy, rx, ry = thing.shade
            amarillo.shade(image, cx - corner[0], cy - corner[1], rx, ry)
        lay(image, thing, corner, *holes(thing, everything))
    return image, everything


def screen(corner, state=None, player=None, extra=(), hud=True, size=(640, 360)):
    """What a player would see: the 640x360 whose top left is `corner`, at `state["hour"]`. By night the dark covers all
    but what the `player` at x, y sees and what the lights open."""
    state = dict({"hour": "day"}, **(state or {}))
    if player and "player" not in state:
        state["player"] = player
    view, everything = world(corner, *size, state=state, extra=extra)
    hour = state["hour"]
    if hour in ("night", "dusk"):
        shining = [light for light in ask("lights", state) if light.reach and (hour == "night" or light.dusk)]
        pools, circles = [light for light in shining if light.pool], None
        if hour == "night":
            circles = [(player[0], player[1] - 6, amarillo.SIGHT_PX, False)] if player else []
            circles += [(light.x, light.y, light.reach, light.clear) for light in shining]
        view = under_hour(view, corner, DUSK if hour == "dusk" else kit.HOURS["night"], pools, circles)
        order = in_order(everything)
        for index, thing in enumerate(order):
            if thing.lit is not None:
                shine(view, thing, order[index + 1:], corner)
    if hud and size == (640, 360):
        folder = kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES
        shot = png.read_png(folder / f"{balsa.ISLAND}_frame.png")
        for x, y, w, h in balsa.HUD:
            over(view, kit.cut(shot, x, y, w, h), x, y)
        if hour == "dusk":
            evening(view, shot)
        elif hour == "night" and state.get("clock", 21) < 6:
            small_hours(view, shot, state["clock"])
    return view


def small_hours(view, shot, clock):
    """The night's frame was taken a little after nine: past midnight its window says how long the dawn still takes."""
    over(view, kit.cut(shot, 360, 8, 4, 7), 355, 8)
    over(view, kit.cut(shot, 355, 8, 4, 7), 308 + round((clock + 18) * 3), 8)
    left(view, f"en {math.ceil(6 - clock)}h")


def left(view, text):
    """How long the night or the dawn still takes, at the end of the clock's row."""
    word(view, text, 395, 32, RGBA["1"])


def word(view, text, x, wide, tone):
    under = view.get(x, 7)
    for at in range(wide * 10):
        view.set(x + at % wide, 7 + at // wide, under)
    for shift, colour in ((1, RGBA["n"]), (0, tone)):
        balsa.letters.draw(view, text, x + shift, 15 + shift, balsa.SMALL[1], colour)


def evening(view, shot):
    """The day's frame was taken at ten in the morning: at dusk its window says so, an hour before the night."""
    night = png.read_png(kit.CAPTURES / "night" / f"{balsa.ISLAND}_frame.png")
    over(view, kit.cut(night, 308, 8, 75, 7), 308, 8)
    over(view, kit.cut(night, 360, 8, 4, 7), 355, 8)
    over(view, kit.cut(shot, 320, 8, 4, 7), 347, 8)
    word(view, "Atardecer", 239, 46, (155, 173, 183, 255))
    left(view, "en 1h")


# ---- what the game writes over it

## A call window with its tail over x, y, and the prompt of a press that is held (all in the view's pixels).
call = venta.call
asks = venta.asks


def press(image, lines, x, top):
    """A prompt with no ring: of a press that is not held ("[E] Entregar" is its first line) or of nothing to press."""
    lines = [lines] if isinstance(lines, str) else lines
    texts = [row for line in lines for row in balsa.rows_of(line, venta.PROMPT_PX)]
    wide = max(map(balsa.width, texts)) + 6
    left = max(4, min(image.width - 4 - wide, x - wide // 2))
    balsa.plate(image, left, top, wide, balsa.ROW * len(texts))
    for index, row in enumerate(texts):
        balsa.written(image, row, left + (wide - balsa.width(row)) // 2, top + index * balsa.ROW)
