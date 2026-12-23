"""Tests for tools/audio/run_mix.py, the report of a whole run (openspec change que-no-canse): how sharp a sound is, and
the list of what tires. They need numpy and scipy, as the tool does, and are skipped without them. CI installs neither, so
whoever changes the tool runs them."""
import io
import pathlib
import re
import sys
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

try:
    import numpy as np

    import run_mix
except ImportError:
    np = run_mix = None


def _tone(freq, seconds=0.5):
    """A steady tone, as loud to run_mix's ear as any other of these."""
    wave = np.sin(2 * np.pi * freq * np.arange(int(run_mix.RATE * seconds)) / run_mix.RATE)
    both = np.stack([wave, wave], 1).astype(np.float32)
    return both * 10 ** ((-25.0 - run_mix.loudness(run_mix.as_heard(both)[2000:])) / 20)


@unittest.skipIf(run_mix is None, "run_mix.py needs numpy and scipy")
class RunMixTest(unittest.TestCase):
    def setUp(self):
        run_mix._files.update({"dull.wav": _tone(500), "sharp.wav": _tone(6000)})

    def tearDown(self):
        run_mix._files.clear()

    def tiring(self, times):
        """The end of the report of a made-up run in which each sound was played so many times."""
        bank = {sid: {"files": [f"{sid}.wav"], "bus": 0, "db": 0.0, "loop": False, "spread": 0.0, "fade": 1.0, "turn": 0} for sid in times}
        events = [{"kind": "sfx", "id": sid, "t": at * 2.0 + turn, "db": 0.0, "pan": 0.0, "pitch": 1.0}
                  for turn, (sid, count) in enumerate(times.items()) for at in range(count)]
        mix = run_mix.Mix(events, bank)
        mix.play(0.0, 30.0, io.BytesIO())
        return mix.report().split("what tires most: ")[1].split("\n")

    def test_sharpness_is_near_the_norms_own_marks(self):
        noise = np.random.default_rng(1).normal(size=run_mix.RATE * 2)
        self.assertAlmostEqual(run_mix.sharpness(noise), 3.0, delta=0.15, msg="white noise is about 3 acum")
        power = np.fft.rfft(noise)
        hz = np.fft.rfftfreq(len(noise), 1 / run_mix.RATE)
        band = np.fft.irfft(np.where((hz > 920) & (hz < 1080), power, 0))
        self.assertAlmostEqual(run_mix.sharpness(band), 1.0, delta=0.1, msg="a narrow band at 1 kHz is 1, by definition")
        self.assertAlmostEqual(run_mix.sharpness(band * 0.01), run_mix.sharpness(band), places=3, msg="however loud it is played")
        self.assertEqual(run_mix.sharpness(np.zeros(4000)), 0.0)

    def test_of_two_as_loud_and_as_often_the_sharper_tires_more(self):
        lines = self.tiring({"dull": 5, "sharp": 5})
        first, second = (re.fullmatch(r" +(\d+) +([\d.]+) +(-[\d.]+) +([\d.]+)  (\w+)", line).groups() for line in lines[2:])
        self.assertEqual([first[4], second[4]], ["sharp", "dull"])
        self.assertEqual(first[0], "100")
        self.assertEqual([first[1], second[1]], ["10.00", "10.00"], "five times in half a minute")
        self.assertAlmostEqual(float(first[2]), float(second[2]), delta=0.3)
        self.assertAlmostEqual(float(second[0]) / 100, float(second[3]) / float(first[3]), delta=0.03, msg="by as much as it is sharper")

    def test_what_is_heard_more_often_tires_more(self):
        self.assertTrue(self.tiring({"dull": 14, "sharp": 1})[2].endswith("  dull"))

    def test_the_report_says_what_the_list_is_not(self):
        lines = self.tiring({"dull": 2, "sharp": 2})
        self.assertIn("(2 of 2)", lines[0])
        self.assertIn("no ear was asked, and it does not know what a sound is for", lines[1])


if __name__ == "__main__":
    unittest.main()
