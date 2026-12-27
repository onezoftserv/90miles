"""Tests for small_life.py, the small living things of an island (openspec change la-tierra-viva).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import pathlib
import tempfile
import unittest

import palette
import png
import small_life

# Each picture: a frame's width and height, frames a row, rows.
FRAMES = {
    "gull_peck.png": (16, 16, 2, 1),
    "butterfly.png": (5, 5, 3, 2),
    "dragonfly.png": (7, 5, 2, 1),
    "passing_bird.png": (9, 7, 3, 1),
    "foot_ring.png": (14, 5, 4, 2),
    "mud_bubble.png": (5, 3, 3, 1),
    "item_sparkle.png": (5, 5, 3, 1),
    "cloud_shadow.png": (160, 80, 3, 1),
}


class SmallLifeTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.images = small_life.build()

    def test_the_tracked_files_are_the_scripts_byte_for_byte(self):
        self.assertEqual(small_life.main(["--check"]), 0)
        for name, image in small_life.build().items():
            self.assertEqual(png.encode_png(image), png.encode_png(self.images[name]), f"{name}: the same run after run")

    def test_a_changed_file_is_told(self):
        with tempfile.TemporaryDirectory() as scratch:
            self.assertEqual(small_life.main(["--out", scratch]), 0)
            self.assertEqual(small_life.main(["--out", scratch, "--check"]), 0)
            png.write_png(pathlib.Path(scratch) / "butterfly.png", png.blank(4, 4))
            self.assertEqual(small_life.main(["--out", scratch, "--check"]), 1)

    def test_only_master_colours_and_whole_pixels(self):
        allowed = palette.load_palette()
        for name, image in self.images.items():
            for y in range(image.height):
                for x in range(image.width):
                    pixel = image.get(x, y)
                    self.assertIn(pixel[3], (0, 255), f"{name} at {x},{y}")
                    if pixel[3]:
                        self.assertIn(tuple(pixel[:3]), allowed, f"{name} at {x},{y}")

    def test_every_picture_has_its_frames_and_no_animation_is_over_budget(self):
        self.assertEqual(sorted(self.images), sorted(FRAMES))
        for name, (width, height, frames, rows) in FRAMES.items():
            image = self.images[name]
            self.assertEqual((image.width, image.height), (width * frames, height * rows), name)
            self.assertLessEqual(frames, 6, name)

    def test_nothing_small_is_the_size_of_an_item(self):
        # An item's icon is 16x16; a thing nobody can take is never half of it.
        for name in ("butterfly.png", "dragonfly.png", "passing_bird.png", "mud_bubble.png", "item_sparkle.png"):
            width, height, _frames, _rows = FRAMES[name]
            self.assertLessEqual(width * height, 64, name)

    def test_a_clouds_shadow_is_whole_and_ends_in_a_hard_edge(self):
        image = self.images["cloud_shadow.png"]
        for cloud in range(3):
            left = cloud * 160
            inked = sum(1 for y in range(80) for x in range(160) if image.get(left + x, y)[3])
            self.assertGreater(inked, 2500, "it is a cloud")
            self.assertLess(inked, 160 * 80 * 0.7, "and not a roof")
            edge = [image.get(left + x, y)[3] for y in (0, 79) for x in range(160)] + [image.get(left + x, y)[3] for x in (0, 159) for y in range(80)]
            self.assertEqual(max(edge), 0, "it never touches its cell's edge, so none is cut off")
            for y in range(80):
                row = [image.get(left + x, y)[3] > 0 for x in range(160)]
                turns = sum(1 for a, b in zip(row, row[1:]) if a != b)
                self.assertLessEqual(turns, 8, "its edge is a line, never a grain (ART_RULES: no dithering)")


if __name__ == "__main__":
    unittest.main()
