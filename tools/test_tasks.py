"""Tests for tasks.py: entries under tasks/ land in the right place of TASKS.md, and bad ones are named."""
import contextlib
import io
import pathlib
import subprocess
import tempfile
import unittest

import tasks

ROOT = pathlib.Path(__file__).resolve().parents[1]

TASKS = """# Tasks

## 3. Milestone A

- [x] `walk`: done
- [ ] Hand playtest: walk

## 4. Milestone B

- [x] `raft`: done
  - [ ] The oars
- [ ] The wedding on the beach
- [ ] The wedding cake

### Follow-ups

## 5. Milestone C

Text only.
"""


class Folding(unittest.TestCase):
    def setUp(self) -> None:
        self._dir = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self._dir.name)
        (self.root / "tasks").mkdir()
        (self.root / "tasks" / "README.md").write_text("how to\n", encoding="utf-8")
        (self.root / "TASKS.md").write_text(TASKS, encoding="utf-8")

    def tearDown(self) -> None:
        self._dir.cleanup()

    def _entry(self, name: str, text: str) -> None:
        (self.root / "tasks" / f"{name}.md").write_text(text, encoding="utf-8")

    def _run(self, command: str) -> tuple[int, str]:
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            code = tasks.main([command, "--root", str(self.root)])
        return code, out.getvalue()

    def _tasks(self) -> str:
        return (self.root / "TASKS.md").read_text(encoding="utf-8")

    def test_a_new_box_goes_to_the_end_of_its_section(self) -> None:
        self._entry("swim", "## 3. Milestone A\n\n- [x] `swim`: done\n- [ ] Hand playtest: swim\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertEqual(self._tasks(), TASKS.replace(
            "- [ ] Hand playtest: walk\n", "- [ ] Hand playtest: walk\n- [x] `swim`: done\n- [ ] Hand playtest: swim\n"))
        self.assertEqual([path.name for path in (self.root / "tasks").iterdir()], ["README.md"])

    def test_the_heading_may_be_its_start(self) -> None:
        self._entry("swim", "## 3.\n- [x] `swim`: done\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertIn("- [ ] Hand playtest: walk\n- [x] `swim`: done\n\n## 4.", self._tasks())

    def test_closing_a_box_puts_the_ticked_line_in_its_place(self) -> None:
        self._entry("boda", "## 4. Milestone B\ncloses: The wedding on\n- [ ] Rice to throw\n- [x] `la-boda`: built\n  with a second line\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertEqual(self._tasks(), TASKS.replace(
            "- [ ] The wedding on the beach\n- [ ] The wedding cake\n",
            "- [x] `la-boda`: built\n  with a second line\n- [ ] The wedding cake\n- [ ] Rice to throw\n"))

    def test_an_indented_box_keeps_its_place_under_its_parent(self) -> None:
        self._entry("oars", "## 4. Milestone B\ncloses: The oars\n- [x] `los-remos`: built\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertIn("- [x] `raft`: done\n  - [x] `los-remos`: built\n", self._tasks())

    def test_two_entries_for_one_section_both_land(self) -> None:
        self._entry("b", "## 3. Milestone A\n- [x] `b`: done\n")
        self._entry("a", "## 3. Milestone A\n- [x] `a`: done\n\n## 5. Milestone C\n- [ ] later\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertIn("walk\n- [x] `a`: done\n- [x] `b`: done\n\n## 4.", self._tasks())
        self.assertTrue(self._tasks().endswith("Text only.\n- [ ] later\n"))

    def test_an_empty_section_takes_a_box(self) -> None:
        self._entry("a", "### Follow-ups\n- [ ] one\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertIn("### Follow-ups\n\n- [ ] one\n\n## 5.", self._tasks())

    def test_show_prints_and_changes_nothing(self) -> None:
        self._entry("swim", "## 3. Milestone A\n- [x] `swim`: done\n")
        code, out = self._run("show")
        self.assertEqual(code, 0)
        self.assertIn("- [x] `swim`: done", out)
        self.assertEqual(self._tasks(), TASKS)
        self.assertTrue((self.root / "tasks" / "swim.md").exists())

    def test_a_bad_entry_is_named_and_nothing_is_folded(self) -> None:
        self._entry("good", "## 3. Milestone A\n- [x] `good`: done\n")
        for text, reason in [
            ("", "it is empty"),
            ("- [x] no heading\n", "start with a heading"),
            ("## 9. Nowhere\n- [x] a\n", "no heading of TASKS.md fit"),
            ("## 3. Milestone A\n", "no box under"),
            ("## 3. Milestone A\nSome text.\n", "neither a heading"),
            ("## 4. Milestone B\ncloses: The oars\n- [ ] a\n", "closes more boxes than"),
            ("## 4. Milestone B\ncloses:\n- [x] a\n", "quotes no box"),
        ]:
            self._entry("bad", text)
            for command in ("check", "fold"):
                code, out = self._run(command)
                self.assertEqual(code, 1, text)
                self.assertIn("tasks/bad.md: ", out)
                self.assertIn(reason, out)
            self.assertEqual(self._tasks(), TASKS)
            self.assertTrue((self.root / "tasks" / "good.md").exists())

    def test_a_box_that_is_not_there_puts_the_line_at_the_end_with_a_note(self) -> None:
        for quote, count in [("The wedding", 2), ("`raft`", 0), ("The oars of another", 0)]:
            (self.root / "TASKS.md").write_text(TASKS, encoding="utf-8")
            self._entry("boda", f"## 4. Milestone B\ncloses: {quote}\n- [x] `la-boda`: built\n")
            self.assertEqual(self._run("check")[0], 0)
            code, out = self._run("fold")
            self.assertEqual(code, 0)
            self.assertIn(f"note: tasks/boda.md: {count} open boxes", out)
            self.assertEqual(self._tasks(), TASKS.replace("wedding cake\n", "wedding cake\n- [x] `la-boda`: built\n"))

    def test_two_entries_that_close_one_box_both_land(self) -> None:
        self._entry("a", "## 4. Milestone B\ncloses: The oars\n- [x] `a`: built\n")
        self._entry("b", "## 4. Milestone B\ncloses: The oars\n- [x] `b`: built too\n")
        self.assertEqual(self._run("fold")[0], 0)
        self.assertIn("  - [x] `a`: built\n", self._tasks())
        self.assertIn("wedding cake\n- [x] `b`: built too\n", self._tasks())

    def test_check_passes_good_entries(self) -> None:
        self._entry("swim", "## 3. Milestone A\n- [x] `swim`: done\n")
        self.assertEqual(self._run("check"), (0, "1 entries waiting under tasks/, all well formed\n"))


class TwoPullRequests(unittest.TestCase):
    """What the folder is for: two branches that add to one section merge without a conflict."""

    def test_two_branches_with_an_entry_each_merge_clean(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = pathlib.Path(folder)

            def git(*args: str) -> None:
                subprocess.run(["git", "-c", "user.name=t", "-c", "user.email=t@example.com", "-c", "commit.gpgsign=false", *args],
                               check=True, capture_output=True, cwd=root)

            (root / "tasks").mkdir()
            (root / "tasks" / "README.md").write_text("how to\n", encoding="utf-8")
            (root / "TASKS.md").write_text(TASKS, encoding="utf-8")
            git("init", "-q", "-b", "main")
            git("add", "-A")
            git("commit", "-q", "-m", "base")
            for name in ("a", "b"):
                git("switch", "-q", "-c", name, "main")
                (root / "tasks" / f"{name}.md").write_text(f"## 3. Milestone A\n- [x] `{name}`: done\n", encoding="utf-8")
                git("add", "-A")
                git("commit", "-q", "-m", name)
            git("merge", "-q", "--no-edit", "a")
            text, problems, notes = tasks.folded(root)
            self.assertEqual((problems, notes), ([], []))
            self.assertIn("- [x] `a`: done\n- [x] `b`: done\n", text)


class TheProject(unittest.TestCase):
    def test_every_waiting_entry_fits_tasks_md(self) -> None:
        self.assertEqual(tasks.folded(ROOT)[1], [])

    def test_folding_nothing_changes_nothing(self) -> None:
        with tempfile.TemporaryDirectory() as folder:
            root = pathlib.Path(folder)
            (root / "tasks").mkdir()
            text = (ROOT / "TASKS.md").read_text(encoding="utf-8")
            (root / "TASKS.md").write_text(text, encoding="utf-8")
            self.assertEqual(tasks.folded(root), (text, [], []))


if __name__ == "__main__":
    unittest.main()
