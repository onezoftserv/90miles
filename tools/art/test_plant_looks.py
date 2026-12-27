"""Tests for plant_looks.py, the identify game's look icons (openspec change fruta-roja D1): the
fifteen looks keep the art rules, the shapes of a group share one silhouette (the colour and
the marks inside are the look), the rule check catches each break, and the tracked icons are what the script draws.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import tempfile
import pathlib
import unittest

import palette
import plant_looks
import png

FRUITS = ("fruta_roja", "fruta_verde", "fruta_amarilla", "fruta_anaranjada")
MUSHROOMS = ("hongo_blanco", "hongo_pardo", "hongo_rojo")


def silhouette(image):
    """The set of filled pixels of `image`."""
    return {(x, y) for y in range(image.height) for x in range(image.width) if image.get(x, y)[3] > 0}


class PlantLooksTest(unittest.TestCase):
    def test_fifteen_looks_keep_the_rules(self):
        images = plant_looks.looks()
        self.assertEqual(len(images), 15)
        self.assertEqual(plant_looks.problems(images, palette.load_palette()), [])
        for name, image in images.items():
            self.assertEqual((image.width, image.height), (16, 16), name)
            self.assertTrue(silhouette(image), f"{name} draws something")

    def test_a_shape_shares_its_silhouette(self):
        images = plant_looks.looks()
        for group in (FRUITS, MUSHROOMS):
            first = silhouette(images[group[0]])
            for name in group[1:]:
                self.assertEqual(silhouette(images[name]), first, f"{name} has {group[0]}'s outline")

    def test_the_check_catches_each_break(self):
        colours = palette.load_palette()
        image = png.blank(16, 16)
        image.set(0, 0, (0, 0, 0, 255))
        image.set(7, 7, (0x12, 0x34, 0x56, 255))
        image.set(9, 9, next(c for c in colours if c != plant_looks.BLACK) + (255,))
        found = plant_looks.problems({"bad": image}, colours)
        self.assertTrue(any("outside 1..14" in line for line in found), found)
        self.assertTrue(any("off the palette" in line for line in found), found)
        self.assertTrue(any("(9, 9) is an edge pixel" in line for line in found), found)

    def test_the_tracked_icons_are_the_scripts(self):
        self.assertEqual(plant_looks.main(["--check"]), 0)
        with tempfile.TemporaryDirectory() as folder:
            out = pathlib.Path(folder)
            self.assertEqual(plant_looks.main(["--out", str(out)]), 0)
            self.assertEqual(len(list(out.glob("*.png"))), 15)
            stale = out / "fruta_roja.png"
            image = png.read_png(stale)
            image.set(8, 8, (0, 0, 0, 255))
            png.write_png(stale, image)
            self.assertEqual(plant_looks.main(["--check", "--out", str(out)]), 1)


if __name__ == "__main__":
    unittest.main()
