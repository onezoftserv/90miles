"""Tests for drift.py (lo-que-faltaba): the tracked sources are what it paints, the creatures' pictures are
the ones their sheets hold now, and the castaway is as big as a player.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import unittest

import drift
import png


class DriftTest(unittest.TestCase):
    def test_the_tracked_pictures_are_what_it_paints(self):
        for name, painter in drift.PICTURES.items():
            image = painter()
            self.assertEqual(image, painter(), f"{name}: the same twice")
            self.assertEqual(png.read_png(drift.OUT / f"{name}.png"), image, f"{name}: run tools/art/drift.py again, then mood.py")

    def test_the_castaways_head_is_a_players(self):
        man = drift.naufrago()
        head = [x for x in range(man.width) for y in range(8, 14) if man.alpha(x, y) and x < 28]
        self.assertEqual(max(head) - min(head) + 1, 14, "as wide as the head of the players' body with its hair")

    def test_the_two_beats_of_a_mat_differ_and_hold_no_white(self):
        sheet = drift.sargazo()
        width, height = drift.MAT
        for which in range(2):
            first, second = (sheet.crop((which * 2 + beat) * width, 0, width, height) for beat in range(2))
            self.assertNotEqual(first, second)
        self.assertNotIn((255, 255, 255), sheet.colours())


if __name__ == "__main__":
    unittest.main()
