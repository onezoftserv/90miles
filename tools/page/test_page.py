"""What page.py decides before and after filming (la-vidriera). Nothing here needs Godot or ffmpeg."""
import json
import re
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import page
import phone_shots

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

    def test_the_clips_of_the_posts(self) -> None:
        clips = page.clips_of(CUT)
        self.assertEqual(sorted(clips), ["balsa", "ciclon", "planes"])
        for name, shots in clips.items():
            length = sum(CUT["trailer"][i]["s"] for i in shots)
            self.assertTrue(6 <= length <= 30, f"{name}: {length:.1f} s")
            self.assertEqual(CUT["trailer"][shots[-1]]["take"], "titulo", name)

    def test_a_shot_can_go_in_two_clips(self) -> None:
        cut = {"trailer": [{"clip": "a"}, {"clip": ["a", "b"]}, {}, {"clip": "b"}, {}]}
        self.assertEqual(page.clips_of(cut), {"a": [0, 1, 4], "b": [1, 3, 4]})

    def test_no_take_is_left_that_nothing_shows(self) -> None:
        shown = {shot["take"] for group in ("trailer", "shots", "moving") for shot in CUT[group]}
        self.assertEqual(set(re.findall(r"^func _toma_(\w+)\(", TAKES, re.M)) - shown, set())

    def test_the_stores_least_number_of_screenshots(self) -> None:
        self.assertGreaterEqual(len(CUT["shots"]), 5)

    def test_the_form_asks_for_pictures_that_are_made(self) -> None:
        form = (page.ROOT / "docs/release/form.md").read_text(encoding="utf-8")
        covers = re.findall(r"covers/([\w-]+)\.png", form)
        shots = re.findall(r"`(0\d-[\w-]+)`", form)
        self.assertLessEqual({"itch-cover", "itch-banner"}, set(covers))
        self.assertLessEqual(set(covers), {cover["name"] for cover in CUT["covers"]})
        self.assertEqual({"itch-cover", "itch-banner"}, set(re.findall(r"covers/([\w-]+)\.gif", form)))
        self.assertLessEqual({"itch-cover", "itch-banner"}, {cover["name"] for cover in CUT["covers"] if cover.get("frames", 1) > 1})
        moving = set(re.findall(r"`(?:moving/)?([\w-]+)\.gif`", form))
        self.assertTrue(moving, "the pictures for the page's text")
        self.assertLessEqual(moving, {picture["name"] for picture in CUT["moving"]})
        self.assertTrue(3 <= len(shots) <= 5, "what itch.io advises")
        self.assertLessEqual(set(shots), {shot["name"] for shot in CUT["shots"]})
        tags = re.search(r"\| Tags.*?\| (.*?)\. ", form).group(1).split(", ")
        self.assertLessEqual(len(tags), 10)

    def test_the_press_gets_both_languages_and_covers_that_are_made(self) -> None:
        files = page.press_files(CUT)
        for language in page.LANGUAGES:
            self.assertEqual(sum(f"-{language}.mp4" in name for name in files), 1 + len(page.clips_of(CUT)))
            self.assertEqual(sum(name.startswith(f"fotos/{language}/") for name in files), len(CUT["shots"]))
        self.assertLessEqual(set(page.PRESS_COVERS), {cover["name"] for cover in CUT["covers"]})
        self.assertEqual(len(set(files.values())), len(files))

    def test_a_wrong_cut_is_refused_before_filming(self) -> None:
        cut = {"trailer": [{"take": "nadie", "at": 0, "s": 1}, {"take": "mar", "at": 0, "s": 0, "es": "Hola"}, {"take": "mar", "at": 1, "s": 1, "zoom": 1.5, "clip": "x"}],
               "shots": [{"name": "a", "take": "mar"}, {"name": "a", "take": "nadie", "zoom": 3}], "covers": [], "moving": [{"name": "m", "take": "nadie"}], "music": "assets/audio/loops/nada.ogg"}
        found = "\n".join(page.problems(cut, TAKES))
        for words in ("shot 1 (nadie): there is no such take", "one language only", "for 0 s", "shot 3 (mar): zoom is 1 or 2", "screenshot a: zoom is 1 or 2", "closes every clip", "screenshot a: there is no take nadie", "moving picture m: there is no take nadie", "two are called a", "nada.ogg, is not in the game"):
            self.assertIn(words, found)


