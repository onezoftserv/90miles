"""El amarillo (change el-amarillo): the man in yellow at the arrow, his clipboard, his lifted hand, his lantern, and
the paper nailed on the arrow's post.

Writes docs/v2/art/sheets/rumbo_papel.png and farol.png, his three parts in docs/v2/art/sheets/people/ (from the
recipe people_amarillo.json) with their LookPart files, his look file docs/v2/art/data/el_amarillo.tres, what names
the two sheets in the game (data/rumbo_papel_frames.tres and farol_frames.tres) and the boards
docs/v2/art/boards/amarillo_*.png.
His gesture is not a sheet: it is gestures_amarillo.txt, written as tools/art/gestures.txt is, and the boards show
it put together as the game's GesturePainter does.

Usage: python3 -I docs/v2/art/painters/amarillo.py
"""
import math
import pathlib
import sys

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import kit  # noqa: E402  (puts tools/art on the path)

import balsa  # noqa: E402
import gestures  # noqa: E402
import png  # noqa: E402
from paint import KEYS, RGBA, canvas, mirrored, outline, over, stamp  # noqa: E402

PEOPLE = kit.SHEETS / "people"
DATA = kit.OUT / "data"
RECIPE = kit.HERE / "people_amarillo.json"
GESTURE = kit.HERE / "gestures_amarillo.txt"
## His yellow, light to dark: one flat yellow with an orange shade. The third player's row has white for its
## light and tan for its shade over olive shorts, so the two never look alike.
YELLOW = tuple(KEYS[key] for key in "yyoB")
SKIN = 1
## The post's own cell (structures/rumbo_post.png) and where its origin falls in it: RumboPost draws it bottom
## centre with its foot 4 px under the origin.
POST_CELL = (30, 32)
POST_ORIGIN = (15, 28)
## A person's cell is drawn from -16, -27 of where they stand (NpcBody's sprite offset).
FEET = (16, 27)
## He is drawn this far from his cell's middle, away from the post: a person in the next cell hides 6 px of the
## board, and the board's tip is all that tells left from right. At 11 his clipboard also stands clear of the small
## tin that may hang from the board's tail (lata.py).
ASIDE = 11


# ---- the man

def part(name):
    return kit.part(name, PEOPLE)


def man():
    """His whole 320x128 sheet, as LookComposer puts it together."""
    return kit.person(outfit="outfit_amarillo", hair="hair_el_amarillo", item="item_tablilla", skin=SKIN, cloth=YELLOW,
                      folder=PEOPLE)


def _layers():
    ramps = png.read_png(kit.ART / "palette" / "skin_ramps.png")
    skin = [ramps.get(x, SKIN)[:3] + (255,) for x in range(4)]
    return kit.person(outfit="outfit_amarillo", skin=SKIN, cloth=kit.CLOTH, folder=PEOPLE), skin


def _lay(out, sheet, cell, rows, by):
    """GesturePainter._lay: some rows of a cell of a sheet, moved."""
    source = kit.cut(sheet, cell[0] * kit.CELL, cell[1] * kit.CELL, kit.CELL, kit.CELL)
    for y in rows:
        for x in range(kit.CELL):
            if source.alpha(x, y) and 0 <= x + by[0] < kit.CELL and 0 <= y + by[1] < kit.CELL:
                out.set(x + by[0], y + by[1], source.get(x, y))


def _gesture_frame(frame, clothed, skin):
    """One frame of a gesture on him: GesturePainter._frame for a grown figure (legs, torso, what he holds, head,
    then the arms drawn anew), so the boards show what the game will."""
    out = png.blank(kit.CELL, kit.CELL)
    _lay(out, clothed, frame.legs_from or frame.source, range(25, 32), frame.legs)
    _lay(out, clothed, frame.source, range(18, 25), frame.torso)
    for gap in range(frame.head[1], frame.torso[1]):
        _lay(out, clothed, frame.source, range(18, 19), (frame.torso[0], gap))
    _lay(out, part("item_tablilla"), frame.source, range(32), frame.torso)
    head = frame.head_from or frame.source
    _lay(out, clothed, head, range(18), frame.head)
    _lay(out, part("hair_el_amarillo"), head, range(32), frame.head)
    colours = {key: png.parse_colour(text)[:3] + (255,) for key, text in gestures.LEGEND.items()}
    colours["x"] = RGBA["."]
    colours.update(zip("WXYZ", skin))
    for key, at in zip("1234", ((13, 22), (15, 22), (14, 22), (12, 22))):
        colours[key] = clothed.get(*at)
    for (x, y), key in frame.pixels.items():
        out.set(x, y, colours[key])
    return kit._swap(out, {png.parse_colour(a)[:3]: png.parse_colour(b)[:3] for a, b in zip(kit.CLOTH, YELLOW)})


