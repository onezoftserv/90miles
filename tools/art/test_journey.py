"""Tests for journey.py, the run's end (openspec change en-que-paro).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import journey
import palette
import png


class Journey(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            journey.main(["--out", cls.made.name])
        cls.folder = pathlib.Path(cls.made.name)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        for name in journey.PICTURES:
            self.assertEqual((self.folder / name).read_bytes(), (journey.OUT / name).read_bytes(), f"{name}: run python3 -I tools/art/journey.py")

    def test_every_pixel_is_in_the_palette(self):
        allowed = set(palette.load_palette())
        for name in journey.PICTURES:
            image = png.read_png(self.folder / name)
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), name)
                    if pixel[3]:
                        self.assertIn(pixel[:3], allowed, f"{name} ({x},{y})")

    def test_every_drawing_has_its_size(self):
        for drawings, wide, tall in ((journey.ENDS, 16, 16), (journey.MARKS, 11, 11), (dict(enumerate(journey.ISLES)), 22, 12)):
            for name, rows in drawings.items():
                self.assertEqual(len(rows), tall, name)
                self.assertEqual({len(row) for row in rows}, {wide}, name)

    def test_the_strait_fills_its_frame(self):
        image = png.read_png(self.folder / "journey_strait.png")
        self.assertEqual((image.width, image.height), journey.SIZE)
        clear = [(x, y) for y in range(image.height) for x in range(image.width) if not image.alpha(x, y)]
        self.assertEqual(len(clear), 4, "only its four corners are cut")

    def test_a_far_stop_has_the_shape_of_the_near_one(self):
        """Down to the water's edge, whose foam is only seen from near."""
        image = png.read_png(self.folder / "journey_isles.png")
        for x in range(image.width):
            for y in range(11):
                self.assertEqual(image.alpha(x, y), image.alpha(x, y + 12), (x, y))


if __name__ == "__main__":
    unittest.main()
