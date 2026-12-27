"""Tests for tierra_adentro.py (la-que-no-salio): the painter gives the pictures the game holds, the same each
run, four different frames each, every one with its foot on the ground and a pole's top where the look ties its
red rag, which is a sheet of its own: the game moves it with the wind."""
import pathlib
import re
import unittest

import png
import tierra_adentro

HERE = pathlib.Path(__file__).resolve().parent
GAME = HERE.parents[1] / "game" / "assets" / "art" / "structures"
LOOKS = HERE.parents[1] / "game" / "scenes" / "art"
FRAMES = 4
RAG = "trapo"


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

    def frames(self, name, count=FRAMES):
        image = self.pictures[name]
        width = image.width // count
        return [image.crop(at * width, 0, width, image.height) for at in range(count)]

    def test_the_same_picture_every_run(self):
        for name, paint in tierra_adentro.PICTURES.items():
            self.assertEqual(png.encode_png(paint()), png.encode_png(self.pictures[name]), name)

    def test_the_sources_and_the_game_hold_what_the_painter_draws(self):
        for name, image in self.pictures.items():
            self.assertEqual(png.read_png(HERE / "fixes" / "structures" / f"{name}.png"), image, f"{name}: run tierra_adentro.py again")
            self.assertEqual(png.read_png(GAME / f"{name}.png"), image, f"{name}: build its sheet again")

    def test_every_picture_of_the_rag_is_another_and_has_its_knot_round_the_pole(self):
        count = len(tierra_adentro.RAG)
        frames = self.frames(RAG, count)
        self.assertEqual((frames[0].width, frames[0].height), tierra_adentro.RAG_CELL)
        self.assertEqual(len({png.encode_png(frame) for frame in frames}), count)
        middle, top = tierra_adentro.RAG_POLE
        self.assertEqual(middle * 2 + 1, frames[0].width, "the mirror turns it round the pole")
        for at, frame in enumerate(frames):
            self.assertGreater(red(frame), 15, f"rag {at}")
            for x in (middle - 1, middle, middle + 1):
                self.assertTrue(frame.alpha(x, top) and frame.alpha(x, top + 1), f"rag {at}: the knot at {x}")

    def test_four_different_frames_and_a_pole_for_the_rag_in_each(self):
        for name in self.pictures.keys() - {RAG}:
            frames = self.frames(name)
            told = re.search(r"^rags = PackedVector2Array\((.*)\)$", (LOOKS / f"{name}_look.tscn").read_text(), re.M).group(1)
            numbers = [int(number) for number in told.split(",")]
            knots = list(zip(numbers[::2], numbers[1::2]))
            self.assertEqual(len({png.encode_png(frame) for frame in frames}), FRAMES, name)
            for at, frame in enumerate(frames):
                x, y = knots[min(at, len(knots) - 1)]
                self.assertTrue(all(frame.alpha(x + aside, y + 1) for aside in (-1, 0, 1)), f"{name}, frame {at}: a pole under the knot")
                self.assertFalse(frame.alpha(x, y - 2), f"{name}, frame {at}: the knot is at its top")
                self.assertTrue(any(frame.alpha(x, y) for x in range(frame.width) for y in range(frame.height - 4, frame.height)), f"{name}, frame {at}")


if __name__ == "__main__":
    unittest.main()
