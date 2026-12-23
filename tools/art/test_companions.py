"""Tests for companions.py, the companions' own heads (openspec change caras-conocidas): the method
rebuilds the tracked pack hairs pixel for pixel from their frame 0, the tracked hair_papo,
hair_dayana and hair_el_chino are the recipe's, and the builder refuses what it cannot draw. The
status overlays (la-tablilla) get the same checks: the tracked splint_dayana is the recipe's, two
runs write the same bytes, and a refused overlay writes nothing. mono-y-pomo: Papo's flask is an
item part drawn like a head, at his left hip; El Chino's tracksuit is the soldiers' uniform recoloured
by a colour map, with its mask, poses and rim kept, and the builder refuses a map it cannot apply.
caras-propias: the other six companions' heads are recipe parts too, held to the same checks.
el-chama: the recipe's figure parts (the boy's body and outfit) are the tracked grown sheets with
three torso rows out of each walk frame and every pose made by the boy's rules; Yunior's head is
drawn over the boy's body, and the builder refuses a figure part it cannot make.
la-farera: Caridad's grey bun, Dayana's rows recoloured, sits beside Dayana's head in the recipe.

Run: python -I -m pytest -q tools/art
"""
import copy
import json
import pathlib
import subprocess
import sys
import tempfile
import unittest

import companions
import palette
import png
import poses

HERE = pathlib.Path(__file__).resolve().parent
PARTS = companions.DEFAULT_PARTS
PALETTE = palette.load_palette()
OUTLINE_SET = palette.outline_set()
BODY = png.read_png(PARTS / "body_man.png")
## The pack hairs whose walk is their frame 0 raised by the bob. hair_0 and hair_3 sway on the side
## walk and hair_5 moves on its own, so the method does not claim them.
BOBBED_HAIRS = ("hair_1", "hair_2", "hair_4", "hair_6", "hair_7", "hair_cap")
SWAYING_HAIRS = ("hair_0", "hair_3", "hair_5")
## caras-propias: the other six companions' heads follow Papo's flask in the recipe. la-farera:
## Caridad's head sits beside Dayana's.
COMPANION_PARTS = (
    "hair_papo", "hair_dayana", "hair_caridad", "hair_el_chino", "item_flask_papo",
    "hair_yusnavy", "hair_tania", "hair_marisol", "hair_alfredo", "hair_tomas", "hair_yunior",
    # pelos-ganados: the heads a player wins for Tu pinta.
    "hair_yarey", "hair_cinta_roja", "hair_gorra_roja", "hair_espendru", "hair_barba",
    # cada-cual-con-lo-suyo: the people of the cays.
    "hair_ramon", "hair_fefa", "hair_garrido", "hair_el_loco", "hair_rosita", "hair_senora_del_cayo",
    "hair_mirta", "hair_tito", "hair_eusebio", "hair_turista", "hair_yamile", "hair_suset", "hair_yoyo",
    "hair_lanchero", "hair_lanchero_rojo", "hair_novia", "hair_novio",
)
## The layer each part's .tres names, by id prefix (LookPart.Layer: OUTFIT 1, HAIR 2, ITEM 3).
LAYERS = {"hair_": 2, "item_": 3, "outfit_": 1}
STATUS = companions.DEFAULT_STATUS
OVERLAYS = ("splint_dayana",)
RECOLOURS = ("outfit_tracksuit",)
## cada-cual-con-lo-suyo: the outfits cut from a tracked one.
CLOTHES = (
    "outfit_bata", "outfit_delantal", "outfit_delantal_azul", "outfit_sayon", "outfit_farera", "outfit_vestido", "outfit_novia",
    "outfit_guayabera", "outfit_inspector", "outfit_hawaiana", "outfit_marinera", "outfit_pescador",
    "outfit_futbol", "outfit_lanchero", "outfit_merolico", "outfit_harapos", "outfit_mono",
    "outfit_enfermera", "outfit_pelota", "outfit_jean", "outfit_traje", "outfit_tee_saya",
)
## The clothing key ramp: highlight, base, shade, line.
KEY_RAMP = palette.key_ramp()


def _recipe():
    return companions.load_recipe()["parts"]


def _entry(part_id):
    return copy.deepcopy({p["id"]: p for p in _recipe()}[part_id])


def _build(part):
    return companions.build_part(part, PARTS, PALETTE, OUTLINE_SET)


def _overlays():
    return companions.load_recipe()["overlays"]


def _recolours():
    return companions.load_recipe()["recolours"]


def _recolour(recolour_id):
    return copy.deepcopy({r["id"]: r for r in _recolours()}[recolour_id])


def _layer(part_id):
    return next(layer for prefix, layer in LAYERS.items() if part_id.startswith(prefix))


def _overlay(overlay_id):
    return copy.deepcopy({o["id"]: o for o in _overlays()}[overlay_id])


class MethodTest(unittest.TestCase):
    """The method: frame 0 per facing, the walk by the bob, the made cells by the pose rules, the rim over the body."""

    def test_the_tracked_pack_hairs_rebuild_pixel_for_pixel_from_their_frame_0(self):
        for part_id in BOBBED_HAIRS:
            with self.subTest(part_id):
                sheet = png.read_png(PARTS / f"{part_id}.png")
                self.assertEqual(companions.rebuild(sheet, part_id, BODY, OUTLINE_SET), sheet)

    def test_the_hairs_that_sway_are_not_claimed(self):
        for part_id in SWAYING_HAIRS:
            with self.subTest(part_id):
                sheet = png.read_png(PARTS / f"{part_id}.png")
                self.assertNotEqual(companions.rebuild(sheet, part_id, BODY, OUTLINE_SET), sheet)

    def test_a_walk_frame_is_frame_0_raised_by_the_bob(self):
        frame = png.blank(poses.CELL, poses.CELL)
        frame.set(10, 5, (0, 0, 0, 255))
        walk = companions.walk_of({facing: frame for facing in poses.FACINGS})
        for facing in poses.FACINGS:
            rows = [next(y for y in range(poses.CELL) if cell.alpha(10, y)) for cell in walk[facing]]
            self.assertEqual(rows, [5 + dy for dy in companions.BOB])


