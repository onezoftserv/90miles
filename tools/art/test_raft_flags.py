"""Tests for raft_flags.py, what flies on the raft (openspec change la-balsa-con-nombre).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import palette
import png
import raft_flags


class RaftFlags(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            raft_flags.main(["--out", cls.made.name])
        cls.out = pathlib.Path(cls.made.name)
        cls.image = png.read_png(cls.out / raft_flags.NAME)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def cells(self):
        width, height = raft_flags.CELL
        for row, look in enumerate(raft_flags.THINGS):
            for frame in range(raft_flags.FRAMES):
                yield look, frame, frame * width, row * height

    def solid(self, left, top):
        width, height = raft_flags.CELL
        return {(x, y) for y in range(height) for x in range(width) if self.image.alpha(left + x, top + y)}

    def test_what_is_in_the_game_is_what_the_tool_draws(self):
        for name in (raft_flags.NAME, raft_flags.FRAMES_NAME):
            self.assertEqual((self.out / name).read_bytes(), (raft_flags.OUT / name).read_bytes(), "run python3 -I tools/art/raft_flags.py")

    def test_it_is_in_the_palette_with_a_dark_edge_all_round(self):
        allowed, edge = set(palette.load_palette()), set(palette.outline_set())
        width, height = raft_flags.CELL
        for look, frame, left, top in self.cells():
            solid = self.solid(left, top)
            for x, y in solid:
                colour = self.image.get(left + x, top + y)[:3]
                self.assertIn(colour, allowed, (look, frame, x, y))
                beside = [(x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)]
                if any(at not in solid for at in beside):
                    self.assertIn(colour, edge, (look, frame, x, y, "on the rim"))
            # Nothing is cut by its cell but the pole's own foot and knob.
            self.assertFalse(any(x == width - 1 for x, _ in solid), (look, frame))

    def test_the_foot_is_where_the_game_plants_it(self):
        look = (palette.GAME / "scenes/art/raft_flags_look.gd").read_text(encoding="utf-8")
        self.assertIn("const FOOT: Vector2 = Vector2(%d.0, %d.0)" % raft_flags.FOOT, look)
        for name, frame, left, top in self.cells():
            self.assertTrue(self.image.alpha(left + raft_flags.FOOT[0], top + raft_flags.FOOT[1]), (name, frame))

    def test_each_is_told_by_its_shape(self):
        """No two have nearly the same outline at rest, so colour is never all there is to tell them by."""
        shapes = {look: self.solid(left, top) for look, frame, left, top in self.cells() if frame == 0}
        pole = set.intersection(*shapes.values())
        looks = sorted(shapes)
        for i, one in enumerate(looks):
            for other in looks[i + 1:]:
                a, b = shapes[one] - pole, shapes[other] - pole
                self.assertGreater(len(a ^ b) / len(a | b), 0.15, (one, other))

    def test_it_waves(self):
        for look in raft_flags.THINGS:
            frames = {frozenset(self.solid(left, top)) for name, _, left, top in self.cells() if name == look}
            self.assertGreater(len(frames), 1, look)


if __name__ == "__main__":
    unittest.main()
