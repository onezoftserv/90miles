"""Tests for the painters of la-balsa-de-verdad: rafts.py, vessels.py and title_raft.py paint what is tracked
in fixes/, the same bytes each run, in master palette colours, each frame closed by its outline; every deck
is wide enough for four people and leaves room north of it for a swimmer's head.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import json
import pathlib
import tempfile
import unittest

import palette
import png
import rafts
import title_raft
import vessels
from paint import RGBA

FIXES = pathlib.Path(__file__).resolve().parent / "fixes"
PAINTERS = (rafts, vessels, title_raft)
INK = RGBA["n"][:3], RGBA["p"][:3], RGBA["k"][:3]
# Deck sheet: its frame, and the middle of the deck in it.
DECKS = {"raft": (96, 64), "boat_deck": (96, 80), "launch_deck": (96, 80), "esquife_deck": (96, 80), "bote_remos_deck": (96, 80), "turtle_back": (128, 112)}


def frames(painter, name):
    return [frame() for frame in painter.SHEETS[name]]


class PaintedPictures(unittest.TestCase):
    def test_the_tracked_sources_are_what_the_painters_paint(self):
        for painter in PAINTERS:
            for name, made in painter.SHEETS.items():
                with self.subTest(name):
                    self.assertEqual(png.read_png(FIXES / f"{name}.png"), rafts.row_of(made))

    def test_the_plan_in_the_sand_is_tracked_and_keeps_inside_the_line(self):
        plan = rafts.row_of(rafts.GROUND["terrain/raft_plan"])
        self.assertEqual(png.read_png(FIXES / "terrain/raft_plan.png"), plan)
        fence = rafts.site_marked()
        for y in range(plan.height):
            for x in range(plan.width):
                if plan.alpha(x, y):
                    self.assertFalse(fence.alpha(x, y), f"({x}, {y}) is under the line")
                    self.assertTrue(any(fence.alpha(at, y) for at in range(x)) and any(fence.alpha(at, y) for at in range(x + 1, 96)))

    def test_the_game_lays_each_thing_where_the_plan_draws_it(self):
        text = (pathlib.Path(rafts.HERE).parents[1] / "game/assets/art/structures/structure_art.tres").read_text(encoding="utf-8")
        for item, places in (("inner_tube", rafts.SITE_TUBES), ("driftwood", rafts.SITE_WOOD), ("rope", rafts.SITE_ROPES)):
            numbers = ", ".join(str(number) for place in places for number in place)
            self.assertIn(f'&"{item}": PackedVector2Array({numbers})', text, item)

    def test_a_second_run_writes_the_same_bytes(self):
        with tempfile.TemporaryDirectory() as folder:
            for painter in PAINTERS:
                name = next(iter(painter.SHEETS))
                written = []
                for turn in ("a", "b"):
                    self.assertEqual(rafts.painter(painter.SHEETS, "test", "Test.", [name.split("/")[1], "--out", f"{folder}/{turn}"]), 0)
                    written.append(pathlib.Path(folder, turn, f"{name}.png").read_bytes())
                self.assertEqual(written[0], written[1], name)

    def test_whole_palette_colours_inside_a_closed_outline(self):
        allowed = set(palette.load_palette())
        for painter in PAINTERS:
            for name in painter.SHEETS:
                for at, image in enumerate(frames(painter, name)):
                    with self.subTest(f"{name} {at}"):
                        for y in range(image.height):
                            for x in range(image.width):
                                pixel = image.get(x, y)
                                if not pixel[3]:
                                    continue
                                self.assertEqual(pixel[3], 255)
                                self.assertIn(pixel[:3], allowed)
                                if name.startswith("ui/") or pixel[:3] in INK:
                                    continue
                                for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                                    inside = 0 <= nx < image.width and 0 <= ny < image.height
                                    self.assertTrue(inside and image.alpha(nx, ny), f"({x}, {y}) is open to the outside")

    def test_a_deck_holds_four_people_and_leaves_a_swimmer_in_sight(self):
        for name, size in DECKS.items():
            painter = rafts if name == "raft" else vessels
            for at, image in enumerate(frames(painter, f"structures/{name}")):
                with self.subTest(f"{name} {at}"):
                    self.assertEqual((image.width, image.height), size)
                    middle = image.height // 2
                    drawn = [x for x in range(image.width) if image.alpha(x, middle)]
                    self.assertGreaterEqual(drawn[-1] - drawn[0] + 1, 64, "the deck the rules know, 4 tiles, and no less")
                    # Heads of the swimmers off the outer seats, 12 px either side of the middle.
                    for seat in (-12, 12):
                        for x in range(image.width // 2 + seat - 6, image.width // 2 + seat + 6):
                            self.assertFalse(any(image.alpha(x, y) for y in range(middle - 30)), f"column {x}")


class Recipes(unittest.TestCase):
    def test_the_recipes_take_every_painted_sheet_whole(self):
        sheets = {entry["out"]: entry for entry in json.loads((pathlib.Path(rafts.HERE) / "structure_sheets.json").read_text(encoding="utf-8"))["sheets"]}
        for painter in (rafts, vessels):
            for name, made in painter.SHEETS.items():
                if not name.startswith("structures/"):
                    continue
                entry = sheets[f"{name}.png"]
                first = made[0]()
                self.assertEqual(entry["frame"], [first.width, first.height], name)
                self.assertEqual(entry["frames"], [[{"hand": f"{name.split('/')[1]}.png", "rect": [at * first.width, 0, first.width, first.height]}] for at in range(len(made))], name)


if __name__ == "__main__":
    unittest.main()
