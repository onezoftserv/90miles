"""The phone's icon and first picture (la-cara-del-telefono): the files in the repository, and what a phone cuts."""
import pathlib
import re
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import app_icon  # noqa: E402
import check  # noqa: E402
import paint  # noqa: E402
import palette  # noqa: E402
import phone_icon  # noqa: E402
import png  # noqa: E402

PRESETS = phone_icon.ROOT / "game/export_presets.cfg"
PROJECT = phone_icon.ROOT / "game/project.godot"
# Of the 108 units of an adaptive icon a phone shows 72 at most, and 66 whatever its shape.
SHOWN, SAFE = 72, 66
SUN = paint.RGBA["y"]


def middle(image, units):
    """The pixels of `image` within the circle of `units` units across, with their unit."""
    half = phone_icon.CANVAS / 2
    for y in range(phone_icon.CANVAS):
        for x in range(phone_icon.CANVAS):
            if (x + 0.5 - half) ** 2 + (y + 0.5 - half) ** 2 <= (units / 2) ** 2:
                yield x, y, image.get(x * phone_icon.SCALE, y * phone_icon.SCALE)


class PhoneIcon(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.icon = phone_icon.read()
        cls.drawn = phone_icon.draw(cls.icon)

    def test_the_files_in_the_repository_are_the_tools(self):
        with tempfile.TemporaryDirectory() as held:
            self.assertEqual(phone_icon.main(["--out", held]), 0)
            for name in self.drawn:
                self.assertEqual((pathlib.Path(held) / name).read_bytes(), (phone_icon.OUT / name).read_bytes(), name)

    def test_the_sail_the_sun_and_the_balsero_are_inside_every_shape(self):
        floats = app_icon.afloat()
        above_the_water = {(x, y) for y in range(app_icon.HORIZON) for x in range(phone_icon.SIDE) if floats.get(x, y)[3]}
        safe = {(x - phone_icon.EDGE, y - phone_icon.EDGE) for x, y, _pixel in middle(self.drawn["icon_fore.png"], SAFE)}
        self.assertGreater(len(above_the_water), 1000)
        self.assertEqual(above_the_water - safe, set())
        sun = [1 for _x, _y, pixel in middle(self.drawn["icon_back.png"], SHOWN) if pixel == SUN]
        self.assertGreater(len(sun), 1000)

    def test_most_of_the_raft_and_the_fin_is_inside_what_a_circle_shows(self):
        floats = app_icon.afloat()
        whole = {(x, y) for y in range(phone_icon.SIDE) for x in range(phone_icon.SIDE) if floats.get(x, y)[3]}
        shown = {(x - phone_icon.EDGE, y - phone_icon.EDGE) for x, y, _pixel in middle(self.drawn["icon_fore.png"], SHOWN)}
        self.assertGreater(len(whole & shown), 0.95 * len(whole))

    def test_the_back_has_no_hole_and_nothing_of_the_raft(self):
        back = self.drawn["icon_back.png"]
        for y in range(0, back.height, phone_icon.SCALE):
            for x in range(0, back.width, phone_icon.SCALE):
                pixel = back.get(x, y)
                self.assertEqual(pixel[3], 255)
                self.assertNotIn(pixel, phone_icon.LINES, (x, y))

    def test_the_two_layers_together_are_the_icon(self):
        for y in range(phone_icon.SIDE):
            for x in range(phone_icon.SIDE):
                if not self.icon.alpha(x, y):
                    continue
                at = ((x + phone_icon.EDGE) * phone_icon.SCALE, (y + phone_icon.EDGE) * phone_icon.SCALE)
                fore = self.drawn["icon_fore.png"].get(*at)
                self.assertEqual(fore if fore[3] else self.drawn["icon_back.png"].get(*at), self.icon.get(x, y), (x, y))

    def test_the_icon_of_one_colour_still_says_ninety(self):
        mono = self.drawn["icon_mono.png"]
        on_the_sail = [mono.alpha((x + phone_icon.EDGE) * phone_icon.SCALE, (y + phone_icon.EDGE) * phone_icon.SCALE)
                       for y in range(16, 28) for x in range(23, 41)]
        self.assertGreater(on_the_sail.count(0), 100)
        self.assertGreater(len(on_the_sail) - on_the_sail.count(0), 40)

    def test_the_first_picture_fits_the_circle_android_shows(self):
        first = self.drawn["first.png"]
        half = first.width / 2
        for y in range(0, first.height, phone_icon.FIRST_SCALE):
            for x in range(0, first.width, phone_icon.FIRST_SCALE):
                if first.get(x, y)[3]:
                    # Android shows the middle two thirds.
                    self.assertLessEqual(((x - half) ** 2 + (y - half) ** 2) ** 0.5, first.width / 3 + phone_icon.FIRST_SCALE)

    def test_every_colour_is_the_games_and_the_folder_says_whose_it_is(self):
        master = set(palette.load_palette())
        for name, image in self.drawn.items():
            found = {image.get(x, y) for y in range(0, image.height, 3) for x in range(0, image.width, 3)}
            self.assertEqual({pixel[3] for pixel in found} - {0, 255}, set(), name)
            self.assertEqual({pixel[:3] for pixel in found if pixel[3]} - master - {phone_icon.WHITE[:3]}, set(), name)
        self.assertEqual(check.check_tree(phone_icon.OUT, licence_only=True), [])
        self.assertTrue((phone_icon.OUT / ".gdignore").is_file())

    def test_the_phone_copy_uses_them(self):
        text = PRESETS.read_text(encoding="utf-8")
        named = re.findall(r'"res://assets/phone/(\w+\.png)"', text)
        self.assertEqual(sorted(named), sorted(self.drawn))
        self.assertIn("splash_screen/disable_godot_boot_splash=true", text)
        clear = re.search(r"default_clear_color=(Color\(.*?\))", PROJECT.read_text(encoding="utf-8")).group(1)
        self.assertIn("screen/background_color=" + clear, text)

    def test_the_stores_icon_is_the_games_with_its_corners_whole(self):
        with tempfile.TemporaryDirectory() as held:
            path = pathlib.Path(held) / "covers" / "play-icon.png"
            self.assertEqual(phone_icon.main(["--store", str(path)]), 0)
            self.assertEqual([found.name for found in path.parent.iterdir()], ["play-icon.png"])
            self.assertLess(path.stat().st_size, 1_000_000)
            icon = png.read_png(path)
        self.assertEqual((icon.width, icon.height), (512, 512))
        cut = 0
        for y in range(phone_icon.SIDE):
            for x in range(phone_icon.SIDE):
                shown = icon.get(x * phone_icon.STORE_SCALE + 4, y * phone_icon.STORE_SCALE + 4)
                self.assertEqual(shown[3], 255)
                if self.icon.get(x, y)[3]:
                    self.assertEqual(shown, self.icon.get(x, y), (x, y))
                else:
                    cut += 1
        self.assertGreater(cut, 0, "the game's own icon has its corners cut")

    def test_an_icon_of_another_size_is_refused(self):
        with tempfile.TemporaryDirectory() as held:
            path = pathlib.Path(held) / "icon.png"
            png.write_png(path, png.blank(32, 32))
            with self.assertRaises(ValueError):
                phone_icon.read(path)


if __name__ == "__main__":
    unittest.main()
