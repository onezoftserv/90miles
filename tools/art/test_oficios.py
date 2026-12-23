"""Tests for oficios.py, the places the oficios come from (openspec change cada-oficio-su-lugar).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import oficios
import palette
import png


class Oficios(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            oficios.main(["--out", cls.made.name])
        cls.files = sorted(pathlib.Path(cls.made.name).glob("*.png"))

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_pictures_in_the_game_are_what_the_tool_draws(self):
        self.assertEqual(len(self.files), len(oficios.PICTURES) + len(oficios.MARKS) + 3)
        for path in self.files:
            self.assertEqual(path.read_bytes(), (oficios.OUT / path.name).read_bytes(), f"{path.name}: run python3 -I tools/art/oficios.py")

    def test_they_are_in_the_palette_and_whole(self):
        allowed = set(palette.load_palette())
        for path in self.files:
            image = png.read_png(path)
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), (path.name, x, y))
                    if pixel[3]:
                        self.assertIn(pixel[:3], allowed, (path.name, x, y))

    def test_every_background_has_its_place(self):
        data = pathlib.Path(__file__).resolve().parents[2] / "game/resources/backgrounds"
        self.assertEqual({path.stem for path in data.glob("*.tres")}, set(oficios.PICTURES))
        for name in oficios.PICTURES:
            image = png.read_png(pathlib.Path(self.made.name) / f"oficio_{name}.png")
            self.assertEqual((image.width, image.height), oficios.SIZE, name)
            self.assertTrue(all(image.get(x, y)[3] == 255 for x in range(image.width) for y in range(image.height)), name)


if __name__ == "__main__":
    unittest.main()
