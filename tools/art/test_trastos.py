"""Tests for trastos.py (los-trastos-de-la-playa): the painter gives the pictures the game holds, the same
each run, closed by their outline, and at their size beside a person of 16x28."""
import json
import pathlib
import unittest

import palette
import png
import trastos

HERE = pathlib.Path(__file__).resolve().parent
GAME = HERE.parents[1] / "game" / "assets" / "art"
PERSON = (16, 28)
# a-la-vista: what is read where it lies: a page under a stone and a plank.
LYING = ("sign_papel", "sign_tabla")
# Frames in a row; one for every other picture.
FRAMES = {
    "chest": 2, "rain_catcher": 4, "destilador": 5, "caldero": 4, "buried_cache": 2, "cave_cache": 2, "cofre_capitan": 4,
    "nevera_abierta": 2, "jaba_abierta": 2, "hueco": 2, "rumbo_post": 2, "manual_stand": 5, "board": 3, "domino_box": 2,
    "tendedero": 3, "promise_candle": 2, "rite_flowers": 2, "cama_familia": 2, "nasa": 5, "pry_plate": 5,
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
            if name in trastos.FLAT + trastos.NETS + ("cama_tapa",):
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

    def test_a_net_is_open_cord_and_its_recipe_says_so(self):
        cord = {trastos.paint.RGBA[key][:3] for key in trastos.CORD + "n"}
        sheets = {s.get("out"): s for s in json.loads((HERE / "structure_sheets.json").read_text(encoding="utf-8"))["sheets"]}
        for name in trastos.NETS:
            image = self.pictures[name]
            solid = [image.get(x, y)[:3] for y in range(image.height) for x in range(image.width) if image.alpha(x, y)]
            self.assertLessEqual(set(solid), cord, name)
            wide, high = drawn(image)
            self.assertLess(len(solid), wide * high * 0.5, f"{name}: what it caught shows through it")
            self.assertEqual(sheets[f"structures/{name}.png"]["loose"], [{"rows": [0, image.height - 1], "colours": [trastos.paint.KEYS[k] for k in trastos.CORD]}])

    def test_the_familys_bed_is_slept_in_by_nobody_in_particular(self):
        """mijo-y-mija: the pillow is bare (the game lays the sleeper's own head on it), and the cover is the
        bed's own blanket and net, pixel for pixel."""
        bed, cover = self.pictures["cama_familia"], self.pictures["cama_tapa"]
        slept = bed.crop(44, 0, 44, 40)
        for key in "234":
            self.assertNotIn(trastos.paint.RGBA[key][:3], [slept.get(x, y)[:3] for y in range(10, 28) for x in range(7, 17)], "no face is painted")
        over = [(x, y) for y in range(40) for x in range(44) if cover.alpha(x, y)]
        self.assertGreater(len(over), 150)
        knot = [(x, y) for y in range(2, 6) for x in range(18, 26)]
        for x, y in over:
            if (x, y) not in knot:
                self.assertEqual(cover.get(x, y), slept.get(x, y), f"{x},{y}")

    def test_a_hole_is_dark_and_flat_and_the_two_holes_differ(self):
        dark = {trastos.paint.RGBA[key][:3] for key in "np"}
        for name, frame in (("hueco", 0), ("buried_cache", 1)):
            sheet = self.pictures[name]
            hole = sheet.crop(frame * sheet.width // 2, 0, sheet.width // 2, sheet.height)
            pixels = [hole.get(x, y)[:3] for y in range(hole.height) for x in range(hole.width) if hole.alpha(x, y)]
            self.assertGreater(sum(p in dark for p in pixels), len(pixels) * 0.3, f"{name}: the dark is its biggest shape")
        pit, cache = self.pictures["hueco"], self.pictures["buried_cache"]
        red = trastos.paint.RGBA["R"][:3]
        self.assertNotIn(red, [pit.get(x, y)[:3] for y in range(pit.height) for x in range(pit.width // 2)])
        self.assertIn(red, [cache.get(x, y)[:3] for y in range(cache.height) for x in range(cache.width // 2, cache.width)], "the rag lies by the emptied one")

    def test_a_dark_part_at_the_edge_keeps_its_line(self):
        image = trastos.canvas(5, 5)
        trastos.rect(image, 1, 1, 3, 1, "B")
        trastos.rect(image, 1, 2, 3, 2, "p")
        trastos.outline(image, "p")
        for x, y in ((0, 2), (0, 3), (4, 2), (4, 3), (2, 4)):
            self.assertTrue(image.alpha(x, y), f"no line at {x},{y}")
        thing = trastos.canvas(7, 7)
        trastos.lay(thing, ("R",), 3, 3, "p")
        trastos.outline(thing, "p")
        self.assertEqual(drawn(thing), (3, 3), "a line that is there already gets no second one")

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
                if name in LYING:
                    self.assertGreaterEqual(height, 12, f"{name} is big enough to be seen")
                    self.assertLess(height, 24, f"{name} lies on the ground and hides nothing")
                    continue
                self.assertGreater(height, tall * 0.6, f"{name} is not lost in the sand")


if __name__ == "__main__":
    unittest.main()
