"""Tests for music.py, the music generator (openspec change la-musica). They stand in for ears:
every piece in music.json parses, fits its length, renders loud enough without clipping, holds its
loop seam, and the tracked WAVs are the score.

Run: python -I -m unittest discover -s tools/audio -p "test_*.py"
"""
import math
import pathlib
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import music  # noqa: E402
import sfx  # noqa: E402

PIECE_IDS = {"song_son", "song_guaguanco", "song_bolero", "ending_llegada", "ending_solo", "ending_devuelto", "music_title"}


class NotationTest(unittest.TestCase):
    def test_frequency_of_known_notes(self):
        self.assertAlmostEqual(music.frequency("A4"), 440.0)
        self.assertAlmostEqual(music.frequency("A3"), 220.0)
        self.assertAlmostEqual(music.frequency("C#4"), music.frequency("Db4"))
        self.assertAlmostEqual(music.frequency("C4"), 261.6256, places=3)

    def test_frequency_refuses_nonsense(self):
        for bad in ("H4", "C", "C#", "4"):
            with self.assertRaises(ValueError, msg=bad):
                music.frequency(bad)

    def test_parse_reads_chords_hits_rests_and_bars(self):
        events = music.parse("C4+E4/1 r/0.5 x*0.5/0.5 | G4/2")
        self.assertEqual(len(events), 3)
        self.assertEqual(events[0][0], 0.0)
        self.assertEqual(len(events[0][2]), 2)
        self.assertEqual(events[1][:2], (1.5, 0.5))
        self.assertEqual(events[1][2], [])
        self.assertEqual(events[1][3], 0.5)
        self.assertEqual(events[2][0], 2.0)
        self.assertEqual(music.length_in_beats("C4+E4/1 r/0.5 x*0.5/0.5 | G4/2"), 4.0)

    def test_parse_refuses_bad_tokens(self):
        for bad in ("C4", "C4/0", "C4*2/1"):
            with self.assertRaises(ValueError, msg=bad):
                music.parse(bad)

    def test_check_piece_catches_a_long_part_and_a_pitched_clave(self):
        piece = {"id": "t", "bpm": 120, "beats": 2, "parts": [
            {"instrument": "bass", "notes": "C2/3"},
            {"instrument": "clave", "notes": "C4/1"},
        ]}
        self.assertEqual(len(music.check_piece(piece)), 2)


class ScoreTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.score = music.load_score()
        cls.pieces = {p["id"]: p for p in cls.score["pieces"]}
        cls.rendered = {pid: music.render_piece(p) for pid, p in cls.pieces.items()}

    def test_the_seven_pieces(self):
        self.assertEqual(set(self.pieces), PIECE_IDS)

    def test_every_piece_is_well_formed(self):
        for pid, piece in self.pieces.items():
            self.assertEqual(music.check_piece(piece), [], pid)
            for part in piece["parts"]:
                self.assertIn(part["instrument"], music.INSTRUMENTS, pid)

    def test_every_piece_is_exactly_its_beats_long(self):
        for pid, piece in self.pieces.items():
            seconds = float(piece["beats"]) * 60.0 / float(piece["bpm"])
            self.assertEqual(len(self.rendered[pid]), int(round(seconds * music.RATE)), pid)

    def test_level_without_clipping(self):
        for pid, samples in self.rendered.items():
            peak = max(abs(s) for s in samples)
            rms = math.sqrt(sum(s * s for s in samples) / len(samples))
            self.assertLessEqual(peak, 0.95, pid)
            self.assertGreater(20.0 * math.log10(rms), -20.0, f"{pid} is too quiet")

    def test_every_piece_holds_its_seam(self):
        for pid, samples in self.rendered.items():
            self.assertTrue(sfx.seam_ok(samples, music.RATE), f"{pid} clicks at its seam")

    def test_two_renders_are_identical(self):
        piece = self.pieces["song_bolero"]
        self.assertEqual(sfx.wav_bytes(music.render_piece(piece), music.RATE), sfx.wav_bytes(self.rendered["song_bolero"], music.RATE))

    def test_the_tracked_files_are_the_score(self):
        self.assertEqual(music.check(self.score), [], "run python -I tools/audio/music.py")

    def test_build_writes_only_inside_out(self):
        with tempfile.TemporaryDirectory() as tmp:
            written = music.build(self.score, pathlib.Path(tmp), only={"ending_solo"})
            self.assertEqual([p.relative_to(tmp).as_posix() for p in written], ["loops/ending_solo.wav"])


if __name__ == "__main__":
    unittest.main()
