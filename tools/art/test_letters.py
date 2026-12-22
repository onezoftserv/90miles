"""Tests for letters.py, the game's own pixel fonts (openspec change letra-propia).

Run: python -I -m unittest discover -s tools/art -p "test_*.py"
"""
import io
import pathlib
import struct
import tempfile
import unittest
from contextlib import redirect_stderr, redirect_stdout

import letters

FONTS = pathlib.Path(__file__).resolve().parents[2] / "game" / "assets" / "fonts"
SPANISH = "ñÑáéíóúüÁÉÍÓÚÜ¿¡"


def tables(data):
    count = struct.unpack(">H", data[4:6])[0]
    found = {}
    for i in range(count):
        tag, _, offset, length = struct.unpack(">4sIII", data[12 + 16 * i:28 + 16 * i])
        found[tag.decode("ascii")] = data[offset:offset + length]
    return found


class Drawn(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.faces = {face.key: (face, *built) for face, built in letters.build(letters.DEFAULT_LETTERS)}

    def test_the_fonts_in_the_game_are_what_the_letters_make(self):
        for face, order, glyphs, caps in self.faces.values():
            made = letters.to_ttf(face, order, glyphs, caps)
            path = FONTS / f"{face.name.replace(' ', '')}.ttf"
            self.assertEqual(made, path.read_bytes(), f"{path.name}: run python3 -I tools/art/letters.py")

    def test_both_faces_draw_the_same_letters_and_all_of_spanish(self):
        small, big = (set(self.faces[key][2]) for key in ("chica", "grande"))
        for letter in SPANISH + "abcxyzABCXYZ0123456789.,;:!?'\"()[]+-/%&":
            self.assertIn(letter, small)
            self.assertIn(letter, big)

    def test_no_two_letters_look_the_same(self):
        told_apart = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789" + SPANISH
        for face, _, glyphs, _ in self.faces.values():
            seen = {}
            for letter in told_apart:
                shape = frozenset(glyphs[letter].pixels())
                self.assertNotIn(shape, seen, f"{face.name}: {letter} looks like {seen.get(shape)}")
                seen[shape] = letter

    def test_digits_are_all_as_wide(self):
        for face, _, glyphs, _ in self.faces.values():
            self.assertEqual(len({glyphs[digit].advance for digit in "0123456789"}), 1, face.name)

    def test_a_key_is_one_plate_with_its_name_cut_out(self):
        face, _, glyphs, caps = self.faces["chica"]
        cap = letters.key_cap(glyphs, face, "E").pixels()
        across = [x for x, _ in cap]
        up = [y for _, y in cap]
        whole = (max(across) - min(across) + 1) * (max(up) - min(up) + 1)
        self.assertLess(len(cap), whole, "the name is cut out of it")
        self.assertGreater(len(cap), whole // 2, "and it is a plate")
        self.assertGreater(len(caps), 100)

    def test_every_table_a_font_needs_is_there(self):
        for face, order, glyphs, caps in self.faces.values():
            found = tables(letters.to_ttf(face, order, glyphs, caps))
            for tag in ("cmap", "glyf", "head", "hhea", "hmtx", "loca", "maxp", "name", "post", "OS/2", "GSUB"):
                self.assertIn(tag, found, face.name)


class Reading(unittest.TestCase):
    def read(self, text):
        with tempfile.TemporaryDirectory() as folder:
            path = pathlib.Path(folder) / "x.txt"
            path.write_text(text, encoding="utf-8")
            return letters.read(path)

    def test_a_block(self):
        glyph = self.read("= g drop=1\n##\n.#\n#.\n")["g"]
        self.assertEqual(glyph.advance, 3)
        self.assertEqual(glyph.pixels(), {(0, 1), (1, 1), (1, 0), (0, -1)})

    def test_what_it_refuses(self):
        for text, why in (
            ("= ab\n#\n", "one letter"), ("= a\n#\n##\n", "as wide"), ("= a\n= b\n#\n", "no rows"),
            ("#\n", "before any letter"), ("= a\n#\n= a\n#\n", "twice"), ("= a tall=2\n#\n", "drop="), ("= a\n#x\n", "cannot read"),
        ):
            with self.assertRaisesRegex(letters.LettersError, why):
                self.read(text)

    def test_the_command_says_what_is_wrong(self):
        with tempfile.TemporaryDirectory() as folder, redirect_stderr(io.StringIO()) as said, redirect_stdout(io.StringIO()):
            self.assertEqual(letters.main(["--letters", folder, "--out", folder]), 1)
        self.assertIn("letters:", said.getvalue())


if __name__ == "__main__":
    unittest.main()
