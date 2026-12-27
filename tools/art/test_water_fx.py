"""Tests for water_fx.txt (del-agua-a-la-balsa), the rings, the swimmer's wake and the loose foam, built by
ride_fx.py: the tracked pictures are the recipe's, with the frames SeaMarks counts, each ring wider than the last
and the wake the same on both sides."""
import pathlib
import subprocess
import sys
import unittest

import ride_fx

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = HERE / "water_fx.txt"
FRAMES = {"anillo": 4, "estela_nado": 3, "espuma_suelta": 4}


def _wide(rows):
    columns = [at for row in rows for at, letter in enumerate(row) if letter != "."]
    return max(columns) - min(columns) + 1


class WaterFxTest(unittest.TestCase):
    def setUp(self):
        self.made = ride_fx.parse(RECIPE.read_text(encoding="utf-8"))

    def test_the_tracked_pictures_are_the_recipes(self):
        tool = [sys.executable, "-I", str(HERE / "ride_fx.py"), "--recipe", str(RECIPE), "--check"]
        self.assertEqual(subprocess.run(tool, capture_output=True, text=True).returncode, 0)

    def test_every_picture_has_its_frames_none_empty(self):
        self.assertEqual({name: len(picture[2]) for name, picture in self.made.items()}, FRAMES)
        for name, (_, _, frames) in self.made.items():
            for index, rows in enumerate(frames):
                self.assertTrue(any(row.strip(".") for row in rows), f"{name} {index}")

    def test_a_ring_only_opens(self):
        widths = [_wide(rows) for rows in self.made["anillo"][2]]
        self.assertEqual(widths, sorted(set(widths)))

    def test_the_wake_parts_the_same_way_on_both_sides(self):
        width, _, frames = self.made["estela_nado"]
        for rows in frames:
            for row in rows:
                row = row.ljust(width, ".")
                self.assertEqual(row, row[::-1])


if __name__ == "__main__":
    unittest.main()