class TrackedTest(unittest.TestCase):
    def test_the_recipe_holds_every_head_and_papos_flask(self):
        self.assertEqual(tuple(p["id"] for p in _recipe()), COMPANION_PARTS)

    def test_the_tracked_companion_parts_are_the_recipes(self):
        for part in _recipe():
            with self.subTest(part["id"]):
                tracked = png.read_png(PARTS / f"{part['id']}.png")
                self.assertEqual(tracked, _build(part), "rebuild with python -I tools/art/companions.py")

    def test_each_tracked_part_keeps_the_pose_invariant_over_its_body(self):
        for part in _recipe():
            with self.subTest(part["id"]):
                sheet = png.read_png(PARTS / f"{part['id']}.png")
                body = png.read_png(PARTS / f"{part['over']}.png")
                figure = poses.BODY_FIGURES[part["over"]]
                self.assertEqual(poses.invariant_problems(sheet, part["id"], OUTLINE_SET, over=body, figure=figure), [])

    def test_each_part_has_a_tres_beside_it_on_its_layer(self):
        for part_id in COMPANION_PARTS + RECOLOURS + CLOTHES:
            with self.subTest(part_id):
                text = (PARTS / f"{part_id}.tres").read_text(encoding="utf-8")
                self.assertIn(f'id = &"{part_id}"', text)
                self.assertIn(f"layer = {_layer(part_id)}", text)
                self.assertIn(f"parts/{part_id}.png", text)

    def test_two_runs_write_the_tracked_bytes_and_only_the_parts(self):
        with tempfile.TemporaryDirectory() as root:
            first, second = pathlib.Path(root) / "a", pathlib.Path(root) / "b"
            for out in (first, second):
                companions.build_parts(_recipe(), PARTS, out, PALETTE, OUTLINE_SET, log=lambda *_: None)
            names = sorted(path.name for path in first.iterdir())
            self.assertEqual(names, sorted(f"{part_id}.png" for part_id in COMPANION_PARTS))
            for name in names:
                self.assertEqual((first / name).read_bytes(), (second / name).read_bytes(), name)
                self.assertEqual((first / name).read_bytes(), (PARTS / name).read_bytes(), f"{name} is the tracked file")

    def test_the_command_builds_into_the_out_folder(self):
        with tempfile.TemporaryDirectory() as out:
            command = [sys.executable, "-I", str(HERE / "companions.py"), "hair_papo", "--out", out]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual([path.name for path in pathlib.Path(out).iterdir()], ["hair_papo.png"])
            self.assertEqual(png.read_png(pathlib.Path(out) / "hair_papo.png"), png.read_png(PARTS / "hair_papo.png"))

    def test_the_command_refuses_an_unknown_part(self):
        with tempfile.TemporaryDirectory() as out:
            command = [sys.executable, "-I", str(HERE / "companions.py"), "hair_nobody", "--out", out]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 1)
            self.assertIn("hair_nobody", result.stderr)
            self.assertEqual(list(pathlib.Path(out).iterdir()), [])


class RefusalTest(unittest.TestCase):
    def assertRefused(self, part, *words):
        with self.assertRaises(companions.CompanionError) as caught:
            _build(part)
        for word in words:
            self.assertIn(word, str(caught.exception))

    def test_a_colour_off_the_master_palette_is_refused(self):
        part = _entry("hair_papo")
        part["legend"]["G"] = "#123456"
        self.assertRefused(part, "hair_papo", "G", "master palette")

    def test_a_row_of_the_wrong_width_is_refused(self):
        part = _entry("hair_dayana")
        part["side"][3] = part["side"][3][:-1]
        self.assertRefused(part, "hair_dayana", "side row 3")

    def test_a_key_the_legend_lacks_is_refused(self):
        part = _entry("hair_el_chino")
        part["up"][5] = "Q" + part["up"][5][1:]
        self.assertRefused(part, "hair_el_chino", "'Q'")

    def test_a_legend_key_never_drawn_is_refused(self):
        part = _entry("hair_papo")
        part["legend"]["W"] = "#ffffff"
        self.assertRefused(part, "hair_papo", "W", "never drawn")

    def test_an_empty_facing_is_refused(self):
        part = _entry("hair_papo")
        part["up"] = ["." * poses.CELL]
        self.assertRefused(part, "hair_papo", "up draws nothing")

    def test_a_pixel_the_bob_pushes_out_of_the_cell_is_refused(self):
        part = _entry("hair_dayana")
        part["down"][0] = "K" + part["down"][0][1:]
        self.assertRefused(part, "bob")

    def test_an_id_that_is_not_a_hair_or_an_item_is_refused(self):
        part = _entry("hair_papo")
        part["id"] = "outfit_papo"
        self.assertRefused(part, "outfit_papo", "hair_ or item_")

    def test_an_outline_outside_the_outline_set_is_refused(self):
        part = _entry("hair_papo")
        part["outline"] = "#ffffff"
        self.assertRefused(part, "outline")

    def test_a_refused_part_leaves_nothing_written(self):
        bad = _entry("hair_el_chino")
        bad["legend"]["R"] = "#123456"
        with tempfile.TemporaryDirectory() as out:
            with self.assertRaises(companions.CompanionError):
                companions.build_parts([_entry("hair_papo"), bad], PARTS, out, PALETTE, OUTLINE_SET, log=lambda *_: None)
            self.assertEqual(list(pathlib.Path(out).iterdir()), [])