def stops():
    """His gesture's three frames by facing: the arm on its way, the palm up, and he notes it down."""
    clothed, skin = _layers()
    made = gestures.settle(gestures.parse(GESTURE.read_text(encoding="utf-8")))
    return {g.facing: [_gesture_frame(frame, clothed, skin) for frame in g.frames] for g in made}


def look_file():
    """scenes/npc/looks/el_amarillo.tres, ready to copy."""
    ramp = []
    for text in YELLOW:
        ramp += [f"{value / 255:.8g}" for value in png.parse_colour(text)[:3]] + ["1"]
    return "\n".join([
        '[gd_resource type="Resource" script_class="NpcLookData" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/npc/npc_look_data.gd" id="1_look"]',
        '[ext_resource type="Script" path="res://scripts/art/player_look_data.gd" id="2_player_look"]', "",
        '[sub_resource type="Resource" id="Look_el_amarillo"]', 'script = ExtResource("2_player_look")',
        'id = &"el_amarillo"', 'body_id = &"body_man"', f"skin_row = {SKIN}", 'outfit_id = &"outfit_amarillo"',
        'hair_id = &"hair_el_amarillo"', 'item_id = &"item_tablilla"', "",
        "[resource]", 'script = ExtResource("1_look")', 'look = SubResource("Look_el_amarillo")',
        f"clothing = PackedColorArray({', '.join(ramp)})", 'gestures = Array[StringName]([&"stop"])', ""])


## His parts as LookPart files: id, the two names, the layer (1 clothes, 2 head, 3 what is held).
PARTS = (("outfit_amarillo", "Uniforme amarillo", "Yellow uniform", 1),
         ("hair_el_amarillo", "Gorra de la botella", "Roadside cap", 2),
         ("item_tablilla", "Tablilla", "Clipboard", 3))


def part_file(name, spanish, english, layer):
    """assets/art/characters/parts/<name>.tres, ready to copy beside its sheet."""
    return "\n".join([
        '[gd_resource type="Resource" script_class="LookPart" format=3]', "",
        '[ext_resource type="Script" path="res://scripts/art/look_part.gd" id="1_part"]',
        f'[ext_resource type="Texture2D" path="res://assets/art/characters/parts/{name}.png" id="2_sheet"]', "",
        "[resource]", 'script = ExtResource("1_part")', f'id = &"{name}"', f'name_es = "{spanish}"',
        f'name_en = "{english}"', f"layer = {layer}", 'sheet = ExtResource("2_sheet")', ""])


# ---- the paper

## The sheet: its heading in big print and the rest smaller and paler, which is all the joke there is room for.
## The nail is the board's; the corner is held down in the first frame and lifted by the wind in the second.
PAPER = (
    ("wwwdCwww",
     "wwwwwwwC",
     "waaaawwC",
     "waaaawwC",
     "wwwwwwwC",
     "wsssssCC",
     "wwwwwwwC",
     "wsssswwC",
     "wwwwwwwC",
     "wssswwCs",
     "wwwwwCs."),
    ("wwwdCwww",
     "wwwwwwwC",
     "waaaawwC",
     "waaaawwC",
     "wwwwwwwC",
     "wsssssCC",
     "wwwwwwww",
     "wssswwCC",
     "wwwwwCCs",
     "wsswCss.",
     "wwwCs..."),
)
PAPER_AT = (11, 15)


def paper(frame):
    """The sheet in a cell of the post's own size, so it is laid with the post's own call at the post's own
    foot. Its top edge is the board's own lower line; it covers the red rag whole, on purpose."""
    image = canvas(*POST_CELL)
    stamp(image, PAPER[frame], *PAPER_AT)
    return outline(image, "n")


