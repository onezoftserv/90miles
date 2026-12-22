"""Tests for storm.py, the storm's moving art (openspec change el-tiempo-se-ve-venir).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import pathlib
import tempfile
import unittest

import palette
import png
import storm

RAIN = sorted(f"{name}.png" for name in storm.PLANES)


class StormTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.images = storm.build()

    def share(self, name):
        image = self.images[name]
        return sum(1 for a in image.pixels[3::4] if a) / (image.width * image.height)

    def test_the_tracked_files_are_the_scripts_byte_for_byte(self):
        self.assertEqual(storm.main(["--check"]), 0)
        again = storm.build()
        self.assertEqual(sorted(again), sorted(self.images))
        for name, image in again.items():
            self.assertEqual(png.encode_png(image), png.encode_png(self.images[name]), f"{name}: the same run after run")

    def test_a_changed_file_is_told(self):
        with tempfile.TemporaryDirectory() as scratch:
            self.assertEqual(storm.main(["--out", scratch]), 0)
            self.assertEqual(storm.main(["--out", scratch, "--check"]), 0)
            png.write_png(pathlib.Path(scratch) / "rain_far.png", png.blank(4, 4))
            self.assertEqual(storm.main(["--out", scratch, "--check"]), 1)

    def test_only_master_colours_and_whole_pixels(self):
        allowed = palette.load_palette()
        for name, image in self.images.items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), f"{name} at {x},{y}")
                    if pixel[3]:
                        self.assertIn(tuple(pixel[:3]), allowed, f"{name} at {x},{y}")

    def test_the_rain_leaves_the_world_to_be_seen(self):
        light = self.share("rain_far.png")
        heavy = light + self.share("rain_near.png")
        gale = self.share("rain_gale_far.png") + self.share("rain_gale_near.png")
        self.assertLess(self.share("rain_drizzle.png"), light)
        self.assertLessEqual(light, 0.12)
        self.assertLess(light, heavy)
        self.assertLess(heavy, gale)
        # A gust lays its near plane down once more.
        self.assertLessEqual(gale + self.share("rain_gale_near.png"), 0.25)

    def test_a_rain_tile_is_seamless(self):
        """Every streak goes on over the tile's edge: no more streaks end on the seam than inside."""
        for name in RAIN:
            image = self.images[name]
            size = image.width
            across, down = storm.PLANES[name[:-4]].slant
            self.assertEqual(image.width, image.height, name)
            ends = [0] * size
            for y in range(size):
                for x in range(size):
                    if image.alpha(x, y) and not any(image.alpha((x + dx) % size, (y - dy) % size) for dx in range(0, across + 1) for dy in range(0, down + 1) if dx or dy):
                        ends[y] += 1
            self.assertLess(ends[0], 3 + 4 * sum(ends) / size, f"{name}: streaks start on the seam")

    def test_the_three_masks_of_the_edge_fit_with_no_gap_and_no_overlap(self):
        edge = self.images["cloud_edge.png"]
        width, height = storm.EDGE_SIZE
        rim = storm.RIM
        self.assertEqual((edge.width, edge.height), (width * 3 + rim, height))
        for y in range(height):
            for x in range(width + rim):
                ahead = x < width and edge.alpha(x, y) > 0
                on_rim = edge.alpha(width + x, y) > 0
                behind = edge.alpha(width * 2 + rim + x - rim, y) > 0 if x >= rim else False
                self.assertEqual(int(ahead) + int(on_rim) + int(behind), 1, f"at {x},{y}")

    def test_every_frame_of_what_flies_and_burns_has_something_in_it(self):
        for name, cell, frames in (("wind_litter.png", (16, 16), 4), ("rain_splash.png", (7, 5), 3), ("bolt_scorch.png", (12, 8), 4)):
            sheet = self.images[name]
            for top in range(0, sheet.height, cell[1]):
                for frame in range(frames):
                    self.assertFalse(sheet.crop(frame * cell[0], top, *cell).is_empty(), f"{name}: frame {frame} of the row at {top}")


if __name__ == "__main__":
    unittest.main()