class ItemTest(unittest.TestCase):
    """mono-y-pomo: Papo's flask, an item part drawn like a head and worn at his left hip."""

    def setUp(self):
        self.sheet = png.read_png(PARTS / "item_flask_papo.png")

    def _drawn(self, column, row):
        cell = poses.cell(self.sheet, column, row)
        return [(x, y) for y in range(poses.CELL) for x in range(poses.CELL) if cell.alpha(x, y)]

    def test_the_flask_hangs_at_the_hip_in_every_walk_frame(self):
        # Below the shoulders (the neck row and the two under it) and above the feet, so it never
        # covers the head, the hands' top or the shoes.
        for row, facing in enumerate(poses.FACINGS):
            for column in range(poses.WALK_FRAMES):
                with self.subTest(facing=facing, frame=column):
                    drawn = self._drawn(column, row)
                    self.assertEqual(len(drawn), 16)
                    self.assertGreaterEqual(min(y for _, y in drawn), poses.NECK_ROW + 4)
                    self.assertLessEqual(max(y for _, y in drawn), 27)

    def test_a_walk_frame_is_frame_0_raised_by_the_bob_with_the_belt(self):
        for row in range(len(poses.FACINGS)):
            top = min(y for _, y in self._drawn(0, row))
            tops = [min(y for _, y in self._drawn(column, row)) for column in range(poses.WALK_FRAMES)]
            self.assertEqual(tops, [top + dy for dy in companions.BOB])

    def test_his_left_hip_faces_the_camera_from_the_front_and_away_from_it_from_behind(self):
        # The left hip is on the viewer's right from the front and on the viewer's left from
        # behind: the two frames are mirror images in their mask.
        front = set(self._drawn(0, poses.FACINGS.index("down")))
        back = set(self._drawn(0, poses.FACINGS.index("up")))
        self.assertTrue(all(x > poses.CELL // 2 for x, _ in front), front)
        self.assertEqual(back, {(poses.CELL - 1 - x, y) for x, y in front})

    def test_the_flask_is_metal_with_a_cap_in_black_outline(self):
        colours = {png.colour_hex(c) for c in self.sheet.colours()}
        self.assertEqual(colours, {"#000000", "#595652", "#cbdbfc", "#9badb7", "#847e87"})
        self.assertFalse(set(KEY_RAMP) & self.sheet.colours(), "an item takes no slot colour")

    def test_every_made_cell_has_a_frame(self):
        for made in poses.MADE_CELLS:
            with self.subTest(cell=(made.column, made.row)):
                self.assertTrue(self._drawn(made.column, made.row))


class RecolourTest(unittest.TestCase):
    """mono-y-pomo: a recolour is a tracked outfit sheet with a colour map applied."""

    def assertRefused(self, entry, *words):
        with self.assertRaises(companions.CompanionError) as caught:
            companions.build_recolour(entry, PARTS, PALETTE, OUTLINE_SET)
        for word in words:
            self.assertIn(word, str(caught.exception))

    def test_the_recipe_holds_el_chinos_tracksuit(self):
        self.assertEqual(tuple(r["id"] for r in _recolours()), RECOLOURS)
        self.assertEqual(_recolour("outfit_tracksuit")["from"], "outfit_uniform")

    def test_the_tracked_recolours_are_the_recipes(self):
        for entry in _recolours():
            with self.subTest(entry["id"]):
                tracked = png.read_png(PARTS / f"{entry['id']}.png")
                built = companions.build_recolour(entry, PARTS, PALETTE, OUTLINE_SET)
                self.assertEqual(tracked, built, "rebuild with python -I tools/art/companions.py")

    def test_the_tracksuit_is_the_uniform_with_only_the_mapped_colours_swapped(self):
        entry = _recolour("outfit_tracksuit")
        mapping = {png.parse_colour(k): png.parse_colour(v) for k, v in entry["map"].items()}
        source = png.read_png(PARTS / "outfit_uniform.png")
        tracksuit = png.read_png(PARTS / "outfit_tracksuit.png")
        for y in range(source.height):
            for x in range(source.width):
                was, now = source.get(x, y), tracksuit.get(x, y)
                self.assertEqual(was[3], now[3], f"the mask is the uniform's at ({x}, {y})")
                if was[3]:
                    self.assertEqual(now[:3], mapping.get(was[:3], was[:3]), f"({x}, {y})")

    def test_the_tracksuit_wears_the_key_ramp_white_trim_and_sneakers_and_no_olive(self):
        colours = png.read_png(PARTS / "outfit_tracksuit.png").colours()
        olive = png.read_png(PARTS / "outfit_uniform.png").colours() - {(0, 0, 0)}
        self.assertEqual(colours & olive, set(), "no colour of the soldiers' uniform is left")
        self.assertEqual(colours & set(KEY_RAMP), set(KEY_RAMP[1:]), "base, shade and line take his colour")
        self.assertIn((255, 255, 255), colours, "white trim and sneakers")
        self.assertEqual(colours, set(KEY_RAMP[1:]) | {(255, 255, 255), (0, 0, 0)})

    def test_each_recolour_keeps_the_pose_invariant_over_the_body(self):
        for recolour_id in RECOLOURS:
            with self.subTest(recolour_id):
                sheet = png.read_png(PARTS / f"{recolour_id}.png")
                self.assertEqual(poses.invariant_problems(sheet, recolour_id, OUTLINE_SET, over=BODY), [])

    def test_two_runs_write_the_tracked_bytes_and_only_the_recolours(self):
        with tempfile.TemporaryDirectory() as root:
            first, second = pathlib.Path(root) / "a", pathlib.Path(root) / "b"
            for out in (first, second):
                companions.build_recolours(_recolours(), PARTS, out, PALETTE, OUTLINE_SET, log=lambda *_: None)
            names = sorted(path.name for path in first.iterdir())
            self.assertEqual(names, sorted(f"{recolour_id}.png" for recolour_id in RECOLOURS))
            for name in names:
                self.assertEqual((first / name).read_bytes(), (second / name).read_bytes(), name)
                self.assertEqual((first / name).read_bytes(), (PARTS / name).read_bytes(), f"{name} is the tracked file")

    def test_the_command_builds_a_recolour_into_the_out_folder_only(self):
        with tempfile.TemporaryDirectory() as parts_out, tempfile.TemporaryDirectory() as status_out:
            command = [sys.executable, "-I", str(HERE / "companions.py"), "outfit_tracksuit",
                    "--out", parts_out, "--status-out", status_out]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual([path.name for path in pathlib.Path(parts_out).iterdir()], ["outfit_tracksuit.png"])
            self.assertEqual(list(pathlib.Path(status_out).iterdir()), [])

    def test_an_id_that_is_not_an_outfit_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["id"] = "hair_tracksuit"
        self.assertRefused(entry, "hair_tracksuit", "outfit_")

    def test_a_source_that_is_not_another_outfit_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["from"] = "outfit_tracksuit"
        self.assertRefused(entry, "outfit_tracksuit", "another outfit")
        entry["from"] = "hair_papo"
        self.assertRefused(entry, "another outfit")

    def test_a_source_not_built_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["from"] = "outfit_nothing"
        self.assertRefused(entry, "outfit_nothing", "not built")

    def test_a_map_key_the_source_lacks_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["map"]["#d77bba"] = "#ffffff"
        self.assertRefused(entry, "outfit_tracksuit", "#d77bba", "not a colour of outfit_uniform")

    def test_a_map_value_off_the_master_palette_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["map"]["#8f974a"] = "#123456"
        self.assertRefused(entry, "#8f974a", "master palette")

    def test_a_colour_mapped_to_itself_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["map"]["#8f974a"] = "#8f974a"
        self.assertRefused(entry, "#8f974a", "itself")

    def test_an_empty_map_is_refused(self):
        entry = _recolour("outfit_tracksuit")
        entry["map"] = {}
        self.assertRefused(entry, "no \"map\"")

    def test_a_map_that_breaks_the_outline_is_refused(self):
        # The black rim turned white leaves open edges that are no outline colour.
        entry = _recolour("outfit_tracksuit")
        entry["map"]["#000000"] = "#ffffff"
        self.assertRefused(entry, "outfit_tracksuit", "outline")

    def test_a_refused_recolour_stops_the_command_before_anything_is_written(self):
        recipe = companions.load_recipe()
        recipe["recolours"][0]["map"]["#8f974a"] = "#123456"
        with tempfile.TemporaryDirectory() as root:
            recipe_path = pathlib.Path(root) / "recipe.json"
            recipe_path.write_text(json.dumps(recipe), encoding="utf-8")
            parts_out, status_out = pathlib.Path(root) / "parts", pathlib.Path(root) / "status"
            command = [sys.executable, "-I", str(HERE / "companions.py"), "--recipe", str(recipe_path),
                    "--out", str(parts_out), "--status-out", str(status_out)]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 1)
            self.assertIn("master palette", result.stderr)
            self.assertFalse(parts_out.exists() and any(parts_out.iterdir()))
            self.assertFalse(status_out.exists() and any(status_out.iterdir()))


class OverlayTest(unittest.TestCase):
    """la-tablilla: a status overlay is a 32x32 still drawn from rows, with no walk, pose or rim."""

    def assertRefused(self, entry, *words):
        with self.assertRaises(companions.CompanionError) as caught:
            companions.build_overlay(entry, PALETTE)
        for word in words:
            self.assertIn(word, str(caught.exception))

    def test_the_recipe_holds_dayanas_splint(self):
        self.assertEqual(tuple(o["id"] for o in _overlays()), OVERLAYS)

    def test_the_tracked_overlays_are_the_recipes(self):
        for entry in _overlays():
            with self.subTest(entry["id"]):
                tracked = png.read_png(STATUS / f"{entry['id']}.png")
                built = companions.build_overlay(entry, PALETTE)
                self.assertEqual(tracked, built, "rebuild with python -I tools/art/companions.py")
                self.assertEqual((tracked.width, tracked.height), (poses.CELL, poses.CELL))

    def test_the_splint_draws_only_on_her_leg_rows(self):
        frame = companions.build_overlay(_overlay("splint_dayana"), PALETTE)
        drawn = [(x, y) for y in range(poses.CELL) for x in range(poses.CELL) if frame.alpha(x, y)]
        self.assertEqual(len(drawn), 13)
        self.assertEqual(min(y for _, y in drawn), 26)
        self.assertEqual(max(y for _, y in drawn), 30)
        self.assertTrue(all(11 <= x <= 14 for x, _ in drawn), drawn)

    def test_two_runs_write_the_tracked_bytes_and_only_the_overlays(self):
        with tempfile.TemporaryDirectory() as root:
            first, second = pathlib.Path(root) / "a", pathlib.Path(root) / "b"
            for out in (first, second):
                companions.build_overlays(_overlays(), out, PALETTE, log=lambda *_: None)
            names = sorted(path.name for path in first.iterdir())
            self.assertEqual(names, sorted(f"{overlay_id}.png" for overlay_id in OVERLAYS))
            for name in names:
                self.assertEqual((first / name).read_bytes(), (second / name).read_bytes(), name)
                self.assertEqual((first / name).read_bytes(), (STATUS / name).read_bytes(), f"{name} is the tracked file")

    def test_the_command_builds_an_overlay_into_the_status_folder_only(self):
        with tempfile.TemporaryDirectory() as parts_out, tempfile.TemporaryDirectory() as status_out:
            command = [sys.executable, "-I", str(HERE / "companions.py"), "splint_dayana",
                    "--out", parts_out, "--status-out", status_out]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 0, result.stderr)
            self.assertEqual([path.name for path in pathlib.Path(status_out).iterdir()], ["splint_dayana.png"])
            self.assertEqual(list(pathlib.Path(parts_out).iterdir()), [])
            self.assertEqual(png.read_png(pathlib.Path(status_out) / "splint_dayana.png"),
                    png.read_png(STATUS / "splint_dayana.png"))

    def test_a_colour_off_the_master_palette_is_refused(self):
        entry = _overlay("splint_dayana")
        entry["legend"]["W"] = "#123456"
        self.assertRefused(entry, "splint_dayana", "W", "master palette")

    def test_a_legend_key_never_drawn_is_refused(self):
        entry = _overlay("splint_dayana")
        entry["legend"]["G"] = "#ffffff"
        self.assertRefused(entry, "splint_dayana", "G", "never drawn")

    def test_a_row_of_the_wrong_width_is_refused(self):
        entry = _overlay("splint_dayana")
        entry["rows"][27] = entry["rows"][27] + "."
        self.assertRefused(entry, "splint_dayana", "row 27")

    def test_an_overlay_that_draws_nothing_is_refused(self):
        entry = _overlay("splint_dayana")
        entry["rows"] = ["." * poses.CELL]
        self.assertRefused(entry, "splint_dayana", "draws nothing")

    def test_an_id_that_is_not_lower_case_is_refused(self):
        entry = _overlay("splint_dayana")
        entry["id"] = "Splint-Dayana"
        self.assertRefused(entry, "Splint-Dayana")

    def test_a_refused_overlay_leaves_nothing_written(self):
        bad = _overlay("splint_dayana")
        bad["id"] = "splint_bad"
        bad["legend"]["R"] = "#123456"
        with tempfile.TemporaryDirectory() as out:
            with self.assertRaises(companions.CompanionError):
                companions.build_overlays([_overlay("splint_dayana"), bad], out, PALETTE, log=lambda *_: None)
            self.assertEqual(list(pathlib.Path(out).iterdir()), [])

    def test_a_refused_overlay_stops_the_command_before_the_parts_are_written(self):
        recipe = companions.load_recipe()
        recipe["overlays"][0]["legend"]["R"] = "#123456"
        with tempfile.TemporaryDirectory() as root:
            recipe_path = pathlib.Path(root) / "recipe.json"
            recipe_path.write_text(json.dumps(recipe), encoding="utf-8")
            parts_out, status_out = pathlib.Path(root) / "parts", pathlib.Path(root) / "status"
            command = [sys.executable, "-I", str(HERE / "companions.py"), "--recipe", str(recipe_path),
                    "--out", str(parts_out), "--status-out", str(status_out)]
            result = subprocess.run(command, capture_output=True, text=True, check=False)
            self.assertEqual(result.returncode, 1)
            self.assertIn("master palette", result.stderr)
            self.assertFalse(parts_out.exists() and any(parts_out.iterdir()))
            self.assertFalse(status_out.exists() and any(status_out.iterdir()))


