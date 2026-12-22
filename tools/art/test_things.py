"""Tests of things.py (cada-cosa-que-queda): standard library only, no packs, no Godot."""
import contextlib
import io
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import items  # noqa: E402
import palette  # noqa: E402
import png  # noqa: E402
import things  # noqa: E402


class ThingsTest(unittest.TestCase):
    def test_the_sources_are_what_the_painter_paints(self):
        for name, paint in things.pictures().items():
            self.assertEqual(png.read_png(things.OUT / name).pixels, paint().pixels, name)

    def test_every_icon_keeps_the_icons_rules(self):
        colours = palette.load_palette()
        shapes = {}
        for name, layers in things.ICONS.items():
            icon = things.icon(things.laid(*layers))
            self.assertEqual(list(items.icon_problems(icon, name, colours, (0, 0, 0))), [], name)
            shape = bytes(icon.pixels[3::4])
            self.assertNotIn(shape, shapes, f"{name} and {shapes.get(shape)} share a silhouette")
            shapes[shape] = name

    def test_a_short_row_is_refused(self):
        with self.assertRaises(things.RowsError):
            things.grid("k" * 13 + "\n" + "\n".join(["." * 14] * 13))

    def test_one_picture_by_name_and_an_unknown_one(self):
        with tempfile.TemporaryDirectory() as folder, contextlib.redirect_stdout(io.StringIO()), contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(things.main(["rum", "--out", folder]), 0)
            self.assertEqual([path.name for path in pathlib.Path(folder).rglob("*.png")], ["rum.png"])
            self.assertEqual(things.main(["ron", "--out", folder]), 1)


if __name__ == "__main__":
    unittest.main()