def post(right, sheet=None):
    """The game's own post, with the paper's frame `sheet` on it (None: a fork with no small print)."""
    image = kit.cut(png.read_png(kit.ART / "structures" / "rumbo_post.png"), 30 if right else 0, 0, *POST_CELL)
    return image if sheet is None else over(image, paper(sheet))


# ---- his lantern

## A kerosene lantern, as wide at its foot as at its globe, with the wire it is carried by. "*" is where the glass goes:
## gray by day, and by night the flame, white in its middle, yellow and orange out.
LANTERN = (
    "...nnn..",
    "..n...n.",
    "..n.n.n.",
    "..nnRnn.",
    "..nRrpn.",
    ".nn***nn",
    ".n*****n",
    ".n*****n",
    ".nn***nn",
    "..nrrpn.",
    ".nRrrrpn",
    ".nnnnnnn",
)
GLASS = {"off": (".Css.", "CCssa", "Csssa", ".ssa."), "lit": (".1wy.", "1wwyo", "1wyyo", ".yyo.")}
GLASS_AT = (2, 5)
LANTERN_CELL = (8, 12)
## On the sand between the two and in front of them: this far from the post towards him, and its foot this far under
## the post's point, so it covers neither the board, the paper, the tin on the tail nor his clipboard.
LANTERN_AT = (17, 14)


def lantern(look):
    image = canvas(*LANTERN_CELL)
    stamp(image, [row.replace("*", ".") for row in LANTERN], 0, 0)
    stamp(image, GLASS[look], *GLASS_AT)
    return image


## What the lantern does to the night: the middle of its circle from the post's point (towards him, and up), how far
## it reaches, and the pool of light in it, coloured and ringed as LightLook does for a lamp somebody set down.
CIRCLE_AT = (14, -10)
CIRCLE_PX = 44
GLOW = (1.0, 0.82, 0.5)
GLOW_ENERGY = 0.6
GLOW_RINGS = (1.0, 0.7, 0.45, 0.22)
## The night of the game (resources/light_tuning.tres): how dark it is away from light, over how many pixels a light's
## edge comes on and in how many steps; and what a player with no light sees around them once it has closed in.
DARKNESS = 0.8
EDGE_PX = 24
EDGE_STEPS = 3
SIGHT_PX = 38


def by_night(image, circles, pools=(), corner=(0, 0)):
    """The picture (its top left at `corner` of the world) in the game's night: the hour's tint, the light of `pools`
    added to it, and NightDarkness over all of it but the `circles` (x, y, radius)."""
    out = image.copy()
    for y in range(image.height):
        for x in range(image.width):
            at = (x + corner[0] + 0.5, y + corner[1] + 0.5)
            light = list(kit.HOURS["night"])
            for px, py, reach in pools:
                far = math.hypot(at[0] - px, at[1] - py)
                if far < reach:
                    ring = GLOW_RINGS[int(far / reach * len(GLOW_RINGS))]
                    light = [v + g * GLOW_ENERGY * ring for v, g in zip(light, GLOW)]
            seen = max([0.0] + [min(1.0, (r - math.hypot(at[0] - cx, at[1] - cy)) / EDGE_PX) for cx, cy, r in circles])
            dark = DARKNESS * (1 - math.ceil(seen * EDGE_STEPS) / EDGE_STEPS)
            pixel = image.get(x, y)
            lit = [min(255.0, v * level) * (1 - dark) for v, level in zip(pixel, light)]
            out.set(x, y, (round(lit[0]), round(lit[1]), round(lit[2] + 7.65 * dark), pixel[3]))
    return out


def lantern_circle(origin, side):
    """The circle the lantern opens in the night for the post at `origin` with him on `side`."""
    return (origin[0] + side * CIRCLE_AT[0], origin[1] + CIRCLE_AT[1], CIRCLE_PX)


# ---- putting him beside it

