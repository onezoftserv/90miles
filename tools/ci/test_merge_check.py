"""Tests for merge_check.py: two changes that are each green alone and break main together are
caught before the second one is merged, and nothing in the caller's checkout moves."""
import contextlib
import io
import os
import pathlib
import re
import stat
import subprocess
import sys
import tempfile
import unittest
from unittest import mock

import merge_check

ROOT = pathlib.Path(__file__).resolve().parents[2]

# Stands in for Godot. A unit test "passes" when every item in the project is as short as the
# project's rule says; the import logs an error for an item with "broken" in it, and GUT's own when GitHub does
# not say which version is the newest, which fails nothing.
FAKE_GODOT = f"""#!{sys.executable} -I
import json, os, pathlib, sys
with open(os.environ["CALLS"], "a") as calls:
    print(*sys.argv[1:], file=calls)
game = pathlib.Path(sys.argv[sys.argv.index("--path") + 1])
items = [file.read_text() for file in (game / "items").glob("*.tres")]
if "--import" in sys.argv:
    print("ERROR: cannot read it" if any("broken" in item for item in items) else "imported")
    print("ERROR: [GUT] Could not get version info, response code:  403 (API rate limit exceeded)")
for config in [a for a in sys.argv if a.startswith("-gconfig=")]:
    longest = int((game / "rule.gd").read_text())
    for path in json.load(open(config[len("-gconfig="):]))["tests"]:
        print(path)
        if any(len(item) > longest for item in items):
            print("    [Failed]:  an item's card is too long")
            sys.exit(1)
"""


class TheChecks(unittest.TestCase):
    def test_only_unit_test_scripts_are_picked_from_the_changed_files(self) -> None:
        self.assertEqual(merge_check.test_scripts([
            "game/tests/unit/test_item_card.gd", "game/tests/unit/test_item_card.gd.uid", "game/tests/unit/helpers/shell.gd",
            "game/tests/manual/coop_full_run.gd", "tools/ci/test_changed.py"]), {"res://tests/unit/test_item_card.gd"})

    def test_it_runs_the_same_tool_tests_as_ci(self) -> None:
        workflow = (ROOT / ".github/workflows/ci.yml").read_text(encoding="utf-8")
        job = re.search(r"^  godot:\n(.*?)^  \w+:\n", workflow, re.MULTILINE | re.DOTALL)
        assert job is not None
        self.assertEqual(sorted(re.findall(r"python3 -I (.+)", job[1].replace("'", ""))), sorted(merge_check.TOOL_TESTS))

    def test_the_slow_tool_tests_run_when_either_side_changed_their_folder(self) -> None:
        art, audio, *quick = merge_check.TOOL_TESTS
        self.assertEqual(merge_check.tool_tests(["game/assets/art/items/coco.png"]), quick)
        self.assertEqual(merge_check.tool_tests(["game/project.godot", "tools/art/test_items.py"]), [art, *quick])
        self.assertEqual(merge_check.tool_tests(["tools/audio/mix.json"]), [audio, *quick])

    def test_a_refused_version_lookup_is_no_error_of_ours(self) -> None:
        lookup = "ERROR: [GUT] Could not get version info, response code:  403 (API rate limit exceeded.)"
        self.assertIsNone(merge_check._ERROR.search(f"imported\n{lookup}\ndone"))
        for ours in ("ERROR: cannot read it", "SCRIPT ERROR: Parse Error", "ERROR: [GUT] Invalid version data"):
            self.assertIsNotNone(merge_check._ERROR.search(f"{lookup}\n{ours}"))

    def test_the_test_that_loads_every_script_exists(self) -> None:
        self.assertTrue((ROOT / "game" / merge_check.ALWAYS[len("res://"):]).is_file())