class ThePhonesListing(unittest.TestCase):
    """docs/release/play.*.md: what is pasted into Google Play, in its order."""
    LIMITS = {"name": 30, "short": 80, "full": 4000, "news": 500}

    def setUp(self) -> None:
        self.texts = {}
        for language in page.LANGUAGES:
            written = (page.ROOT / f"docs/release/play.{language}.md").read_text(encoding="utf-8")
            self.texts[language] = dict(zip(self.LIMITS, re.findall(r"^```text\n(.*?)\n```$", written, re.M | re.S), strict=True))

    def test_each_text_fits(self) -> None:
        for language, texts in self.texts.items():
            for name, limit in self.LIMITS.items():
                self.assertTrue(0 < len(texts[name]) <= limit, f"{language} {name}: {len(texts[name])} of {limit}")

    def test_nothing_reads_as_markdown_or_as_a_shout(self) -> None:
        for language, texts in self.texts.items():
            for name, text in texts.items():
                self.assertNotRegex(text, r"\*\*|\]\(|^#|^- ", f"{language} {name}")
            # Google Play's own list for a name and a short text.
            self.assertNotRegex(texts["name"] + texts["short"], r"(?i)\b(gratis|free|new|nuevo|best|mejor|#1|download|descarga)\b")

    def test_the_picture_for_its_top_has_the_size_it_asks(self) -> None:
        self.assertEqual([cover["size"] for cover in CUT["covers"] if cover["name"] == "play-feature"], [[1024, 500]])


class ThePrivacyPage(unittest.TestCase):
    """docs/release/privacy.md, the page a store links, says what the phone's own page says (PhonePrivacy)."""

    def test_it_says_the_same_in_both_languages(self) -> None:
        written = (page.ROOT / "docs/release/privacy.md").read_text(encoding="utf-8")
        script = (page.ROOT / "game/scripts/phone/phone_privacy.gd").read_text(encoding="utf-8")
        text = script.split("const TEXT", 1)[1].split("\n]\n", 1)[0]
        said = [json.loads(line) for line in re.findall(r'^\t\t(".*"),$', text, re.M)]
        self.assertEqual(len(said), 2 * text.count("\n\t[\n"), "a paragraph in each language")
        self.assertGreaterEqual(len(said), 2)
        for paragraph in said:
            self.assertIn(f"\n{paragraph}\n", written, paragraph[:60])


class ThePhonesPictures(unittest.TestCase):
    """phone_shots.py: Google Play takes from two to eight a language."""

    def test_each_is_a_still_of_a_take_there_is(self) -> None:
        self.assertTrue(4 <= len(phone_shots.SHOTS) <= phone_shots.MOST)
        self.assertEqual(sorted(shot.name for shot in phone_shots.SHOTS), [shot.name for shot in phone_shots.SHOTS])
        known = set(re.findall(r"^func _toma_(\w+)\(", TAKES, re.M))
        for shot in phone_shots.SHOTS:
            self.assertIn(shot.take, known, shot.name)
            self.assertIn(f'"{shot.still.rsplit("_", 1)[0]}', TAKES, shot.name)

    def test_it_is_filmed_on_the_phones_glass_at_the_size_the_store_shows_large(self) -> None:
        command = phone_shots.command_of("godot", "mar", "en", Path("/tmp/x"))
        self.assertIn("--phone", command)
        self.assertIn("1920x1080", command)
        self.assertEqual(phone_shots.SCREEN[0] * 9, phone_shots.SCREEN[1] * 16)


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


