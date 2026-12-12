"""Tests for tools/audio/mix.py (openspec change el-ambiente): every bank sound sits in one tier and
plays within its tolerance, and --apply moves only the ones out of it."""
import array
import pathlib
import sys
import tempfile
import unittest
import wave

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import mix  # noqa: E402


def _write_wav(path, level, seconds=0.2, rate=22050):
    samples = array.array("h", [int(level * 32767) if (i // 20) % 2 else -int(level * 32767) for i in range(int(rate * seconds))])
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(rate)
        handle.writeframes(samples.tobytes())


BANK = '''[ext_resource type="AudioStream" path="res://a.wav" id="1"]
[ext_resource type="AudioStream" path="res://b.wav" id="2"]

[sub_resource type="Resource" id="Resource_a"]
id = &"a"
stream = ExtResource("1")
bus = 0
volume_db = -10.0

[sub_resource type="Resource" id="Resource_b"]
id = &"b"
stream = ExtResource("2")
bus = 0
volume_db = -3.0
'''
MIX = {"window_s": 0.05, "tiers": {"t": {"target_db": -16.0, "tolerance_db": 1.0, "ids": ["a", "b"]}}}


class MixTest(unittest.TestCase):
    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.game = pathlib.Path(self.dir.name)
        _write_wav(self.game / "a.wav", 0.5)
        _write_wav(self.game / "b.wav", 0.5)

    def tearDown(self):
        self.dir.cleanup()

    def test_a_full_scale_square_window_reads_its_level(self):
        self.assertAlmostEqual(mix.loudest_window_db(self.game / "a.wav", 0.05), -6.02, delta=0.05)

    def test_out_of_tolerance_is_reported_and_applied_to_the_target(self):
        rows, problems = mix.measure(MIX, BANK, self.game)
        self.assertEqual(len(problems), 1)
        self.assertIn("b (t)", problems[0])
        fixed = mix.apply(MIX, BANK, self.game)
        self.assertIn("volume_db = -10.0", fixed, "a was within tolerance and keeps its level")
        self.assertIn("volume_db = -10.0\n", fixed.split('id = &"b"')[1], "b moves to -16 - (-6)")
        self.assertEqual(mix.measure(MIX, fixed, self.game)[1], [])

    def test_a_sound_in_no_tier_or_two_tiers_is_refused(self):
        lone = {"window_s": 0.05, "tiers": {"t": {"target_db": -16.0, "tolerance_db": 20.0, "ids": ["a"]}}}
        self.assertIn("b is in no tier", mix.measure(lone, BANK, self.game)[1])
        twice = {"window_s": 0.05, "tiers": {"t": {"target_db": 0, "tolerance_db": 1, "ids": ["a"]}, "u": {"target_db": 0, "tolerance_db": 1, "ids": ["a"]}}}
        with self.assertRaises(ValueError):
            mix.tier_of(twice)


class TrackedMixTest(unittest.TestCase):
    """The tracked bank and files."""

    def test_every_bank_sound_plays_within_its_tier(self):
        _, problems = mix.measure(mix.load_mix(), mix.BANK.read_text(encoding="utf-8"))
        self.assertEqual(problems, [])


if __name__ == "__main__":
    unittest.main()