class InARepository(unittest.TestCase):
    """main() on a scratch repository: main and a change that parted from it one commit ago."""

    def setUp(self) -> None:
        self._dir = tempfile.TemporaryDirectory()
        root = pathlib.Path(self._dir.name)
        self.calls = root / "calls"
        self.calls.touch()
        self.godot = root / "godot"
        self.godot.write_text(FAKE_GODOT, encoding="utf-8")
        self.godot.chmod(self.godot.stat().st_mode | stat.S_IXUSR)
        self.repo = root / "repo"
        self.repo.mkdir()
        self._back = os.getcwd()
        os.chdir(self.repo)
        # No git identity, as on a CI runner: the check must not need one.
        no_identity = {"GIT_CONFIG_GLOBAL": os.devnull, "GIT_CONFIG_SYSTEM": os.devnull, "GIT_CONFIG_COUNT": "1",
                       "GIT_CONFIG_KEY_0": "user.useConfigOnly", "GIT_CONFIG_VALUE_0": "true"}
        for patch in (mock.patch.dict(os.environ, no_identity, CALLS=str(self.calls)), mock.patch.object(merge_check, "TOOL_TESTS", ["tools/count.py"])):
            patch.start()
            self.addCleanup(patch.stop)
        self._git("init", "-q", "-b", "main")
        self._commit({"game/.gutconfig.json": '{"dirs": ["res://tests/unit"]}', "game/rule.gd": "20", "game/items/coco.tres": "coco",
                      "game/tests/unit/test_suite_integrity.gd": "", "game/tests/unit/test_other.gd": "",
                      "tools/count.py": "import glob, sys\nsys.exit(len(glob.glob('game/items/*')) != 1)\n", "docs/plan.md": "plan"})
        self._git("branch", "change")

    def tearDown(self) -> None:
        os.chdir(self._back)
        self._dir.cleanup()

    def _git(self, *args: str) -> str:
        return subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@localhost", "-c", "commit.gpgsign=false", *args],
                              check=True, capture_output=True, text=True).stdout

    def _commit(self, files: dict[str, str]) -> None:
        for name, text in files.items():
            path = pathlib.Path(name)
            path.parent.mkdir(parents=True, exist_ok=True)
            path.write_text(text, encoding="utf-8")
        self._git("add", "-A")
        self._git("commit", "-qm", "work")

    def _check(self, on_main: dict[str, str], on_change: dict[str, str]) -> tuple[int, str]:
        """merge_check on a main and a change with these files, called from a checkout in use."""
        self._commit(on_main)
        self._git("switch", "-q", "change")
        self._commit(on_change)
        pathlib.Path("game/rule.gd").write_text("not committed", encoding="utf-8")
        status = self._git("status", "--porcelain", "--branch")
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            code = merge_check.main(["change", "--base", "main", "--godot", str(self.godot)])
        self.assertEqual(self._git("status", "--porcelain", "--branch"), status, "the checkout is as it was")
        self.assertEqual(self._git("worktree", "list").count("\n"), 1, "no scratch checkout is left")
        return code, out.getvalue()

    def test_two_changes_that_fit_pass_with_the_tests_both_changed(self) -> None:
        code, out = self._check({"game/rule.gd": "10", "game/tests/unit/test_card.gd": ""},
                                {"game/items/coco.tres": "un coco", "game/tests/unit/test_coco.gd": ""})
        self.assertEqual(code, 0, out)
        self.assertEqual(sum(int(count) for count in re.findall(r"(\d+) unit test scripts: passed", out)), 3, out)
        self.assertIn("res://tests/smoke.gd", self.calls.read_text())
        self.assertEqual(self.calls.read_text().count("--import"), 2)

    def test_a_new_rule_on_main_meets_the_changes_content(self) -> None:
        code, out = self._check({"game/rule.gd": "10", "game/tests/unit/test_card.gd": ""}, {"game/items/coco.tres": "un coco americano"})
        self.assertEqual(code, 1, out)
        self.assertIn("[Failed]:  an item's card is too long", out)

    def test_a_tool_test_that_counts_fails_when_both_add_one(self) -> None:
        count = "import glob, sys\nsys.exit(len(glob.glob('game/items/*')) != 2)\n"
        code, out = self._check({"game/items/mango.tres": "mango", "tools/count.py": count}, {"game/items/agua.tres": "agua", "tools/count.py": count})
        self.assertEqual(code, 1, out)
        self.assertIn("python3 -I tools/count.py failed", out)

    def test_an_error_line_fails_the_import(self) -> None:
        code, out = self._check({"game/rule.gd": "10"}, {"game/items/coco.tres": "broken"})
        self.assertEqual(code, 1, out)
        self.assertIn("ERROR: cannot read it", out)

    def test_a_conflict_is_named(self) -> None:
        code, out = self._check({"game/rule.gd": "10"}, {"game/rule.gd": "11"})
        self.assertEqual(code, 1, out)
        self.assertIn("conflicts with main in:\ngame/rule.gd", out)

    def test_documents_on_one_side_need_nothing(self) -> None:
        code, out = self._check({"docs/plan.md": "new plan"}, {"game/rule.gd": "10"})
        self.assertEqual((code, self.calls.read_text()), (0, ""), out)

    def test_documents_still_must_not_conflict(self) -> None:
        code, out = self._check({"docs/plan.md": "new plan"}, {"docs/plan.md": "another plan"})
        self.assertEqual(code, 1, out)
        self.assertIn("docs/plan.md", out)


if __name__ == "__main__":
    unittest.main()