class TheSound(unittest.TestCase):
    PEAK = """[Parsed_astats_0 @ 0x5607eaf3dfc0] Overall
[Parsed_astats_0 @ 0x5607eaf3dfc0] Peak level dB: %s
"""

    def test_a_click_that_nobody_filmed_is_heard_before_anybody_hears_it(self) -> None:
        self.assertEqual(page.peak_of(self.PEAK % "-1.523000"), -1.523)
        with self.assertRaisesRegex(page.PageError, "3.0 dB"):
            page.peak_of(self.PEAK % "3.024114")

    def test_a_film_without_a_measure_is_an_error(self) -> None:
        with self.assertRaises(page.PageError):
            page.peak_of("no such file")


class AShot(unittest.TestCase):
    FILM = page.Film(200, 560)

    def test_a_close_up_stays_inside_the_view(self) -> None:
        self.assertEqual(page.crop_of({}), (640, 360, 0, 0))
        self.assertEqual(page.crop_of({"zoom": 2}), (320, 180, 160, 90))
        self.assertEqual(page.crop_of({"zoom": 2, "center": [100, 350]}), (320, 180, 0, 180))

    def test_a_screenshot_that_changed_its_number_leaves_no_old_file(self) -> None:
        with tempfile.TemporaryDirectory() as made:
            folder = Path(made)
            for name in ("05-aguanta.png", "05-pelota.png", "10-aguanta.png", "notes.png"):
                (folder / name).touch()
            page.drop_old_shots(folder, {"05-pelota.png", "10-aguanta.png"})
            self.assertEqual(sorted(path.name for path in folder.iterdir()), ["05-pelota.png", "10-aguanta.png", "notes.png"])

    def test_it_takes_its_seconds_from_where_the_take_rolls(self) -> None:
        command = page.shot_command({"take": "boda", "at": 1.0, "s": 2.0}, self.FILM, Path("t"), None, Path("o.mkv"))
        self.assertEqual(command[command.index("-start_number") + 1], "260")
        self.assertEqual(command[command.index("-frames:v") + 1], "120")
        self.assertIn("scale=1920:1080:flags=neighbor", command[command.index("-filter_complex") + 1])

    def test_a_take_that_goes_on_in_the_next_shot_keeps_its_sound_whole(self) -> None:
        shots = [{"take": "ola", "at": 0.6, "s": 1.6, "hud": True}, {"take": "ola", "at": 2.2, "s": 1.8, "hud": True, "zoom": 2},
                 {"take": "ola", "at": 4.0, "s": 1.0}, {"take": "mar", "at": 5.0, "s": 1.0}]
        self.assertEqual([page.fades_of(shots, i) for i in range(4)], [(True, False), (False, True), (True, True), (True, True)])
        command = " ".join(page.shot_command(shots[0], self.FILM, Path("t"), None, Path("o.mkv"), (True, False)))
        self.assertIn("afade=t=in", command)
        self.assertNotIn("afade=t=out", command)

    def test_it_cannot_ask_for_more_than_was_filmed(self) -> None:
        with self.assertRaisesRegex(page.PageError, "the take has 6.0"):
            page.shot_command({"take": "boda", "at": 5.0, "s": 2.0}, self.FILM, Path("t"), None, Path("o.mkv"))

    def test_a_moving_picture_fits_the_column_of_the_page_in_whole_pixels(self) -> None:
        self.assertEqual(page.MOVING[0] * 2, 560)
        self.assertEqual(page.crop_of({"window": page.MOVING, "center": [190, 175]}), (280, 158, 50, 96))
        command = page.gif_command(Path("t/f%08d.png"), 230, 180, 60, 4, "crop=280:158:50:96,", Path("o.gif"))
        self.assertEqual(command[command.index("-start_number") + 1], "230")
        self.assertIn("trim=end_frame=180,crop=280:158:50:96,framestep=4,", command[command.index("-filter_complex") + 1])

    def test_a_scene_with_and_without_the_hud_is_filmed_twice_and_no_more(self) -> None:
        cut = {"trailer": [{"take": "mar"}, {"take": "mar"}], "moving": [{"take": "mar"}], "shots": [{"take": "mar", "hud": True}, {"take": "mar"}]}
        self.assertEqual([take.folder for take in page.takes_of(cut, ["es"], {"trailer", "shots"})], ["mar-es", "mar-es-hud"])


if __name__ == "__main__":
    unittest.main()
