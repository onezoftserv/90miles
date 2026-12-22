"""The phone's icon and first picture (la-cara-del-telefono): the files in the repository, and what a phone cuts."""
import pathlib
import re
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import check  # noqa: E402
import palette  # noqa: E402
import phone_icon  # noqa: E402
import png  # noqa: E402

PRESETS = phone_icon.ROOT / "game/export_presets.cfg"
PROJECT = phone_icon.ROOT / "game/project.godot"
# Of the 108 units of an adaptive icon a phone shows 72 at most, and 66 whatever its shape.
SHOWN, SAFE = 72, 66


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

    def test_the_sail_the_sun_and_the_people_are_inside_every_shape(self):
        whole = {(x, y) for y in range(phone_icon.SIDE) for x in range(phone_icon.SIDE) if self.icon.get(x, y) == phone_icon.INK[0]}
        safe = {(x - phone_icon.EDGE, y - phone_icon.EDGE) for x, y, _pixel in middle(self.drawn["icon_fore.png"], SAFE)}
        above_the_deck = {(x, y) for x, y in whole if y < min(phone_icon.DECK) and 12 <= x < 56}
        self.assertGreater(len(above_the_deck), 600)
        self.assertLess(len(above_the_deck - safe), 20)
        sun = [1 for _x, _y, pixel in middle(self.drawn["icon_back.png"], SHOWN) if pixel == phone_icon.SUN]
        all_of_it = [1 for y in range(phone_icon.CANVAS) for x in range(phone_icon.CANVAS)
                     if self.drawn["icon_back.png"].get(x * phone_icon.SCALE, y * phone_icon.SCALE) == phone_icon.SUN]
        self.assertGreater(len(sun), 0.9 * len(all_of_it))

    def test_the_back_has_no_hole_and_nothing_of_the_raft(self):
        back = self.drawn["icon_back.png"]
        for y in range(0, back.height, phone_icon.SCALE):
            for x in range(0, back.width, phone_icon.SCALE):
                pixel = back.get(x, y)
                self.assertEqual(pixel[3], 255)
                self.assertFalse(phone_icon.is_ink(pixel), (x, y))

    def test_the_two_layers_together_are_the_icon(self):
        # But for the light around the yard and around a head, where the drawing leaves the sun out.
        other = []
        for y in range(8, phone_icon.SEA_Y):
            for x in range(4, phone_icon.SIDE - 4):
                at = ((x + phone_icon.EDGE) * phone_icon.SCALE, (y + phone_icon.EDGE) * phone_icon.SCALE)
                fore = self.drawn["icon_fore.png"].get(*at)
                shown = fore if fore[3] else self.drawn["icon_back.png"].get(*at)
                if shown != self.icon.get(x, y):
                    other.append((x, y))
                    self.assertEqual(shown, phone_icon.SUN, (x, y))
        self.assertLess(len(other), 25)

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

    def test_an_icon_of_another_size_is_refused(self):
        with tempfile.TemporaryDirectory() as held:
            path = pathlib.Path(held) / "icon.png"
            png.write_png(path, png.blank(32, 32))
            with self.assertRaises(ValueError):
                phone_icon.read(path)


if __name__ == "__main__":
    unittest.main()
