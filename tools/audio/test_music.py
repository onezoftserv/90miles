"""Tests for music.py, the game's music (openspec changes la-musica and la-banda). They stand in for ears,
and for the synthesiser CI does not have: every score is well formed and stays inside its instruments, and
the lock says that each tracked file is the render of the score beside it. Standard library only.

Run: python -I -m unittest discover -s tools/audio -p "test_*.py"
"""
import copy
import json
import math
import pathlib
import re
import sys
import tempfile
import unittest

sys.path.insert(0, str(pathlib.Path(__file__).resolve().parent))

import music  # noqa: E402

PIECE_IDS = {
    "music_title", "music_lobby_domino", "music_night", "music_danger", "music_danger_mozambique", "music_hunt", "music_patrol", "music_patrol_retreta", "music_boss",
    "song_son", "song_guaguanco", "song_bolero", "radio_faena", "radio_concurso", "fiesta",
    "ending_todos", "ending_llegada", "ending_solo", "ending_devuelto", "ending_nino", "ending_quedaron", "ending_lost",
    "landing_tune", "lost_tune",
    "music_night_criolla", "music_night_trova", "sea_day", "sea_day_punto", "sea_night", "sea_night_nengon", "sea_storm",
    "tune_sandbar", "tune_sandbar_tres", "tune_coast_cay", "tune_reef", "tune_mangrove", "tune_rocky", "tune_lighthouse", "tune_storm", "tune_wreck", "tune_final",
    "tune_pregon", "tune_sucu", "tune_siesta", "radio_novela", "radio_pelota",
}
# The lowest and highest note each instrument is asked for (A4 is 69), as its real player could give it.
RANGE = {
    "tres": (52, 88), "guitar": (40, 79), "bass": (26, 57), "piano": (28, 100), "marimba": (48, 96), "music_box": (60, 108), "vibes": (53, 90),
    "marimbula": (28, 60), "trumpet": (55, 89), "trumpet_mute": (55, 86), "trombone": (40, 74), "trombone_wah": (40, 74), "corneta": (60, 90),
    "clarinet": (50, 91), "flute": (60, 98), "whistle": (67, 103), "violins": (55, 91), "tuba": (26, 60), "piccolo": (72, 108)}
# Nobody hears the same few bars go round all day: the least a loop lasts.
SHORTEST_LOOP_S = 25.0


class NotationTest(unittest.TestCase):
    def test_midi_of_known_notes(self):
        self.assertEqual(music.midi("A4"), 69)
        self.assertEqual(music.midi("C4"), 60)
        self.assertEqual(music.midi("C#4"), music.midi("Db4"))
        for bad in ("H4", "C", "C#", "4", "Cb"):
            with self.assertRaises(ValueError, msg=bad):
                music.midi(bad)

    def test_a_line_is_read_note_by_note(self):
        notes, bars = music.read_line("C5q. D5e*0.5 r h".replace("r h", "rh") + " | E5+G5w", 4.0)
        self.assertEqual(bars, 2)
        self.assertEqual(notes, [(0.0, 1.5, [72], 0.8), (1.5, 0.5, [74], 0.5), (4.0, 4.0, [76, 79], 0.8)])

    def test_triplets_fill_a_beat(self):
        notes, _ = music.read_line("C5et D5et E5et F5qt G5et rh", 4.0)
        self.assertEqual(len(notes), 5)
        self.assertAlmostEqual(notes[3][0], 1.0)

    def test_a_phrase_a_text_reads_as_one_line(self):
        self.assertEqual(music.read_line(["C5w | D5w", "E5w"], 4.0), music.read_line("C5w | D5w | E5w", 4.0))

    def test_a_short_bar_and_a_wrong_token_are_named(self):
        with self.assertRaisesRegex(ValueError, "bar 2 is 3 beats long"):
            music.read_line("C5w | D5h.", 4.0)
        for bad in ("C5", "C5x", "Q5q", "C5q*2"):
            with self.assertRaises(ValueError, msg=bad):
                music.read_line(bad, 1.0)

    def test_chords(self):
        self.assertEqual(music.chord("C"), (0, (0, 4, 7), 0))
        self.assertEqual(music.chord("Dm7"), (2, (0, 3, 7, 10), 2))
        self.assertEqual(music.chord("C7b9")[1], (0, 4, 7, 10, 13))
        self.assertEqual(music.chord("Bb/F"), (10, (0, 4, 7), 5))
        self.assertEqual(len(music.chord_bars("C G7 | % | Am")), 3)
        for bad in ("H", "Cmin", "C/x"):
            with self.assertRaises(ValueError, msg=bad):
                music.chord(bad)

    def test_a_voicing_sits_round_its_middle(self):
        stack = music.voicing(music.chord("C"), 64, 3)
        self.assertEqual({n % 12 for n in stack}, {0, 4, 7})
        self.assertLessEqual(abs(sum(stack) / 3 - 64), 3)

    def test_a_bass_that_leans_on_the_chord_to_come(self):
        am, d7 = music.chord("Am"), music.chord("D7")
        self.assertEqual(music.bass_note(am, "r", 28, d7) % 12, 9)
        self.assertEqual(music.bass_note(am, "R", 28, d7) % 12, 2)
        self.assertEqual(music.bass_note(am, "f", 28, d7) % 12, 4)


