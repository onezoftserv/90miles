"""tools/art/carriers.py: the build is byte-stable, every sheet passes the art rules, and the
committed sheets and SpriteFrames are what the script writes (art-carriers)."""
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import carriers  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402


class CarriersTest(unittest.TestCase):
    def test_two_builds_are_the_same_bytes(self):
        first = {path: png.encode_png(image) for path, image in carriers.build().items()}
        second = {path: png.encode_png(image) for path, image in carriers.build().items()}
        self.assertEqual(first, second)

    def test_every_sheet_is_in_the_palette_with_whole_alpha(self):
        colours = {tuple(c[:3]) for c in palette.load_palette()}
        for path, image in carriers.build().items():
            for i in range(0, len(image.pixels), 4):
                self.assertIn(image.pixels[i + 3], (0, 255), path)
            self.assertLessEqual(image.colours(), colours, path)

    def test_the_committed_files_match_the_script(self):
        with tempfile.TemporaryDirectory() as out:
            carriers.main(["--out", out])
            for path in list(carriers.SHEETS) + list(carriers.FRAMES):
                made = (pathlib.Path(out) / path).read_bytes()
                committed = (palette.ART / path).read_bytes()
                self.assertEqual(made, committed, f"{path}: run tools/art/carriers.py")

    def test_frame_regions_stay_inside_their_sheets(self):
        for path, (sheet_path, cell, columns, animations) in carriers.FRAMES.items():
            image = carriers.build()[sheet_path]
            for _, indices in animations.values():
                for index in indices:
                    self.assertLessEqual((index % columns + 1) * cell[0], image.width, path)
                    self.assertLessEqual((index // columns + 1) * cell[1], image.height, path)


if __name__ == "__main__":
    unittest.main()
