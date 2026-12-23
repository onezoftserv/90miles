"""Tests for ride_fx.py (la-balsa-se-mece): the tracked splashes, splinters, wreckage, bubbles and weed are what
the recipe gives, twice the same, in the master palette, and a bad recipe is refused with its line."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import palette
import png
import ride_fx

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = ride_fx.DEFAULT_RECIPE.read_text(encoding="utf-8")
FRAMES = {"salpicon": 6, "salpicon_chico": 5, "astillas": 12, "restos": 6, "burbujas": 4, "sargazo_prendido": 6}


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "ride_fx.py"), *map(str, args)], capture_output=True, text=True)


class TrackedTest(unittest.TestCase):
    def test_the_tracked_pictures_are_the_recipes(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_the_same_recipe_gives_the_same_bytes_and_a_changed_picture_is_told(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            for name in FRAMES:
                self.assertEqual((pathlib.Path(a) / f"{name}.png").read_bytes(), (pathlib.Path(b) / f"{name}.png").read_bytes(), name)
            png.write_png(pathlib.Path(a) / "restos.png", png.Image(4, 4))
            self.assertEqual(_tool("--out", a, "--check").returncode, 1)

    def test_every_picture_has_its_frames_none_empty(self):
        made = ride_fx.parse(RECIPE)
        self.assertEqual({name: len(picture[2]) for name, picture in made.items()}, FRAMES)
        for name, (_, _, frames) in made.items():
            for index, rows in enumerate(frames):
                self.assertTrue(any(row.strip(".") for row in rows), f"{name} {index}")

    def test_every_colour_is_the_master_palettes(self):
        colours = {tuple(colour[:3]) for colour in palette.load_palette()}
        for letter, value in ride_fx.LEGEND.items():
            self.assertIn(tuple(int(value[at:at + 2], 16) for at in (1, 3, 5)), colours, letter)


class RefusedTest(unittest.TestCase):
    def test_a_bad_recipe_is_refused_with_its_line(self):
        for text, line in (
            ("= a 4x2\n- one\nzz\n", 3),
            ("= a 4x2\n- one\nggggg\n", 3),
            ("= a 4x1\n- one\ng\ng\n", 4),
            ("- one\n", 1),
            ("= a 4x2\ngg\n", 2),
            ("= a\n", 1),
            ("= a 4x2\n= a 4x2\n", 2),
        ):
            with self.assertRaises(ride_fx.RecipeError, msg=text) as raised:
                ride_fx.parse(text)
            self.assertIn(f"line {line}:", str(raised.exception), text)


if __name__ == "__main__":
    unittest.main()
