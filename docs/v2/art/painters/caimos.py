"""What the painters of the places to land share (donde-caimos): stills cut from a person's own sheet, the picture's
data file written from one table, and the picture put together here as the game puts it.

`picture` does in Python what game/scenes/shell/ending_picture.gd does: flat props in order, a shadow under each
person, then everything that stands sorted by its feet, the hour's tint, the lamps over it. The shadows over a flat
prop need `flat.z_index = -1` there, a line the game lacks today (docs/v2/art/donde-caimos-ventanita.md says why).

The ground is the game's own, drawn once by it from the picture's rows and kept in
docs/v2/art/data/<picture>_ground.png, since only the game's shader knows how sand meets water. Without that file no
board is made. Standard library only; the same run always writes the same bytes.
"""
import contextlib
import functools
import io
import math
import pathlib
import sys
import tempfile

HERE = pathlib.Path(__file__).resolve().parent
sys.path.insert(0, str(HERE))

import kit  # noqa: E402
import png  # noqa: E402
from paint import KEYS, RGBA, canvas, dot, key_at, mirrored, over  # noqa: E402

RECIPE = HERE / "people_caimos_b.json"
## Where the two places whose host is a look of the game leave theirs (caimos_a.py). The stills here need none.
PEOPLE = kit.SHEETS / "people"
DATA = kit.OUT / "data"
SHADOWS = kit.ART / "shadows"
VIEW = (320, 180)
## Decided for the four places: the light just before sunrise.
TINT = (0.86, 0.80, 0.92)
## Where a person's cell lies from their point in the world (PlayerPose.OFFSET), and their shadow.
FIGURE = (-16, -27)
## A still's shadow is a flat prop (its bottom centre on its point): this far under the feet, it is a person's.
SHADOW_AT = 6
## A still of 32x32 (feet on row 30) has its last row this far under the person's point.
STILL_AT = 5
## Nothing that matters may stand lower than this between CAPTION_X: the words go there. Measured on the game's own
## card (libreta_ending.tscn): x 46 to 274, from y 116 with the two longest lines any ending writes, from y 128 with a
## place's own.
CAPTION_X = (46, 274)
CAPTION_TOP = 116


# ---- people

def ramp(keys):
    """Four palette letters, light to dark, as a person's clothing colours."""
    return tuple(KEYS[key] for key in keys)


@functools.lru_cache(maxsize=None)
def people_parts():
    """The heads and clothes the stills are cut from, built once a run in a folder that goes with it: the picture shows
    stills, so the game needs none of them. Returns the folder (its handle, which clears it, and its path)."""
    room = tempfile.TemporaryDirectory(prefix="v2_caimos_")
    with contextlib.redirect_stdout(io.StringIO()):
        kit.recipe_parts(RECIPE, room.name)
    return room, pathlib.Path(room.name)


def dressed(look):
    """The whole sheet of a host, from this recipe's parts and the game's."""
    return kit.person(look["body"], look["skin"], look["outfit"], look["hair"], "", ramp(look["cloth"]),
                      people_parts()[1])


def patched(cell, rows, top=0):
    """`cell` with drawn rows laid on it from row `top`: "." keeps what is there, "-" clears it."""
    out = cell.copy()
    for y, row in enumerate(rows):
        if len(row) != cell.width:
            raise SystemExit(f"row {top + y} is {len(row)} wide: {row}")
        for x, key in enumerate(row):
            if key == "-":
                out.set(x, top + y, (0, 0, 0, 0))
            elif key != ".":
                dot(out, x, top + y, key)
    return out


def rows_of(cell, first, last):
    """Only the rows `first` to `last` of a cell, the rest clear."""
    out = canvas(cell.width, cell.height)
    for y in range(first, last + 1):
        for x in range(cell.width):
            out.set(x, y, cell.get(x, y))
    return out


# ---- the sheet and the data file

def sheet_of(cells, width):
    """The pieces laid on one sheet where `cells` says: name -> (image, x, y). Returns the sheet and the regions."""
    height = max(y + image.height for image, _x, y in cells.values())
    out, taken, regions = canvas(width, height), {}, {}
    for name, (image, x, y) in cells.items():
        for yy in range(image.height):
            for xx in range(image.width):
                if x + xx >= width or taken.setdefault((x + xx, y + yy), name) != name:
                    raise SystemExit(f"{name} lies on another piece of the sheet")
        over(out, image, x, y)
        regions[name] = (x, y, image.width, image.height)
    return out, regions


