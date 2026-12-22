"""Tests for bosses.py, the faces in the bosses' bars (openspec change la-cara-del-jefe).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import bosses
import palette
import png


class Bosses(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            bosses.main(["--out", cls.made.name])
        cls.folder = pathlib.Path(cls.made.name)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        for name in bosses.SHEETS:
            self.assertEqual((self.folder / name).read_bytes(), (bosses.OUT / name).read_bytes(), f"{name}: run python3 -I tools/art/bosses.py")

    def test_every_cell_is_whole_and_in_the_palette(self):
        allowed = set(palette.load_palette())
        for name, cells in (("boss_el_tigre.png", 3), ("boss_el_viejo.png", 3), ("boss_huracan.png", 2)):
            image = png.read_png(self.folder / name)
            self.assertEqual((image.width, image.height), (bosses.W * cells, bosses.H), name)
            for y in range(image.height):
                for x in range(image.width):
                    self.assertEqual(image.get(x, y)[3], 255, (name, x, y))
                    self.assertIn(image.get(x, y)[:3], allowed, (name, x, y))

    def test_no_two_cells_are_alike(self):
        for name, paint in bosses.SHEETS.items():
            cells = [[cell.get(x, y) for y in range(cell.height) for x in range(cell.width)] for cell in paint()]
            for i, cell in enumerate(cells):
                self.assertNotIn(cell, cells[:i], name)


if __name__ == "__main__":
    unittest.main()