def shade(image, cx, cy, rx, ry, share=0.74):
    """The soft oval the game lays under what stands."""
    for y in range(math.floor(cy - ry), math.ceil(cy + ry) + 1):
        for x in range(math.floor(cx - rx), math.ceil(cx + rx) + 1):
            inside = ((x + 0.5 - cx) / rx) ** 2 + ((y + 0.5 - cy) / ry) ** 2 <= 1
            if inside and 0 <= x < image.width and 0 <= y < image.height:
                r, g, b, a = image.get(x, y)
                image.set(x, y, (round(r * share), round(g * share), round(b * share), a))


def stand(image, figure, x, y):
    """A person's cell with their feet where the game puts them, for somebody standing at x, y."""
    shade(image, x, y + 3, 6.5, 2.5)
    return over(image, figure, x - FEET[0], y - FEET[1])


def flipped(facing, side):
    """Whether he is drawn mirrored on the left (-1) or the right (1) of the post, so that the hand that goes up
    is the one away from the board: facing us it is his right, on our left; from behind it is on our right; and
    from the side he looks away from the post, never across it."""
    return side > 0 if facing == "down" else side < 0


def beside(image, origin, side, facing, figure):
    """Him on the cell left (-1) or right (1) of the post at `origin`, ASIDE px further off, and his lantern."""
    x, y = origin
    stand(image, mirrored(figure) if flipped(facing, side) else figure, x + side * (16 + ASIDE), y)
    shade(image, x + side * LANTERN_AT[0] + 0.5, y + LANTERN_AT[1] - 1, 4.5, 1.6)
    return put_lantern(image, origin, side, "off")


def put_lantern(image, origin, side, look):
    return over(image, lantern(look), origin[0] + side * LANTERN_AT[0] - LANTERN_CELL[0] // 2,
                origin[1] + LANTERN_AT[1] - LANTERN_CELL[1])


def put_post(image, origin, right, sheet=0):
    over(image, post(right, sheet), origin[0] - POST_ORIGIN[0], origin[1] - POST_ORIGIN[1])
    return image


# ---- boards

def row(figures, under="beach", hour="day", width=28, gap=0):
    """Cells of 32x32 in a line, cut to `width`, on one ground."""
    left = (kit.CELL - width) // 2
    return kit.line_up([kit.cut(f, left, 0, width, kit.CELL) for f in figures], under, hour, who="", gap=gap, margin=4)


def board_who():
    sheet, up = man(), stops()
    third = kit.person(hair="hair_0", cloth=kit.PLAYERS["yellow"], skin=1)
    garrido = kit.somebody("garrido")
    first = [kit.pose(sheet, "down"), kit.pose(sheet, "side"), kit.pose(sheet, "up"),
             kit.pose(sheet, "down", 1), kit.pose(sheet, "side", 2), kit.pose(sheet, "up", 4),
             kit.pose(third, "down"), kit.pose(third, "side"), kit.pose(garrido, "down"), kit.pose(garrido, "side")]
    second = [kit.pose(sheet, "down")] + up["down"] + up["side"] + up["up"]
    rows = [row(first), row(second), row(first, "rock", "night"), row(first, "beach", "fog")]
    kit.write(kit.scaled(kit.stacked(rows, 1), 5), "amarillo_quien", kit.BOARDS)


def board_yellow():
    """His yellow beside the third player's on every ground he may stand on."""
    sheet = man()
    his = [kit.pose(sheet, "down"), kit.pose(sheet, "side")]
    theirs = [kit.pose(kit.person(hair=hair, cloth=kit.PLAYERS["yellow"], skin=skin), "down")
              for hair, skin in (("hair_0", 1), ("hair_cap", 2))]
    grounds = ("beach", "dune", "meadow", "shingle", "rock")
    strips = [kit.side_by_side([row(his + theirs, under, hour, 22) for under in grounds], 1)
              for hour in ("day", "night", "fog")]
    kit.write(kit.scaled(kit.stacked(strips, 1), 3), "amarillo_suelos", kit.BOARDS)


def scene(right, side, facing, figure, hour="day", under="beach", sheet=0):
    """The post at the middle with him beside it; at night the lantern is all the light there is."""
    image = kit.ground(under, 98, 68)
    origin = (49 - 8 * side, 44)
    put_post(image, origin, right, sheet)
    beside(image, origin, side, facing, figure)
    if hour == "night":
        circle = lantern_circle(origin, side)
        # Lit, it is drawn unshaded: the hour does not touch it.
        return put_lantern(by_night(image, [circle], [circle]), origin, side, "lit")
    return image if hour == "day" else kit.at_hour(image, hour)


