"""Tests for habla.py, what the game's people talk with (openspec change la-habladera). They stand in for ears
and for the synthesiser CI does not have: the recipe is well formed, the lock says that each file is its render,
and the files themselves are short, clean, as loud as each other and told apart. Standard library only.

Run: python -I -m unittest discover -s tools/audio -p "test_*.py"
"""
import array
import copy
import math
import pathlib
import sys
import tempfile
import unittest
import wave

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import habla  # noqa: E402


def samples_of(path):
    with wave.open(str(path)) as handle:
        assert handle.getnchannels() == 1 and handle.getsampwidth() == 2 and handle.getframerate() == habla.RATE
        return array.array("h", handle.readframes(handle.getnframes()))


def loudest_db(samples, window_s=0.05):
    size = int(habla.RATE * window_s)
    total, best = 0, 0
    for i, x in enumerate(samples):
        total += x * x - (samples[i - size] ** 2 if i >= size else 0)
        best = max(best, total)
    return 20.0 * math.log10(math.sqrt(best / size) / 32768.0)


def turns(samples):
    """How often the wave crosses zero a second: a rough ear for how bright it is."""
    return sum(1 for a, b in zip(samples, samples[1:]) if (a < 0) != (b < 0)) * habla.RATE / len(samples)


class RecipeTest(unittest.TestCase):
    def setUp(self):
        self.recipe = habla.load()

    def test_it_is_well_formed(self):
        self.assertEqual(habla.problems(self.recipe), [])
        self.assertEqual(len(self.recipe["voices"]), 12)
        for voice in self.recipe["voices"]:
            self.assertTrue(voice["about"], voice["id"])

    def test_what_is_wrong_is_named(self):
        bad = copy.deepcopy(self.recipe)
        bad["voices"][0]["hz"] = 5000.0
        bad["voices"][1]["id"] = bad["voices"][2]["id"]
        bad["voices"][3]["long_s"] = 1.0
        del bad["voices"][4]["mouth"]
        self.assertEqual(len(habla.problems(bad)), 4)


class LockTest(unittest.TestCase):
    def setUp(self):
        self.recipe = habla.load()

    def test_every_file_is_its_recipes_render(self):
        self.assertEqual(habla.check(self.recipe, habla.load_lock()), [])

    def test_no_stray_files(self):
        named = {habla.file_name(v["id"], x) for v in self.recipe["voices"] for x in habla.VOWELS}
        self.assertEqual({p.name for p in habla.OUT.glob("*.wav")}, named)

    def test_a_changed_recipe_and_a_missing_file_are_stale(self):
        changed = copy.deepcopy(self.recipe)
        changed["voices"][0]["breath"] += 0.01
        self.assertEqual([vid for vid, _ in habla.check(changed, habla.load_lock())], [changed["voices"][0]["id"]])
        with tempfile.TemporaryDirectory() as empty:
            self.assertEqual(len(habla.check(self.recipe, habla.load_lock(), empty)), 12)


class SyllableTest(unittest.TestCase):
    def test_each_is_short_clean_and_as_loud_as_the_rest(self):
        for path in sorted(habla.OUT.glob("*.wav")):
            samples = samples_of(path)
            self.assertTrue(0.09 <= len(samples) / habla.RATE <= 0.25, path.name)
            self.assertLessEqual(max(abs(x) for x in samples), int(habla.PEAK * 32768), path.name)
            self.assertLess(abs(samples[0]), 330, f"{path.name} starts with a click")
            self.assertLess(abs(samples[-1]), 330, f"{path.name} ends with a click")
            self.assertAlmostEqual(loudest_db(samples), habla.LEVEL_DB, delta=1.0, msg=path.name)

    def test_an_i_is_brighter_than_a_u_on_every_instrument(self):
        for voice in habla.load()["voices"]:
            bright = turns(samples_of(habla.OUT / habla.file_name(voice["id"], "i")))
            dark = turns(samples_of(habla.OUT / habla.file_name(voice["id"], "u")))
            self.assertGreater(bright, dark, voice["id"])


if __name__ == "__main__":
    unittest.main()
