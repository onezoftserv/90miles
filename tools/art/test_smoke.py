"""Tests for smoke.py, the smoke at the view's edge (openspec change el-humo-se-ve).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import palette
import png
import smoke
from paint import key_at


class Smoke(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            smoke.main(["--out", cls.made.name])
        cls.path = pathlib.Path(cls.made.name) / smoke.NAME
        cls.image = png.read_png(cls.path)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_picture_in_the_game_is_what_the_tool_draws(self):
        self.assertEqual(self.path.read_bytes(), (smoke.OUT / smoke.NAME).read_bytes(), "run python3 -I tools/art/smoke.py")

    def test_it_is_in_the_palette_and_keeps_inside_its_cells(self):
        allowed = set(palette.load_palette())
        self.assertEqual((self.image.width, self.image.height), (smoke.W * smoke.FRAMES, smoke.H))
        for y in range(self.image.height):
            for x in range(self.image.width):
                pixel = self.image.get(x, y)
                self.assertIn(pixel[3], (0, 255), (x, y))
                if pixel[3]:
                    self.assertIn(pixel[:3], allowed, (x, y))
                    if x % smoke.W in (0, smoke.W - 1) or y == 0:
                        self.assertEqual(key_at(self.image, x, y), "n", f"a puff cut by its cell's edge at {x}, {y}")

    def test_no_two_cells_are_alike(self):
        cells = [[self.image.get(x + i * smoke.W, y) for y in range(smoke.H) for x in range(smoke.W)] for i in range(smoke.FRAMES)]
        for i, cell in enumerate(cells):
            self.assertNotIn(cell, cells[:i])


if __name__ == "__main__":
    unittest.main()
