"""tools/build without Godot and without the network (el-paquete)."""
import contextlib
import datetime
import io
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
import textwrap
import unittest
import unittest.mock
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build  # noqa: E402
import bundle  # noqa: E402
import check  # noqa: E402
import check_android  # noqa: E402
import log_pictures  # noqa: E402
import measure_android  # noqa: E402
import opening  # noqa: E402
import serie  # noqa: E402
import stranger  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
CI = ROOT / ".github/workflows/ci.yml"
BUILD = ROOT / ".github/workflows/build.yml"
ANDROID = ROOT / ".github/workflows/android.yml"
STORE = ROOT / ".github/workflows/android-store.yml"
WALL = ROOT / ".github/workflows/windows-wall.yml"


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

    @contextlib.contextmanager
    def repository(self, base: str):
        """A repository whose main has three commits that say `base`: its folder, git in it, and a way to commit another number."""
        with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as held:
            root = Path(held) / "one"
            (root / "game").mkdir(parents=True)

            def git(*args, cwd=root):
                subprocess.run(["git", "-c", "user.name=a", "-c", "user.email=a@example.com", "-c", "commit.gpgsign=false", *args],
                               cwd=cwd, check=True, capture_output=True)

            def commit(number, note):
                (root / "game/project.godot").write_text(f'config/version="{number}"\n; {note}\n', encoding="utf-8")
                git("add", ".")
                git("commit", "-m", note)

            git("init", "-b", "main")
            for count in range(3):
                commit(base, str(count))
            yield root, git, commit

    def test_a_commit_counts_the_same_anywhere_and_half_a_history_is_refused(self):
        with self.repository("0.1") as (root, git, _commit):
            self.assertEqual(build.commit_version("HEAD", root)[0], "0.1.3")
            self.assertEqual(build.commit_version("HEAD~1", root)[0], "0.1.2")
            git("switch", "-c", "other")
            git("commit", "--allow-empty", "-m", "off main")
            self.assertRegex(build.commit_version("HEAD", root)[0], r"^0\.1\.4-[0-9a-f]{7}$")
            # A phone with a copy of the branch takes the first copy of main that has it.
            self.assertEqual([build.android_code("main~1", root), build.android_code("main", root), build.android_code("other", root)], [2, 3, 3])
            git("clone", "--depth=1", root.as_uri(), "two", cwd=root.parent)
            with self.assertRaisesRegex(build.BuildError, "unshallow"):
                build.commit_version("HEAD", root.parent / "two")

    def test_a_fix_to_v1_has_a_number_of_its_own_and_no_tail(self):
        # el-remiendo: v1 is mended on a branch that leaves from what players have, while main goes on.
        with self.repository("1.0") as (root, git, commit):
            git("branch", "v1")
            self.assertEqual(build.commit_version("main", root)[0], "1.0.3")
            commit("1.0", "main goes on and still says 1.0")
            with self.assertRaisesRegex(build.BuildError, "config/version"):
                build.commit_version("main", root)
            git("switch", "v1")
            commit("1.0", "the fix")
            with self.assertRaisesRegex(build.BuildError, "config/version"):
                build.commit_version("v1", root)
            git("switch", "main")
            commit("1.5", "main says what comes next")
            self.assertEqual([build.commit_version(name, root)[0] for name in ("v1~1", "v1", "main")], ["1.0.3", "1.0.4", "1.5.5"])
            # main's fourth commit, from before its number went up, says 1.0 too: 1.0.4 is the fix.
            self.assertEqual(build.commit_version("1.0.4", root), build.commit_version("v1", root))

    def test_a_version_leads_back_to_its_commit(self):
        with self.repository("1.0") as (root, git, commit):
            git("branch", "v1")
            git("switch", "-c", "feature")
            commit("1.0", "a branch that came in with a merge")
            git("switch", "main")
            commit("1.5", "next")
            git("merge", "-s", "ours", "feature")
            git("switch", "v1")
            commit("1.0", "the fix")
            for name in ("v1", "v1~1", "main", "main~1"):
                version, made = build.commit_version(name, root)
                self.assertEqual(build.commit_version(version, root), (version, made), name)
            for unknown in ("1.0.5", "1.5.3", "1.0.4-1a2b3c4", "0.1.3"):
                with self.assertRaises(build.BuildError):
                    build.commit_version(unknown, root)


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

    def test_the_credits_fit_in_notepad(self):
        text = "90 MILLAS: CRÉDITOS / CREDITS\n\n" + "una palabra " * 20 + "\n\nDawnLike\n    Página / Page: https://example.org/" + "a" * 90 + "\n"
        rows = build.folded(text).splitlines()
        self.assertEqual(" ".join(rows).split(), text.split(), "no word is lost")
        self.assertLessEqual(max(len(row) for row in rows if "https" not in row), build.GUIDE_COLUMNS)
        self.assertEqual(rows[-1], text.splitlines()[-1], "an address stays whole")
        self.assertEqual(build.folded(text).count("\n\n"), 2)

    def test_the_players_guide_names_what_the_menus_say(self):
        menus = json.loads((ROOT / "tools/text/en_menus.json").read_text(encoding="utf-8"))
        spanish, english = (re.sub(r"\s+", " ", (ROOT / "docs/release" / source).read_text(encoding="utf-8")) for source in build.GUIDES.values())
        named = [(said, now) for said in re.findall("«([^»]+)»", spanish) for text, now in menus.items() if text == said]
        self.assertGreater(len(named), 20)
        for said, now in named:
            self.assertRegex(english, f'"{re.escape(now)}[,.]?"', said)
        outside = set(re.findall("«([^»]+)»", spanish)) - {said for said, _now in named}
        self.assertEqual(outside, {"de invitados", "puertos", "Port forwarding", "NAT", "Servidor virtual", "origen", "cuál es mi IP", "Abierto", "Mediodía", "Zarpar",
                                   "Permitir una aplicación a través del firewall", "Cambiar la configuración", "¡Alto!"})
        self.assertTrue(any(text.startswith("Abierto.") for text in menus))
        # palabra-de-balsero: what the raft's own prompt says, which is in the HUD's words and not in the menus'.
        self.assertIn('&"launch": PackedStringArray("Zarpar", "Set off")', (ROOT / "game/resources/hud_text.tres").read_text(encoding="utf-8"))
        self.assertIn('it says "Set off"', english)
        # And the guard's shout, which nobody answers.
        self.assertIn('"¡Alto!', (ROOT / "game/resources/creatures/patrol_boat.tres").read_text(encoding="utf-8"))
        self.assertIn('shouts "Halt!"', english)

    def test_the_answers_name_what_the_menus_say(self):
        menus = json.loads((ROOT / "tools/text/en_menus.json").read_text(encoding="utf-8"))
        spanish, english = ((ROOT / "docs/release" / name).read_text(encoding="utf-8") for name in ("faq.es.md", "faq.en.md"))
        said = set(re.findall("«([^»]+)»", spanish))
        named = {text for text in said if text in menus}
        # American English writes the comma inside the quotes.
        quoted = set(re.findall(r'"([^"]+?)[,.]?"', english))
        for text in named:
            self.assertIn(menus[text], quoted, text)
        # Windows', the browser's and GitHub's words, and the button whose name goes on with the language.
        self.assertEqual(said - named, {"-windows.zip", "Extraer todo", "90 Millas.exe", "Source code", "protegió su PC", "Más información", "Ejecutar de todas formas",
                                        "Conservar", "Mostrar más", "Conservar de todos modos", "Control inteligente de aplicaciones", "Permitir", "Issues", "Idioma: Español", "¡Alto!", "cuál es mi IP"})
        self.assertIn("Halt!", quoted)
        for text in (spanish, english):
            self.assertEqual(re.findall(r"^## (\d+)", text, re.M), [str(number) for number in range(1, 11)])

    def test_the_guide_tells_a_stranger_what_windows_may_do_and_how_to_remove_the_game(self):
        spanish, english = (ROOT / "tools/build/LEAME.txt").read_text(encoding="utf-8").split("\nENGLISH\n")
        for text, words in ((spanish, ("Ejecutar de todas formas", "Smart App", "F11", "PARA QUITARLO")), (english, ("Run anyway", "Smart App Control", "F11", "TO REMOVE THE GAME"))):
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

    def test_the_rehearsal_knows_which_run_the_log_tells_of(self):
        first = "[90] screen RUN\n[90] run: solo, seed 1500680607, island 1 sandbar_1, day 1 08:00\n"
        self.assertEqual(stranger.trip_of(first + "[90] run: solo, seed -42, island 1 sandbar_1, day 1 08:00\n"), "-42")
        self.assertEqual(stranger.trip_of(first), "1500680607")
        self.assertEqual(stranger.trip_of("[90] screen TITLE, language es\n"), "")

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
        done = build.android_presets(self.presets, "0.1.863-1a2b3c4", 860, "android-emulator", True)
        before, mine = done.split('name="Android"')
        self.assertEqual(before, self.presets.split('name="Android"')[0], "the other presets are left alone")
        for line in ('version/code=860', 'version/name="0.1.863-1a2b3c4"', "architectures/x86_64=true", "architectures/arm64-v8a=false",
                     f'custom_features="{build.TRIAL_FEATURE}"'):
            self.assertIn(f"\n{line}\n", mine)
        phone = build.android_presets(done, "0.1.863", 863, "android", False)
        self.assertIn("\narchitectures/arm64-v8a=true\n", phone)
        self.assertIn("\narchitectures/x86_64=false\n", phone)
        self.assertIn("\ngradle_build/use_gradle_build=false\ngradle_build/export_format=0\n", phone)

    def test_the_stores_copy_is_a_bundle_for_both_kinds_of_phone(self):
        store = build.android_presets(self.presets, "0.1.863", 863, "android-store", False)
        for line in ("gradle_build/use_gradle_build=true", "gradle_build/export_format=1", "architectures/arm64-v8a=true",
                     "architectures/armeabi-v7a=true", "architectures/x86_64=false"):
            self.assertIn(f"\n{line}\n", store)
        self.assertEqual(build.export_mode("android-store", False), ["--install-android-build-template", "--export-release"])
        self.assertEqual(build.android_name("0.1.9", "android-store", False, False), "90-millas-0.1.9-android-store.aab")
        for kind in ("--trial", "--debug"):
            with self.assertRaises(SystemExit), contextlib.redirect_stderr(io.StringIO()):
                build.main(["--for", "android-store", kind])

    def test_the_game_reads_the_same_trial_mark(self):
        frame = (ROOT / "game/scenes/phone/phone_frame.gd").read_text(encoding="utf-8")
        self.assertIn(f'const TRIAL_FEATURE: String = "{build.TRIAL_FEATURE}"', frame)
        self.assertIn(f'package/unique_name="{check_android.PACKAGE}"', self.presets)

    def test_a_phone_may_go_online_and_shake_and_nothing_else(self):
        asked = [line for line in self.presets.splitlines() if line.startswith("permissions/")]
        self.assertEqual(asked, ["permissions/internet=true", "permissions/vibrate=true"])

    def test_a_new_phone_gets_the_players_files(self):
        self.assertIn("user_data_backup/allow=true", self.presets)

    def test_only_the_copy_imports_a_phones_textures(self):
        project = (ROOT / "game/project.godot").read_text(encoding="utf-8")
        self.assertNotIn("import_etc2_astc", project)
        self.assertEqual(build.with_phone_textures(project).count("import_etc2_astc=true"), 1)
        self.assertTrue(build.with_phone_textures("a=1\n").endswith("[rendering]\n\ntextures/vram_compression/import_etc2_astc=true\n"))

    def test_the_test_plugin_stays_out_of_a_long_build(self):
        project = (ROOT / "game/project.godot").read_text(encoding="utf-8")
        left = build.without_editor_plugins(project)
        section = '[editor_plugins]\n\nenabled=PackedStringArray("res://addons/gut/plugin.cfg")\n\n'
        self.assertIn(section, project)
        self.assertEqual(left, project.replace(section, ""), "and nothing else goes")
        self.assertEqual(build.without_editor_plugins("a=1\n\n[editor_plugins]\n\nenabled=1\n"), "a=1\n\n")

    def test_no_key_no_copy(self):
        with tempfile.TemporaryDirectory() as held, unittest.mock.patch.dict(build.os.environ, clear=True):
            with self.assertRaisesRegex(build.BuildError, "KEYSTORE_RELEASE_PATH"):
                build.android_settings(Path(held))

    def test_only_a_copy_to_find_faults_is_a_debug_one(self):
        self.assertEqual(build.export_mode("windows", True), ["--export-release"])
        self.assertEqual(build.export_mode("android", False), ["--export-release"])
        self.assertEqual(build.export_mode("android", True), ["--export-debug"])
        self.assertEqual(build.export_mode("android-emulator", False), ["--export-debug"])

    def test_a_copys_name_says_what_it_is_and_the_workflow_finds_its_own(self):
        self.assertEqual(build.android_name("0.1.9", "android", False, False), "90-millas-0.1.9-android.apk")
        self.assertEqual(build.android_name("0.1.9", "android", True, True), "90-millas-0.1.9-android-trial-debug.apk")
        self.assertEqual(build.android_name("0.1.9", "android-32", True, False), "90-millas-0.1.9-android-32-trial.apk")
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

    def test_a_phone_that_is_not_there_yet_is_asked_for_root_again(self):
        phone = check_android.Phone.__new__(check_android.Phone)
        asked = []

        def run(*args, **_more):
            asked.append(args[0])
            if asked.count("root") < 3 and args[0] == "root":
                raise check_android.CheckError("adb: unable to connect for root: closed")
            return ""

        phone.run = run
        with unittest.mock.patch.object(check_android.time, "sleep"):
            phone.as_root()
        self.assertEqual(asked, ["root", "wait-for-device"] * 3)
        phone.run = unittest.mock.Mock(side_effect=check_android.CheckError("closed"))
        with unittest.mock.patch.object(check_android.time, "sleep"), self.assertRaises(check_android.CheckError):
            phone.as_root()

    def test_a_film_goes_through_a_log_too(self):
        with tempfile.TemporaryDirectory() as held, unittest.mock.patch.dict(sys.modules, {"PIL": unittest.mock.MagicMock()}):
            (Path(held) / "start.mp4").write_bytes(b"film" * 3000)
            said = io.StringIO()
            with contextlib.redirect_stdout(said):
                log_pictures.write(Path(held))
        self.assertEqual(log_pictures.pictures_in(said.getvalue()), {"start.mp4": b"film" * 3000})

    def test_the_ground_beside_the_icon_is_read_from_the_phones_screen(self):
        points = bytearray(bytes((8, 31, 61, 255)) * 40)
        points[4 * 12:4 * 12 + 4] = bytes((239, 239, 244, 255))
        self.assertEqual(check_android.ground_in(struct.pack("<IIII", 10, 4, 1, 1) + points), (239, 239, 244))
        self.assertIsNone(check_android.ground_in(struct.pack("<III", 4, 10, 1) + points), "upright: the list of programs")
        presets = (ROOT / "game/export_presets.cfg").read_text(encoding="utf-8")
        ground = opening.colour_of(presets)
        self.assertLess(max(ground >> 16 & 255, ground >> 8 & 255, ground & 255), check_android.LIGHTEST)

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
        self.assertEqual(check_android.last_time("I/godot: PHONE LAST none\nI/godot: PHONE LAST closed\n"), "closed")
        self.assertEqual(check_android.last_time(""), "nothing")
        self.assertEqual(check_android.surfaces_made("I/godot: PHONE SURFACE nothing drawn in 2000 ms: made again (1)\nI/godot: x\n"), 1)
        surface = (ROOT / "game/scripts/phone/phone_surface.gd").read_text(encoding="utf-8")
        self.assertIn('print("PHONE SURFACE nothing drawn', surface)
        self.assertEqual(check_android.on_glass((0, 0), 2400, 1080), (240, 0))
        self.assertEqual(check_android.on_glass((640, 360), 2400, 1080), (2160, 1080))
        # A screen between two whole sizes is filled, as PhoneFit does.
        self.assertEqual(check_android.on_glass((0, 0), 2992, 1344), (301, 0))
        self.assertEqual(check_android.on_glass((0, 0), 1366, 768), (43, 24))
        fit = (ROOT / "game/scripts/phone/phone_fit.gd").read_text(encoding="utf-8")
        self.assertIn(f"const WORTH_FILLING: float = {check_android.WORTH_FILLING}", fit)
        self.assertEqual(check_android.errors_in("a\nE/godot: SCRIPT ERROR: x\nI/godot: y\nE/godot   : ERROR: z\n"), ["E/godot: SCRIPT ERROR: x", "E/godot   : ERROR: z"])
        self.assertEqual(check_android.errors_in("E/ActivityManager(5): ANR in com.android.intentresolver (com.android.intentresolver/.ChooserActivity)\n"), [])
        silent = f"E/ActivityManager(5): ANR in {check_android.PACKAGE} ({check_android.PACKAGE}/com.godot.game.GodotApp)"
        self.assertEqual(check_android.errors_in(silent), [silent])

    def test_the_check_waits_for_what_a_slow_phone_says_late(self):
        logs = ["", "I/godot: x\n", "I/godot: PHONE NET lo 127.0.0.1\n", "never read"]
        self.assertEqual(check_android.last_said(lambda: logs.pop(0), check_android.NET_LINE, 5.0, 0.0), "lo 127.0.0.1")
        self.assertEqual(logs, ["never read"], "and waits no longer than it has to")
        both = "I/godot: PHONE NET lo 127.0.0.1\nI/godot: PHONE NET wlan0 10.0.2.16\n"
        self.assertEqual(check_android.last_said(lambda: both, check_android.NET_LINE, 0.0), "wlan0 10.0.2.16")
        self.assertEqual(check_android.last_said(lambda: "", check_android.NET_LINE, 0.0), "")
        frame = (ROOT / "game/scenes/phone/phone_frame.gd").read_text(encoding="utf-8")
        self.assertIn('print("PHONE NET %s"', frame)
        top = "  topResumedActivity=ActivityRecord{1 u0 com.android.intentresolver/.ChooserActivity t9}"
        self.assertTrue(check_android.last_said(lambda: top, check_android.CHOOSER, 0.0))

    def test_the_game_is_ended_only_once_it_knows_it_was_left(self) -> None:
        # A picture every two seconds: the log says so at the third look.
        said = [1, 1, 2]
        self.assertTrue(check_android.more_than(lambda: said.pop(0), 1, 5.0, 0.0))
        self.assertEqual(said, [])
        self.assertFalse(check_android.more_than(lambda: 1, 1, 0.0))
        trail = (ROOT / "game/scripts/run/run_trail.gd").read_text(encoding="utf-8")
        self.assertIn('const MARK: String = "[90] "', trail)
        self.assertIn('const CLOSED: String = "closed"', trail)
        self.assertEqual(check_android.CLOSED, "[90] closed")

    def test_a_check_that_failed_says_what_the_phone_did_with_the_game(self):
        line = "I/godot (9): PHONE TITLE MENU · x @ 1 · 30 fps · 33.0 ms · 100% · 400 MB · (10, 20)"
        told = [f"I/ActivityTaskManager(5): Displayed {check_android.PACKAGE}/com.godot.game.GodotApp", "E/ActivityManager(5): ANR in io.nadie", "I/godot (9): [90] back"]
        log = "\n".join([told[0], "I/WifiHAL(3): scanning", line, *told[1:], line])
        self.assertTrue(check_android.SCREEN_LINE.search(line))
        self.assertEqual(check_android.end_of(log), told)
        self.assertEqual(check_android.end_of(log, 1), told[-1:])

    def test_of_all_its_threads_it_shows_the_one_that_draws_and_the_phones(self):
        stacks = ("----- pid 7 at 2026-12-23 -----\nCmd line: x\n\n"
                  '"v.noventamillas" sysTid=7\n    #00 pc 1  libc.so (syscall+28)\n\n"Signal Catcher" sysTid=8\n    #00 pc 2  libc.so\n\n'
                  '"GLThread 42" sysTid=9\n    #00 pc 3  libEGL.so (eglSwapBuffers+4)\n')
        self.assertEqual(check_android.own_threads(stacks), ['"v.noventamillas" sysTid=7', "    #00 pc 1  libc.so (syscall+28)",
                                                             '"GLThread 42" sysTid=9', "    #00 pc 3  libEGL.so (eglSwapBuffers+4)"])
        self.assertEqual(check_android.own_threads("denied"), ["denied"])

    def test_the_measure_knows_the_games_first_word(self):
        self.assertTrue(measure_android.WORD.search("--------- beginning of main\nI/godot   : Godot Engine v4.7.2\n"))
        self.assertFalse(measure_android.WORD.search("--------- beginning of crash\nF/DEBUG   : org.godotengine.godot.gl.GLSurfaceView\n"))

    def test_the_measure_asks_the_check_only_for_what_it_has(self):
        source = (ROOT / "tools/build/measure_android.py").read_text(encoding="utf-8")
        phone = check_android.Phone()
        for name in set(re.findall(r"\bphone\.(\w+)", source)) - {"phone"}:
            self.assertTrue(hasattr(phone, name), f"check_android.Phone has no {name}")
        for name in set(re.findall(r"\bcheck\.(\w+)", source)):
            self.assertTrue(hasattr(check_android, name), f"check_android has no {name}")


