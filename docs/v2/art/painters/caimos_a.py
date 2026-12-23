"""What the golf course and the marina of donde-caimos need besides caimos.py, which puts the four pictures together:
the man each of the two places belongs to, who is a look of the game and stands in a pose of it, and the whole screen
with the landing card and its words. Standard library only; run caimos_golf.py and caimos_marina.py, not this."""
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import caimos as stage  # noqa: E402
import kit  # noqa: E402
import companions  # noqa: E402
import letters  # noqa: E402
import png  # noqa: E402
from paint import KEYS, RGBA, over  # noqa: E402

RECIPE = kit.HERE / "people_caimos_a.json"
PART_NAMES = {
    "hair_golfista": ("Calva con marca de gorra", "Bald, with a cap line", 2),
    "hair_planchao": ("Peinado a raya", "Ruler-straight parting", 2),
    "outfit_polo": ("Polo y cuadros", "Polo and plaid", 1),
    "outfit_blazer": ("Blazer de marina", "Marina blazer", 1),
    "item_carpeta": ("Carpeta", "Clipboard", 3),
}
## The two hosts: their look as scenes/npc/looks/<id>.tres has it, the ramp light to dark.
HOSTS = {
    "el_del_carrito": {"skin_row": 0, "outfit_id": "outfit_polo", "hair_id": "hair_golfista", "item_id": "",
                       "clothing": "1mRP"},
    "el_de_la_carpeta": {"skin_row": 0, "outfit_id": "outfit_blazer", "hair_id": "hair_planchao",
                         "item_id": "item_carpeta", "clothing": "Uink"},
}
## In the boards a host is a piece of the picture like any other, under a name no texture has.
HOST = "host"


# ---- the two men

def host(npc):
    """The 320x128 sheet of one of the two."""
    look = HOSTS[npc]
    return kit.person("body_man", look["skin_row"], look["outfit_id"], look["hair_id"], look["item_id"],
                      [KEYS[key] for key in look["clothing"]], stage.PEOPLE)


def colours(keys):
    """A ramp as a PackedColorArray writes it."""
    values = []
    for key in keys:
        values += ["%.8g" % round(v / 255, 8) for v in RGBA[key][:3]] + ["1"]
    return ", ".join(values)


