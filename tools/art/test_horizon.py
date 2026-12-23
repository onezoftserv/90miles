"""Tests for horizon.py, the small signs of what is coming (openspec change lo-que-viene).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import horizon
import palette
import png
from paint import key_at


class Horizon(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            horizon.main(["--out", cls.made.name])
        cls.folder = pathlib.Path(cls.made.name)
        cls.images = {name: png.read_png(cls.folder / name) for name in horizon.PICTURES}

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def cells(self, name, size):
        image = self.images[name]
        self.assertEqual(image.width % size[0], 0)
        self.assertEqual(image.height, size[1])
        return [[image.get(x + left, y) for y in range(size[1]) for x in range(size[0])] for left in range(0, image.width, size[0])]

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        for name in horizon.PICTURES:
            self.assertEqual((self.folder / name).read_bytes(), (horizon.OUT / name).read_bytes(), f"{name}: run python3 -I tools/art/horizon.py")

    def test_every_colour_is_the_palettes(self):
        allowed = set(palette.load_palette())
        for name, image in self.images.items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), (name, x, y))
                    if pixel[3]:
                        self.assertIn(pixel[:3], allowed, (name, x, y))

    def test_the_rows_are_as_wide_as_their_cells(self):
        for index, rows in enumerate([horizon.LEFT_BEHIND, horizon.AHEAD, horizon.COAST] + horizon.RIDES):
            self.assertEqual(len(rows), horizon.MARK[1], index)
            for row in rows:
                self.assertEqual(len(row), horizon.MARK[0], (index, row))

    def test_no_two_cells_are_alike(self):
        for name, size in (("crossing_marks.png", horizon.MARK), ("tide_mark.png", horizon.POST)):
            cells = self.cells(name, size)
            for index, cell in enumerate(cells):
                self.assertNotIn(cell, cells[:index], (name, index))

    def test_the_water_climbs_the_post(self):
        image = self.images["tide_mark.png"]
        tops = []
        for index in range(len(horizon.LEVELS)):
            column = [key_at(image, index * horizon.POST[0] + 5, y) for y in range(horizon.POST[1])]
            tops.append(next(y for y, key in enumerate(column) if key in "89"))
        self.assertEqual(tops, sorted(tops, reverse=True))
        self.assertEqual(len(set(tops)), len(tops), "every step is seen")

    def test_the_patrol_boat_by_day_by_night_and_its_line(self):
        day, night, line = (self.images[f"boat_chip_{kind}.png"] for kind in ("day", "night", "outline"))
        for y in range(line.height):
            for x in range(line.width):
                self.assertIn(key_at(line, x, y), (".", "k"))
                if key_at(line, x, y) == "k":
                    self.assertEqual((key_at(day, x, y), key_at(night, x, y)), ("k", "k"))
                self.assertEqual(day.alpha(x, y), night.alpha(x, y))
        self.assertIn("y", [key_at(night, x, y) for y in range(night.height) for x in range(night.width)], "a lit lamp")
        self.assertNotIn("y", [key_at(day, x, y) for y in range(day.height) for x in range(day.width)])

    def test_the_clouds_repeat_without_a_seam(self):
        image = self.images["squall_bank.png"]
        floors = [max(y for y in range(image.height) if key_at(image, x, y) not in ".9") for x in range(image.width)]
        steps = [abs(floors[x] - floors[(x + 1) % image.width]) for x in range(image.width)]
        self.assertLessEqual(steps[-1], 3, "the two ends meet")
        self.assertEqual([x for x in range(image.width) if key_at(image, x, 0) == "."], [], "no sky over the bank")


if __name__ == "__main__":
    unittest.main()
