"""Tests for pointers.py, the mouse's pointer (openspec change desde-que-abre).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import palette
import png
import pointers


class Pointers(unittest.TestCase):
    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        with tempfile.TemporaryDirectory() as made:
            with redirect_stdout(io.StringIO()):
                pointers.main(["--out", made])
            for name in pointers.PICTURES:
                drawn = (pathlib.Path(made) / f"{name}.png").read_bytes()
                self.assertEqual(drawn, (pointers.OUT / f"{name}.png").read_bytes(), f"{name}: run python3 -I tools/art/pointers.py")

    def test_each_is_whole_in_its_cell_with_a_dark_line_round_it(self):
        allowed = set(palette.load_palette())
        dark = pointers.paint(["n"]).get(0, 0)
        for name, rows in pointers.PICTURES.items():
            self.assertLessEqual(len(rows), pointers.CELL, name)
            self.assertLessEqual(max(map(len, rows)), pointers.CELL, name)
            image = pointers.paint(rows)
            for y in range(image.height):
                for x in range(image.width):
                    if not image.alpha(x, y):
                        continue
                    self.assertIn(image.get(x, y)[:3], allowed, (name, x, y))
                    beside = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
                    if any(not (0 <= bx < image.width and 0 <= by < image.height) or not image.alpha(bx, by) for bx, by in beside):
                        self.assertEqual(image.get(x, y), dark, f"{name} has no line at {x},{y}")


if __name__ == "__main__":
    unittest.main()
