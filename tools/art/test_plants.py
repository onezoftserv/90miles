"""Tests for plants.py, the painter of the trees and plants (openspec change las-matas-de-verdad): the
same bytes every run, only the master palette and whole alpha, a closed dark line round every piece in its
own cell, every piece on its foot, and the tracked sources are what the script draws.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import contextlib
import io
import pathlib
import tempfile
import unittest

import palette
import plants
import png

FIXES = pathlib.Path(plants.__file__).resolve().parent / "fixes"
BLACK = (0, 0, 0)


def paint(folder):
    with contextlib.redirect_stdout(io.StringIO()):
        plants.main(["--out", str(folder)])


class PlantsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.folder = tempfile.TemporaryDirectory()
        cls.out = pathlib.Path(cls.folder.name)
        paint(cls.out)

    @classmethod
    def tearDownClass(cls):
        cls.folder.cleanup()

    def pieces(self, name):
        """Each picture of `name` as {(x, y): colour}, a cell of the sheet at a time."""
        image = png.read_png(self.out / (name + ".png"))
        width, height = plants.CELLS.get(name, (image.width, image.height))
        for left in range(0, image.width, width):
            yield height, {(x, y): image.get(left + x, y) for y in range(height) for x in range(width)
                           if image.get(left + x, y)[3] > 0}

    def test_the_tracked_sources_are_the_scripts(self):
        for name in plants.PICTURES:
            self.assertEqual((self.out / (name + ".png")).read_bytes(), (FIXES / (name + ".png")).read_bytes(),
                             f"{name}: run tools/art/plants.py")

    def test_only_the_master_palette_and_whole_alpha(self):
        colours = set(palette.load_palette())
        for name in plants.PICTURES:
            for _, piece in self.pieces(name):
                self.assertTrue(piece, name)
                self.assertEqual({c[3] for c in piece.values()}, {255}, name)
                self.assertEqual({c[:3] for c in piece.values()} - colours, set(), name)

    def test_a_closed_line_round_every_piece(self):
        lines = {c[:3] for c in palette.outline_set()}
        for name in plants.PICTURES:
            if name in plants.UNLINED:
                continue
            allowed = {BLACK} if name.startswith("creatures/") else lines
            for _, piece in self.pieces(name):
                for (x, y), colour in piece.items():
                    around = ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                    if any(at not in piece for at in around):
                        self.assertIn(colour[:3], allowed, f"{name} at {(x, y)}")

    def test_its_tones_lie_in_clumps_and_not_in_dust(self):
        for name in ("structures/palm", "structures/palm_bowed", "structures/palm_upright", "structures/casuarinas",
                     "structures/mata_mango", "creatures/manzanillo_arbol", "terrain/trees", "terrain/shrubs"):
            for _, piece in self.pieces(name):
                alone = [at for at, colour in piece.items()
                         if not any(piece.get((at[0] + a, at[1] + b)) == colour for a in (-1, 0, 1) for b in (-1, 0, 1) if (a, b) != (0, 0))]
                self.assertLess(len(alone) / len(piece), 0.03, name)

    def test_every_tree_stands_on_its_foot(self):
        for name in plants.PICTURES:
            if "coconuts" in name or "nest" in name or name in plants.UNLINED:
                continue
            for height, piece in self.pieces(name):
                self.assertEqual(max(y for _, y in piece), height - 1, name)


if __name__ == "__main__":
    unittest.main()