def board_arrow():
    """He never covers the arrow: both sides, both ways it points, with the hand up."""
    up = stops()
    places = ((False, -1, "down"), (True, -1, "side"), (False, 1, "down"), (True, 1, "side"))
    strips = [kit.side_by_side([scene(right, side, facing, up[facing][1], hour) for right, side, facing in places], 1)
              for hour in ("day", "night", "fog")]
    kit.write(kit.scaled(kit.stacked(strips, 1), 4), "amarillo_flecha", kit.BOARDS)


def board_lantern():
    """The lantern out and lit, big, beside him and with nobody in the way."""
    who = kit.pose(man(), "down")
    day = kit.line_up([lantern("off"), lantern("lit")], "beach", "day", gap=8, margin=6, who=who)
    rock = kit.line_up([lantern("off"), lantern("lit")], "shingle", "day", gap=8, margin=6, who=who)
    kit.write(kit.scaled(kit.side_by_side([day, rock], 1), 8), "amarillo_farol", kit.BOARDS)


def board_paper():
    who = kit.pose(kit.person(hair="hair_1"), "down")
    figures = [post(False), post(False, 0), post(False, 1), post(True), post(True, 0), post(True, 1)]
    strips = [kit.line_up(figures, under, hour, gap=6, margin=5, who=who)
              for under, hour in (("beach", "day"), ("shingle", "day"), ("beach", "night"), ("beach", "fog"))]
    kit.write(kit.scaled(kit.stacked(strips, 1), 5), "amarillo_papel", kit.BOARDS)


# ---- the whole screens, on a capture of the coast cay

ISLAND = "coast_cay_plain_2"
## The camera of the captured screen over the picture of the whole island.
VIEW = (0, 500, 640, 360)
## Where the arrow stands in the screens: a cell with two free cells of sand on his side of it, as he asks for. The
## captured one is right on the shore.
ISLAND_POST = (216, 680)
## What the screen has over the world (x, y, w, h): the meters, the day, the goal, what is in hand, the bag's slots
## and the two plates beside them; and by night one more row under the goal.
HUD = ((4, 4, 132, 56), (206, 4, 228, 26), (246, 32, 147, 10), (249, 318, 142, 10), (151, 329, 338, 29),
       (491, 327, 46, 10), (491, 339, 63, 10))
HUD_NIGHT = ((225, 45, 189, 12),)
## The game's own pictures that stood behind the people and the arrow of the capture, and where they were drawn.
PALM_AT = (256, 560)
SITE_AT = (228, 669)


def cleaned(island):
    """The captured island without its people and without its arrow: sand laid by the world's position, as the game
    lays it, and over it the palm and the raft's site they stood before."""
    out = island.copy()
    sand, dune = kit.ground("beach", 64, 64), kit.ground("dune", 64, 64)
    for x, y, width, height, fill in ((285, 606, 26, 14, dune), (284, 620, 27, 52, sand), (156, 650, 24, 40, sand),
                                      (297, 650, 34, 34, sand)):
        for yy in range(y, y + height):
            for xx in range(x, x + width):
                out.set(xx, yy, (sand if xx > 300 else fill).get(xx % 64, yy % 64))
    shade(out, 298, 648.5, 14.5, 5)
    for name, at in (("palm", PALM_AT), ("palm_coconuts_2", PALM_AT)):
        over(out, png.read_png(kit.ART / "structures" / f"{name}.png"), *at)
    return over(out, kit.cut(png.read_png(kit.ART / "structures" / "raft_site.png"), 0, 0, 96, 64), *SITE_AT)


def bare_island():
    return cleaned(png.read_png(kit.CAPTURES / f"{ISLAND}.png"))