class ClothesTest(unittest.TestCase):
    """cada-cual-con-lo-suyo: outfits cut from a tracked one by colours, cuts and pieces laid on."""

    def setUp(self):
        self.clothes = companions.load_recipe()["clothes"]

    def _entry(self, clothes_id):
        return copy.deepcopy({c["id"]: c for c in self.clothes}[clothes_id])

    def _build(self, entry):
        return companions.build_clothes(entry, PARTS, PALETTE, OUTLINE_SET)

    def assertRefused(self, entry, *words):
        with self.assertRaises(companions.CompanionError) as caught:
            self._build(entry)
        for word in words:
            self.assertIn(word, str(caught.exception))

    def test_the_recipe_holds_the_twenty_outfits(self):
        self.assertEqual(tuple(c["id"] for c in self.clothes), CLOTHES)

    def test_the_tracked_outfits_are_the_recipes(self):
        for entry in self.clothes:
            with self.subTest(entry["id"]):
                tracked = png.read_png(PARTS / f"{entry['id']}.png")
                self.assertEqual(tracked, self._build(entry), "rebuild with python -I tools/art/companions.py")

    def test_the_sleeves_keep_the_key_ramp(self):
        for entry in self.clothes:
            with self.subTest(entry["id"]):
                standing = poses.cell(self._build(entry), 0, 0)
                shades = [standing.get(x, y)[:3] for x, y in companions.SLEEVE_CELLS]
                self.assertEqual(shades, [tuple(c[:3]) for c in KEY_RAMP])

    def test_a_piece_rises_with_the_walk(self):
        entry = self._entry("outfit_futbol")
        sheet = self._build(entry)
        band = png.parse_colour(entry["lay"]["down"][0]["legend"]["y"])
        for index, bob in enumerate(companions.BOB):
            frame = poses.cell(sheet, index, 0)
            self.assertEqual(frame.get(16, 20 + bob)[:3], band, f"frame {index}")

    def test_a_piece_laid_on_stays_on_the_cloth(self):
        entry = self._entry("outfit_jean")
        entry["lay"] = {"down": [{"mode": "on", "top": 19, "legend": {"y": "#fbf236"}, "rows": ["y" * poses.CELL]}]}
        source, made = png.read_png(PARTS / "outfit_uniform.png"), self._build(entry)
        for x in range(poses.CELL):
            self.assertEqual(made.alpha(x, 19) > 0, source.alpha(x, 19) > 0, f"column {x}")
        self.assertEqual(made.get(15, 19)[:3], (0xfb, 0xf2, 0x36))

    def test_a_piece_over_the_sleeves_shades_is_refused(self):
        entry = self._entry("outfit_jean")
        entry["lay"] = {"down": [{"mode": "on", "top": 22, "legend": {"y": "#fbf236"}, "rows": ["y" * poses.CELL]}]}
        self.assertRefused(entry, "outfit_jean", "(13, 22)")

    def test_a_piece_in_an_unknown_mode_or_facing_is_refused(self):
        entry = self._entry("outfit_futbol")
        entry["lay"]["down"][0]["mode"] = "under"
        self.assertRefused(entry, "mode")
        entry = self._entry("outfit_futbol")
        entry["lay"]["left"] = entry["lay"].pop("down")
        self.assertRefused(entry, "left")

    def test_a_piece_off_the_palette_or_with_a_colour_never_drawn_is_refused(self):
        entry = self._entry("outfit_futbol")
        entry["lay"]["down"][0]["legend"]["y"] = "#123456"
        self.assertRefused(entry, "master palette")
        entry = self._entry("outfit_futbol")
        entry["lay"]["down"][0]["legend"]["z"] = "#ffffff"
        self.assertRefused(entry, "never drawn")

    def test_a_source_that_is_not_another_outfit_is_refused(self):
        entry = self._entry("outfit_jean")
        entry["from"] = "hair_1"
        self.assertRefused(entry, "outfit_jean")
        entry["from"] = "outfit_nada"
        self.assertRefused(entry, "not built")

    def test_two_runs_write_the_tracked_bytes(self):
        with tempfile.TemporaryDirectory() as folder:
            out = pathlib.Path(folder)
            for _ in range(2):
                self.assertEqual(companions.main([*CLOTHES, "--out", str(out)]), 0)
                for clothes_id in CLOTHES:
                    self.assertEqual((out / f"{clothes_id}.png").read_bytes(), (PARTS / f"{clothes_id}.png").read_bytes(), clothes_id)


