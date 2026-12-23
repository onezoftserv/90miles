"""Tests for libreta.py, the notebook, the chart and their marks (openspec change las-paginas).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import libreta
import palette
import png


class Libreta(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            libreta.main(["--out", cls.made.name])
        cls.folder = pathlib.Path(cls.made.name)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        for name in libreta.PICTURES:
            self.assertEqual((self.folder / name).read_bytes(), (libreta.OUT / name).read_bytes(), f"{name}: run python3 -I tools/art/libreta.py")

    def test_every_colour_is_in_the_palette_with_whole_alpha(self):
        allowed = set(palette.load_palette())
        for name in libreta.PICTURES:
            image = png.read_png(self.folder / name)
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), (name, x, y))
                    if pixel[3]:
                        self.assertIn(pixel[:3], allowed, (name, x, y))

    def test_every_row_of_a_mark_is_as_wide_as_the_others(self):
        for name, rows in libreta.MARKS.items():
            self.assertEqual({len(row) for row in rows}, {len(rows[0])}, name)

    def test_the_notebook_leaves_the_same_room_on_both_pages(self):
        left, _top, right, _bottom = libreta.PAPER
        self.assertLessEqual(abs((libreta.MIDDLE - left) - (right - libreta.MIDDLE)), 1)


if __name__ == "__main__":
    unittest.main()