class Checks(unittest.TestCase):
    def test_errors_are_told_from_the_engines_noise(self):
        said = ("ERROR: Attempt to disconnect a nonexistent connection from 'A'. Signal: 'tree_exiting', callable: ''.\n"
                "ERROR: 4 resources still in use at exit.\nSCRIPT ERROR: broken\nBUILD PASS fine\n")
        self.assertEqual(check.errors_in(said), ["SCRIPT ERROR: broken"])

    def test_a_run_cut_goes_on_with_no_more_than_it_had(self):
        last = check.goes_on("cut1", "BUILD kept seed=7 health=90.00\nBUILD kept seed=7 health=80.50\n", None)
        self.assertEqual(last, ("7", 80.5))
        self.assertEqual(check.goes_on("cut2", "BUILD on seed=7 health=80.40\n", last), ("7", 80.4))
        self.assertEqual(check.goes_on("cut2", "BUILD on seed=7 health=80.52\n", last), ("7", 80.52))
        for said in ("BUILD on seed=7 health=80.70\n", "BUILD on seed=8 health=80.00\n", "BUILD kept seed=7 health=80.00\n", ""):
            with self.assertRaises(check.CheckError):
                check.goes_on("cut2", said, last)

    def test_what_the_new_copy_reads_otherwise_is_named(self):
        old = "BUILD profile runs 2\nBUILD profile counts 0d6f092e01f5\n"
        self.assertEqual(check.lost(old, old + "BUILD profile hats 3\n"), [])
        self.assertEqual(check.lost(old, "BUILD profile runs 0\nBUILD PASS fine\n"), ["counts", "runs"])
        with self.assertRaises(check.CheckError):
            check.lost("BUILD PASS fine\n", old)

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


