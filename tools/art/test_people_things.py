"""Tests for people_things.py (la-gente-tambien): the tracked picture is what the drawing gives, twice the same,
in the palette's colours and dark at every edge, and a bad line is refused with its number."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import palette
import people_things
import png

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = people_things.DEFAULT_RECIPE.read_text(encoding="utf-8")


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "people_things.py"), *map(str, args)], capture_output=True, text=True)


def _refused(text):
    try:
        people_things.parse(text)
    except people_things.ThingError as error:
        return str(error)
    return ""


class PeopleThingsTest(unittest.TestCase):
    def test_the_tracked_picture_is_what_the_drawing_gives(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_twice_the_same_and_a_changed_one_is_told(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            one, other = (pathlib.Path(out) / "domino_table.png" for out in (a, b))
            self.assertEqual(one.read_bytes(), other.read_bytes())
            image = png.read_png(one)
            image.set(4, 4, (0, 0, 0, 255))
            png.write_png(one, image)
            told = _tool("--out", a, "--check")
            self.assertEqual(told.returncode, 1)
            self.assertIn("domino_table.png", told.stderr)

    def test_palette_colours_and_a_dark_edge(self):
        colours = set(palette.load_palette())
        edge = people_things.rgba(people_things.LEGEND["#"])
        for name, image in people_things.parse(RECIPE).items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    if not pixel[3]:
                        continue
                    self.assertEqual(pixel[3], 255, name)
                    self.assertIn(tuple(pixel[:3]), colours, name)
                    beside = [(x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)]
                    open_air = any(not (0 <= i < image.width and 0 <= j < image.height) or not image.get(i, j)[3] for i, j in beside)
                    if open_air:
                        self.assertEqual(tuple(pixel), edge, f"{name}: the edge at {x}, {y}")

    def test_a_bad_line_is_refused_with_its_number(self):
        self.assertIn("line 1", _refused("ab"))
        self.assertIn("line 2: 3 pixels, not 2", _refused("= thing 2x1\n###"))
        self.assertIn("line 2: no colour", _refused("= thing 2x1\n#q"))
        self.assertIn("1 rows, not 2", _refused("= thing 2x2\n##"))
        self.assertIn("twice", _refused("= thing 1x1\n#\n= thing 1x1\n#"))


if __name__ == "__main__":
    unittest.main()
