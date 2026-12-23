"""Tests for tools/audio/mix.py (openspec change el-ambiente): every bank sound sits in one tier and
plays within its tolerance, and --apply moves only the ones out of it."""
import array
import math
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

    def test_a_sound_with_more_takes_is_moved_too(self):
        """la-balsa-suena: a list of takes stands between an entry's stream and its volume."""
        _write_wav(self.game / "b2.wav", 0.5)
        bank = BANK.replace('stream = ExtResource("2")\n', 'stream = ExtResource("2")\ntakes = Array[AudioStream]([ExtResource("3")])\n')
        fixed = mix.apply(MIX, bank, self.game)
        self.assertIn("volume_db = -10.0\n", fixed.split('id = &"b"')[1])

    def test_a_sound_in_no_tier_or_two_tiers_is_refused(self):
        lone = {"window_s": 0.05, "tiers": {"t": {"target_db": -16.0, "tolerance_db": 20.0, "ids": ["a"]}}}
        self.assertIn("b is in no tier", mix.measure(lone, BANK, self.game)[1])
        twice = {"window_s": 0.05, "tiers": {"t": {"target_db": 0, "tolerance_db": 1, "ids": ["a"]}, "u": {"target_db": 0, "tolerance_db": 1, "ids": ["a"]}}}
        with self.assertRaises(ValueError):
            mix.tier_of(twice)


class SustainTest(unittest.TestCase):
    """el-volumen: the held loudness and the tier's ceiling on it."""

    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.game = pathlib.Path(self.dir.name)
        _write_wav(self.game / "a.wav", 0.5, seconds=0.05)
        _write_wav(self.game / "b.wav", 0.5, seconds=1.0)

    def tearDown(self):
        self.dir.cleanup()

    def test_a_short_sound_is_held_quieter_than_a_long_one_of_the_same_peak(self):
        self.assertAlmostEqual(mix.loudest_window_db(self.game / "a.wav", 0.05), mix.loudest_window_db(self.game / "b.wav", 0.05), delta=0.05)
        self.assertAlmostEqual(mix.sustain_db(self.game / "b.wav", 0.4), -6.02, delta=0.05)
        # 0.05 s of sound in a 0.4 s window: 1/8 of the energy, 9 dB down.
        self.assertAlmostEqual(mix.sustain_db(self.game / "a.wav", 0.4), -6.02 - 9.03, delta=0.1)

    def test_a_sound_held_above_the_ceiling_is_reported_and_lowered_to_it(self):
        tiers = {"window_s": 0.05, "sustain_window_s": 0.4,
                 "tiers": {"t": {"target_db": -16.0, "tolerance_db": 4.0, "sustain_max_db": -18.0, "ids": ["a", "b"]}}}
        bank = BANK.replace("volume_db = -3.0", "volume_db = -10.0")
        _, problems = mix.measure(tiers, bank, self.game)
        self.assertEqual(len(problems), 1)
        self.assertIn("b (t) holds -16.0", problems[0])
        fixed = mix.apply(tiers, bank, self.game)
        self.assertIn("volume_db = -12.0\n", fixed.split('id = &"b"')[1], "b holds -6.02 in the file: lowered to -12, under -18 in 0.5 dB steps")
        self.assertIn("volume_db = -10.0\n", fixed.split('id = &"b"')[0], "a, short, keeps its level")
        self.assertEqual(mix.measure(tiers, fixed, self.game)[1], [])

    def test_a_tier_with_no_ceiling_lets_a_held_sound_be(self):
        tiers = {"window_s": 0.05, "tiers": {"t": {"target_db": -16.0, "tolerance_db": 4.0, "ids": ["a", "b"]}}}
        bank = BANK.replace("volume_db = -3.0", "volume_db = -10.0")
        self.assertEqual(mix.measure(tiers, bank, self.game)[1], [])


def _write_tone(path, freq, level=0.5, seconds=0.3, rate=22050):
    samples = array.array("h", [int(level * 32767 * math.sin(2 * math.pi * freq * i / rate)) for i in range(int(rate * seconds))])
    with wave.open(str(path), "wb") as handle:
        handle.setnchannels(1)
        handle.setsampwidth(2)
        handle.setframerate(rate)
        handle.writeframes(samples.tobytes())


class SmallSpeakerTest(unittest.TestCase):
    """en-cualquier-bocina: a sound made only of lows is not there on a laptop or a phone."""

    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.game = pathlib.Path(self.dir.name)
        _write_tone(self.game / "a.wav", 60)
        _write_tone(self.game / "b.wav", 1000)

    def tearDown(self):
        self.dir.cleanup()

    def test_a_low_tone_falls_away_and_a_high_one_stays(self):
        for name in ("a.wav", "b.wav"):
            self.assertAlmostEqual(mix.loudest_window_db(self.game / name, 0.05), -9.03, delta=0.1)
        self.assertLess(mix.small_speaker_db(self.game / "a.wav", 0.05, 250), -31.0, "60 Hz: two octaves under, 24 dB down")
        self.assertAlmostEqual(mix.small_speaker_db(self.game / "b.wav", 0.05, 250), -9.03, delta=0.2)

    def test_the_one_it_loses_is_named(self):
        bank = BANK.replace("volume_db = -3.0", "volume_db = -10.0")
        tiers = {**MIX, "small_speaker": {"highpass_hz": 250, "max_loss_db": 9.0}}
        self.assertEqual([row[0] for row in mix.lost_on_a_small_speaker(tiers, bank, self.game)], ["a"])
        self.assertEqual(mix.lost_on_a_small_speaker(MIX, bank, self.game), [], "no rule, nothing asked")


class TrackedMixTest(unittest.TestCase):
    """The tracked bank and files."""

    def test_the_one_shot_tiers_cap_what_a_sound_holds(self):
        tiers = mix.load_mix()["tiers"]
        for name in ("alarm", "cue", "feedback", "soft"):
            self.assertLess(tiers[name]["sustain_max_db"], tiers[name]["target_db"], name)

    def test_every_bank_sound_plays_within_its_tier(self):
        _, problems = mix.measure(mix.load_mix(), mix.BANK.read_text(encoding="utf-8"))
        self.assertEqual(problems, [])

    def test_a_small_speaker_loses_none(self):
        self.assertEqual(mix.lost_on_a_small_speaker(mix.load_mix(), mix.BANK.read_text(encoding="utf-8")), [])


if __name__ == "__main__":
    unittest.main()
