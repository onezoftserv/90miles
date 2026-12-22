"""Tests for boats.py (barcos-de-verdad): every picture is painted the same twice, in the palette with
whole pixels and a closed line round every frame; the shipped files are what it paints; and every boat is
as long as the people who ride it need.

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import contextlib
import io
import pathlib
import tempfile
import unittest

import boats
import palette
import png

BLACK = (0, 0, 0)
NAVY = (0x22, 0x20, 0x34)
# Frame cells, as the recipes of creatures.py and structures.py name them.
CELLS = {
    "fishing_boat": (96, 72), "bote_del_68": (96, 72), "wreck": (96, 72), "esquife": (64, 40), "bote_remos": (64, 40), "bote_familia": (88, 56),
    "patrol_boat": (112, 76), "dinghy": (56, 40), "jet_ski": (52, 48), "lancha_lancheros": (96, 48), "cutter": (160, 96), "cutter_us": (160, 96),
    "lancha_turistica": (112, 80), "lancha_de_pasaje": (112, 80), "campo_de_restos": (96, 60), "muelle_pescadores": (128, 54), "muelle_faro": (64, 48),
    "muelle_faro_sur": (40, 68), "avioneta": (96, 48), "paquete_avioneta": (40, 56), "dron": (24, 16),
}
# A person is 16 px wide. How many of them have to fit along each thing people ride.
ABOARD = {"fishing_boat": 3, "patrol_boat": 4, "bote_familia": 3, "esquife": 2, "bote_remos": 2, "dinghy": 2, "jet_ski": 2, "lancha_lancheros": 3, "cutter": 6}
PERSON = 16


def frames(name, image):
    width, height = CELLS[name]
    return [image.crop(x, 0, width, height) for x in range(0, image.width, width)]


def edge_colours(frame):
    found = set()
    for y in range(frame.height):
        for x in range(frame.width):
            if frame.alpha(x, y) and any(
                not (0 <= x + dx < frame.width and 0 <= y + dy < frame.height) or not frame.alpha(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))
            ):
                found.add(frame.get(x, y)[:3])
    return found


class BoatsTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.painted = {path: painter() for path, painter in boats.PICTURES.items()}

    def test_every_picture_has_a_cell_here_and_is_whole_cells(self):
        self.assertEqual({path.split("/")[1] for path in boats.PICTURES}, set(CELLS))
        for path, image in self.painted.items():
            width, height = CELLS[path.split("/")[1]]
            self.assertEqual((image.width % width, image.height), (0, height), path)

    def test_the_same_picture_every_time_and_the_one_that_ships(self):
        with tempfile.TemporaryDirectory() as folder:
            with contextlib.redirect_stdout(io.StringIO()):
                boats.main(["fishing_boat", "muelle_faro", "--out", folder])
            written = sorted(p.relative_to(folder).as_posix() for p in pathlib.Path(folder).rglob("*.png"))
            self.assertEqual(written, ["creatures/fishing_boat.png", "structures/muelle_faro.png"], "only the pictures named")
            for name in written:
                self.assertEqual((pathlib.Path(folder) / name).read_bytes(), (boats.OUT / name).read_bytes(), name)
        for path, image in self.painted.items():
            shipped = png.read_png(boats.OUT / (path + ".png"))
            self.assertEqual((shipped.width, shipped.height), (image.width, image.height), path)
            self.assertTrue(all(shipped.get(x, y) == image.get(x, y) for y in range(image.height) for x in range(image.width)), f"{path}: paint it again")

    def test_whole_pixels_of_the_palette_inside_one_closed_line(self):
        allowed = {tuple(c[:3]) for c in palette.load_palette()}
        for path, image in self.painted.items():
            line = BLACK if path.startswith("creatures/") else NAVY
            for index, frame in enumerate(frames(path.split("/")[1], image)):
                pixels = {frame.get(x, y) for y in range(frame.height) for x in range(frame.width) if frame.alpha(x, y)}
                self.assertTrue(all(p[3] == 255 for p in pixels), f"{path} {index}: whole pixels")
                self.assertTrue({p[:3] for p in pixels} <= allowed, f"{path} {index}: the master palette")
                self.assertEqual(edge_colours(frame), {line}, f"{path} {index}: its line")

    def test_the_people_who_ride_it_fit_along_it(self):
        for name, people in ABOARD.items():
            for index, frame in enumerate(frames(name, self.painted["creatures/" + name])):
                columns = [x for x in range(frame.width) if any(frame.alpha(x, y) for y in range(frame.height))]
                self.assertGreaterEqual(columns[-1] - columns[0] + 1, people * PERSON, f"{name} {index}")

    def test_the_lamps_hold_still_where_the_art_data_puts_them(self):
        lit = ((0xFB, 0xF2, 0x36), (255, 255, 255))
        for frame in frames("patrol_boat", self.painted["creatures/patrol_boat"]):
            self.assertIn(frame.get(*boats.LAUNCH_LAMP)[:3], lit)
        for name in ("cutter", "cutter_us"):
            lamps = [frame.get(*boats.CUTTER_LAMP)[:3] in lit for frame in frames(name, self.painted["creatures/" + name])]
            self.assertEqual(lamps, [False, True, True, True], name)


if __name__ == "__main__":
    unittest.main()
