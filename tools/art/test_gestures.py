"""Tests for gestures.py (la-gente-se-mueve): the tracked arms and frames are what the recipe gives, twice
the same, inside the frame rules, and a bad recipe is refused with its line."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import gestures

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = gestures.DEFAULT_RECIPE.read_text(encoding="utf-8")
ONCE = {"swing", "hurt"}
NEEDS = {"thirst", "hunger", "tired", "heat", "low"}
FACED = {"run", "work", "swing", "use", "hurt", "talk", "cheer", "stroke", "float", "sit", "nap", "carry", "fish", "duel", *NEEDS}


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "gestures.py"), *map(str, args)], capture_output=True, text=True)


class TrackedTest(unittest.TestCase):
    def test_the_tracked_files_are_the_recipes(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_the_same_recipe_gives_the_same_files(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            for name in ("gestures.png", "gestures.tres"):
                self.assertEqual((pathlib.Path(a) / name).read_bytes(), (pathlib.Path(b) / name).read_bytes(), name)
            (pathlib.Path(a) / "gestures.tres").write_text("other", encoding="utf-8")
            self.assertEqual(_tool("--out", a, "--check").returncode, 1, "a file that is not the recipe's is told")

    def test_every_gesture_keeps_the_frame_rules(self):
        made = gestures.parse(RECIPE)
        names = {(gesture.name, gesture.facing) for gesture in made}
        for gesture in made:
            self.assertLessEqual(len(gesture.frames), 6, gesture.name)
            self.assertLessEqual(gesture.fps, 12, gesture.name)
            self.assertEqual(gesture.loop, gesture.name not in ONCE, gesture.name)
        for name in FACED:
            for facing in ("down", "side", "up"):
                self.assertIn((name, facing), names)

    def test_every_drawing_stays_inside_its_frame(self):
        sheet, _, _ = gestures.build(RECIPE)
        self.assertEqual(sheet.width, gestures.CELL * gestures.COLUMNS)
        self.assertEqual(sheet.height % gestures.CELL, 0)


class RefusedTest(unittest.TestCase):
    def _refused(self, text, said):
        with self.assertRaises(gestures.GestureError) as caught:
            gestures.build(text)
        self.assertIn(said, str(caught.exception))

    def test_a_bad_line_is_refused_and_named(self):
        self._refused("= wave north 6\n-\n", "line 1")
        self._refused("= wave down 6\n- hat=1,0\n", "line 2")
        self._refused("= wave down 6\n- head=1\n", "line 2")
        self._refused("= wave down 6\n-\n@ 4,20\n..Q..\n", "line 4")
        self._refused("= wave down 6\n-\n@ 30,20\n.####\n", "line 4")
        self._refused("= wave down 6\n- like=wink_down_0\n", "wink_down_0")
        self._refused("- head=1,0\n", "line 1")

    def test_the_tool_says_it_and_writes_nothing(self):
        with tempfile.TemporaryDirectory() as folder:
            bad = pathlib.Path(folder) / "bad.txt"
            bad.write_text("= wave north 6\n-\n", encoding="utf-8")
            told = _tool("--recipe", bad, "--out", folder)
            self.assertEqual(told.returncode, 1)
            self.assertIn("line 1", told.stderr)
            self.assertFalse((pathlib.Path(folder) / "gestures.png").exists())


if __name__ == "__main__":
    unittest.main()