def field(number: int, value: "int | bytes | str") -> bytes:
    """One field of a protobuf message."""
    def varint(left: int) -> bytes:
        out = bytearray()
        while left > 127:
            out.append(left & 127 | 128)
            left >>= 7
        return bytes([*out, left])
    if isinstance(value, int):
        return varint(number << 3) + varint(value)
    value = value.encode() if isinstance(value, str) else value
    return varint(number << 3 | 2) + varint(len(value)) + value


def node(name: str, attributes: "dict[str, str | bool | int]", *children: bytes) -> bytes:
    """An element as aapt2 writes it: words as they are, a number and a yes or no as what they mean."""
    said = b""
    for key, value in attributes.items():
        meant = field(3, value) if isinstance(value, str) else field(6, field(7, field(8 if isinstance(value, bool) else 6, int(value))))
        said += field(4, field(1, "http://schemas.android.com/apk/res/android") + field(2, key) + meant)
    return field(1, field(3, name) + said + b"".join(field(5, child) for child in children))


def library(page: int) -> bytes:
    """An ELF of 64 bits with one part to load, laid out for pages of `page`."""
    head = bytearray(64)
    head[:5] = b"\x7fELF\x02"
    struct.pack_into("<Q", head, 32, 64)
    struct.pack_into("<HH", head, 54, 56, 1)
    part = bytearray(56)
    struct.pack_into("<I", part, 0, 1)
    struct.pack_into("<Q", part, 48, page)
    return bytes(head + part)


