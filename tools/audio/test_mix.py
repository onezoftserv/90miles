"""Tests for tools/audio/mix.py (openspec change el-ambiente): every bank sound sits in one tier and
plays within its tolerance, and --apply moves only the ones out of it."""
import array
import contextlib
import io
import json
import math
import pathlib
import re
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


BANK = '''[sub_resource type="Resource" id="Resource_a"]
id = &"a"
file = "res://a.wav"
bus = 0
volume_db = -10.0

[sub_resource type="Resource" id="Resource_b"]
id = &"b"
file = "res://b.wav"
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
        """la-balsa-suena: a list of takes stands between an entry's file and its volume."""
        _write_wav(self.game / "b2.wav", 0.5)
        # 2026-12-23, change que-no-canse: the takes are read out of the bank, so the one named here is there too.
        bank = BANK.replace('file = "res://b.wav"\n', 'file = "res://b.wav"\ntake_files = PackedStringArray("res://b2.wav")\n')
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


def _with_takes(sid, *names):
    """BANK, with these files as `sid`'s other takes."""
    listed = ", ".join(f'"res://{name}"' for name in names)
    head, tail = BANK.split(f'id = &"{sid}"\n')
    file, rest = tail.split("\n", 1)
    return f'{head}id = &"{sid}"\n{file}\ntake_files = PackedStringArray({listed})\n{rest}'


class AllTheTimeTest(unittest.TestCase):
    """que-no-canse: what is heard hundreds of times a run has little hiss, in every take."""

    RULE = {"over_hz": 4000, "max_share": 0.3, "takes": 4, "ids": ["a"]}

    def setUp(self):
        self.dir = tempfile.TemporaryDirectory()
        self.game = pathlib.Path(self.dir.name)

    def tearDown(self):
        self.dir.cleanup()

    def named(self, rule=RULE, bank=BANK):
        return [row[:2] for row in mix.too_sharp({**MIX, "all_the_time": rule}, bank, self.game)]

    def test_the_share_is_what_is_over_the_line(self):
        _write_tone(self.game / "low.wav", 500)
        _write_tone(self.game / "high.wav", 9000)
        self.assertLess(mix.share_over(self.game / "low.wav", 4000), 0.01)
        self.assertGreater(mix.share_over(self.game / "high.wav", 4000), 0.9)

    def test_a_sound_of_the_list_is_named_and_another_is_not(self):
        for name in ("a.wav", "b.wav"):
            _write_tone(self.game / name, 7000)
        self.assertEqual(self.named(), [("a", "a.wav")], "b may be as sharp as it likes: it is not heard all the time")
        self.assertEqual(mix.too_sharp(MIX, BANK, self.game), [], "no rule, nothing asked")

    def test_one_sharp_take_is_enough(self):
        bank = _with_takes("a", "a_2.wav", "a_3.wav")
        for name in ("a.wav", "a_2.wav", "a_3.wav", "b.wav"):
            _write_tone(self.game / name, 500)
        self.assertEqual(self.named(bank=bank), [])
        _write_tone(self.game / "a_3.wav", 7000)
        self.assertEqual(self.named(bank=bank), [("a", "a_3.wav")])

    def test_a_sound_with_that_many_takes_is_heard_all_the_time(self):
        _write_tone(self.game / "a.wav", 500)
        for name in ("b.wav", "b_2.wav", "b_3.wav", "b_4.wav"):
            _write_tone(self.game / name, 7000)
        self.assertEqual(self.named(bank=_with_takes("b", "b_2.wav", "b_3.wav")), [], "three takes, and not on the list")
        self.assertEqual([row[0] for row in self.named(bank=_with_takes("b", "b_2.wav", "b_3.wav", "b_4.wav"))], ["b"])

    def test_the_takes_are_the_banks_whatever_their_files_are_called(self):
        """An instrument people talk with has a file a vowel, habla_x_a.wav to habla_x_u.wav."""
        vowels = ["b_e.wav", "b_i.wav", "b_o.wav"]
        for name in ("a.wav", "b.wav", *vowels):
            _write_tone(self.game / name, 500)
        self.assertEqual(self.named(bank=_with_takes("b", *vowels)), [])
        _write_tone(self.game / "b_o.wav", 7000)
        self.assertEqual(self.named(bank=_with_takes("b", *vowels)), [("b", "b_o.wav")])

    def test_a_sound_played_higher_is_measured_as_high_as_it_goes(self):
        _write_tone(self.game / "a.wav", 2500)
        _write_tone(self.game / "b.wav", 500)
        self.assertEqual(self.named(), [], "as the file is")
        self.assertEqual(self.named({**self.RULE, "raised": {"a": 12}}), [("a", "a.wav")], "an octave up it is at 5000")

    def checked(self):
        """What `mix.py --check` answers and says of a game folder with this bank."""
        (self.game / "resources").mkdir(exist_ok=True)
        (self.game / "resources" / "sound_bank.tres").write_text(_with_takes("a", "a_2.wav", "a_3.wav", "a_4.wav"), encoding="utf-8")
        tiers = {"t": {"target_db": -16.0, "tolerance_db": 20.0, "ids": ["a", "b"]}}
        (self.game / "mix.json").write_text(json.dumps({**MIX, "tiers": tiers, "all_the_time": {**self.RULE, "ids": []}}), encoding="utf-8")
        said = io.StringIO()
        with contextlib.redirect_stderr(said):
            code = mix.main(["--check"], self.game, self.game / "mix.json")
        return code, said.getvalue()

    def test_the_check_fails_and_names_the_sound_and_the_take(self):
        for name in ("a.wav", "a_2.wav", "a_3.wav", "a_4.wav", "b.wav"):
            _write_tone(self.game / name, 500)
        self.assertEqual(self.checked(), (0, ""))
        _write_tone(self.game / "a_3.wav", 7000)
        code, said = self.checked()
        self.assertEqual(code, 1)
        self.assertRegex(said, r"^a is heard all the time and a_3\.wav has \d+% of its energy over 4000 Hz, above 30%")
        self.assertEqual(said.count("\n"), 1, "and nothing else")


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

    def test_a_small_speaker_plays_every_beat_of_the_heart(self):
        """con-el-corazon-en-la-boca: the heart of the HUD is a cue played under its own bank level, so the bank's check
        says nothing of it. Each beat is at least what a world cue must be there, and the last ones what an alarm must."""
        rule, entries = mix.load_mix(), mix.bank_entries(mix.BANK.read_text(encoding="utf-8"))
        text = (mix.GAME / "resources" / "hurt_cue_tuning.tres").read_text(encoding="utf-8")
        heart = entries[re.search(r'^heart_id = &"([^"]+)"', text, re.M).group(1)]
        small = rule["small_speaker"]
        full = heart["volume_db"] + mix.small_speaker_db(mix.GAME / heart["path"], rule["window_s"], small["highpass_hz"])
        least = {tier: rule["tiers"][tier]["target_db"] - small["max_loss_db"] for tier in ("cue", "alarm")}
        first, last = (float(x) for x in re.search(r"^heart_db = Vector2\((.+), (.+)\)", text, re.M).groups())
        quiet = [float(re.search(rf"^{name} = (.+)$", text, re.M).group(1)) for name in ("heart_far_db", "heart_rest_db")]
        self.assertGreaterEqual(full + min(quiet + [first]), least["cue"])
        self.assertGreaterEqual(full + last, least["alarm"])

    def test_what_is_heard_all_the_time_does_not_tire(self):
        """The limit is 0.3 of a take's energy over 4 kHz, and the sharpest today is a swimming stroke, 0.29. Before
        que-no-canse five were over it: a page (0.73), a step in the brush (0.36 to 0.52, by take), a tick of
        harvesting (0.5), the file at the bench (0.37) and a step on the reef flat (0.36). It is a plain measure
        of hiss, and says nothing of whether a sound is any good."""
        rule, text = mix.load_mix(), mix.BANK.read_text(encoding="utf-8")
        self.assertEqual(mix.too_sharp(rule, text), [])
        self.assertEqual(set(rule["all_the_time"]["ids"]) - set(mix.bank_entries(text)), set(), "each of them is in the bank")
        for sid in ("footstep", "step_brush", "work_leaf", "page_turn", "pickup", "ui_tick"):
            self.assertIn(sid, rule["all_the_time"]["ids"])
        entries = mix.bank_entries(text)
        files = [1 + len(entry["takes"]) for sid, entry in entries.items() if sid.startswith("habla_")]
        self.assertGreaterEqual(min(files), rule["all_the_time"]["takes"], "and what people talk with is asked, by its takes")
        steps = re.search(r"^pickup_steps = PackedFloat32Array\((.*)\)$", text, re.M).group(1).split(", ")
        # 2026-12-23, change la-mar-con-lo-suyo: re-pinned on purpose, a pull at a rope is played higher as it tightens too.
        sea = (mix.BANK.parent / "sea_sounds.tres").read_text(encoding="utf-8")
        tight = float(re.search(r"^haul_tight_pitch = (.*)$", sea, re.M).group(1))
        raised = {"pickup": float(steps[-1]), "rope_haul": round(12.0 * math.log2(tight), 0)}
        self.assertEqual(rule["all_the_time"]["raised"], raised, "the top of the bank's scale, and of a rope's")


if __name__ == "__main__":
    unittest.main()
