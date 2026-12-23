"""What the hotel pool and the line outside the store (otros-cuatro-sitios) need besides caimos.py, which puts the
pictures together: the two hosts who stand in a pose of the game, with the parts they wear, and the boards a place has.

Usage: python3 -I docs/v2/art/painters/sitios_a.py paints the board with the eight places as thumbnails. It reads the
boards the places' own painters write, so it goes after them.
"""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import caimos_a  # noqa: E402
import kit  # noqa: E402
import companions  # noqa: E402
import png  # noqa: E402
from paint import KEYS, canvas, dot, over  # noqa: E402

RECIPE = kit.HERE / "people_sitios_a.json"
## A part of the game: its two names and its layer (outfit 1, hair 2, item 3).
PART_NAMES = {
    "hair_toallero": ("Pelado cuadrado", "Flat top", 2),
    "hair_lista": ("Moño con lápiz y antifaz", "Bun with a pencil and a sleep mask", 2),
    "outfit_toallero": ("Polo blanco", "White polo", 1),
    "outfit_pijama": ("Pijama de lunares", "Dotted pyjamas", 1),
    "item_libretica": ("Libretica", "Little pad", 3),
    "item_lista": ("Lista larga", "Long list", 3),
}
## The two hosts, as scenes/npc/looks/<id>.tres has them; the clothing ramp light to dark.
HOSTS = {
    "el_de_las_toallas": {"body_id": "body_man", "skin_row": 1, "outfit_id": "outfit_toallero",
                          "hair_id": "hair_toallero", "item_id": "item_libretica", "clothing": "wCsa"},
    "la_de_la_lista": {"body_id": "body_woman", "skin_row": 0, "outfit_id": "outfit_pijama", "hair_id": "hair_lista",
                       "item_id": "item_lista", "clothing": "PmPp"},
}
## The four tones of a skin, light to dark, by the row of palette/skin_ramps.png and one between the last two.
SKINS = ("1T2B", "t3Bp", "Bbpn", "3Bbp", "T23B")
HOST = "host"


# ---- people

def host(npc):
    """The whole sheet of one of the two."""
    look = HOSTS[npc]
    return kit.person(look["body_id"], look["skin_row"], look["outfit_id"], look["hair_id"], look["item_id"],
                      [KEYS[key] for key in look["clothing"]], stage.PEOPLE)


def write_people(npc):
    """The sheets of the parts `npc` wears, their LookPart files and the look itself, ready to copy into the game."""
    look = HOSTS[npc]
    ids = [look[key] for key in ("outfit_id", "hair_id", "item_id")]
    stage.PEOPLE.mkdir(parents=True, exist_ok=True)
    if companions.main(ids + ["--recipe", str(RECIPE), "--out", str(stage.PEOPLE)]):
        raise SystemExit("companions.py refused the recipe")
    for name in ids:
        spanish, english, layer = PART_NAMES[name]
        caimos_a.save(stage.PEOPLE / f"{name}.tres", f"""[gd_resource type="Resource" script_class="LookPart" format=3]

[ext_resource type="Script" path="res://scripts/art/look_part.gd" id="1_part"]
[ext_resource type="Texture2D" path="res://assets/art/characters/parts/{name}.png" id="2_sheet"]

[resource]
script = ExtResource("1_part")
id = &"{name}"
name_es = "{spanish}"
name_en = "{english}"
layer = {layer}
sheet = ExtResource("2_sheet")
""")
    caimos_a.save(stage.DATA / f"{npc}.tres", f"""[gd_resource type="Resource" script_class="NpcLookData" format=3]

[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]
[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]

[sub_resource type="Resource" id="Look_{npc}"]
script = ExtResource("2_player_look")
id = &"{npc}"
body_id = &"{look["body_id"]}"
skin_row = {look["skin_row"]}
outfit_id = &"{look["outfit_id"]}"
hair_id = &"{look["hair_id"]}"
item_id = &"{look["item_id"]}"

[resource]
script = ExtResource("1_look")
look = SubResource("Look_{npc}")
clothing = PackedColorArray({caimos_a.colours(look["clothing"])})
""")


def put(image, rows, x, y, skin=0, **swap):
    """Pastes rows of keys: ( ) [ ] are the skin's four tones, a keyword gives any other letter its key, "." skips
    and "_" rubs out."""
    table = dict(zip("()[]", SKINS[skin]), **swap)
    for dy, row in enumerate(rows):
        for dx, key in enumerate(row):
            if key == "_":
                if 0 <= x + dx < image.width and 0 <= y + dy < image.height:
                    image.set(x + dx, y + dy, (0, 0, 0, 0))
            elif key not in ". ":
                dot(image, x + dx, y + dy, table.get(key, key))
    return image


# ---- a place

class Place:
    """One of the two pictures: `props` as caimos.py takes them, `stills` which of them show somebody
    (EndingPropData.host), and the host who stands in a pose (`hosts` in EndingArtData)."""

    def __init__(self, name, rows, glyphs, props, stills, party, trail, lights, npc, host_at):
        self.name, self.rows, self.glyphs, self.props = f"landfall_{name}", rows, glyphs, props
        self.stills, self.party, self.trail, self.lights = stills, party, trail, lights
        self.npc, self.host_at, self.host_pose = npc, host_at, "idle_down"
        self.sheet = f"endings/{self.name}.png"


