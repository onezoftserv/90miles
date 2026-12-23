"""Tests for vitrina.py, the little pictures of the Recuerdos page (openspec change la-vitrina).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import re
import tempfile
import unittest
from contextlib import redirect_stdout

import palette
import png
import vitrina

RESOURCE = pathlib.Path(__file__).resolve().parents[2] / "game/resources/vitrina_art.tres"


class Vitrina(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            vitrina.main(["--out", cls.made.name])
        cls.folder = pathlib.Path(cls.made.name)
        cls.images = {name: png.read_png(cls.folder / name) for name in vitrina.PICTURES}

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def cells(self, name, row=0):
        image, (w, h) = self.images[name], vitrina.CELL
        return [[image.get(x + left, y + row * h) for y in range(h) for x in range(w)] for left in range(0, image.width, w)]

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        for name in vitrina.PICTURES:
            self.assertEqual((self.folder / name).read_bytes(), (vitrina.OUT / name).read_bytes(), f"{name}: run python3 -I tools/art/vitrina.py")

    def test_every_colour_is_the_palettes(self):
        allowed = set(palette.load_palette())
        for name, image in self.images.items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), (name, x, y))
                    if pixel[3]:
                        self.assertIn(pixel[:3], allowed, (name, x, y))

    def test_the_games_list_is_in_the_sheets_order(self):
        text = RESOURCE.read_text(encoding="utf-8")
        for field, drawn in (("cay_ids", vitrina.CAYS), ("way_ids", vitrina.WAYS), ("ending_ids", vitrina.ENDINGS)):
            listed = re.search(rf"^{field} = Array\[StringName\]\(\[(.*)\]\)$", text, re.M).group(1)
            self.assertEqual(re.findall(r'&"([^"]+)"', listed), list(drawn), field)

    def test_no_two_pictures_nor_two_shapes_are_alike(self):
        for name, rows in (("vitrina_cays.png", 2), ("vitrina_ways.png", 2), ("vitrina_endings.png", 1)):
            for row in range(rows):
                cells = self.cells(name, row)
                for index, cell in enumerate(cells):
                    self.assertNotIn(cell, cells[:index], (name, row, index))

    def test_a_picture_fills_its_cell(self):
        for name in ("vitrina_cays.png", "vitrina_ways.png", "vitrina_endings.png"):
            image = self.images[name]
            for y in range(image.height):
                for x in range(image.width):
                    self.assertEqual(image.alpha(x, y), 255, (name, x, y))

    def test_what_is_not_seen_yet_is_a_dark_shape_and_no_more(self):
        dark = {png.parse_colour(vitrina.KEYS[key]) for key in (vitrina.UNSEEN, vitrina.UNSEEN_SKY, vitrina.UNSEEN_SEA)}
        for name in ("vitrina_cays.png", "vitrina_ways.png"):
            for index, cell in enumerate(self.cells(name, 1)):
                self.assertLessEqual({pixel[:3] for pixel in cell}, dark, (name, index))
                shape = sum(1 for pixel in cell if pixel[:3] == png.parse_colour(vitrina.KEYS[vitrina.UNSEEN]))
                self.assertGreater(shape, 40, (name, index, "there is something to guess"))


if __name__ == "__main__":
    unittest.main()
