"""tools/build without Godot and without the network (el-paquete)."""
import json
import re
import subprocess
import sys
import tempfile
import unittest
import unittest.mock
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build  # noqa: E402
import check  # noqa: E402
import check_android  # noqa: E402
import log_pictures  # noqa: E402
import stranger  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
CI = ROOT / ".github/workflows/ci.yml"
BUILD = ROOT / ".github/workflows/build.yml"
ANDROID = ROOT / ".github/workflows/android.yml"


class Versions(unittest.TestCase):
    def test_the_number_and_the_commit_count(self):
        self.assertEqual(build.version_of("0.1", 863, True, "1a2b3c4d5e"), "0.1.863")
        self.assertEqual(build.version_of("0.1", 863, False, "1a2b3c4d5e"), "0.1.863-1a2b3c4")

    def test_windows_gets_four_numbers(self):
        self.assertEqual(build.windows_version("0.1.863"), "0.1.863.0")
        self.assertEqual(build.windows_version("0.1.863-1a2b3c4"), "0.1.863.0")

    def test_the_real_files_take_the_version(self):
        project = build.with_version((ROOT / "game/project.godot").read_text(encoding="utf-8"), "0.1.863")
        self.assertEqual(build.base_version(project), "0.1.863")
        presets = build.presets_with_version((ROOT / "game/export_presets.cfg").read_text(encoding="utf-8"), "0.1.863")
        self.assertEqual(presets.count('_version="0.1.863.0"'), 2)

    def test_a_build_names_the_older_releases_it_meets(self):
        # nos-entendemos: read by NetVersion.meets(), under its own setting.
        real = (ROOT / "game/project.godot").read_text(encoding="utf-8")
        rule = (ROOT / "game/scripts/net/net_version.gd").read_text(encoding="utf-8")
        self.assertIn('MEETS_SETTING: String = "application/config/meets"', rule)
        self.assertIn(f"MAX_MEETS: int = {build.MAX_MEETS}\n", rule)
        self.assertNotIn("config/meets", real)
        self.assertEqual(build.with_meets(real, []), real)
        named = build.with_meets(build.with_version(real, "0.1.950"), ["0.1.920", "0.1.900-1a2b3c4"])
        self.assertIn('config/version="0.1.950"\nconfig/meets=PackedStringArray("0.1.920", "0.1.900-1a2b3c4")\n', named)
        for wrong in (["0.1"], ['0.1.9")'], ["0.1.9"] * (build.MAX_MEETS + 1)):
            with self.assertRaises(build.BuildError):
                build.with_meets(real, wrong)

    def test_the_project_names_two_numbers(self):
        # A copy run from the source is told by its two numbers (NetVersion.same_version).
        self.assertRegex(build.base_version((ROOT / "game/project.godot").read_text(encoding="utf-8")), r"^\d+\.\d+$")

    def test_a_commit_counts_the_same_anywhere_and_half_a_history_is_refused(self):
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as held:
            root = Path(held) / "one"
            root.mkdir()

            def git(*args, cwd=root):
                subprocess.run(["git", "-c", "user.name=a", "-c", "user.email=a@example.com", "-c", "commit.gpgsign=false", *args],
                               cwd=cwd, check=True, capture_output=True)

            git("init", "-b", "main")
            (root / "game").mkdir()
            for count in range(3):
                (root / "game/project.godot").write_text(f'config/version="0.1"\n; {count}\n', encoding="utf-8")
                git("add", ".")
                git("commit", "-m", str(count))
            self.assertEqual(build.commit_version("HEAD", root)[0], "0.1.3")
            self.assertEqual(build.commit_version("HEAD~1", root)[0], "0.1.2")
            git("switch", "-c", "other")
            git("commit", "--allow-empty", "-m", "off main")
            self.assertRegex(build.commit_version("HEAD", root)[0], r"^0\.1\.4-[0-9a-f]{7}$")
            # A phone with a copy of the branch takes the first copy of main that has it.
            self.assertEqual([build.android_code("main~1", root), build.android_code("main", root), build.android_code("other", root)], [2, 3, 3])
            git("clone", "--depth=1", root.as_uri(), "two", cwd=Path(held))
            with self.assertRaisesRegex(build.BuildError, "unshallow"):
                build.commit_version("HEAD", Path(held) / "two")