def finish(island, hour, player=(), lantern_side=0):
    """The 640x360 screen: the world cut to the camera, the hour and the captured HUD over it; at night with what the
    `player` at x, y sees and, with him on `lantern_side` of the arrow, the lantern lit."""
    view = kit.cut(island, *VIEW)
    if hour == "fog":
        view = kit.at_hour(view, "fog")
    if hour == "night":
        pools = [lantern_circle(ISLAND_POST, lantern_side)] if lantern_side else []
        view = by_night(view, [(player[0], player[1] - 6, SIGHT_PX)] + pools, pools, VIEW[:2])
        if lantern_side:
            put_lantern(view, (ISLAND_POST[0] - VIEW[0], ISLAND_POST[1] - VIEW[1]), lantern_side, "lit")
    shot = png.read_png((kit.CAPTURES / "night" if hour == "night" else kit.CAPTURES) / f"{ISLAND}_frame.png")
    for x, y, w, h in HUD + (HUD_NIGHT if hour == "night" else ()):
        over(view, kit.cut(shot, x, y, w, h), x, y)
    return view


def screens():
    sheet, up = man(), stops()
    blue = kit.person(hair="hair_0", cloth=kit.PLAYERS["blue"], skin=2)
    third = kit.person(hair="hair_0", cloth=kit.PLAYERS["yellow"], skin=1)
    bare = bare_island()
    # By day he stops nobody, out to sea; the third player looks on.
    day = put_post(bare.copy(), ISLAND_POST, False, 0)
    stand(day, mirrored(kit.pose(third, "side")), 262, 662)
    beside(day, ISLAND_POST, -1, "side", up["side"][1])
    stand(day, kit.pose(blue, "down"), 268, 744)
    kit.write(kit.scaled(finish(day, "day"), 2), "amarillo_pantalla_dia", kit.BOARDS)
    # At night, seen from the raft: the player's own circle and, up the beach, the lantern's.
    night = put_post(bare.copy(), ISLAND_POST, True, 1)
    beside(night, ISLAND_POST, -1, "down", up["down"][1])
    stand(night, kit.pose(blue, "up"), 290, 744)
    kit.write(kit.scaled(finish(night, "night", (290, 744), -1), 2), "amarillo_pantalla_noche", kit.BOARDS)
    fog = put_post(bare.copy(), ISLAND_POST, True, 0)
    beside(fog, ISLAND_POST, -1, "down", kit.pose(sheet, "down"))
    stand(fog, kit.pose(blue, "up"), 268, 744)
    kit.write(kit.scaled(finish(fog, "fog"), 2), "amarillo_pantalla_niebla", kit.BOARDS)


## What names the two sheets in the game, each beside its own: a look a cell.
FRAMES = {
    "rumbo_papel": (("still", "rumbo_papel", ((0, 0, *POST_CELL),), 1.0),
                    ("lifted", "rumbo_papel", ((POST_CELL[0], 0, *POST_CELL),), 1.0)),
    "farol": (("off", "farol", ((0, 0, 8, 12),), 1.0), ("lit", "farol", ((8, 0, 8, 12),), 1.0)),
}


def main():
    kit.recipe_parts(RECIPE, PEOPLE)
    kit.write(kit.side_by_side([paper(0), paper(1)]), "rumbo_papel")
    kit.write(kit.side_by_side([lantern("off"), lantern("lit")]), "farol")
    DATA.mkdir(parents=True, exist_ok=True)
    (DATA / "el_amarillo.tres").write_text(look_file(), encoding="utf-8", newline="\n")
    for name, looks in FRAMES.items():
        (DATA / f"{name}_frames.tres").write_text(balsa.frames_file(looks), encoding="utf-8", newline="\n")
    for entry in PARTS:
        (PEOPLE / f"{entry[0]}.tres").write_text(part_file(*entry), encoding="utf-8", newline="\n")
    board_who()
    board_yellow()
    board_arrow()
    board_paper()
    board_lantern()
    screens()
    found = kit.problems(png.read_png(kit.SHEETS / "rumbo_papel.png"), ("n",), "rumbo_papel")
    found += kit.problems(png.read_png(kit.SHEETS / "farol.png"), ("n",), "farol")
    for name in ("down", "side", "up"):
        for index in range(6):
            found += kit.problems(kit.pose(man(), name, index), ("k",), f"{name} {index}")
        for index, frame in enumerate(stops()[name]):
            found += kit.problems(frame, ("k",), f"stop {name} {index}")
    for line in found:
        print(line, file=sys.stderr)
    return 1 if found else 0


if __name__ == "__main__":
    sys.exit(main())