class PatternTest(unittest.TestCase):
    def test_every_pattern_is_of_strokes_its_players_know(self):
        for name, pattern in music.PATTERNS.items():
            known = {"drum": set(pattern.get("strokes", {})), "bass": set("rfteRFn"), "chords": set("0123alho")}[pattern["kind"]]
            for grid in pattern["bars"] + ([pattern["fill"]] if pattern.get("fill") else []):
                self.assertLessEqual(set(grid) - set("-."), known, name)
            for drum, loud in pattern.get("strokes", {}).values():
                self.assertIn(drum, music.DRUMS, name)
                self.assertTrue(0.0 < loud <= 1.0, name)

    def test_the_clave_has_five_strokes_and_turns_round(self):
        piece = {"id": "t", "bpm": 120, "band": {"clave": {"play": "clave_son"}}, "sections": {"A": {"chords": "C | C", "who": ["clave"]}}, "form": ["A"]}
        two_three = [n[0] for n in music.arrange(piece)]
        self.assertEqual(two_three, [1.0, 2.0, 4.0, 5.5, 7.0])
        piece["clave"] = "3-2"
        self.assertEqual([n[0] for n in music.arrange(piece)], [0.0, 1.5, 3.0, 5.0, 6.0])

    def test_the_two_voice_lists_are_the_bands(self):
        text = (music.ROOT / "tools" / "audio" / "band.py").read_text(encoding="utf-8")
        table = text[text.index("VOICES = {"):text.index("UNPITCHED = {")]
        self.assertEqual(set(re.findall(r'^    "([a-z_]+)": \(', table, re.M)), music.DRUMS | music.PITCHED)


class ScoreTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.pieces = {p["id"]: p for p in music.load_score()}

    def test_the_pieces(self):
        self.assertEqual(set(self.pieces), PIECE_IDS)

    def test_every_piece_is_well_formed(self):
        for pid, piece in self.pieces.items():
            self.assertEqual(music.problems(piece), [], pid)
            self.assertTrue(piece.get("about", ""), f"{pid} says nothing of itself")

    def test_every_player_plays(self):
        for pid, piece in self.pieces.items():
            played = {m for name in piece["form"] for m in list(piece["sections"][name].get("who", [])) + list(piece["sections"][name].get("lines", {}))}
            self.assertEqual(played, set(piece["band"]), f"{pid}: a player with nothing to do")

    def test_nobody_leaves_their_instrument(self):
        for pid, piece in self.pieces.items():
            for beat, _long, voice, midi, _loud, _db, _pan in music.arrange(piece):
                if voice in music.PITCHED:
                    low, high = RANGE[voice]
                    self.assertTrue(low <= midi <= high, f"{pid}: {voice} is asked for {midi} at beat {beat:g}")

    def test_a_loop_is_long_enough_to_forget(self):
        for pid, piece in self.pieces.items():
            if not piece.get("once"):
                self.assertGreaterEqual(music.seconds_of(piece), SHORTEST_LOOP_S, pid)

    def test_a_loop_has_somebody_playing_in_every_bar(self):
        for pid, piece in self.pieces.items():
            meter = float(piece.get("meter", 4))
            bars = int(round(music.beats_of(piece) / meter))
            heard = {int(n[0] // meter) for n in music.arrange(piece)}
            if not piece.get("once"):
                self.assertEqual(heard, set(range(bars)), pid)


def _bank():
    """{id: its lines as text} of the game's sound bank."""
    text = (music.ROOT / "game" / "resources" / "sound_bank.tres").read_text(encoding="utf-8")
    blocks = [dict(re.findall(r"^(\w+) = (.*)$", block, re.M)) for block in text.split("\n[sub_resource ")[1:]]
    return {block["id"].strip('&"'): block for block in blocks if "id" in block}


def _held(sound):
    """(pitch class, weight) of each note of a recipe that stays where it is: no slide, no drum, no cricket."""
    for part in sound["parts"]:
        slides = abs(part.get("to", part.get("freq", 1.0)) / part.get("freq", 1.0) - 1.0) > 0.01
        if part.get("wave", "square") in ("noise", "brown") or slides or "gate" in part:
            continue
        start = part.get("start", 0.0)
        end = start + part.get("length", sound["length_s"] - start)
        turns = [(start, part["freq"])] + [(start + at, freq) for at, freq in part.get("steps", [])] + [(end, 0.0)]
        for (at, freq), (until, _) in zip(turns, turns[1:]):
            yield round(69 + 12 * math.log2(freq / 440.0)) % 12, (until - at) * part.get("volume", 1.0)


class KeyTest(unittest.TestCase):
    """a-tono: a short tune written in C is moved into the key of the score it is heard over."""

    @classmethod
    def setUpClass(cls):
        cls.pieces = {p["id"]: p for p in music.load_score()}
        cls.bank = _bank()
        sounds = json.loads((music.ROOT / "tools" / "audio" / "sounds.json").read_text(encoding="utf-8"))["sounds"]
        cls.sounds = {s["id"]: s for s in sounds}

    def test_the_key_of_known_notes(self):
        for notes, key in (("C4 D4 E4 F4 G4 A4 B4 C4 E4 G4", (0, False)), ("A3 B3 C4 D4 E4 F4 G4 G#4 A4 C4 E4", (9, True)),
                           ("D4 E4 F#4 G4 A4 B4 C#4 D4 F#4 A4", (2, False)), ("C4 D4 Eb4 F4 G4 Ab4 Bb4 C4 Eb4 G4", (0, True))):
            weights = [0.0] * 12
            for note in notes.split():
                weights[music.midi(note) % 12] += 1.0
            self.assertEqual(tuple(music.key_of(weights)), key, notes)

    def test_a_piece_in_another_key_moves_the_tunes_there(self):
        def of(*lines):
            sections = {str(i): {"chords": "C | %", "lines": {"flute": line} if line else {}} for i, line in enumerate(lines)}
            return music.key_step({"id": "x", "bpm": 100, "seed": 1, "band": {"flute": {}}, "form": list(sections), "sections": sections})
        in_d = "D5q E5q F#5q G5q | A5q B5q C#6q D6q"
        in_g = "G5q A5q B5q C6q | D6q E6q F#6q G6q"
        in_c_minor = "C5q D5q Eb5q F5q | G5q Ab5q Bb5q C6q"
        in_e = "E5q F#5q G#5q A5q | B5q C#6q D#6q E6q"
        self.assertEqual(of(in_d), 2)
        self.assertEqual(of(in_c_minor), 3, "to its major")
        self.assertEqual(of(in_g), 0, "one note off C is near enough")
        self.assertEqual(of(in_e), 0, "too far")
        self.assertEqual(of(in_d, in_d, in_g), 2, "most of it")
        self.assertEqual(of(in_d, in_g), 0, "no one answer")
        self.assertEqual(of(in_d, ""), 2, "drums alone have no say")
        self.assertEqual(of(""), 0)

    def test_the_bank_has_the_key_of_every_score(self):
        for pid, piece in self.pieces.items():
            step = 0 if piece.get("once") else music.key_step(piece)
            self.assertLessEqual(abs(step), music.FURTHEST_STEP)
            self.assertEqual(int(self.bank[pid].get("key_step", 0)), step, f"{pid}: its key_step in sound_bank.tres should be {step}")
        for sid, entry in self.bank.items():
            if sid not in self.pieces:
                self.assertNotIn("key_step", entry, f"{sid} is no score")

    def test_what_is_said_to_be_in_c_is_in_c(self):
        said = [sid for sid, entry in self.bank.items() if entry.get("in_c") == "true"]
        self.assertGreaterEqual(len(said), 16)
        for sid in said:
            notes = list(_held(self.sounds[sid]))
            inside = sum(w for note, w in notes if note in (0, 2, 4, 5, 7, 9, 11))
            self.assertGreaterEqual(inside, 0.8 * sum(w for _, w in notes), sid)

    def test_what_is_heard_all_over_a_run_fits_its_two_scores_as_it_is(self):
        """The pick-up, the hour's bell and the sea's gate stay on their notes, so they are of the march's scale and of the
        danger's."""
        march = {5, 7, 9, 10, 0, 2, 4}
        danger = {0, 2, 3, 5, 7, 8, 10}
        for sid in ("pickup", "night_near", "sea_open", "sea_shut"):
            self.assertNotIn("in_c", self.bank[sid], sid)
            low = [n for n, _ in _held(self.sounds[sid])]
            self.assertTrue(low, sid)
            self.assertLessEqual(set(low), march & danger, sid)

    def test_a_thing_taken_is_not_a_thing_used(self):
        """The pick-up is D and G. The notes of `use_done`, G and C, would fit the two scores as well."""
        taken = {n for n, _ in _held(self.sounds["pickup"])}
        self.assertEqual(taken, {2, 7})
        self.assertNotEqual(taken, {n for n, _ in _held(self.sounds["use_done"])})


class LockTest(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        cls.pieces = music.load_score()
        cls.lock = music.load_lock()

    def test_the_tracked_files_are_the_score(self):
        self.assertEqual(music.check(self.pieces, self.lock), [], "run python tools/audio/music.py")

    def test_every_file_is_as_long_as_its_score(self):
        for piece in self.pieces:
            path = music.DEFAULT_OUT / music.folder_of(piece) / f"{piece['id']}.ogg"
            rate, channels, frames = music.ogg_frames(path)
            self.assertEqual((rate, channels), (44100, 2), piece["id"])
            self.assertEqual(frames, self.lock[piece["id"]]["frames"], f"{piece['id']}: a loop cut short or long clicks")
            self.assertAlmostEqual(frames / rate, music.seconds_of(piece), delta=0.001, msg=piece["id"])

    def test_level(self):
        for pid, entry in self.lock.items():
            self.assertTrue(-28.0 < entry["held_db"] < -14.0, f"{pid} holds {entry['held_db']} dB")

    def test_a_changed_bar_a_swapped_file_and_a_lost_score_are_named(self):
        piece = copy.deepcopy(next(p for p in self.pieces if p["id"] == "ending_solo"))
        self.assertEqual(music.check([piece], {"ending_solo": self.lock["ending_solo"]}), [])
        piece["bpm"] += 1
        self.assertIn("score changed", music.check([piece], {"ending_solo": self.lock["ending_solo"]})[0])
        piece["bpm"] -= 1
        for key, said in (("file", "not the file"), ("band", "another band.py")):
            self.assertIn(said, music.check([piece], {"ending_solo": dict(self.lock["ending_solo"], **{key: "0"})})[0])
        self.assertIn("never rendered", music.check([piece], {})[0])
        self.assertIn("no score", music.check([], {"ending_solo": self.lock["ending_solo"]})[0])

    def test_words_about_a_piece_are_not_its_notes(self):
        piece = copy.deepcopy(self.pieces[0])
        before = music.score_hash(piece)
        piece["about"] = "something else"
        self.assertEqual(music.score_hash(piece), before)

    def test_the_lock_is_written_whole(self):
        with tempfile.TemporaryDirectory() as tmp:
            path = pathlib.Path(tmp) / "lock.json"
            music.save_lock(self.lock, path)
            self.assertEqual(music.load_lock(path), self.lock)
            self.assertIn("Never edited by hand", json.loads(path.read_text(encoding="utf-8"))["about"])


if __name__ == "__main__":
    unittest.main()
