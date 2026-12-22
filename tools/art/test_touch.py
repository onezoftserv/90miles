"""The touch buttons' pictures (con-los-dedos): the recipe, the font and the files in the repository."""
import json
import pathlib
import re
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))
import touch  # noqa: E402

NAMES = touch.HERE.parents[1] / "game/scripts/phone/touch_names.gd"


class Touch(unittest.TestCase):
    def test_the_files_in_the_repository_are_the_tools(self):
        with tempfile.TemporaryDirectory() as held:
            out = pathlib.Path(held)
            self.assertEqual(touch.main(["--out", held]), 0)
            for name in ("art/touch/touch_icons.png", "fonts/touch_symbols.png", "fonts/touch_symbols.fnt", "fonts/touch_symbols_large.png", "fonts/touch_symbols_large.fnt"):
                self.assertEqual((out / name).read_bytes(), (touch.OUT / name).read_bytes(), name)

    def test_the_game_names_them_in_the_recipes_order(self):
        text = NAMES.read_text(encoding="utf-8")
        block = text[text.index("const PICTURES"):text.index("const ACTIONS")]
        self.assertEqual(re.findall(r'&"(\w+)"', block), [name for name, *_rows in touch.read()])

    def test_every_small_picture_is_its_own(self):
        for size in (1, 2, 3):
            drawn = ["".join(icon[size]) for icon in touch.read()]
            self.assertEqual(len(set(drawn)), len(drawn))

    def test_a_picture_of_another_size_is_refused(self):
        recipe = json.loads(touch.RECIPE.read_text(encoding="utf-8"))
        recipe["icons"][0]["small"].pop()
        with tempfile.TemporaryDirectory() as held:
            path = pathlib.Path(held) / "icons.json"
            path.write_text(json.dumps(recipe), encoding="utf-8")
            with self.assertRaises(touch.RecipeError):
                touch.read(path)


if __name__ == "__main__":
    unittest.main()
