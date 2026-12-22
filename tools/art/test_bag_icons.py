"""Tests of bag_icons.py (cada-cosa-de-la-bolsa). Run: python3 -I tools/art/test_bag_icons.py"""
import pathlib
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import bag_icons  # noqa: E402
import items  # noqa: E402
import paint  # noqa: E402
import palette  # noqa: E402

BLACK = paint.RGBA["k"][:3]


class BagIconTests(unittest.TestCase):
    def test_the_tracked_files_are_what_the_script_draws(self):
        self.assertEqual(bag_icons.main(["--check"]), 0)

    def test_items_py_builds_the_same_picture_from_each_source(self):
        recipe = {entry["id"]: entry for entry in items.load_recipe()["icons"]}
        colours, keys = palette.load_palette(), palette.key_ramp()
        for name in bag_icons.DRAWINGS:
            self.assertIn("hand", recipe[name], f"{name} is a whole hand source")
            built = items.build_icon(recipe[name], None, items.DEFAULT_FIXES, colours, BLACK, keys)
            self.assertEqual(built.pixels, bag_icons.icon(name).pixels, name)

    def test_a_thing_stands_on_the_line_and_a_low_one_a_row_higher(self):
        for name, rows in bag_icons.DRAWINGS.items():
            foot = items.opaque_box(bag_icons.icon(name))[3]
            self.assertEqual(foot, (bag_icons.LOW_FOOT if len(rows) <= bag_icons.LOW else bag_icons.FOOT) + 1, name)

    def test_a_line_drawn_in_the_clear_stays_one_pixel(self):
        steam = [(x, y) for y in range(4) for x in range(16) if bag_icons.icon("agua_hervida").alpha(x, y)]
        self.assertEqual(len(steam), 8, "two wisps of four pixels, with no outline round them")
        for x, y in steam:
            sides = [(x + dx, y + dy) for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))]
            self.assertTrue(any(side in steam for side in sides), f"{x},{y} hangs on to its wisp by a side")

    def test_uneven_rows_and_a_second_drawing_are_refused(self):
        with self.assertRaises(ValueError):
            bag_icons.draw("crooked", "rr\nr")
        with self.assertRaises(ValueError):
            bag_icons.draw("coco", "rr\nrr")
        self.assertNotIn("crooked", bag_icons.DRAWINGS)

    def test_the_rules_refuse_a_twin_and_a_picture_mostly_outline(self):
        coco, thin = bag_icons.icon("coco"), paint.canvas(16, 16)
        paint.stamp(thin, ["kkk", "krk", "kkk"], 6, 6)
        problems = bag_icons.problems_in({"coco": coco, "twin": coco, "thin": thin})
        self.assertEqual(problems, ["thin: more than half of it is outline", "coco and twin share one silhouette"])
        self.assertEqual(bag_icons.problems_in({name: bag_icons.icon(name) for name in bag_icons.DRAWINGS}), [])


if __name__ == "__main__":
    unittest.main()
