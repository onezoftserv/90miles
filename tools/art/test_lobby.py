"""Tests for lobby.py, the lobby's raft (openspec change cuatro-en-la-balsa).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import tempfile
import unittest
from contextlib import redirect_stdout

import lobby
import palette
import png


class Lobby(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.made = tempfile.TemporaryDirectory()
        with redirect_stdout(io.StringIO()):
            lobby.main(["--out", cls.made.name])
        cls.path = pathlib.Path(cls.made.name) / lobby.NAME
        cls.image = png.read_png(cls.path)

    @classmethod
    def tearDownClass(cls):
        cls.made.cleanup()

    def test_the_raft_in_the_game_is_what_the_tool_draws(self):
        self.assertEqual(self.path.read_bytes(), (lobby.OUT / lobby.NAME).read_bytes(), "run python3 -I tools/art/lobby.py")

    def test_it_is_in_the_palette_and_fills_its_frame(self):
        allowed = set(palette.load_palette())
        self.assertEqual((self.image.width, self.image.height), lobby.SIZE)
        for y in range(self.image.height):
            for x in range(self.image.width):
                pixel = self.image.get(x, y)
                self.assertEqual(pixel[3], 255, (x, y))
                self.assertIn(pixel[:3], allowed, (x, y))

    def test_the_ropes_run_between_the_places(self):
        for rope in lobby.ROPES:
            for seat in range(4):
                self.assertGreater(abs(rope + 1 - (46 + 92 * seat)), 8, "under somebody's feet")


if __name__ == "__main__":
    unittest.main()