def picture(place, made, count, sheets=None, tint=stage.TINT):
    """The picture with `count` people arrived, as the game puts it together; the host with a person's shadow."""
    sheet, regions = made
    x, y = place.host_at
    props = place.props + [
        ("shadow", "shadows/shadow_12x7.png", None, (x, y + stage.SHADOW_AT), True, False),
        (HOST, HOST, None, (x, y + stage.STILL_AT), False, False)]
    known = {place.sheet: sheet, HOST: kit.pose(host(place.npc), "down"), **(sheets or {})}
    return stage.picture(place.name, props, known, regions, place.party, count, place.lights, tint, trail=place.trail)


def write_data(place, regions):
    stage.write_data(place.name, place.rows, place.glyphs, place.props, regions, place.party, place.lights,
                     place.stills, place.trail)
    path = stage.DATA / f"{place.name}.tres"
    caimos_a.save(path, path.read_text(encoding="utf-8") + f"""hosts = Array[StringName]([&"{place.npc}"])
hosts_at = PackedVector2Array({place.host_at[0]}, {place.host_at[1]})
host_pose = &"{place.host_pose}"
""")


def check(made, loose):
    """Stops at the first pixel that breaks docs/ART_RULES.md; `loose` names each piece's keys that need no line, None
    for a piece that needs no line at all."""
    sheet, regions = made
    for name, where in regions.items():
        open_edge = loose.get(name, "")
        found = kit.problems(kit.cut(sheet, *where), () if open_edge is None else ("k", "n"), name, open_edge or ())
        if found:
            raise SystemExit("\n".join(found[:20]))


def boards(place, made, said, sheets=None):
    """The picture with 1, 4 and 9 people and the box of the words; and the whole screen of the game with its card,
    four people arrived. `said` is the title and two lines."""
    called = place.name.replace("landfall_", "caimos_")
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(picture(place, made, count, sheets)), 4), f"{called}_{count}", kit.BOARDS)
    screen = kit.scaled(picture(place, made, 4, sheets), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{caimos_a.CARD}.png"))
    caimos_a.words(screen, said[0], said[1:])
    kit.write(kit.scaled(screen, 2), f"{called}_pantalla", kit.BOARDS)


def near(place, made, tile, rows, extra=()):
    """The sheet on a green ground, and its pieces close: rows of names, their feet on one line beside a person on
    `tile`, by day and in the picture's light, then `extra` pictures."""
    sheet, regions = made
    called = place.name.replace("landfall_", "caimos_")
    back = canvas(sheet.width, sheet.height, "e")
    over(back, sheet)
    kit.write(kit.scaled(back, 4), f"{called}_hoja", kit.BOARDS)
    part = {name: trimmed(kit.cut(sheet, *where)) for name, where in regions.items()}
    part[HOST] = trimmed(kit.pose(host(place.npc), "down"))
    me = trimmed(kit.pose(kit.person(hair="hair_1"), "down"))
    shown = [stage.on_ground(tile, [me] + [part[name] for name in row]) for row in rows]
    kit.write(kit.scaled(kit.stacked(shown + list(extra), 2), 4), f"{called}_cerca", kit.BOARDS)


def trimmed(image):
    drawn = [(x, y) for y in range(image.height) for x in range(image.width) if image.alpha(x, y)]
    left, top = min(x for x, _ in drawn), min(y for _, y in drawn)
    return kit.cut(image, left, top, max(x for x, _ in drawn) - left + 1, max(y for _, y in drawn) - top + 1)


# ---- the eight places as thumbnails

PLACES = ("golf", "marina", "ventanita", "perros", "piscina", "cola", "pelicula", "quince")
SMALL = (80, 45)


def thumbnail(name):
    """The place's own board with four people, 16 times smaller by averages; a plain dark card while it has none."""
    path = kit.BOARDS / f"caimos_{name}_4.png"
    out = canvas(*SMALL, "n")
    if path.is_file():
        board = png.read_png(path)
        # Its picture is at 4x, so one px of each four is enough: 4x4 of the picture make one of the thumbnail.
        for y in range(SMALL[1]):
            for x in range(SMALL[0]):
                some = [board.get(16 * x + 4 * dx, 16 * y + 4 * dy)[:3] for dy in range(4) for dx in range(4)]
                out.set(x, y, tuple(round(sum(c[i] for c in some) / 16) for i in range(3)) + (255,))
    return out


def main():
    """The eight in two rows at 4x, and in one row at their real size."""
    small = [thumbnail(name) for name in PLACES]
    rows = [kit.side_by_side([kit.scaled(image, 4) for image in some], 8) for some in (small[:4], small[4:])]
    kit.write(kit.stacked(rows + [kit.side_by_side(small, 8)], 8), "caimos_ocho", kit.BOARDS)
    return 0


if __name__ == "__main__":
    sys.exit(main())