def write_data(name, rows, glyphs, props, regions, party, lights=(), hosts=None, trail=()):
    """The picture as the game loads it (EndingArtData). `props`: (node name, texture path in res://assets/art/, region
    name or None, at, flat, flip). `hosts`: node name -> who that still shows (EndingPropData.host). `trail`: the points
    the party's footprints go along."""
    textures = []
    for prop in props:
        if prop[1] not in textures:
            textures.append(prop[1])
    out = ['[gd_resource type="Resource" script_class="EndingArtData" format=3]', "",
           '[ext_resource type="Script" path="res://scripts/art/ending_art_data.gd" id="1_art"]',
           '[ext_resource type="Script" path="res://scripts/art/ending_prop_data.gd" id="2_prop"]']
    ids = {}
    for index, path in enumerate(textures):
        ids[path] = f"{index + 3}_{pathlib.PurePosixPath(path).stem}"
        out.append(f'[ext_resource type="Texture2D" path="res://assets/art/{path}" id="{ids[path]}"]')
    for key, path, region, at, flat, flip in props:
        out += ["", f'[sub_resource type="Resource" id="Resource_{key}"]', 'script = ExtResource("2_prop")',
                f'texture = ExtResource("{ids[path]}")']
        if region:
            out.append("region = Rect2i(%d, %d, %d, %d)" % regions[region])
        out.append("at = Vector2(%d, %d)" % at)
        if flip:
            out.append("flip_h = true")
        if flat:
            out.append("flat = true")
        if key in (hosts or {}):
            out.append(f'host = &"{hosts[key]}"')
    out += ["", "[resource]", 'script = ExtResource("1_art")',
            "rows = PackedStringArray(%s)" % ", ".join(f'"{row}"' for row in rows),
            "terrain_glyphs = Dictionary[String, int]({%s})" % ", ".join(f'"{k}": {v}' for k, v in glyphs.items()),
            "tint = Color(%s, %s, %s, 1)" % tuple(f"{v:g}" for v in TINT),
            'props = Array[ExtResource("2_prop")]([%s])' % ", ".join(f'SubResource("Resource_{p[0]}")' for p in props)]
    if trail:
        out.append("trail = PackedVector2Array(%s)" % ", ".join(f"{x}, {y}" for x, y in trail))
    if lights:
        out.append("lights = PackedVector2Array(%s)" % ", ".join(f"{x}, {y}" for x, y in lights))
    out += ["party_at = Vector2(%d, %d)" % party["at"], "party_step = Vector2(%d, %d)" % party["step"],
            "party_per_row = %d" % party["per_row"], "party_row_step = Vector2(%d, %d)" % party["row_step"],
            f'pose = &"{party["pose"]}"']
    DATA.mkdir(parents=True, exist_ok=True)
    (DATA / f"{name}.tres").write_text("\n".join(out) + "\n", encoding="utf-8")


# ---- the picture

def spots(party, count):
    """EndingPicture.spots: rows centred on `at`, whole pixels (rounded away from zero, as Godot rounds)."""
    found = []
    for index in range(count):
        row, column = divmod(index, party["per_row"])
        in_row = min(party["per_row"], count - row * party["per_row"])
        off = column - (in_row - 1) * 0.5
        found.append(tuple(int(party["at"][i] + party["step"][i] * off + party["row_step"][i] * row + 0.5)
                           for i in (0, 1)))
    return found


def party_people(count):
    """`count` who arrive: the four players in their own looks and colours, then five of the game's companions."""
    looks = [("body_man", 2, "hair_0", "blue"), ("body_woman", 1, "hair_6", "red"), ("body_man", 0, "hair_3", "yellow"),
             ("body_woman", 2, "hair_2", "green")]
    crew = ["dayana", "el_chino", "papo", "tania", "yunior"]  # in id order, as the picture takes them
    wears = {"body_man": "outfit_tee_shorts", "body_woman": "outfit_tee_saya"}  # as in characters/looks/
    made = [kit.person(body, skin, wears[body], hair, "", kit.PLAYERS[cloth]) for body, skin, hair, cloth in looks]
    return (made + [kit.somebody(npc) for npc in crew])[:count]


def tinted(image, tint):
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            r, g, b, a = image.get(x, y)
            out.set(x, y, tuple(int(v * t + 0.5) for v, t in zip((r, g, b), tint)) + (a,))
    return out


def blend(image, top, x, y):
    """`top` over `image` with its own alpha (the game's shadows are half clear)."""
    for yy in range(top.height):
        for xx in range(top.width):
            r, g, b, a = top.get(xx, yy)
            if a and 0 <= x + xx < image.width and 0 <= y + yy < image.height:
                under = image.get(x + xx, y + yy)
                mixed = tuple(round(u + (v - u) * a / 255) for u, v in zip(under, (r, g, b)))
                image.set(x + xx, y + yy, mixed + (255,))


