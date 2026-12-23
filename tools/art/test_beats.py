"""Tests for beats.py (los-bichos-vivos): the tracked beats are what the sources give, twice the same, inside
the frame rules, black at every edge, and a bad line is refused with its number."""
import pathlib
import subprocess
import sys
import tempfile
import unittest

import beats
import palette

HERE = pathlib.Path(__file__).resolve().parent
RECIPE = beats.DEFAULT_RECIPE.read_text(encoding="utf-8")
BLACK = beats.rgba("#000000")


def _tool(*args):
    return subprocess.run([sys.executable, "-I", str(HERE / "beats.py"), *map(str, args)], capture_output=True, text=True)


def _line(text):
    try:
        beats.parse(text)
    except beats.BeatError as error:
        return str(error)
    return ""


class TrackedTest(unittest.TestCase):
    def test_the_tracked_files_are_what_the_sources_give(self):
        self.assertEqual(_tool("--check").returncode, 0)

    def test_the_same_sources_give_the_same_files(self):
        with tempfile.TemporaryDirectory() as a, tempfile.TemporaryDirectory() as b:
            for out in (a, b):
                self.assertEqual(_tool("--out", out).returncode, 0)
            names = sorted(str(p.relative_to(a)) for p in pathlib.Path(a).rglob("*.*"))
            self.assertEqual(names, sorted(beats.build(RECIPE)))
            for name in names:
                self.assertEqual((pathlib.Path(a) / name).read_bytes(), (pathlib.Path(b) / name).read_bytes(), name)
            (pathlib.Path(a) / "fx" / "beast_fx_frames.tres").write_text("other", encoding="utf-8")
            told = _tool("--out", a, "--check")
            self.assertEqual(told.returncode, 1)
            self.assertIn("fx/beast_fx_frames.tres", told.stderr)


class PicturesTest(unittest.TestCase):
    def test_every_animation_keeps_the_frame_rules(self):
        for sheet in beats.parse(RECIPE):
            for name, fps, frames, _ in sheet.animations:
                self.assertLessEqual(len({cell for cell, _ in frames}), beats.MAX_PICTURES, f"{sheet.name} {name}")
                self.assertLessEqual(fps, beats.MAX_FPS, f"{sheet.name} {name}")

    def test_an_animals_edge_is_black_all_round(self):
        for sheet in beats.parse(RECIPE):
            width, height = sheet.size
            image = beats.drawn_sheet(sheet)
            for index, name in enumerate(sheet.cells):
                left = index * width

                def at(x, y):
                    return image.get(left + x, y) if 0 <= x < width and 0 <= y < height else (0, 0, 0, 0)

                for y in range(height):
                    for x in range(width):
                        if at(x, y)[3] == 0 or at(x, y) == BLACK:
                            continue
                        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                            self.assertNotEqual(at(x + dx, y + dy)[3], 0, f"{sheet.name} {name}: {x},{y} has no edge")
                self.assertIn("#", "".join(sheet.cells[name]), f"{sheet.name} {name} is a picture")

    def test_a_cloud_keeps_every_insect_in_every_picture_and_packs_to_bite(self):
        for name, insects in beats.CLOUDS.items():
            image = beats.cloud(insects)
            wide = []
            for picture in range(6):
                left = picture * beats.CLOUD_CELL
                xs = [x for x in range(beats.CLOUD_CELL) for y in range(beats.CLOUD_CELL) if image.get(left + x, y)[3]]
                self.assertGreaterEqual(len(xs), len(insects) - 2, f"{name} {picture}")
                self.assertGreater(min(xs), 0, f"{name} {picture}: none cut by the cell")
                self.assertLess(max(xs), beats.CLOUD_CELL - 1, f"{name} {picture}: none cut by the cell")
                wide.append(max(xs) - min(xs))
            self.assertLess(max(wide[4:]), min(wide[:4]), f"{name} packs together on whoever it bites")

    def test_the_effects_are_palette_colours_and_every_row_has_four_pictures(self):
        image = beats.effects()
        allowed = {tuple(colour[:3]) for colour in palette.load_palette()}
        self.assertEqual(image.colours() - allowed, set())
        width, height = beats.FX_CELL
        for row, name in enumerate(beats.FX_ROWS):
            for picture in range(4):
                drawn = [1 for x in range(width) for y in range(height) if image.get(picture * width + x, row * height + y)[3]]
                self.assertTrue(drawn, f"{name} {picture}")


class RefusalTest(unittest.TestCase):
    def test_a_bad_line_is_refused_with_its_number(self):
        cell = "= a 2x2\n- one\n##\n##\n"
        self.assertEqual(_line(cell + "> idle 6 one\n"), "")
        self.assertIn("line 1", _line("- one\n"))
        self.assertIn("line 1", _line("= a 2 by 2\n"))
        self.assertIn("line 4", _line("= a 2x2\n- one\n##\n#Z\n"), "a letter that is no colour")
        self.assertIn("line 3", _line("= a 2x2\n- one\n###\n"), "a row too long")
        self.assertIn("1 rows", _line("= a 2x2\n- one\n##\n"))
        self.assertIn("line 5", _line(cell + "- one\n"), "a cell drawn twice")
        self.assertIn("line 5", _line(cell + "> idle 24 one\n"), "too fast")
        self.assertIn("line 5", _line(cell + "> idle 6 two\n"), "no such cell")
        self.assertIn("line 5", _line(cell + "> idle\n"))


if __name__ == "__main__":
    unittest.main()