def save(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8")


def write_people(ids, npc):
    """The sheets of the parts `ids`, their LookPart files and the look of `npc`, ready to copy into the game."""
    stage.PEOPLE.mkdir(parents=True, exist_ok=True)
    if companions.main(list(ids) + ["--recipe", str(RECIPE), "--out", str(stage.PEOPLE)]):
        raise SystemExit("companions.py refused the recipe")
    for name in ids:
        spanish, english, layer = PART_NAMES[name]
        save(stage.PEOPLE / f"{name}.tres", f"""[gd_resource type="Resource" script_class="LookPart" format=3]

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
    look = HOSTS[npc]
    item = f'item_id = &"{look["item_id"]}"\n' if look["item_id"] else ""
    save(stage.DATA / f"{npc}.tres", f"""[gd_resource type="Resource" script_class="NpcLookData" format=3]

[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]
[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]

[sub_resource type="Resource" id="Look_{npc}"]
script = ExtResource("2_player_look")
id = &"{npc}"
body_id = &"body_man"
skin_row = {look["skin_row"]}
outfit_id = &"{look["outfit_id"]}"
hair_id = &"{look["hair_id"]}"
{item}
[resource]
script = ExtResource("1_look")
look = SubResource("Look_{npc}")
clothing = PackedColorArray({colours(look["clothing"])})
""")


# ---- a place: its picture and its data

class Place:
    """One of the two pictures: `props` as caimos.py takes them, and the man whose place it is, who stands in a pose
    of his look (`hosts` in EndingArtData)."""

    def __init__(self, name, rows, props, party, trail, lights, npc, host_at, host_pose):
        self.name, self.rows, self.props, self.party = f"landfall_{name}", rows, props, party
        self.trail, self.lights = trail, lights
        self.npc, self.host_at, self.host_pose = npc, host_at, host_pose
        self.sheet = f"endings/{self.name}.png"


def picture(place, made, count):
    """The picture with `count` people arrived, put together by caimos.py; the host is a still of his look with a
    person's shadow."""
    sheet, regions = made
    x, y = place.host_at
    pose = {"idle_down": "down", "idle_side": "side"}[place.host_pose]
    props = place.props + [
        ("shadow", "shadows/shadow_12x7.png", None, (x, y + stage.SHADOW_AT), True, False),
        (HOST, HOST, None, (x, y + stage.STILL_AT), False, False)]
    sheets = {place.sheet: sheet, HOST: kit.pose(host(place.npc), pose)}
    return stage.picture(place.name, props, sheets, regions, place.party, count, place.lights, trail=place.trail)


def write_data(place, regions):
    """The picture as the game loads it: caimos.py's file and, after it, the host."""
    stage.write_data(place.name, place.rows, {"~": 0, "-": 1, ".": 3}, place.props, regions, place.party, place.lights,
                     trail=place.trail)
    path = stage.DATA / f"{place.name}.tres"
    save(path, path.read_text(encoding="utf-8") + f"""hosts = Array[StringName]([&"{place.npc}"])
hosts_at = PackedVector2Array({place.host_at[0]}, {place.host_at[1]})
host_pose = &"{place.host_pose}"
""")


def check(made, loose):
    """Stops at the first pixel that breaks docs/ART_RULES.md; `loose` names each piece's keys that need no line. A
    piece as wide as the sheet runs out of the picture on both sides, so its two ends are left out."""
    sheet, regions = made
    for name, (x, y, width, height) in regions.items():
        ends = {f"({end}," for end in (0, width - 1)} if width == sheet.width else set()
        found = [line for line in kit.problems(kit.cut(sheet, x, y, width, height), name=name,
                                               open_edge=loose.get(name, ()))
                 if not any(end in line for end in ends)]
        if found:
            raise SystemExit("\n".join(found[:20]))


# ---- the boards

## The landing card of the game with a title and two lines of two rows each, and none of its words (captures/); where
## its words go on the 640x360 screen: their left and width, the title's line and the lines' four.
CARD, WORDS_AT, TITLE_LINE, LINES_AT = "landing_card", (104, 432), 278, ((293, 303), (316, 326))


def words(screen, title, lines):
    """What the card says, in the game's own letters, broken where the game breaks them."""
    small, large = (face[1][1] for face in letters.build(letters.DEFAULT_LETTERS))
    left, wide = WORDS_AT
    letters.draw(screen, title, left + (wide - letters.width_of(title, large)) // 2, TITLE_LINE, large, RGBA["p"])
    for text, rows in zip(lines, LINES_AT):
        said = [""]
        for word in text.split(" "):
            longer = f"{said[-1]} {word}".strip()
            if letters.width_of(longer, small) > wide:
                said.append(word)
            else:
                said[-1] = longer
        if len(said) > len(rows):
            raise SystemExit(f"the card has two rows a line: {text}")
        for row, part in zip(rows, said):
            letters.draw(screen, part, left, row, small, RGBA["n"])


def boards(place, made, title, lines):
    """The picture with 1, 4 and 9 people and the box of the words, as the other two places have them; and the whole
    screen of the game with its card, four people arrived."""
    called = place.name.replace("landfall_", "caimos_")
    for count in (1, 4, 9):
        kit.write(kit.scaled(stage.with_words(picture(place, made, count)), 4), f"{called}_{count}", kit.BOARDS)
    screen = kit.scaled(picture(place, made, 4), 2)
    over(screen, png.read_png(kit.CAPTURES / f"{CARD}.png"))
    words(screen, title, lines)
    kit.write(kit.scaled(screen, 2), f"{called}_pantalla", kit.BOARDS)