if __name__ == "__main__":
    unittest.main()


class FigureTest(unittest.TestCase):
    """el-chama: the boy's figure, made from the tracked grown sheets; la-panza: the pregnant woman's."""

    def setUp(self):
        self.figures = companions.load_recipe()["figures"]
        self.sources = {f["id"]: f["from"] for f in self.figures}

    def _figure(self, figure_id):
        return copy.deepcopy({f["id"]: f for f in self.figures}[figure_id])

    def _build_all(self):
        built = {}
        for entry in self.figures:
            built[entry["id"]] = companions.build_figure(entry, PARTS, OUTLINE_SET, built, sources=self.sources)
        return built

    def test_the_recipe_holds_the_boys_and_the_panza_bodies_and_outfits(self):
        self.assertEqual([f["id"] for f in self.figures], ["body_boy", "outfit_tee_shorts_boy", "body_woman_panza", "outfit_tee_shorts_panza"])
        self.assertEqual([(f["from"], f["figure"]) for f in self.figures],
                         [("body_man", "boy"), ("outfit_tee_shorts", "boy"), ("body_woman", "panza"), ("outfit_tee_shorts", "panza")])

    def test_the_tracked_figure_parts_are_the_recipes(self):
        for part_id, built in self._build_all().items():
            with self.subTest(part_id):
                self.assertEqual(png.read_png(PARTS / f"{part_id}.png"), built, "rebuild with python -I tools/art/companions.py")

    def test_each_keeps_the_boys_pose_invariant(self):
        boy_body = png.read_png(PARTS / "body_boy.png")
        for part_id, over, exempt in (("body_boy", None, companions.compose.fix_pixels(png.read_png(companions.DEFAULT_FIXES / "body_boy.png"))),
                                      ("outfit_tee_shorts_boy", boy_body, frozenset()), ("hair_yunior", boy_body, frozenset())):
            with self.subTest(part_id):
                sheet = png.read_png(PARTS / f"{part_id}.png")
                self.assertEqual(poses.invariant_problems(sheet, part_id, OUTLINE_SET, over=over, exempt=exempt, figure="boy"), [])
                self.assertNotEqual(poses.invariant_problems(sheet, part_id, OUTLINE_SET, over=over, exempt=exempt), [], "not the grown rules")

    def test_his_walk_frames_are_the_grown_ones_with_three_torso_rows_out(self):
        for part_id, source_id in (("body_boy", "body_man"), ("outfit_tee_shorts_boy", "outfit_tee_shorts")):
            boy, grown = png.read_png(PARTS / f"{part_id}.png"), png.read_png(PARTS / f"{source_id}.png")
            shrunk = poses.shrink_walk(poses.walk_cells(grown), part_id)
            for row, facing in enumerate(poses.FACINGS):
                for index in range(poses.WALK_FRAMES):
                    with self.subTest(part=part_id, cell=(index, row)):
                        cell = poses.cell(boy, index, row)
                        expected = shrunk[facing][index]
                        self.assertEqual([[cell.alpha(x, y) > 0 for x in range(32)] for y in range(32)],
                                         [[expected.alpha(x, y) > 0 for x in range(32)] for y in range(32)])

    def test_his_head_is_three_rows_lower_on_the_same_feet(self):
        boy, man = png.read_png(PARTS / "body_boy.png"), png.read_png(PARTS / "body_man.png")
        for row in range(len(poses.FACINGS)):
            for index in range(poses.WALK_FRAMES):
                rows = []
                for sheet in (boy, man):
                    cell = poses.cell(sheet, index, row)
                    opaque = [y for y in range(32) if any(cell.alpha(x, y) for x in range(32))]
                    rows.append((opaque[0], opaque[-1]))
                with self.subTest(cell=(index, row)):
                    self.assertEqual(rows[0], (rows[1][0] + poses.BOY_DROP, rows[1][1]))

    def test_his_crouch_keeps_the_grown_knees_and_feet(self):
        # His crouch's bottom rows come from the same body rows as a grown crouch's, so the hand-fixed
        # knees and feet fit him as they are: the same mask, and the same pixels below the knee row
        # (the knee row's rim follows the torso above it).
        boy, man = png.read_png(PARTS / "body_boy.png"), png.read_png(PARTS / "body_man.png")
        for row in range(len(poses.FACINGS)):
            for column in poses.CROUCH_COLUMNS:
                with self.subTest(cell=(column, row)):
                    a, b = poses.cell(boy, column, row), poses.cell(man, column, row)
                    self.assertEqual([[a.alpha(x, y) > 0 for x in range(32)] for y in range(27, 32)],
                                     [[b.alpha(x, y) > 0 for x in range(32)] for y in range(27, 32)])
                    self.assertEqual([[a.get(x, y) for x in range(32)] for y in range(28, 32)],
                                     [[b.get(x, y) for x in range(32)] for y in range(28, 32)])

    def test_yuniors_head_is_drawn_over_the_boys_body_by_his_rules(self):
        self.assertEqual(_entry("hair_yunior")["over"], "body_boy")
        tracked = png.read_png(PARTS / "hair_yunior.png")
        entry = _entry("hair_yunior")
        entry["over"] = "body_man"
        self.assertNotEqual(_build(entry), tracked, "the grown rules would make another sheet")

    def test_two_runs_write_the_tracked_bytes(self):
        with tempfile.TemporaryDirectory() as root:
            for name in ("a", "b"):
                out = pathlib.Path(root) / name
                code = companions.main(["body_boy", "outfit_tee_shorts_boy", "hair_yunior", "--out", str(out)])
                self.assertEqual(code, 0)
            names = sorted(path.name for path in (pathlib.Path(root) / "a").iterdir())
            self.assertEqual(names, ["body_boy.png", "hair_yunior.png", "outfit_tee_shorts_boy.png"])
            for name in names:
                self.assertEqual((pathlib.Path(root) / "a" / name).read_bytes(), (pathlib.Path(root) / "b" / name).read_bytes(), name)
                self.assertEqual((pathlib.Path(root) / "a" / name).read_bytes(), (PARTS / name).read_bytes(), f"{name} is the tracked file")

    def test_an_unknown_figure_is_refused(self):
        entry = self._figure("body_boy")
        entry["figure"] = "giant"
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET)

    def test_a_body_drawn_over_something_is_refused(self):
        entry = self._figure("body_boy")
        entry["over"] = "body_man"
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET)

    def test_an_outfit_over_a_grown_body_is_refused(self):
        entry = self._figure("outfit_tee_shorts_boy")
        entry["over"] = "body_man"
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET)

    def test_a_source_not_built_is_refused(self):
        entry = self._figure("outfit_tee_shorts_boy")
        entry["from"] = "outfit_nothing"
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET)

    def test_an_id_that_is_not_a_body_or_an_outfit_is_refused(self):
        entry = self._figure("outfit_tee_shorts_boy")
        entry["id"] = "hair_boy"
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET)


