"""Tests for tierra_adentro.py (la-que-no-salio): the painter gives the pictures the game holds, the same each
run, four different frames each, every one with its red rag flying and its foot on the ground."""
import pathlib
import unittest

import png
import tierra_adentro

HERE = pathlib.Path(__file__).resolve().parent
GAME = HERE.parents[1] / "game" / "assets" / "art" / "structures"
FRAMES = 4


def red(image):
    """How many pixels read as the rag: far more red than green and blue."""
    count = 0
    for y in range(image.height):
        for x in range(image.width):
            r, g, b = image.get(x, y)[:3]
            count += image.alpha(x, y) > 0 and r > 150 and r > 2 * g and r > 2 * b
    return count


class TierraAdentroTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.pictures = {name: paint() for name, paint in tierra_adentro.PICTURES.items()}

    def frames(self, name):
        image = self.pictures[name]
        width = image.width // FRAMES
        return [image.crop(at * width, 0, width, image.height) for at in range(FRAMES)]

    def test_the_same_picture_every_run(self):
        for name, paint in tierra_adentro.PICTURES.items():
            self.assertEqual(png.encode_png(paint()), png.encode_png(self.pictures[name]), name)

    def test_the_sources_and_the_game_hold_what_the_painter_draws(self):
        for name, image in self.pictures.items():
            self.assertEqual(png.read_png(HERE / "fixes" / "structures" / f"{name}.png"), image, f"{name}: run tierra_adentro.py again")
            self.assertEqual(png.read_png(GAME / f"{name}.png"), image, f"{name}: build its sheet again")

    def test_four_different_frames_and_the_rag_in_each(self):
        for name in self.pictures:
            frames = self.frames(name)
            self.assertEqual(len({png.encode_png(frame) for frame in frames}), FRAMES, name)
            for at, frame in enumerate(frames):
                self.assertGreater(red(frame), 15, f"{name}, frame {at}")
                self.assertTrue(any(frame.alpha(x, y) for x in range(frame.width) for y in range(frame.height - 4, frame.height)), f"{name}, frame {at}")


if __name__ == "__main__":
    unittest.main()