class Bundle(unittest.TestCase):
    """What build.py looks at before a bundle leaves (para-la-tienda)."""
    WANTED = ("io.github.nadie", "0.1.863", 863, ("arm64-v8a", "armeabi-v7a"))

    def faults(self, asks=("INTERNET", "VIBRATE"), page=bundle.PAGE, without="", debug=False, code=863, extra=None) -> list[str]:
        permissions = [node("uses-permission", {"name": f"android.permission.{name}"}) for name in asks]
        permissions.append(node("uses-permission", {"name": "io.github.nadie.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION"}))
        entries = {
            "BundleConfig.pb": b"", "base/dex/classes.dex": b"", "META-INF/UPLOAD.RSA": b"",
            "base/manifest/AndroidManifest.xml": node("manifest", {"package": "io.github.nadie", "versionName": "0.1.863", "versionCode": code},
                                                      *permissions, node("application", {"debuggable": debug})),
            "base/lib/arm64-v8a/libgodot_android.so": library(page), "base/lib/armeabi-v7a/libgodot_android.so": b"",
        } | (extra or {})
        with tempfile.TemporaryDirectory() as held:
            path = Path(held) / "a.aab"
            with zipfile.ZipFile(path, "w") as made:
                for name, data in entries.items():
                    if name != without:
                        made.writestr(name, data)
            return bundle.faults(path, *self.WANTED)

    def test_a_good_one_has_no_fault(self):
        self.assertEqual(self.faults(), [])

    def test_each_fault_is_named(self):
        for wrong, words in (({"asks": ("INTERNET", "VIBRATE", "READ_PHONE_STATE")}, "READ_PHONE_STATE"), ({"asks": ("INTERNET",)}, "it asks for android.permission.INTERNET"),
                             ({"page": 4096}, "pages of 16 KB"), ({"without": "base/lib/armeabi-v7a/libgodot_android.so"}, "no base/lib/armeabi-v7a"),
                             ({"without": "META-INF/UPLOAD.RSA"}, "nobody signed it"), ({"debug": True}, "a debug copy"), ({"code": 1}, "versionCode is 1 and not 863"),
                             ({"extra": {"base/lib/x86/libgodot_android.so": b""}}, "it is for arm64-v8a, armeabi-v7a, x86")):
            found = self.faults(**wrong)
            self.assertEqual(len(found), 1, found)
            self.assertIn(words, found[0])

    def test_it_says_what_ground_it_opens_on(self):
        def style(*entries: bytes) -> bytes:
            held = b"".join(field(3, entry) for entry in entries)
            for number in (2, 5, 2, 6, 3, 3, 2):
                held = field(number, held)
            return held
        ground = field(3, field(3, "android:attr/windowSplashScreenBackground"))
        other = field(3, field(3, "attr/postSplashScreenTheme")) + field(4, field(1, field(3, "style/GodotAppMainTheme")))
        for item, words in ((field(7, field(9, 0xFF081F3D)), "#ff081f3d"), (field(7, field(10, 0x081F3D)), "#ff081f3d"), (field(1, field(3, "mipmap/icon")), "mipmap/icon")):
            self.assertEqual(bundle.grounds(field(1, b"pool") + style(other, ground + field(4, item))), [words])
        self.assertEqual(bundle.grounds(style(other)), [])

    def test_it_wants_the_permissions_the_game_asks(self):
        presets = (ROOT / "game/export_presets.cfg").read_text(encoding="utf-8")
        asked = {f"android.permission.{name.upper()}" for name in re.findall(r"^permissions/(\w+)=true$", presets, re.M)}
        self.assertEqual(asked, bundle.PERMISSIONS)
        self.assertEqual(build.package_of(presets), check_android.PACKAGE)


