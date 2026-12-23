"""Tests for yachts.py (yates-de-verdad): the sheet is painted the same twice and is the one that ships,
every frame is whole pixels of the palette, and what a yacht holds is gone from its open frame.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import unittest

import palette
import png
import yachts


class YachtsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.sheet = yachts.yates()
        cls.frames = [cls.sheet.crop(x, 0, yachts.WIDTH, yachts.HEIGHT) for x in range(0, cls.sheet.width, yachts.WIDTH)]

    def test_the_sheet_is_the_one_that_ships(self):
        self.assertEqual(len(self.frames), 13)
        self.assertEqual(self.sheet, png.read_png(yachts.OUT / "structures" / "yates.png"))
        self.assertEqual(self.sheet, yachts.yates())

    def test_whole_pixels_of_the_master_palette(self):
        allowed = {tuple(c[:3]) for c in palette.load_palette()}
        for at, frame in enumerate(self.frames):
            for y in range(frame.height):
                for x in range(frame.width):
                    red, green, blue, alpha = frame.get(x, y)
                    self.assertIn(alpha, (0, 255), at)
                    if alpha:
                        self.assertIn((red, green, blue), allowed, at)

    def test_each_is_long_enough_and_opened_looks_another(self):
        for shut, opened in zip(self.frames[:6], self.frames[6:12]):
            columns = [x for x in range(shut.width) if any(shut.alpha(x, y) for y in range(shut.height))]
            self.assertGreaterEqual(max(columns) - min(columns) + 1, 80)
            self.assertNotEqual(shut, opened)


if __name__ == "__main__":
    unittest.main()
