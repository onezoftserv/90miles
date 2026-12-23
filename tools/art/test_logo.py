"""Tests for logo.py, the title's logo (openspec change a-la-entrada).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import tempfile
import pathlib
import unittest
from contextlib import redirect_stdout
import io

import logo
import palette
import png


class Logo(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            logo.main(["--out", cls.made.name])
        cls.path = pathlib.Path(cls.made.name) / logo.NAME
        cls.image = png.read_png(cls.path)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_logo_in_the_game_is_what_the_tool_draws(self):
        self.assertEqual(self.path.read_bytes(), (logo.OUT / logo.NAME).read_bytes(), "run python3 -I tools/art/logo.py")

    def test_it_is_in_the_palette_with_whole_alpha(self):
        allowed = set(palette.load_palette())
        self.assertEqual((self.image.width, self.image.height), logo.SIZE)
        for y in range(self.image.height):
            for x in range(self.image.width):
                pixel = self.image.get(x, y)
                self.assertIn(pixel[3], (0, 255))
                if pixel[3]:
                    self.assertIn(pixel[:3], allowed, (x, y))

    def test_nothing_is_cut_at_the_edges(self):
        w, h = logo.SIZE
        for x in range(w):
            self.assertEqual(self.image.alpha(x, 0), 0, x)
            self.assertEqual(self.image.alpha(x, h - 1), 0, x)
        for y in range(h):
            self.assertEqual(self.image.alpha(0, y), 0, y)
            self.assertEqual(self.image.alpha(w - 1, y), 0, y)

    def test_no_sky_shows_between_the_letters_but_through_their_eyes(self):
        dark = {(x, y) for y in range(self.image.height) for x in range(self.image.width) if self.image.alpha(x, y)}
        small = [hole for hole in logo.holes(dark) if len(hole) <= logo.HOLE]
        eyes = [hole for hole in logo.holes(logo.letters()) if len(hole) > logo.HOLE]
        self.assertEqual(len(eyes), 3, "the 9, the 0 and the a")
        self.assertEqual(len(small), 2, "the eyes of the 9 and the a")
        for hole in small:
            self.assertTrue(any(hole <= eye for eye in eyes), sorted(hole)[0])


if __name__ == "__main__":
    unittest.main()