def _pool(words: list[str], wide: bool) -> bytes:
    """A pool of strings as Android's tools write it."""
    offsets, text = [], b""
    for word in words:
        offsets.append(len(text))
        text += struct.pack("<H", len(word)) + word.encode("utf-16-le") + b"\0\0" if wide else bytes((len(word), len(word))) + word.encode() + b"\0"
    text += b"\0" * (-len(text) % 4)
    start = 28 + 4 * len(words)
    return struct.pack("<HHIIIIII", 1, 28, start + len(text), len(words), 0, 0 if wide else 0x100, start, 0) + struct.pack(f"<{len(words)}I", *offsets) + text


def _type(number: int, entries: list[bytes], short: bool = False) -> bytes:
    """One type of resource, with room for one entry more that is not there."""
    offsets, held = [], b""
    for entry in entries:
        offsets.append(len(held))
        held += entry
    if short:
        room = struct.pack(f"<{len(offsets) + 1}H", *(at // 4 for at in offsets), 0xFFFF)
        room += b"\0" * (-len(room) % 4)
    else:
        room = struct.pack(f"<{len(offsets) + 1}I", *offsets, 0xFFFFFFFF)
    start = 84 + len(room)
    return struct.pack("<HHIBBHII", 0x201, 84, start + len(held), number, 2 if short else 0, 0, len(entries) + 1, start) + bytes(64) + room + held


def _style(key: int, items: list[tuple[int, int, int]]) -> bytes:
    return struct.pack("<HHIII", 16, 1, key, 0, len(items)) + b"".join(struct.pack("<IHBBI", name, 8, 0, kind, value) for name, kind, value in items)


class Opening(unittest.TestCase):
    """sin-un-salto: the ground a phone shows from the tap on the icon to the game's first picture."""
    BLUE = 0xFF081F3D

    def table(self, items: list[tuple[int, int, int]], wide: bool = False, short: bool = False) -> bytes:
        types, keys = _pool(["attr", "style"], wide), _pool(["other", "windowSplashScreenBackground", "Start"], wide)
        attr = b"".join(struct.pack("<HHIIII", 16, 1, key, 0, 0, 0)[:16] for key in (0, 1))
        inside = types + keys + _type(1, [attr[:16], attr[16:]], short) + _type(2, [_style(2, items)], short)
        package = struct.pack("<HHII", 0x200, 288, 288 + len(inside), 0x7F) + bytes(256) + struct.pack("<IIIII", 288, 2, 288 + len(types), 3, 0) + inside
        words = _pool(["x"], wide)
        return struct.pack("<HHII", 2, 12, 12 + len(words) + len(package), 1) + words + package

    def test_the_presets_colour_is_the_ground(self):
        self.assertEqual(opening.colour_of((ROOT / "game/export_presets.cfg").read_text(encoding="utf-8")), self.BLUE)
        with self.assertRaises(opening.OpeningError):
            opening.colour_of("a=1")

    def test_every_style_that_names_the_ground_gets_the_colour_and_nothing_else_moves(self):
        names = [(0x01010058, 0x12, 0), (opening.OF_ANDROID, 1, 0x7F080001), (0x7F010001, 2, 0x01010031), (0x7F010000, 1, 0x7F080002)]
        for wide in (False, True):
            for short in (False, True):
                table = self.table(names, wide, short)
                made = opening.with_ground(table, self.BLUE)
                self.assertEqual(len(made), len(table))
                wanted = self.table([names[0], (opening.OF_ANDROID, 0x1C, self.BLUE), (0x7F010001, 0x1C, self.BLUE), names[3]], wide, short)
                self.assertEqual(made, wanted)

    def test_a_style_that_passes_on_the_librarys_own_is_left(self):
        passes = (opening.OF_ANDROID, 2, 0x7F010001)
        table = self.table([passes, (0x7F010001, 2, 0x01010031)])
        self.assertEqual(opening.with_ground(table, self.BLUE), self.table([passes, (0x7F010001, 0x1C, self.BLUE)]))
        for nothing in ([passes], [(0x01010058, 0x12, 0)]):
            with self.assertRaises(opening.OpeningError):
                opening.with_ground(self.table(nothing), self.BLUE)

    def test_the_copy_of_the_template_differs_only_in_its_table(self):
        with tempfile.TemporaryDirectory() as held:
            folder = Path(held)
            with zipfile.ZipFile(folder / "godot.apk", "w") as made:
                made.writestr("classes.dex", b"dex" * 100, zipfile.ZIP_DEFLATED)
                made.writestr(opening.TABLE, self.table([(opening.OF_ANDROID, 1, 0x7F080001)]))
            mine = opening.template_with_ground(folder / "godot.apk", folder / "mine.apk", self.BLUE)
            with zipfile.ZipFile(mine) as copy:
                self.assertEqual(copy.namelist(), ["classes.dex", opening.TABLE])
                self.assertEqual(copy.read("classes.dex"), b"dex" * 100)
                self.assertEqual(copy.getinfo(opening.TABLE).compress_type, zipfile.ZIP_STORED, "Android reads it where it lies")
                self.assertEqual(copy.read(opening.TABLE), self.table([(opening.OF_ANDROID, 0x1C, self.BLUE)]))
            with self.assertRaises(opening.OpeningError):
                opening.template_with_ground(folder / "none.apk", folder / "mine.apk", self.BLUE)

    def test_the_templates_are_those_of_the_godot_that_builds(self):
        with unittest.mock.patch.object(opening.sys, "platform", "linux"), unittest.mock.patch.dict(opening.os.environ, {"XDG_DATA_HOME": "/kept"}):
            self.assertEqual(opening.templates("4.7.2.stable.official.ed1daf0bf\n"), Path("/kept/godot/export_templates/4.7.2.stable"))
            self.assertEqual(opening.templates("4.8.rc1.official.0"), Path("/kept/godot/export_templates/4.8.rc1"))

    def test_only_what_godot_makes_by_itself_needs_the_template(self):
        presets = (ROOT / "game/export_presets.cfg").read_text(encoding="utf-8")
        mine = build.android_presets(presets, "0.1.9", 9, "android", False, Path("/held/mine.apk")).split('name="Android"')
        self.assertNotIn("/held/mine.apk", mine[0])
        self.assertIn('\ncustom_template/debug="/held/mine.apk"\ncustom_template/release="/held/mine.apk"\n', mine[1])
        # Gradle writes the preset's colour itself.
        self.assertIn('\ncustom_template/release=""\n', build.android_presets(presets, "0.1.9", 9, "android-store", False).split('name="Android"')[1])


CARD = "serie 1\nland 3 aaaaaaaaaaaaaaaa\nseas 100 bbbbbbbbbbbbbbbb\ndates 10 cccccccccccccccc\nwords 1 dddddddddddddddd\n"
DAY = datetime.date(2027, 3, 13)
NEXT_DAY = datetime.date(2027, 3, 14)


class Series(unittest.TestCase):
    """la-serie: the number, the card and what is made of them."""

    @contextlib.contextmanager
    def checkout(self, number: int = 1, card: str | None = None):
        """A checkout whose main holds the last release: `number` in the source and its `card`, if it had one."""
        with Versions.repository(self, "1.0") as (root, git, commit):
            (root / serie.NUMBER_FILE).parent.mkdir(parents=True)
            source = serie.with_number((ROOT / serie.NUMBER_FILE).read_text(encoding="utf-8"), number, 20261230)
            (root / serie.NUMBER_FILE).write_text(source, encoding="utf-8", newline="\n")
            (root / serie.CARD).parent.mkdir(parents=True)
            if card is not None:
                (root / serie.CARD).write_text(card, encoding="utf-8", newline="\n")
            commit("1.0", "the last release")
            git("switch", "-q", "-c", "release")
            yield root

    def now_of(self, root: Path) -> tuple[int, int]:
        source = (root / serie.NUMBER_FILE).read_text(encoding="utf-8")
        return serie.number_in(source), int(serie.SINCE_LINE.search(source).group(1))

    def test_one_changed_line_names_its_part(self):
        other = CARD.replace("bbbb", "eeee")
        self.assertEqual(serie.moved(CARD, other), ["seas"])
        said = serie.verdict(CARD, other)
        self.assertIn("the seas moved", said)
        self.assertNotIn("the land", said)
        self.assertIn("the next release is series 2", said)
        self.assertIn("deals what the last release dealt", serie.verdict(CARD, CARD))
        self.assertEqual(serie.moved(CARD, CARD + "oficios 10 ffffffffffffffff\n"), [], "a new part moved nothing")
        self.assertEqual([line.split(":")[0] for line in serie.differences(CARD, other)], ["seas"])
        self.assertEqual(serie.differences(CARD, CARD), [])

    def write(self, root: Path, now: str, raised: bool = False, today: datetime.date = DAY) -> int:
        return serie.write(now, serie.main_commit(root), root, raised=raised, today=today)

    def test_the_first_card_only_dates_the_number(self):
        with self.checkout() as root:
            self.assertEqual(self.write(root, CARD, raised=True), 1)
            self.assertEqual(self.now_of(root), (1, 20270313))
            written = serie.last_card(root)
            self.assertEqual(written, CARD.replace("serie 1\n", f"serie 1\ncommit {serie.main_commit(root)}\n"))
            self.assertEqual(self.write(root, CARD, today=NEXT_DAY), 1)
            self.assertEqual(self.now_of(root), (1, 20270313), "written again")

    def test_write_raises_the_number_only_when_it_must(self):
        with self.checkout(card=CARD) as root:
            self.write(root, CARD)
            self.assertEqual(self.now_of(root), (1, 20261230), "nothing moved")
        for now, raised in ((CARD.replace("bbbb", "eeee"), False), (CARD, True), (CARD.replace("seas 100 bbbbbbbbbbbbbbbb\n", ""), False)):
            with self.checkout(card=CARD) as root:
                self.assertEqual(self.write(root, now, raised), 2)
                self.assertEqual(self.now_of(root), (2, 20270313))
                self.assertTrue(serie.last_card(root).startswith(f"serie 2\ncommit {serie.main_commit(root)}\n"))

    def test_writing_again_in_one_release_never_raises_it_again(self):
        other = CARD.replace("bbbb", "eeee")
        for first, then, raised in ((other, other, False), (other, CARD.replace("bbbb", "ffff"), False), (CARD, CARD, True)):
            with self.checkout(card=CARD) as root:
                self.assertEqual(self.write(root, first, raised), 2)
                self.assertEqual(self.write(root, then, raised, NEXT_DAY), 2)
                self.assertEqual(self.now_of(root), (2, 20270313), "the number and its date stay")
                self.assertIn(then.split("\n")[2], serie.last_card(root))

    def test_a_part_moved_only_before_the_second_write_raises_it_then(self):
        with self.checkout(card=CARD) as root:
            self.assertEqual(self.write(root, CARD), 1)
            self.assertEqual(self.write(root, CARD.replace("bbbb", "eeee"), today=NEXT_DAY), 2)
            self.assertEqual(self.now_of(root), (2, 20270314))

    def test_a_number_raised_by_hand_is_refused(self):
        for now, number in ((CARD, 2), (CARD.replace("bbbb", "eeee"), 3)):
            with self.checkout(card=CARD) as root:
                path = root / serie.NUMBER_FILE
                path.write_text(serie.with_number(path.read_text(encoding="utf-8"), number, 20270101), encoding="utf-8", newline="\n")
                with self.assertRaisesRegex(serie.SerieError, f"refused: .*says series {number}, above"):
                    self.write(root, now)
                self.assertEqual((self.now_of(root), serie.last_card(root)), ((number, 20270101), CARD))

    def test_the_dates_numbers_and_the_words_may_not_move(self):
        for part in ("cccc", "dddd"):
            with self.checkout(card=CARD) as root:
                with self.assertRaisesRegex(serie.SerieError, "refused"):
                    self.write(root, CARD.replace(part, "eeee"), raised=True)
                self.assertEqual((self.now_of(root), serie.last_card(root)), ((1, 20261230), CARD))

    def test_a_card_is_read_from_what_a_program_or_a_phone_wrote(self):
        said = "Godot Engine\nI/godot: SERIE-CARD serie 1\nI/godot: SERIE-CARD land 3 ab\n03-13 I/godot( 12): SERIE-CARD end\n"
        self.assertEqual(serie.card_in(said), "serie 1\nland 3 ab\n")
        for cut in (said.replace("SERIE-CARD end", ""), "SERIE-CARD serie 1\nSERIE-CARD end\n"):
            with self.assertRaises(serie.SerieError):
                serie.card_in(cut)

    def test_the_phone_has_to_write_the_sources_card(self):
        with tempfile.TemporaryDirectory() as held:
            source = check_android.card_beside(Path(held) / "90-millas-1.0.9-android-emulator.apk")
            self.assertEqual(source.name, "90-millas-1.0.9-serie.txt")
            self.assertIn("no card", check_android.same_deal(lambda: "", source, 0.0)[0])
            source.write_text(CARD, encoding="utf-8")
            said = "".join(f"I/godot: SERIE-CARD {line}\n" for line in [*CARD.splitlines(), "end"])
            self.assertEqual(check_android.same_deal(lambda: said, source, 0.0), [])
            self.assertIn("seas", check_android.same_deal(lambda: said.replace("bbbb", "eeee"), source, 0.0)[0])
            self.assertIn("no whole card", check_android.same_deal(lambda: "", source, 0.0)[0])
        self.assertEqual(check.card_beside(Path("build/90-millas-1.0.9-linux.zip")).name, "90-millas-1.0.9-serie.txt")

    def test_the_emulators_copy_loads_the_card_after_the_games_autoloads(self):
        project = (ROOT / "game/project.godot").read_text(encoding="utf-8")
        with_it = build.with_card_autoload(project)
        added = 'SerieCard="*res://serie_card.gd"'
        self.assertEqual(with_it.replace("\n" + added, ""), project, "one line and nothing else")
        section = with_it[with_it.index("[autoload]"):].split("\n[")[0]
        self.assertEqual(section.strip().splitlines()[-1], added)

    def test_a_release_of_another_series_or_of_none_is_not_named(self):
        with Versions.repository(self, "1.0") as (root, git, commit):
            def series(number: int) -> None:
                path = root / serie.NUMBER_FILE
                path.parent.mkdir(parents=True, exist_ok=True)
                path.write_text(f"const NUMBER: int = {number}\n", encoding="utf-8")
                commit("1.0", f"series {number}")

            series(1)
            series(2)
            # main: 1.0.3 had no series, 1.0.4 has series 1 and 1.0.5 series 2.
            build.check_series("HEAD", ["1.0.5"], root)
            for other in ("1.0.3", "1.0.4"):
                with self.assertRaisesRegex(build.BuildError, f"series 2.*{other}"):
                    build.check_series("HEAD", ["1.0.5", other], root)
            # serie.py write has already put the new series on the card: the commit of the release still says its own.
            (root / "docs/release").mkdir(parents=True)
            (root / serie.CARD).write_text(CARD.replace("serie 1", "serie 2"), encoding="utf-8")
            with self.assertRaises(build.BuildError):
                build.check_series("HEAD", ["1.0.4"], root)
            build.check_series("HEAD~2", ["1.0.3"], root)


class Workflow(unittest.TestCase):
    def setUp(self):
        self.ci = CI.read_text(encoding="utf-8")
        self.build = BUILD.read_text(encoding="utf-8")
        self.android = ANDROID.read_text(encoding="utf-8")
        self.store = STORE.read_text(encoding="utf-8")
        self.wall = WALL.read_text(encoding="utf-8")

    def test_the_build_uses_the_checks_own_godot(self):
        for name in ("GODOT_VERSION", "GODOT_SHA512"):
            line = re.compile(rf'^  {name}: ".+"$', re.M)
            self.assertEqual(line.search(self.build).group(0), line.search(self.ci).group(0))
            self.assertEqual(line.search(self.android).group(0), line.search(self.ci).group(0))
            self.assertEqual(line.search(self.store).group(0), line.search(self.ci).group(0))
        # A Windows Godot, so another sum.
        version = re.compile(r'^  GODOT_VERSION: ".+"$', re.M)
        self.assertEqual(version.search(self.wall).group(0), version.search(self.ci).group(0))
        line = re.compile(r'^  TEMPLATES_SHA512: ".+"$', re.M)
        self.assertEqual(line.search(self.android).group(0), line.search(self.build).group(0))
        self.assertEqual(line.search(self.store).group(0), line.search(self.build).group(0))

    def test_it_runs_only_by_hand_and_writes_nothing_to_the_repository(self):
        triggers = self.build[self.build.index("\non:"):self.build.index("\npermissions:")]
        self.assertEqual(re.findall(r"^  (\w+):", triggers, re.M), ["workflow_dispatch"])
        self.assertIn("permissions:\n  contents: read\n", self.build)

    def test_a_fix_is_tried_against_every_copy_it_names(self):
        # el-remiendo: what is written in the box reaches the programs as text, never as part of a command.
        self.assertEqual(self.build.count("inputs.meets }}"), 1)
        self.assertIn("MEETS: ${{ inputs.meets }}\n", self.build)
        for said in ('older+=(--with "$zip")', '--window --card "build/$CARD" "${older[@]}"'):
            self.assertIn(said, self.build)
        self.assertEqual(self.build.count("build.outputs.older != '0'"), 2)

    def box(self, said: str) -> tuple[int, list[str], str]:
        """What the Build's own step asks of build.py with `said` in the box: (exit, each call, what it hands on)."""
        step = self.build[self.build.index("      - name: Build\n"):]
        script = textwrap.dedent(step[step.index("run: |\n") + 7:step.index("\n\n")])
        with tempfile.TemporaryDirectory() as held:
            folder = Path(held)
            (folder / "build").mkdir()
            (folder / "build/90-millas-1.0.9-windows.zip").touch()
            (folder / "build/90-millas-1.0.9-serie.txt").touch()
            stub = folder / "python3"
            stub.write_text('#!/bin/bash\necho "${*:3}" >> calls\n')
            stub.chmod(0o755)
            env = {"PATH": f"{folder}:{os.environ['PATH']}", "MEETS": said, "GITHUB_OUTPUT": str(folder / "output")}
            done = subprocess.run(["bash", "-c", script], cwd=folder, env=env, capture_output=True, check=False)
            calls = folder / "calls"
            return done.returncode, calls.read_text().splitlines() if calls.exists() else [], (folder / "output").read_text()

    def test_what_is_in_the_box(self):
        for empty in ("", " "):
            self.assertEqual(self.box(empty), (0, ["--for windows --for linux"], "older=0\nzip=90-millas-1.0.9-windows.zip\ncard=90-millas-1.0.9-serie.txt\n"))
        code, calls, output = self.box("1.0.7  1.0.8 ")
        self.assertEqual((code, output.splitlines()[0]), (0, "older=2"))
        self.assertEqual(calls, ["--which 1.0.7", "--which 1.0.8", "--for windows --for linux --meets 1.0.7 --meets 1.0.8",
                                 "--ref 1.0.7 --out build/older", "--ref 1.0.8 --out build/older"])
        # The Windows machine stops at five hours.
        self.assertEqual(self.box("1.0.1 1.0.2 1.0.3 1.0.4 1.0.5 1.0.6 1.0.7")[:2], (1, []))

    def test_actions_are_pinned_by_commit(self):
        for action in re.findall(r"uses: (\S+)", self.build + self.android + self.store + self.wall):
            self.assertRegex(action, r"@[0-9a-f]{40}$")

    def test_the_owners_key_is_only_for_a_copy_asked_by_hand(self):
        asked = re.findall(r"^ +\w+: (\$\{\{.*secrets\..*)$", self.store, re.M)
        self.assertEqual(len(asked), 3)
        self.assertEqual(self.store.count("secrets."), 3)
        for line in asked:
            self.assertTrue(line.startswith("${{ github.event_name == 'workflow_dispatch' && secrets."), line)
        self.assertNotIn("secrets.", self.android + self.build)
        self.assertIn("permissions:\n  contents: read\n", self.store)
        for path in re.findall(r'^      - "([^"]+)"$', self.store, re.M):
            self.assertTrue((ROOT / path).is_file(), path)

    def test_the_phone_is_played_when_what_only_it_uses_changes(self):
        for path in re.findall(r'^      - "([^"]+)"$', self.android, re.M):
            self.assertTrue(list(ROOT.glob(path)), f"{path} names nothing")
        used = [*ROOT.glob("game/**/touch_*.png"), *ROOT.glob("game/assets/fonts/touch_*"), *ROOT.glob("game/**/phone/*")]
        named = {file for path in re.findall(r'^      - "([^"]+)"$', self.android, re.M) for file in [*ROOT.glob(path), *ROOT.glob(f"{path}/*")]}
        self.assertEqual([file for file in used if "/tests/" not in file.as_posix() and ".godot" not in file.as_posix() and file not in named], [])


if __name__ == "__main__":
    unittest.main()
