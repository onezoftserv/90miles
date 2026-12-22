"""Tests for beasts.py (los-bichos-de-nuevo): the tracked animals are the painter's, a re-run gives the same
bytes, each sheet fits its frames, the recipe names its cells, and foam beside an animal keeps no outline.

Usage: python3 -I -m unittest discover -s tools/art -p test_beasts.py
"""
import json
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import beasts  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import rim  # noqa: E402

FIXES = beasts.DEFAULT_OUT
TRACKED = palette.ART / "creatures"
BLACK = (0, 0, 0)


class BeastsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = tempfile.TemporaryDirectory()
        cls.out = pathlib.Path(cls.folder.name)
        beasts.main(["--out", str(cls.out), "--frames", str(cls.out)])

    @classmethod
    def tearDownClass(cls):
        cls.folder.cleanup()

    def test_the_tracked_sheets_and_frames_are_the_painters(self):
        for name in beasts.MAKERS:
            self.assertEqual((self.out / f"{name}.png").read_bytes(), (FIXES / f"{name}.png").read_bytes(), f"{name}: run beasts.py")
            self.assertEqual((self.out / f"{name}_frames.tres").read_text(encoding="utf-8"), (TRACKED / f"{name}_frames.tres").read_text(encoding="utf-8"), f"{name}: run beasts.py --frames")

    def test_every_animal_has_frames_and_a_recipe_of_its_cell(self):
        self.assertEqual(set(beasts.MAKERS), set(beasts.FRAMES))
        recipe = json.loads((beasts.HERE / "creature_sheets.json").read_text(encoding="utf-8"))
        cells = {sheet["id"]: (sheet["cell"], sheet["size"]) for sheet in recipe["sheets"]}
        for name, (cell, columns, _animations) in beasts.FRAMES.items():
            image = png.read_png(self.out / f"{name}.png")
            self.assertEqual(cells[name], (list(cell), [image.width, image.height]), name)
            self.assertEqual(image.width, cell[0] * columns, name)

    def test_an_animation_has_at_most_four_different_frames(self):
        for name, (_cell, _columns, animations) in beasts.FRAMES.items():
            for animation, (fps, _loop, cells) in animations.items():
                self.assertLessEqual(len(set(cells)), 4, f"{name} {animation}")
                self.assertLessEqual(fps, 12.0, f"{name} {animation}")


class FoamTest(unittest.TestCase):
    def _picture(self):
        image = png.blank(12, 6)
        for x in range(1, 5):
            for y in range(1, 5):
                image.set(x, y, (255, 255, 255, 255))  # a white animal
        for x, y in ((2, 2), (3, 3)):
            image.set(x, y, (132, 126, 135, 255))
        image.set(8, 2, (255, 255, 255, 255))
        image.set(9, 2, (203, 219, 252, 255))
        return image

    def test_a_loose_drop_keeps_its_colour_and_the_animal_beside_it_is_rimmed(self):
        image = self._picture()
        self.assertEqual(palette.foam_specks(image), {(8, 2), (9, 2)})
        rimmed = rim.rim(image, [BLACK], outline=BLACK, foam=True)
        self.assertEqual(rimmed.get(8, 2), (255, 255, 255, 255))
        self.assertEqual(rimmed.get(1, 1), BLACK + (255,))
        self.assertEqual(rim.rim(image, [BLACK], outline=BLACK).get(8, 2), BLACK + (255,), "every edge, unless foam is asked for")


if __name__ == "__main__":
    unittest.main()