class PanzaFigureTest(unittest.TestCase):
    """la-panza: Marisol's figure, the grown woman's tracked sheets with the recipe's belly laid on
    every walk frame."""

    def setUp(self):
        self.figures = companions.load_recipe()["figures"]
        self.sources = {f["id"]: f["from"] for f in self.figures}

    def _figure(self, figure_id):
        return copy.deepcopy({f["id"]: f for f in self.figures}[figure_id])

    def _refused(self, entry, sources=None):
        with self.assertRaises(companions.CompanionError):
            companions.build_figure(entry, PARTS, OUTLINE_SET, sources=self.sources if sources is None else sources)

    def test_each_keeps_the_panza_pose_invariant_and_not_the_grown_one(self):
        panza_body = png.read_png(PARTS / "body_woman_panza.png")
        fix = companions.compose.fix_pixels(png.read_png(companions.DEFAULT_FIXES / "body_woman_panza.png"))
        for part_id, over, exempt in (("body_woman_panza", None, fix), ("outfit_tee_shorts_panza", panza_body, frozenset())):
            with self.subTest(part_id):
                sheet = png.read_png(PARTS / f"{part_id}.png")
                self.assertEqual(poses.invariant_problems(sheet, part_id, OUTLINE_SET, over=over, exempt=exempt, figure="panza"), [])
                self.assertNotEqual(poses.invariant_problems(sheet, part_id, OUTLINE_SET, over=over, exempt=exempt), [], "not the grown rules")
        hair = png.read_png(PARTS / "hair_marisol.png")
        self.assertEqual(poses.invariant_problems(hair, "hair_marisol", OUTLINE_SET, over=panza_body, figure="panza"), [])

    def test_only_the_recipes_belly_pixels_change_moved_by_each_frames_bob(self):
        outline = {tuple(c[:3]) for c in OUTLINE_SET}
        for part_id in ("body_woman_panza", "outfit_tee_shorts_panza"):
            entry = self._figure(part_id)
            bumps = companions._bumps(part_id, entry["bump"], PALETTE)
            panza, grown = png.read_png(PARTS / f"{part_id}.png"), png.read_png(PARTS / f"{entry['from']}.png")
            changed = 0
            for row, facing in enumerate(poses.FACINGS):
                laid = {(x, y): rgba for x, y, rgba in bumps.get(facing, ("over", []))[1]}
                for index in range(poses.WALK_FRAMES):
                    bob = poses.WALK_BOBS[index]
                    a, b = poses.cell(panza, index, row), poses.cell(grown, index, row)
                    for y in range(poses.CELL):
                        for x in range(poses.CELL):
                            if a.get(x, y) == b.get(x, y):
                                continue
                            changed += 1
                            with self.subTest(part=part_id, cell=(index, row), pixel=(x, y)):
                                self.assertIn((x, y - bob), laid, "a changed pixel is a belly pixel")
                                self.assertTrue(a.get(x, y) == laid[(x, y - bob)] or a.get(x, y)[:3] in outline, "in the belly's colour")
            self.assertGreater(changed, 0, part_id)

    def test_from_behind_and_at_her_head_and_feet_she_is_the_grown_woman(self):
        for part_id in ("body_woman_panza", "outfit_tee_shorts_panza"):
            panza, grown = png.read_png(PARTS / f"{part_id}.png"), png.read_png(PARTS / f"{self.sources[part_id]}.png")
            up = poses.FACINGS.index("up")
            for index in range(poses.WALK_FRAMES):
                with self.subTest(part=part_id, cell=(index, up)):
                    self.assertEqual(poses.cell(panza, index, up), poses.cell(grown, index, up))
        panza, woman = png.read_png(PARTS / "body_woman_panza.png"), png.read_png(PARTS / "body_woman.png")
        for row in range(len(poses.FACINGS)):
            for index in range(poses.WALK_FRAMES):
                rows = []
                for sheet in (panza, woman):
                    cell = poses.cell(sheet, index, row)
                    opaque = [y for y in range(poses.CELL) if any(cell.alpha(x, y) for x in range(poses.CELL))]
                    rows.append((opaque[0], opaque[-1]))
                with self.subTest(cell=(index, row)):
                    self.assertEqual(rows[0], rows[1], "the same top and bottom rows")

    def test_seated_only_the_rows_her_belly_rests_on_differ(self):
        # The panza crouch keeps the grown head and chest rows above the belly and the grown knees and
        # feet below it, so the hand-fixed knees and feet fit her as they are.
        panza, woman = png.read_png(PARTS / "body_woman_panza.png"), png.read_png(PARTS / "body_woman.png")
        for row in range(len(poses.FACINGS)):
            for column in poses.CROUCH_COLUMNS:
                a, b = poses.cell(panza, column, row), poses.cell(woman, column, row)
                differ = {y for y in range(poses.CELL) for x in range(poses.CELL) if a.get(x, y) != b.get(x, y)}
                with self.subTest(cell=(column, row)):
                    self.assertTrue(differ, "her lap holds the belly")
                    self.assertLessEqual(differ, {25, 26, 27})

    def test_marisols_headwrap_is_drawn_on_the_panza_figure(self):
        entry = _entry("hair_marisol")
        self.assertEqual(entry["over"], "body_woman_panza")
        self.assertEqual(companions._figure(entry, "hair_marisol"), "panza")

    def test_two_runs_write_the_tracked_bytes(self):
        with tempfile.TemporaryDirectory() as root:
            for name in ("a", "b"):
                code = companions.main(["body_woman_panza", "outfit_tee_shorts_panza", "hair_marisol", "--out", str(pathlib.Path(root) / name)])
                self.assertEqual(code, 0)
            names = sorted(path.name for path in (pathlib.Path(root) / "a").iterdir())
            self.assertEqual(names, ["body_woman_panza.png", "hair_marisol.png", "outfit_tee_shorts_panza.png"])
            for name in names:
                self.assertEqual((pathlib.Path(root) / "a" / name).read_bytes(), (pathlib.Path(root) / "b" / name).read_bytes(), name)
                self.assertEqual((pathlib.Path(root) / "a" / name).read_bytes(), (PARTS / name).read_bytes(), f"{name} is the tracked file")

    def test_a_panza_part_without_a_belly_is_refused(self):
        entry = self._figure("body_woman_panza")
        del entry["bump"]
        self._refused(entry)

    def test_a_belly_on_a_boy_part_is_refused(self):
        entry = self._figure("body_boy")
        entry["bump"] = self._figure("body_woman_panza")["bump"]
        self._refused(entry)

    def test_a_belly_on_an_unknown_facing_or_in_an_unknown_mode_is_refused(self):
        entry = self._figure("body_woman_panza")
        entry["bump"]["left"] = entry["bump"].pop("side")
        self._refused(entry)
        entry = self._figure("body_woman_panza")
        entry["bump"]["side"]["mode"] = "under"
        self._refused(entry)

    def test_a_belly_off_the_palette_or_with_a_colour_never_drawn_is_refused(self):
        entry = self._figure("body_woman_panza")
        entry["bump"]["side"]["legend"]["B"] = "#123456"
        self._refused(entry)
        entry = self._figure("body_woman_panza")
        entry["bump"]["side"]["legend"]["Z"] = "#000000"
        self._refused(entry)

    def test_a_belly_that_leaves_a_raised_frame_is_refused(self):
        entry = self._figure("body_woman_panza")
        entry["bump"]["side"] = {"mode": "over", "legend": {"K": "#000000"}, "rows": ["K" + "." * (poses.CELL - 1)]}
        self._refused(entry)

    def test_an_outfit_whose_grown_body_is_unknown_is_refused(self):
        self._refused(self._figure("outfit_tee_shorts_panza"), sources={})
        entry = self._figure("outfit_tee_shorts_panza")
        entry["over"] = "body_boy"
        self._refused(entry)
