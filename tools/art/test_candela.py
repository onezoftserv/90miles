"""Tests for candela.py (la-candela-viva): the tracked pictures and frames are what the recipe gives, twice
the same, inside the frame rules and the master palette, and a bad recipe is refused with its line."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import candela
import palette
import png

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = candela.DEFAULT_RECIPE.read_text(encoding="utf-8")
MASTER = palette.load_palette(palette.MASTER_PALETTE)
## What the game asks for by name (CandelaArt), and the frames each needs.
NEEDED = {
    "flame_low": 4, "flame_mid": 2, "flame_high": 3, "flame_dying": 3, "flame_pot": 3, "ember_bed": 2, "scorch": 3,
    "torch": 2, "torch_blown": 2, "wick": 2, "wick_blown": 2, "torch_side": 1, "torch_down": 1, "torch_up": 1,
    "lamp": 1, "puff_pale": 6, "puff_dark": 6, "puff_red": 6, "puff_white": 6,
}


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "candela.py"), *map(str, args)], capture_output=True, text=True)


class TrackedTest(unittest.TestCase):
    def test_the_tracked_files_are_the_recipes(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_the_same_recipe_gives_the_same_files(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            for name in ("candela.png", "candela_frames.tres"):
                self.assertEqual((pathlib.Path(a) / name).read_bytes(), (pathlib.Path(b) / name).read_bytes(), name)
            (pathlib.Path(a) / "candela_frames.tres").write_text("other", encoding="utf-8")
            self.assertEqual(_tool("--out", a, "--check").returncode, 1, "a file that is not the recipe's is told")

    def test_every_picture_the_game_asks_for_is_there(self):
        made = {name: (fps, len(frames)) for name, fps, frames in candela.parse(RECIPE)}
        self.assertEqual(set(made), set(NEEDED))
        for name, count in NEEDED.items():
            self.assertGreaterEqual(made[name][1], count, name)
            self.assertLessEqual(made[name][1], 6, name)
            self.assertLessEqual(made[name][0], 12, name)

    def test_every_pixel_is_a_master_colour_whole_or_clear(self):
        sheet, _ = candela.build(RECIPE, MASTER)
        allowed = {tuple(colour[:3]) for colour in MASTER}
        for y in range(sheet.height):
            for x in range(sheet.width):
                pixel = sheet.get(x, y)
                self.assertIn(pixel[3], (0, 255))
                if pixel[3]:
                    self.assertIn(tuple(pixel[:3]), allowed)


class RefusedTest(unittest.TestCase):
    def _refused(self, text, said):
        with self.assertRaises(candela.CandelaError) as caught:
            candela.build(text, MASTER)
        self.assertIn(said, str(caught.exception))

    def test_a_bad_line_is_refused_and_named(self):
        self._refused("= Flame 6\n-\n", "line 1")
        self._refused("= flame 24\n-\n", "line 1")
        self._refused("-\n", "line 1")
        self._refused("= flame 6\n@ 0,0\na\n", "line 2")
        self._refused("= flame 6\n-\n@ 0,0\n..Q\n", "line 4")
        self._refused("= flame 6\n-\n@ 19,0\naa\n", "line 4")
        self._refused("= flame 6\n-\n@ 0;0\na\n", "line 3")
        self._refused("= flame 6\n-\na\n", "line 3")
        self._refused("= flame 6\n-\n", "flame needs")
        self._refused("= flame 6\n" + "-\n@ 0,0\na\n" * 7, "flame needs")
        self._refused("= flame 6\n-\n@ 0,0\na\n= flame 6\n", "line 5")
        self._refused("= flame 6\n-\n@ 0,0\na\n\n~ smoke fire ab\n", "line 6")
        self._refused("= flame 6\n-\n@ 0,0\na\n\n~ smoke flame abc\n", "line 6")

    def test_a_copy_is_the_same_drawing_in_other_colours(self):
        made = {name: frames for name, _, frames in candela.parse("= flame 6\n-\n@ 0,0\nab\n\n~ cold flame ad\n")}
        self.assertEqual(made["cold"], [{(0, 0): "d", (1, 0): "b"}])

    def test_a_colour_off_the_palette_is_refused(self):
        with self.assertRaises(candela.CandelaError):
            candela.build(RECIPE, [(1, 2, 3, 255)])

    def test_the_tool_says_it_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            bad = pathlib.Path(folder) / "bad.txt"
            bad.write_text("= flame 24\n-\n", encoding="utf-8")
            told = _tool("--recipe", bad, "--out", folder)
            self.assertEqual(told.returncode, 1)
            self.assertIn("line 1", told.stderr)
            self.assertFalse((pathlib.Path(folder) / "candela.png").exists())


if __name__ == "__main__":
    unittest.main()
