"""Tests for companions.py, the companions' own heads (openspec change caras-conocidas): the method
rebuilds the tracked pack hairs pixel for pixel from their frame 0, the tracked hair_papo,
hair_dayana and hair_el_chino are the recipe's, and the builder refuses what it cannot draw. The
status overlays (la-tablilla) get the same checks: the tracked splint_dayana is the recipe's, two
runs write the same bytes, and a refused overlay writes nothing.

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
COMPANION_PARTS = ("hair_papo", "hair_dayana", "hair_el_chino")
STATUS = companions.DEFAULT_STATUS
OVERLAYS = ("splint_dayana",)


def _recipe():
    return companions.load_recipe()["parts"]


def _entry(part_id):
    return copy.deepcopy({p["id"]: p for p in _recipe()}[part_id])


def _build(part):
    return companions.build_part(part, PARTS, PALETTE, OUTLINE_SET)


def _overlays():
    return companions.load_recipe()["overlays"]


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
    def test_the_recipe_holds_the_three_companions(self):
        self.assertEqual(tuple(p["id"] for p in _recipe()), COMPANION_PARTS)

    def test_the_tracked_companion_parts_are_the_recipes(self):
        for part in _recipe():
            with self.subTest(part["id"]):
                tracked = png.read_png(PARTS / f"{part['id']}.png")
                self.assertEqual(tracked, _build(part), "rebuild with python -I tools/art/companions.py")

    def test_each_tracked_part_keeps_the_pose_invariant_over_the_body(self):
        for part_id in COMPANION_PARTS:
            with self.subTest(part_id):
                sheet = png.read_png(PARTS / f"{part_id}.png")
                self.assertEqual(poses.invariant_problems(sheet, part_id, OUTLINE_SET, over=BODY), [])

    def test_each_part_has_a_tres_beside_it_on_the_hair_layer(self):
        for part_id in COMPANION_PARTS:
            with self.subTest(part_id):
                text = (PARTS / f"{part_id}.tres").read_text(encoding="utf-8")
                self.assertIn(f'id = &"{part_id}"', text)
                self.assertIn("layer = 2", text)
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

    def test_an_id_that_is_not_a_hair_is_refused(self):
        part = _entry("hair_papo")
        part["id"] = "outfit_papo"
        self.assertRefused(part, "outfit_papo")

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


if __name__ == "__main__":
    unittest.main()
