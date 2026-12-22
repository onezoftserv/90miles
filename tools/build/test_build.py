"""tools/build without Godot and without the network (el-paquete)."""
import re
import subprocess
import sys
import tempfile
import unittest
import zipfile
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import build  # noqa: E402
import check  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
CI = ROOT / ".github/workflows/ci.yml"
BUILD = ROOT / ".github/workflows/build.yml"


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

    def test_every_licence_file_goes_along(self):
        found = build.licence_files(ROOT / "game")
        for name in ("CREDITS.md", "fonts - PressStart2P-OFL.txt", "art - creatures - License.txt"):
            self.assertIn(name, found)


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

    def test_the_build_uses_the_checks_own_godot(self):
        for name in ("GODOT_VERSION", "GODOT_SHA512"):
            line = re.compile(rf'^  {name}: ".+"$', re.M)
            self.assertEqual(line.search(self.build).group(0), line.search(self.ci).group(0))

    def test_it_runs_only_by_hand_and_writes_nothing_to_the_repository(self):
        triggers = self.build[self.build.index("\non:"):self.build.index("\npermissions:")]
        self.assertEqual(re.findall(r"^  (\w+):", triggers, re.M), ["workflow_dispatch"])
        self.assertIn("permissions:\n  contents: read\n", self.build)

    def test_actions_are_pinned_by_commit(self):
        for action in re.findall(r"uses: (\S+)", self.build):
            self.assertRegex(action, r"@[0-9a-f]{40}$")


if __name__ == "__main__":
    unittest.main()
