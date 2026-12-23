"""Tests for monte.py, the painter of the things of the wild (los-trastos-del-monte): every picture keeps
the master palette and whole pixels, the tracked sources are what the script draws, and a thing is as big as
it is beside a person of 16x28.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import unittest

import monte
import palette
import png

PERSON = (16, 28)
# frames a sheet holds, for the sheets of more than one
FRAMES = {"car": 5, "comite_post": 2, "pozo_faro": 3, "cantera": 3, "animo_places": 4, "ahogado": 3, "turtle_nest": 2, "crab_nest": 4}


def drawn(image, x0, width):
    """The size of what is drawn of a frame."""
    cells = [(x, y) for y in range(image.height) for x in range(x0, x0 + width) if image.alpha(x, y)]
    xs, ys = [x for x, _ in cells], [y for _, y in cells]
    return max(xs) - min(xs) + 1, max(ys) - min(ys) + 1


class MonteTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.images = {name: paint() for name, (_folder, paint) in monte.THINGS.items()}

    def test_every_pixel_is_whole_and_of_the_master_palette(self):
        allowed = {tuple(c[:3]) for c in palette.load_palette()}
        for name, image in self.images.items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    if pixel[3]:
                        self.assertTrue(pixel[3] == 255 and pixel[:3] in allowed, f"{name} at ({x}, {y})")

    def test_the_tracked_sources_are_what_the_script_draws(self):
        for name, (folder, _paint) in monte.THINGS.items():
            tracked = (monte.OUT / folder / (name + ".png")).read_bytes()
            self.assertEqual(png.encode_png(self.images[name]), tracked, f"{name}: run python -I tools/art/monte.py {name}")

    def test_every_frame_of_a_sheet_draws_something(self):
        for name, count in FRAMES.items():
            image = self.images[name]
            self.assertEqual(image.width % count, 0, name)
            for index in range(count):
                width = image.width // count
                self.assertGreater(drawn(image, index * width, width)[0], 8, f"{name} frame {index}")

    def test_things_are_as_big_as_they_are_beside_a_person(self):
        def size(name):
            image = self.images[name]
            return drawn(image, 0, image.width // FRAMES.get(name, 1))
        long, tall = PERSON[1], PERSON[1]
        self.assertGreater(size("car")[0], 3 * long, "a car is longer than three people lying down")
        self.assertGreater(size("valla")[0], 4 * long, "a billboard is a billboard")
        for name in ("antena", "faro_muerto", "valla"):
            self.assertGreater(size(name)[1], 2.8 * tall, f"{name} stands high over a person")
        for name in ("parada", "planta_electrica", "comite_post", "boda_arco", "cueva_radio", "pozo_faro"):
            self.assertGreater(size(name)[1], 1.7 * tall, f"a person goes under or behind {name}")
        for name in ("cola_lista", "boda_radio"):
            self.assertLess(size(name)[1], 1.4 * tall, f"{name} is a thing to stand by")


if __name__ == "__main__":
    unittest.main()
