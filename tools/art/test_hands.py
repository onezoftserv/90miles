"""Tests for hands.py (las-manos-en-la-obra): the tracked pictures and frames are what the recipe gives, twice
the same, inside the frame rules and the master palette, and a bad recipe is refused with its line."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import hands
import palette
import png

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = hands.DEFAULT_RECIPE.read_text(encoding="utf-8")
MASTER = palette.load_palette(palette.MASTER_PALETTE)
## What the game asks for by name (HandsArt), and the frames each needs.
NEEDED = {
    "slash_side": 2, "slash_down": 2, "jab_side": 2, "jab_down": 2, "thrust_side": 2, "thrust_down": 2,
    "spear_side": 1, "float": 3, "hook": 1, "ripple": 3, "splash": 4, "net": 6,
    "rock": 1, "paper": 1, "scissors": 1,
}


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "hands.py"), *map(str, args)], capture_output=True, text=True)


class TrackedTest(unittest.TestCase):
    def test_the_tracked_files_are_the_recipes(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_the_same_recipe_gives_the_same_files(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            for name in ("hands.png", "hands_frames.tres"):
                self.assertEqual((pathlib.Path(a) / name).read_bytes(), (pathlib.Path(b) / name).read_bytes(), name)
            (pathlib.Path(a) / "hands_frames.tres").write_text("other", encoding="utf-8")
            self.assertEqual(_tool("--out", a, "--check").returncode, 1, "a file that is not the recipe's is told")

    def test_every_picture_the_game_asks_for_is_there(self):
        made = {name: (fps, len(frames)) for name, fps, frames in hands.parse(RECIPE)}
        self.assertEqual(set(made), set(NEEDED))
        for name, count in NEEDED.items():
            self.assertGreaterEqual(made[name][1], count, name)
            self.assertLessEqual(made[name][1], 6, name)
            self.assertLessEqual(made[name][0], 12, name)

    def test_every_pixel_is_a_master_colour_whole_or_clear(self):
        sheet, _ = hands.build(RECIPE, MASTER)
        allowed = {tuple(colour[:3]) for colour in MASTER}
        for y in range(sheet.height):
            for x in range(sheet.width):
                pixel = sheet.get(x, y)
                self.assertIn(pixel[3], (0, 255))
                if pixel[3]:
                    self.assertIn(tuple(pixel[:3]), allowed)


class RefusedTest(unittest.TestCase):
    def _refused(self, text, said):
        with self.assertRaises(hands.HandsError) as caught:
            hands.build(text, MASTER)
        self.assertIn(said, str(caught.exception))

    def test_a_bad_line_is_refused_and_named(self):
        self._refused("= Slash 6\n-\n", "line 1")
        self._refused("= slash 24\n-\n", "line 1")
        self._refused("-\n", "line 1")
        self._refused("= slash 6\n-\n@ 0,0\n..Q\n", "line 4")
        self._refused("= slash 6\n-\n@ 19,0\nff\n", "line 4")
        self._refused("= slash 6\n-\n( f 0,0 5\n", "line 3")
        self._refused("= slash 6\n-\n% f 0,0 5,5 1\n", "line 3")
        self._refused("= slash 6\n-\n", "slash needs")
        self._refused("= slash 6\n" + "-\no f 0,0 3,3\n" * 7, "slash needs")
        self._refused("= slash 6\n-\no f 0,0 3,3\n= slash 6\n", "line 4")

    def test_a_colour_off_the_palette_is_refused(self):
        with self.assertRaises(hands.HandsError):
            hands.build(RECIPE, [(1, 2, 3, 255)])

    def test_the_tool_says_it_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            bad = pathlib.Path(folder) / "bad.txt"
            bad.write_text("= slash 24\n-\n", encoding="utf-8")
            told = _tool("--recipe", bad, "--out", folder)
            self.assertEqual(told.returncode, 1)
            self.assertIn("line 1", told.stderr)
            self.assertFalse((pathlib.Path(folder) / "hands.png").exists())


if __name__ == "__main__":
    unittest.main()
