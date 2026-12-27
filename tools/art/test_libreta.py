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
        for name, rows in {**libreta.MARKS, **libreta.MATES, **libreta.GROUNDS}.items():
            self.assertEqual({len(row) for row in rows}, {len(rows[0])}, name)

    def test_a_friend_has_a_shape_of_their_own_as_heavy_as_the_others(self):
        self.assertEqual(len(libreta.MATES), 4, "a place in the party each")
        shapes = set()
        for name, rows in libreta.MATES.items():
            white = {(x, y) for y, row in enumerate(rows) for x, key in enumerate(row) if key == "w"}
            shapes.add(frozenset(white))
            self.assertTrue(33 <= len(white) <= 45, (name, len(white)))
            for x, y in white:
                for beside in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    self.assertIn(rows[beside[1]][beside[0]], "wn", f"{name}: a dark line all round")
        self.assertEqual(len(shapes), 4)

    def test_the_patterns_of_the_ground_repeat_and_are_not_alike(self):
        inked = []
        for name, rows in libreta.GROUNDS.items():
            self.assertEqual((len(rows), len(rows[0])), (8, 8), name)
            self.assertEqual({key for row in rows for key in row}, {".", "w"}, name)
            inked.append("".join(rows).count("w"))
        self.assertEqual(len(set(inked)), len(inked), "one is thicker than another")

    def test_the_notebook_leaves_the_same_room_on_both_pages(self):
        left, _top, right, _bottom = libreta.PAPER
        self.assertLessEqual(abs((libreta.MIDDLE - left) - (right - libreta.MIDDLE)), 1)


if __name__ == "__main__":
    unittest.main()