class Zips(unittest.TestCase):
    def test_one_folder_with_the_program_the_guide_and_the_licences(self):
        with tempfile.TemporaryDirectory() as held:
            folder = Path(held)
            program = folder / "90 Millas.exe"
            program.write_bytes(b"MZ")
            zipped = folder / "90-millas-0.1.9-windows.zip"
            texts = {"LEAME.txt": build.readme("0.1.9", "1a2b3c4d5e6f"), "LICENCIAS/a.txt": "uno\ndos\r\n"}
            build.pack(zipped, "90 Millas 0.1.9", program, texts)
            with zipfile.ZipFile(zipped) as made:
                self.assertEqual(made.namelist(), ["90 Millas 0.1.9/90 Millas.exe", "90 Millas 0.1.9/LEAME.txt", "90 Millas 0.1.9/LICENCIAS/a.txt"])
                self.assertEqual(made.read("90 Millas 0.1.9/LICENCIAS/a.txt").decode("utf-8-sig"), "uno\r\ndos\r\n")
                guide = made.read("90 Millas 0.1.9/LEAME.txt").decode("utf-8-sig")
            self.assertIn("0.1.9", guide)
            self.assertNotIn("{", guide)
            self.assertEqual(check.unpack(zipped, folder / "out").name, "90 Millas.exe")

    def test_the_guide_names_the_buttons_of_the_title(self):
        title = (ROOT / "game/scenes/shell/title_screen.tscn").read_text(encoding="utf-8")
        guide = (ROOT / "tools/build/LEAME.txt").read_text(encoding="utf-8")
        for button in ("Hospedar partida", "Unirse", "Ajustes"):
            self.assertIn(f'text = "{button}"', title)
            self.assertIn(f'"{button}"', guide)

    def test_the_players_guide_is_plain_text_in_both_languages(self):
        for name in build.GUIDES:
            text = build.guide(name)
            self.assertRegex(text, r"\n5\. .*\n   \S", name)
            self.assertIsNone(re.search(r"\*\*|^#|\]\(|`|—", text, re.M), name)
            self.assertLessEqual(max(map(len, text.splitlines())), build.GUIDE_COLUMNS, name)
        shapes = [re.findall(r"^(#+|-|\d+\.|\*\*)?.*$", (ROOT / "docs/release" / source).read_text(encoding="utf-8"), re.M) for source in build.GUIDES.values()]
        self.assertEqual(*shapes, "the two languages say the same things in the same order")

    def test_every_text_that_another_names_is_in_the_zip(self):
        texts = build.our_texts("0.1.9", "1a2b3c4d5e6f")
        self.assertEqual(list(texts), ["LEAME.txt", "GUIA.txt", "GUIDE.txt", "LICENCIA.txt"])
        for name, text in texts.items():
            self.assertEqual(set(re.findall(r"\w+\.txt", text)) - set(texts), set(), name)

    def test_the_players_guide_names_what_the_menus_say(self):
        menus = json.loads((ROOT / "tools/text/en_menus.json").read_text(encoding="utf-8"))
        spanish, english = (re.sub(r"\s+", " ", (ROOT / "docs/release" / source).read_text(encoding="utf-8")) for source in build.GUIDES.values())
        named = [(said, now) for said in re.findall("«([^»]+)»", spanish) for text, now in menus.items() if text == said]
        self.assertGreater(len(named), 20)
        for said, now in named:
            self.assertRegex(english, f'"{re.escape(now)}[,.]?"', said)
        outside = set(re.findall("«([^»]+)»", spanish)) - {said for said, _now in named}
        self.assertEqual(outside, {"de invitados", "puertos", "Port forwarding", "NAT", "Servidor virtual", "origen", "cuál es mi IP", "Abierto", "Mediodía"})
        self.assertTrue(any(text.startswith("Abierto.") for text in menus))

    def test_the_guide_tells_a_stranger_what_windows_may_do_and_how_to_remove_the_game(self):
        spanish, english = (ROOT / "tools/build/LEAME.txt").read_text(encoding="utf-8").split("\nENGLISH\n")
        for text, words in ((spanish, ("Ejecutar de todas formas", "Smart App", "F11", "PARA QUITARLO")), (english, ("Run anyway", "Smart App Control", "F11", "To remove the game"))):
            for word in (*words, "%APPDATA%\\Godot\\app_userdata\\90 Millas"):
                self.assertIn(word, text)

    def test_the_rehearsal_reads_what_windows_answers(self):
        self.assertEqual(stranger.running("90 Millas.exe", [(4312, "90 millas.exe"), (77, "notepad.exe")]), [4312])
        self.assertEqual(stranger.running("90 Millas.exe", [(77, "notepad.exe")]), [])
        with self.assertRaises(RuntimeError):
            stranger.running("90 Millas.exe", [])
        ports = ("  Proto  Local Address  Foreign Address  State  PID\r\n  TCP    10.0.0.4:5000  140.82.112.3:443  ESTABLISHED  4312\r\n"
                 "  TCP    0.0.0.0:135  0.0.0.0:0  LISTENING  900\r\n  UDP    0.0.0.0:7777  *:*  4312\r\n")
        self.assertEqual(stranger.network(4312, ports), ["TCP 10.0.0.4:5000 to 140.82.112.3:443", "UDP 0.0.0.0:7777"])
        self.assertEqual(stranger.network(77, ports), [])

    def test_every_font_that_ships_brings_its_licence(self):
        found = build.font_licences(ROOT / "game")
        fonts = (ROOT / "game/assets/art/credits.tres").read_text(encoding="utf-8")
        self.assertEqual(len(found), fonts.count('licence = "SIL OFL 1.1"'))
        for name, text in found.items():
            self.assertIn("SIL OPEN FONT LICENSE", text.upper(), name)

    def test_the_terms_say_the_same_in_both_languages_and_the_guide_names_them(self):
        spanish, english = build.terms().split("\nENGLISH\n")
        for text in (spanish, english):
            self.assertIn("© 2026 onezoftserv", text)
        self.assertEqual(spanish.count("\n- "), english.count("\n- "))
        self.assertIn("LICENCIA.txt", build.readme("0.1.9", "1a2b3c4d5e6f"))

    def test_the_scripts_that_write_a_licence_exist(self):
        for script in build.WRITTEN_BY_THE_GAME:
            self.assertIn("extends SceneTree", (ROOT / "tools/build" / script).read_text(encoding="utf-8"))