def footprints(image, points, step=7.0):
    """EndingPicture.trail_marks and Footprints: a bare foot every `step` px along the points, the feet in turn."""
    def pixel(x, y, colour):
        at = [math.floor(abs(v) + 0.5) for v in (x, y)]
        if at[0] < image.width and at[1] < image.height:
            under = image.get(*at)
            image.set(*at, tuple(round(u + (c * 255 - u) * 0.9) for u, c in zip(under, colour)) + (255,))
    carried, side = 0.0, -1
    for (x0, y0), (x1, y1) in zip(points, points[1:]):
        length = math.hypot(x1 - x0, y1 - y0)
        dx, dy = (x1 - x0) / length, (y1 - y0) / length
        while carried <= length:
            x, y = (math.floor(v + 0.5) for v in (x0 + dx * carried, y0 + dy * carried))
            foot = x - dy * 1.5 * side, y + dx * 1.5 * side
            for along in (-1.0, 0.0, 1.0):
                pixel(foot[0] + dx * along, foot[1] + dy * along, (0.56, 0.34, 0.23))
            pixel(foot[0] + dx * 2.5, foot[1] + dy * 2.5, (0.4, 0.22, 0.19))
            carried, side = carried + step, -side
        carried -= length


def picture(name, props, sheets, regions, party, count, lights=(), tint=TINT, pose=None, trail=()):
    """The 320x180 picture with `count` people arrived, as EndingPicture.build draws it."""
    ground = png.read_png(DATA / f"{name}_ground.png")
    out = kit.cut(ground, 0, 0, *VIEW)

    def piece(prop):
        _key, path, region, at, _flat, flip = prop
        image = sheets.get(path) or png.read_png(kit.ART / path)
        if region:
            image = kit.cut(image, *regions[region])
        image = mirrored(image) if flip else image
        return image, at[0] - image.width // 2, at[1] - image.height
    for prop in props:
        if prop[4]:
            image, x, y = piece(prop)
            blend(out, image, x, y)
    footprints(out, trail)
    standing = []
    for prop in props:
        if not prop[4]:
            image, x, y = piece(prop)
            standing.append((prop[3][1], image, x, y))
    shadow = png.read_png(SHADOWS / "shadow_12x7.png")
    cell = {"idle_down": "down", "idle_up": "up", "idle_side": "side"}[pose or party["pose"]]
    for (x, y), sheet in zip(spots(party, count), party_people(count)):
        # The shadow is a centred sprite of 12x7 px, 1.5 px under the feet: the game's 2D snap puts its top left here.
        blend(out, shadow, x - 6, y - 1)
        standing.append((y, kit.pose(sheet, cell), x + FIGURE[0], y + FIGURE[1]))
    for _feet, image, x, y in sorted(standing, key=lambda item: item[0]):
        over(out, image, x, y)
    out = tinted(out, tint)
    for x, y in lights:
        lamp(out, x, y)
    return out


def lamp(image, x, y):
    """EndingPicture.Lamps: a bright point in a warm glow, over the tint."""
    glow, point = (223, 113, 38), (251, 242, 54, 255)
    for dy in (-1, 0, 1):
        for dx in (-1, 0, 1):
            if 0 <= x + dx < image.width and 0 <= y + dy < image.height:
                under = image.get(x + dx, y + dy)
                image.set(x + dx, y + dy, tuple(round(u + (g - u) * 0.45) for u, g in zip(under, glow)) + (255,))
    if 0 <= x < image.width and 0 <= y < image.height:
        image.set(x, y, point)


def with_words(image, top=CAPTION_TOP):
    """The picture with the box where the words go laid faintly over it: a line and every other pixel darker."""
    out = image.copy()
    left, right = CAPTION_X
    for y in range(top, 168):
        for x in range(left, right):
            r, g, b, a = out.get(x, y)
            edge = y in (top, 167) or x in (left, right - 1)
            if edge:
                out.set(x, y, RGBA["1"])
            else:
                out.set(x, y, tuple((v * 3 + w) // 4 for v, w in zip((r, g, b), (255, 237, 222))) + (a,))
    return out


# ---- the other boards

def tiled(tile, width, height):
    out = canvas(width, height)
    for y in range(height):
        for x in range(width):
            out.set(x, y, tile.get(x % tile.width, y % tile.height))
    return out


def on_ground(tile, images, gap=8, margin=6, hour=True):
    """Pictures in a row on `tile`, their feet on one line; when `hour`, the same row again in the picture's tint."""
    tall = max(i.height for i in images) + margin * 2
    row = tiled(tile, sum(i.width for i in images) + gap * (len(images) - 1) + margin * 2, tall)
    x = margin
    for image in images:
        foot = max((y for y in range(image.height) for xx in range(image.width) if image.alpha(xx, y)), default=0)
        over(row, image, x, tall - margin - 1 - foot)
        x += image.width + gap
    return kit.stacked([row, tinted(row, TINT)], 2) if hour else row


__all__ = ["KEYS", "RGBA", "canvas", "dot", "key_at", "over"]
