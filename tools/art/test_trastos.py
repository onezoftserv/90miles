"""Tests for trastos.py (los-trastos-de-la-playa): the painter gives the pictures the game holds, the same
each run, closed by their outline, and at their size beside a person of 16x28."""
import pathlib
import unittest

import palette
import png
import trastos

HERE = pathlib.Path(__file__).resolve().parent
GAME = HERE.parents[1] / "game" / "assets" / "art"
PERSON = (16, 28)
# Frames in a row; one for every other picture.
FRAMES = {
    "chest": 2, "rain_catcher": 2, "destilador": 5, "caldero": 4, "buried_cache": 2, "cave_cache": 2, "cofre_capitan": 4,
    "nevera_abierta": 2, "jaba_abierta": 2, "hueco": 2, "rumbo_post": 2, "manual_stand": 5, "board": 3, "domino_box": 2,
    "tendedero": 3, "promise_candle": 2, "rite_flowers": 2, "cama_familia": 2, "nasa": 5,
}


def drawn(image):
    """The width and height of what is drawn."""
    points = [(x, y) for y in range(image.height) for x in range(image.width) if image.alpha(x, y)]
    xs, ys = [x for x, _ in points], [y for _, y in points]
    return max(xs) - min(xs) + 1, max(ys) - min(ys) + 1


class TrastosTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.pictures = {name: paint() for name, paint in trastos.PICTURES.items()}

    def first(self, name):
        image = self.pictures[name]
        return image.crop(0, 0, image.width // FRAMES.get(name, 1), image.height)

    def test_the_same_picture_every_run(self):
        for name, paint in trastos.PICTURES.items():
            self.assertEqual(png.encode_png(paint()), png.encode_png(self.pictures[name]), name)

    def test_the_sources_and_the_game_hold_what_the_painter_draws(self):
        for name, image in self.pictures.items():
            flat = name in trastos.FLAT
            source = png.read_png(HERE / "fixes" / ("terrain" if flat else "structures") / f"{name}.png")
            built = png.read_png(GAME / ("decals" if flat else "structures") / f"{name}.png")
            self.assertEqual(source, image, f"{name}: run trastos.py again")
            self.assertEqual(built, image, f"{name}: build its sheet again")

    def test_a_standing_thing_is_closed_by_a_dark_line_and_a_flat_one_has_none(self):
        dark = set(palette.outline_set()) - {(0, 0, 0)}
        for name in trastos.PICTURES:
            if name in trastos.FLAT:
                continue
            image = self.pictures[name]
            width = image.width // FRAMES.get(name, 1)
            for start in range(0, image.width, width):
                frame = image.crop(start, 0, width, image.height)
                for y in range(frame.height):
                    for x in range(frame.width):
                        if not frame.alpha(x, y):
                            continue
                        beside = ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1))
                        if any(0 <= a < frame.width and 0 <= b < frame.height and not frame.alpha(a, b) for a, b in beside):
                            self.assertIn(tuple(frame.get(x, y)[:3]), dark, f"{name} at {start + x},{y}")

    def test_sizes_beside_a_person(self):
        wide, tall = PERSON
        self.assertGreaterEqual(drawn(self.first("workbench"))[0], 2 * wide, "a bench is two people wide")
        self.assertLess(drawn(self.first("chest"))[1], tall * 0.6, "a chest stays low")
        self.assertGreater(drawn(self.first("refri"))[1], tall, "a fridge is over a person")
        self.assertGreater(drawn(self.first("cama_familia"))[0], tall, "a person fits in the bed")
        self.assertGreater(drawn(self.first("board"))[1], tall, "a board is longer than its rider")
        self.assertGreater(drawn(self.first("tide_mark"))[1], tall, "the tide staff is over a person")
        for name in trastos.PICTURES:
            if name.startswith("sign_"):
                width, height = drawn(self.first(name))
                self.assertGreater(width, wide, f"{name} is wider than a person")
                self.assertGreater(height, tall * 0.6, f"{name} is not lost in the sand")


if __name__ == "__main__":
    unittest.main()