class Android(unittest.TestCase):
    def setUp(self):
        self.presets = (ROOT / "game/export_presets.cfg").read_text(encoding="utf-8")

    def test_the_preset_takes_the_version_the_machine_and_the_trial(self):
        done = build.android_presets(self.presets, "0.1.863-1a2b3c4", 860, "x86_64", True)
        before, mine = done.split('name="Android"')
        self.assertEqual(before, self.presets.split('name="Android"')[0], "the other presets are left alone")
        for line in ('version/code=860', 'version/name="0.1.863-1a2b3c4"', "architectures/x86_64=true", "architectures/arm64-v8a=false",
                     f'custom_features="{build.TRIAL_FEATURE}"'):
            self.assertIn(f"\n{line}\n", mine)
        phone = build.android_presets(done, "0.1.863", 863, "arm64-v8a", False)
        self.assertIn("\narchitectures/arm64-v8a=true\n", phone)
        self.assertIn("\narchitectures/x86_64=false\n", phone)

    def test_the_game_reads_the_same_trial_mark(self):
        frame = (ROOT / "game/scenes/phone/phone_frame.gd").read_text(encoding="utf-8")
        self.assertIn(f'const TRIAL_FEATURE: String = "{build.TRIAL_FEATURE}"', frame)
        self.assertIn(f'package/unique_name="{check_android.PACKAGE}"', self.presets)

    def test_a_phone_may_go_online_and_shake_and_nothing_else(self):
        asked = [line for line in self.presets.splitlines() if line.startswith("permissions/")]
        self.assertEqual(asked, ["permissions/internet=true", "permissions/vibrate=true"])

    def test_only_the_copy_imports_a_phones_textures(self):
        project = (ROOT / "game/project.godot").read_text(encoding="utf-8")
        self.assertNotIn("import_etc2_astc", project)
        self.assertEqual(build.with_phone_textures(project).count("import_etc2_astc=true"), 1)
        self.assertTrue(build.with_phone_textures("a=1\n").endswith("[rendering]\n\ntextures/vram_compression/import_etc2_astc=true\n"))

    def test_no_key_no_copy(self):
        with tempfile.TemporaryDirectory() as held, unittest.mock.patch.dict(build.os.environ, clear=True):
            with self.assertRaisesRegex(build.BuildError, "KEYSTORE_RELEASE_PATH"):
                build.android_settings(Path(held))

    def test_only_a_copy_to_find_faults_is_a_debug_one(self):
        self.assertEqual(build.export_mode("windows", True), "--export-release")
        self.assertEqual(build.export_mode("android", False), "--export-release")
        self.assertEqual(build.export_mode("android", True), "--export-debug")
        self.assertEqual(build.export_mode("android-emulator", False), "--export-debug")

    def test_a_copys_name_says_what_it_is_and_the_workflow_finds_its_own(self):
        self.assertEqual(build.android_name("0.1.9", "android", False, False), "90-millas-0.1.9-android.apk")
        self.assertEqual(build.android_name("0.1.9", "android", True, True), "90-millas-0.1.9-android-trial-debug.apk")
        self.assertEqual(build.android_name("0.1.9", "android-emulator", True, True), "90-millas-0.1.9-android-emulator.apk")
        self.assertIn("build/*-android-emulator.apk", ANDROID.read_text(encoding="utf-8"))

    def test_the_emulators_keyboard_is_found(self):
        state = ("""INPUT MANAGER (dumpsys input)

Event Hub State:
  BuiltInKeyboardId: -2
  Devices:
    -1: Virtual
      Classes: KEYBOARD | ALPHAKEY | DPAD | VIRTUAL
      Path: <virtual>
    1: Power Button
      Classes: KEYBOARD
      Path: /dev/input/event0
    2: AT Translated Set 2 keyboard
      Classes: KEYBOARD | ALPHAKEY | DPAD
      Path: /dev/input/event1

Input Reader State:
  Device 2: AT Translated Set 2 keyboard
""")
        self.assertEqual(check_android.key_devices(state), ["/dev/input/event1"])

    def test_a_picture_goes_through_a_log_and_back(self):
        held = bytes(range(256)) * 40
        log = "\n".join(f"2026-12-22T19:04:02.02Z {line}" for line in log_pictures.lines_of("01_title.jpg", held))
        self.assertEqual(log_pictures.pictures_in(f"other\n{log}\nmore\n"), {"01_title.jpg": held})

    def test_no_key_is_in_the_repository(self):
        kept = subprocess.run(["git", "ls-files", "*.keystore", "*.jks", "*.p12"], cwd=ROOT, capture_output=True, check=True)
        self.assertEqual(kept.stdout, b"")
        for name in ("mine.keystore", "mine.jks", "mine.p12"):
            self.assertEqual(subprocess.run(["git", "check-ignore", "-q", name], cwd=ROOT, check=False).returncode, 0, name)

    def test_the_check_reads_the_screen_and_finds_the_points(self):
        log = ("I/godot: PHONE TITLE MENU · Balsero @ 0 · 60 fps · 17.1 ms · 100% · 90 MB · (2400.0, 1080.0)\n"
               "I/godot: PHONE RUN PLAY · La Niña · 2 @ -31 · 58 fps · 39.0 ms · 98% · 120 MB · (2400.0, 1080.0)\n")
        self.assertEqual(check_android.last_screen(log), check_android.Screen("RUN", "PLAY", "La Niña · 2", -31, 2400, 1080))
        frame = (ROOT / "game/scenes/phone/phone_frame.gd").read_text(encoding="utf-8")
        self.assertIn('print("PHONE %s · %s @ %d · %s · %s"', frame)
        self.assertIsNone(check_android.last_screen(""))
        self.assertTrue(check_android.IN_FRONT.search(f"  mCurrentFocus=Window{{1a u0 {check_android.PACKAGE}/com.godot.game.GodotApp}}"))
        self.assertIsNone(check_android.IN_FRONT.search("  mCurrentFocus=Window{1a u0 com.android.intentresolver/.ChooserActivity}"))
        self.assertEqual(check_android.on_glass((0, 0), 2400, 1080), (240, 0))
        self.assertEqual(check_android.on_glass((640, 360), 2400, 1080), (2160, 1080))
        self.assertEqual(check_android.errors_in("a\nE/godot: SCRIPT ERROR: x\nI/godot: y\nE/godot   : ERROR: z\n"), ["E/godot: SCRIPT ERROR: x", "E/godot   : ERROR: z"])


