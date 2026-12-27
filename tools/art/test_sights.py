"""Tests for sights.py (openspec change sin-fiarse-del-color): what the game looks like to somebody who
cannot tell some colours, and that no two things of the bag are one picture to any of them.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import itertools
import pathlib
import tempfile
import unittest

import palette
import png
import sights

ITEMS = palette.ART / "items"
# Both are a glass of water that is safe to drink, and the small sign beside the glass tells them (a drop, a sun).
ONE_THING = 0.9


def drawn(image):
    """Where `image` has any colour."""
    return {i for i in range(3, len(image.pixels), 4) if image.pixels[i] > 0}


class SightsTest(unittest.TestCase):
    def test_what_each_sight_mixes_up(self):
        red, green = (0xAC, 0x32, 0x32), (0x4B, 0x69, 0x2F)
        blue, teal = (0x30, 0x60, 0x82), (0x15, 0x7A, 0x5C)
        self.assertGreater(sights.apart(red, green), 40)
        self.assertLess(sights.apart(red, green, "deutan"), 15)
        self.assertGreater(sights.apart(blue, teal), 20)
        self.assertLess(sights.apart(blue, teal, "tritan"), 12)
        for sight in sights.SIGHTS:
            self.assertEqual(sights.apart(red, red, sight), 0)
            self.assertAlmostEqual(sights.apart((0, 0, 0), (255, 255, 255), sight), 100, delta=0.5)

    def test_grey_is_grey_to_everybody(self):
        for sight in sights.SIGHTS:
            for value in (0, 90, 200, 255):
                for channel in sights.seen((value, value, value), sight):
                    self.assertAlmostEqual(channel, value, delta=1)

    def test_a_mark_counts_whatever_its_colour(self):
        plain, ribbed = png.blank(16, 16), png.blank(16, 16)
        for y in range(16):
            for x in range(16):
                plain.set(x, y, (0x6A, 0xBE, 0x30, 255))
                ribbed.set(x, y, ((0x66, 0x39, 0x31) if x % 5 == 2 else (0xDF, 0x71, 0x26)) + (255,))
        for sight in sights.SIGHTS:
            self.assertGreaterEqual(sights.unlike(plain, ribbed, sight), sights.ENOUGH)
        with self.assertRaises(ValueError):
            sights.unlike(plain, png.blank(8, 16))

    def test_nothing_in_the_bag_is_one_picture_to_anybody(self):
        icons = {path.relative_to(ITEMS).with_suffix("").as_posix(): png.read_png(path) for path in ITEMS.rglob("*.png")}
        shapes = {name: drawn(image) for name, image in icons.items()}
        self.assertGreater(len(icons), 100)
        looked_at = 0
        for one, other in itertools.combinations(sorted(icons), 2):
            first, second = icons[one], icons[other]
            if (first.width, first.height) != (second.width, second.height):
                continue
            if len(shapes[one] & shapes[other]) < ONE_THING * len(shapes[one] | shapes[other]):
                continue
            looked_at += 1
            for sight in sights.SIGHTS:
                self.assertGreaterEqual(sights.unlike(first, second, sight), sights.ENOUGH, f"{one} and {other}, {sight}")
        self.assertGreater(looked_at, 20, "the looks of one shape are among them")

    def test_the_sheet_has_the_four_sights(self):
        image = png.blank(3, 2)
        image.set(1, 1, (0xAC, 0x32, 0x32, 255))
        with tempfile.TemporaryDirectory() as folder:
            source, out = pathlib.Path(folder) / "shot.png", pathlib.Path(folder) / "sheet.png"
            png.write_png(source, image)
            self.assertEqual(sights.main([str(source), str(out), "--box", "1,1,2,1", "--scale", "2"]), 0)
            sheet = png.read_png(out)
        self.assertEqual((sheet.width, sheet.height), (2 * 4 + sights.GAP, 2 * 2 + sights.GAP))
        for i, sight in enumerate(sights.SIGHTS):
            corner = sheet.get((i % 2) * (4 + sights.GAP), (i // 2) * (2 + sights.GAP))
            self.assertEqual(corner[:3], sights.seen((0xAC, 0x32, 0x32), sight))


if __name__ == "__main__":
    unittest.main()
