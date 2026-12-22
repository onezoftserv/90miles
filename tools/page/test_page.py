"""What page.py decides before and after filming (la-vidriera). Nothing here needs Godot or ffmpeg."""
import json
import re
import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import page

CUT = json.loads(page.CUT.read_text(encoding="utf-8"))
TAKES = page.TAKES.read_text(encoding="utf-8")
LOG = """Godot Engine v4.7.2
VIDRIERA rolls 200
VIDRIERA still boda_00 230
VIDRIERA still boda_01 260
VIDRIERA cuts 560
ERROR: 1 resources still in use at exit (run with --verbose for details).
"""


class TheCut(unittest.TestCase):
    def test_it_can_be_filmed(self) -> None:
        self.assertEqual(page.problems(CUT, TAKES), [])

    def test_the_trailer_is_short_enough_to_be_watched(self) -> None:
        length = sum(shot["s"] for shot in CUT["trailer"])
        self.assertTrue(40 <= length <= 65, f"{length:.1f} s")

    def test_a_player_alone_is_shown(self) -> None:
        # `ashore(chain, island, clock)`: with no party named, one player.
        parties = dict(re.findall(r"^func _toma_(\w+)\(.*\n\tawait ashore\((.*)\)$", TAKES, re.M))
        alone = {shot["take"] for shot in CUT["trailer"] if parties.get(shot["take"], "").count(",") == 2}
        self.assertIn("mar", alone)

    def test_the_stores_least_number_of_screenshots(self) -> None:
        self.assertGreaterEqual(len(CUT["shots"]), 5)

    def test_a_wrong_cut_is_refused_before_filming(self) -> None:
        cut = {"trailer": [{"take": "nadie", "at": 0, "s": 1}, {"take": "mar", "at": 0, "s": 0, "es": "Hola"}, {"take": "mar", "at": 1, "s": 1, "zoom": 1.5}],
               "shots": [{"name": "a", "take": "mar"}, {"name": "a", "take": "nadie"}], "covers": [], "music": "assets/audio/loops/nada.ogg"}
        found = "\n".join(page.problems(cut, TAKES))
        for words in ("shot 1 (nadie): there is no such take", "one language only", "for 0 s", "zoom is 1 or 2", "screenshot a: there is no take nadie", "two are called a", "nada.ogg, is not in the game"):
            self.assertIn(words, found)


class ALog(unittest.TestCase):
    def test_it_says_which_frames_to_keep(self) -> None:
        film = page.read_log(LOG)
        self.assertEqual((film.rolls, film.cuts), (200, 560))
        self.assertEqual(film.stills, {"boda_00": 230, "boda_01": 260})

    def test_a_script_error_a_failure_or_no_end_is_an_error(self) -> None:
        for log, why in ((LOG.replace("Godot Engine", "SCRIPT ERROR: Out of bounds\nGodot Engine"), "Out of bounds"),
                         ("VIDRIERA rolls 3\nVIDRIERA failed the squad never landed\n", "never landed"),
                         (LOG.replace("VIDRIERA cuts 560\n", ""), "did not reach its end")):
            with self.assertRaisesRegex(page.PageError, why):
                page.read_log(log)


class AShot(unittest.TestCase):
    FILM = page.Film(200, 560)

    def test_a_close_up_stays_inside_the_view(self) -> None:
        self.assertEqual(page.crop_of({}), (640, 360, 0, 0))
        self.assertEqual(page.crop_of({"zoom": 2}), (320, 180, 160, 90))
        self.assertEqual(page.crop_of({"zoom": 2, "center": [100, 350]}), (320, 180, 0, 180))

    def test_it_takes_its_seconds_from_where_the_take_rolls(self) -> None:
        command = page.shot_command({"take": "boda", "at": 1.0, "s": 2.0}, self.FILM, Path("t"), None, Path("o.mkv"))
        self.assertEqual(command[command.index("-start_number") + 1], "260")
        self.assertEqual(command[command.index("-frames:v") + 1], "120")
        self.assertIn("scale=1920:1080:flags=neighbor", command[command.index("-filter_complex") + 1])

    def test_it_cannot_ask_for_more_than_was_filmed(self) -> None:
        with self.assertRaisesRegex(page.PageError, "the take has 6.0"):
            page.shot_command({"take": "boda", "at": 5.0, "s": 2.0}, self.FILM, Path("t"), None, Path("o.mkv"))

    def test_a_scene_with_and_without_the_hud_is_filmed_twice_and_no_more(self) -> None:
        cut = {"trailer": [{"take": "mar"}, {"take": "mar"}], "shots": [{"take": "mar", "hud": True}, {"take": "mar"}]}
        self.assertEqual([take.folder for take in page.takes_of(cut, ["es"], {"trailer", "shots"})], ["mar-es", "mar-es-hud"])


if __name__ == "__main__":
    unittest.main()