class Checks(unittest.TestCase):
    def test_errors_are_told_from_the_engines_noise(self):
        said = ("ERROR: Attempt to disconnect a nonexistent connection from 'A'. Signal: 'tree_exiting', callable: ''.\n"
                "ERROR: 4 resources still in use at exit.\nSCRIPT ERROR: broken\nBUILD PASS fine\n")
        self.assertEqual(check.errors_in(said), ["SCRIPT ERROR: broken"])

    def test_a_run_cut_goes_on_with_no_more_than_it_had(self):
        last = check.goes_on("cut1", "BUILD kept seed=7 health=90.00\nBUILD kept seed=7 health=80.50\n", None)
        self.assertEqual(last, ("7", 80.5))
        self.assertEqual(check.goes_on("cut2", "BUILD on seed=7 health=80.40\n", last), ("7", 80.4))
        for said in ("BUILD on seed=7 health=90.00\n", "BUILD on seed=8 health=80.00\n", "BUILD kept seed=7 health=80.00\n", ""):
            with self.assertRaises(check.CheckError):
                check.goes_on("cut2", said, last)

    def test_the_tests_find_their_classes_by_path(self):
        with tempfile.TemporaryDirectory() as held:
            tests = Path(held) / "tests"
            (tests / "unit").mkdir(parents=True)
            (tests / "unit/test_a.gd").write_text("extends GutTest\n", encoding="utf-8")
            (tests / "rig.gd").write_text("class_name Rig\nextends Node\nvar other: Rig\n", encoding="utf-8")
            (tests / "run.gd").write_text("extends Node\nvar rig: Rig\n", encoding="utf-8")
            check.pack_tests(Path(held) / "t.zip", tests)
            with zipfile.ZipFile(Path(held) / "t.zip") as pack:
                self.assertEqual(sorted(pack.namelist()), ["tests/rig.gd", "tests/run.gd"])
                for name in pack.namelist():
                    text = pack.read(name).decode()
                    self.assertIn('const Rig = preload("res://tests/rig.gd")', text)
                    self.assertNotIn("class_name", text)


