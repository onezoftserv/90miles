"""Tests for changed.py: only a pull request made of documents alone skips the long checks."""
import contextlib
import io
import os
import pathlib
import re
import subprocess
import tempfile
import unittest

import changed

ROOT = pathlib.Path(__file__).resolve().parents[2]


class Documents(unittest.TestCase):
    def test_documents_alone_skip_the_long_checks(self) -> None:
        self.assertFalse(changed.needs_full_run(["TASKS.md", "tasks/la-boda.md", "docs/ISLANDS.md", "docs/art/boat.png", "openspec/specs/audio/spec.md"]))

    def test_one_other_file_brings_every_check(self) -> None:
        for path in ["game/scripts/data/item_data.gd", "game/assets/CREDITS.md", "game/project.godot", "tools/ci/changed.py",
                     ".github/workflows/ci.yml", ".gitattributes", "backend/README.md", "docs.gd", "openspec.md/x.gd"]:
            self.assertTrue(changed.needs_full_run(["TASKS.md", path]), path)

    def test_no_change_at_all_gets_every_check(self) -> None:
        self.assertTrue(changed.needs_full_run([]))


class InARepository(unittest.TestCase):
    """main() on a scratch repository: a commit on main, then one change on top."""

    def setUp(self) -> None:
        self._dir = tempfile.TemporaryDirectory()
        self._back = os.getcwd()
        os.chdir(self._dir.name)
        self._git("init", "-q")
        self._write("game/rules.gd", "extends Node\n" * 30)
        self._write("docs/plan.md", "plan\n")
        self._commit()

    def tearDown(self) -> None:
        os.chdir(self._back)
        self._dir.cleanup()

    def _git(self, *args: str) -> None:
        subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false", *args],
                       check=True, capture_output=True)

    def _write(self, path: str, text: str) -> None:
        file = pathlib.Path(path)
        file.parent.mkdir(parents=True, exist_ok=True)
        file.write_text(text, encoding="utf-8")

    def _commit(self) -> None:
        self._git("add", "-A")
        self._git("commit", "-q", "-m", "change")

    def _answer(self, base: str) -> str:
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(io.StringIO()):
            self.assertEqual(changed.main(["--base", base]), 0)
        return out.getvalue()

    def test_a_change_to_a_document(self) -> None:
        self._write("docs/plan.md", "a new plan\n")
        self._commit()
        self.assertEqual(self._answer("HEAD^1"), "full=false\n")

    def test_a_change_to_the_game(self) -> None:
        self._write("game/rules.gd", "extends Node2D\n")
        self._commit()
        self.assertEqual(self._answer("HEAD^1"), "full=true\n")

    def test_a_script_moved_into_the_documents_is_a_change_to_the_game(self) -> None:
        self._git("mv", "game/rules.gd", "docs/rules.gd")
        self._commit()
        self.assertEqual(self._answer("HEAD^1"), "full=true\n")

    def test_a_push_or_a_missing_base_gets_every_check(self) -> None:
        self.assertEqual(self._answer(""), "full=true\n")
        self.assertEqual(self._answer("HEAD^1"), "full=true\n", "the first commit has no parent")


class TheProject(unittest.TestCase):
    def test_no_check_reads_the_documents(self) -> None:
        """What lets a documents-only change skip the tests: the game, its unit tests and the smoke
        run never open a file under docs/, openspec/ or tasks/, or a Markdown file at the top. (The manual
        capture scripts write pictures there; no check runs them.)"""
        outside = re.compile(r"""["'](?:res://)?\.\./(?:docs|openspec|tasks)\b|["'](?:res://)?\.\./[^"'/]+\.md["']""")
        found = []
        for script in sorted((ROOT / "game").rglob("*.gd")):
            relative = script.relative_to(ROOT).as_posix()
            if relative.startswith(("game/tests/manual/", "game/addons/")):
                continue
            if outside.search(script.read_text(encoding="utf-8")):
                found.append(relative)
        self.assertEqual(found, [])


if __name__ == "__main__":
    unittest.main()