class Workflow(unittest.TestCase):
    def setUp(self):
        self.ci = CI.read_text(encoding="utf-8")
        self.build = BUILD.read_text(encoding="utf-8")
        self.android = ANDROID.read_text(encoding="utf-8")

    def test_the_build_uses_the_checks_own_godot(self):
        for name in ("GODOT_VERSION", "GODOT_SHA512"):
            line = re.compile(rf'^  {name}: ".+"$', re.M)
            self.assertEqual(line.search(self.build).group(0), line.search(self.ci).group(0))
            self.assertEqual(line.search(self.android).group(0), line.search(self.ci).group(0))
        line = re.compile(r'^  TEMPLATES_SHA512: ".+"$', re.M)
        self.assertEqual(line.search(self.android).group(0), line.search(self.build).group(0))

    def test_it_runs_only_by_hand_and_writes_nothing_to_the_repository(self):
        triggers = self.build[self.build.index("\non:"):self.build.index("\npermissions:")]
        self.assertEqual(re.findall(r"^  (\w+):", triggers, re.M), ["workflow_dispatch"])
        self.assertIn("permissions:\n  contents: read\n", self.build)

    def test_actions_are_pinned_by_commit(self):
        for action in re.findall(r"uses: (\S+)", self.build + self.android):
            self.assertRegex(action, r"@[0-9a-f]{40}$")

    def test_the_phone_is_played_when_what_only_it_uses_changes(self):
        for path in re.findall(r'^      - "([^"]+)"$', self.android, re.M):
            self.assertTrue(list(ROOT.glob(path)), f"{path} names nothing")
        used = [*ROOT.glob("game/**/touch_*.png"), *ROOT.glob("game/assets/fonts/touch_*"), *ROOT.glob("game/**/phone/*")]
        named = {file for path in re.findall(r'^      - "([^"]+)"$', self.android, re.M) for file in [*ROOT.glob(path), *ROOT.glob(f"{path}/*")]}
        self.assertEqual([file for file in used if "/tests/" not in file.as_posix() and ".godot" not in file.as_posix() and file not in named], [])


if __name__ == "__main__":
    unittest.main()
