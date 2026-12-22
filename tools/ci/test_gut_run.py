"""Tests for gut_run.py: the processes together run every unit test script exactly once, and any
failure, crash, time-out or script that never ran fails the run."""
import contextlib
import io
import json
import os
import pathlib
import stat
import sys
import tempfile
import time
import unittest

import gut_run

GAME = pathlib.Path(__file__).resolve().parents[2] / "game"

# Stands in for Godot: "runs" the config's scripts, printing what GUT prints. A script's name says
# what it does: fail (exit 1), crash (stop half way), skipped (never starts), hang, or pass.
FAKE_GODOT = f"""#!{sys.executable} -I
import json, os, sys, time
config = json.load(open(next(a for a in sys.argv if a.startswith("-gconfig="))[len("-gconfig="):]))
assert config["dirs"] == [] and "-gexit" in sys.argv and "--headless" in sys.argv
print("user data in", os.environ["XDG_DATA_HOME"])
print("clock", "start", time.monotonic(), *config["tests"])
failed = 0
for path in config["tests"]:
    if "skipped" in path:
        continue
    print("\\x1b[4m\\n\\n" + path, flush=True)
    if "crash" in path:
        os._exit(139)
    if "hang" in path:
        time.sleep(60)
    failed += "fail" in path
time.sleep(0.2)
print("clock", "end", time.monotonic(), *config["tests"])
print("\\x1b[33m= Run Summary", flush=True)
print("\\x1b[0m" + "\\n".join(config["tests"]))
sys.exit(1 if failed else 0)
"""


def _touch(root: pathlib.Path, relative: str) -> None:
    path = root / relative
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text("", encoding="utf-8")


def _names(count: int) -> list[str]:
    return [f"res://tests/unit/test_{n:03d}.gd" for n in range(count)]


class Dealing(unittest.TestCase):
    """How the scripts are split into groups."""

    def test_the_groups_cover_every_script_once_in_name_order(self) -> None:
        paths = _names(60)
        times = {path: float(n % 7 + 1) for n, path in enumerate(paths[:40])}
        for count in range(1, 14):
            groups = gut_run.deal(paths, times, count)
            self.assertEqual(len(groups), count)
            self.assertEqual(sorted(path for group in groups for path in group), paths, f"{count} groups")
            for group in groups:
                self.assertEqual(group, sorted(group), f"{count} groups: in name order")

    def test_the_groups_take_about_as_long_as_each_other(self) -> None:
        paths = _names(60)
        times = {path: 100.0 / (n + 1) for n, path in enumerate(paths)}
        loads = [sum(times[path] for path in group) for group in gut_run.deal(paths, times, 4)]
        self.assertLess(max(loads) - min(loads), 3.0, str(loads))

    def test_a_new_changed_or_deleted_script_moves_no_other(self) -> None:
        paths = _names(60)
        times = {path: float(n % 7 + 1) for n, path in enumerate(paths[:40])}
        before = gut_run.deal(paths, times, 12)
        changed = [path for path in paths if path not in (paths[3], paths[50])]
        changed += ["res://tests/unit/test_0005_new.gd", "res://tests/unit/test_aaa.gd"]
        for group, now in zip(before, gut_run.deal(changed, times, 12)):
            self.assertEqual([path for path in now if path in paths], [path for path in group if path in changed])

    def test_the_runners_share_the_groups_out(self) -> None:
        groups = [[str(n)] for n in range(12)]
        shares = [gut_run.runner_groups(groups, index, 3) for index in (1, 2, 3)]
        self.assertEqual([len(share) for share in shares], [4, 4, 4])
        self.assertCountEqual([group for share in shares for group in share], groups)

    def test_a_runner_or_a_deal_that_cannot_be_is_refused(self) -> None:
        for index, count in [(0, 3), (4, 3), (1, 0)]:
            with self.assertRaises(ValueError):
                gut_run.runner_groups([["a"]], index, count)
        with self.assertRaises(ValueError):
            gut_run.deal(["res://tests/unit/test_a.gd"], {}, 0)


class ScratchProject(unittest.TestCase):
    """A scratch project: four test scripts (one in a subfolder), a helper, a .uid and a stray."""

    def setUp(self) -> None:
        self._dir = tempfile.TemporaryDirectory()
        self.root = pathlib.Path(self._dir.name)
        self.game = self.root / "game"
        for relative in [
            "tests/unit/test_b.gd", "tests/unit/test_a.gd", "tests/unit/test_a.gd.uid",
            "tests/unit/helper.gd", "tests/unit/deep/test_d.gd", "tests/unit/test_c.gd",
            "tests/manual/test_stray.gd",
        ]:
            _touch(self.game, relative)
        self.config = {
            "dirs": ["res://tests/unit/"], "include_subdirs": True, "prefix": "test_", "suffix": ".gd",
            "should_exit": True, "log_level": 1,
            "pre_run_script": "res://tests/hooks/pre_run.gd", "post_run_script": "res://tests/hooks/post_run.gd",
        }
        self._write_config(self.config)
        self.godot = self.root / "godot"
        self.godot.write_text(FAKE_GODOT, encoding="utf-8")
        self.godot.chmod(self.godot.stat().st_mode | stat.S_IXUSR)
        self.times = self.root / "times.json"

    def tearDown(self) -> None:
        self._dir.cleanup()

    def _write_config(self, config: dict) -> None:
        (self.game / ".gutconfig.json").write_text(json.dumps(config), encoding="utf-8")

    def _main(self, *extra: str) -> tuple[int, str]:
        """main() on the scratch project with the stand-in Godot: its exit code and what it printed."""
        out = io.StringIO()
        with contextlib.redirect_stdout(out), contextlib.redirect_stderr(out):
            code = gut_run.main(["--game", str(self.game), "--godot", str(self.godot), "--times", str(self.times), *extra])
        return code, out.getvalue()

    def test_it_collects_what_gut_collects_sorted(self) -> None:
        self.assertEqual(gut_run.collect(self.game, self.config), [
            "res://tests/unit/deep/test_d.gd", "res://tests/unit/test_a.gd",
            "res://tests/unit/test_b.gd", "res://tests/unit/test_c.gd",
        ])

    def test_without_subfolders_it_keeps_to_the_folder(self) -> None:
        flat = dict(self.config, include_subdirs=False)
        self.assertNotIn("res://tests/unit/deep/test_d.gd", gut_run.collect(self.game, flat))

    def test_the_config_keeps_the_settings_and_hooks_and_lists_only_the_group(self) -> None:
        tests = ["res://tests/unit/test_a.gd"]
        out = gut_run.group_config(self.config, tests)
        self.assertEqual(out["dirs"], [])
        self.assertEqual(out["tests"], tests)
        for key in ["prefix", "suffix", "should_exit", "log_level", "pre_run_script", "post_run_script"]:
            self.assertEqual(out[key], self.config[key], key)
        self.assertEqual(self.config["dirs"], ["res://tests/unit/"], "the project's config is left alone")

    def test_a_run_whose_scripts_all_pass_passes(self) -> None:
        code, out = self._main("--processes", "2")
        self.assertEqual(code, 0, out)
        for path in gut_run.collect(self.game, self.config):
            self.assertIn(path, out)

    def test_the_runners_together_run_every_script(self) -> None:
        seen: set[str] = set()
        for index in ("1", "2", "3"):
            code, out = self._main("--processes", "2", "--shard", index, "--of", "3")
            self.assertEqual(code, 0, out)
            ran = gut_run.record([out])
            self.assertFalse(seen & set(ran), "no script runs twice")
            seen |= set(ran)
        self.assertEqual(sorted(seen), gut_run.collect(self.game, self.config))

    def test_every_process_has_its_own_user_folder(self) -> None:
        _, out = self._main("--processes", "2")
        folders = [line for line in out.splitlines() if line.startswith("user data in")]
        self.assertEqual(len(folders), len(set(folders)))
        self.assertGreaterEqual(len(folders), 1)

    def test_a_script_that_asks_for_it_runs_by_itself_first(self) -> None:
        timed = "res://tests/unit/test_c_timed.gd"
        (self.game / "tests/unit/test_c_timed.gd").write_text(f"extends GutTest\n{gut_run.ALONE_MARK}\n", encoding="utf-8")
        code, out = self._main("--processes", "3")
        self.assertEqual(code, 0, out)
        spans: dict[str, list[float]] = {}
        for line in out.splitlines():
            if line.startswith("clock "):
                _, _, at, *tests = line.split()
                spans.setdefault(" ".join(tests), []).append(float(at))
        self.assertIn(timed, spans, "in a process of its own")
        ended = spans.pop(timed)[1]
        self.assertGreaterEqual(len(spans), 1)
        for tests, (started, _) in spans.items():
            self.assertGreater(started, ended, tests)
        self.assertIn(timed, self._main("--processes", "1", "--shard", "1", "--of", "2")[1])
        self.assertNotIn(timed, self._main("--processes", "1", "--shard", "2", "--of", "2")[1])

    def test_a_failing_script_fails_the_run_and_its_output_is_shown(self) -> None:
        _touch(self.game, "tests/unit/test_fail.gd")
        code, out = self._main("--processes", "3")
        self.assertEqual(code, 1, out)
        self.assertIn("exited with 1", out)
        self.assertIn("test_fail.gd", out)

    def test_a_crash_fails_the_run_and_names_what_never_ran(self) -> None:
        _touch(self.game, "tests/unit/test_a_crash.gd")
        code, out = self._main("--processes", "1")
        self.assertEqual(code, 1, out)
        self.assertIn("exited with 139", out)
        self.assertRegex(out, r"scripts never ran: .*test_c\.gd")

    def test_a_script_godot_leaves_out_fails_the_run_though_it_exits_0(self) -> None:
        _touch(self.game, "tests/unit/test_skipped.gd")
        code, out = self._main("--processes", "2")
        self.assertEqual(code, 1, out)
        self.assertNotIn("exited with", out)
        self.assertRegex(out, r"1 of its \d scripts never ran: res://tests/unit/test_skipped\.gd")

    def test_a_process_that_hangs_is_stopped_and_fails_the_run(self) -> None:
        _touch(self.game, "tests/unit/test_hang.gd")
        began = time.monotonic()
        code, out = self._main("--processes", "2", "--timeout", "2")
        self.assertLess(time.monotonic() - began, 20.0)
        self.assertEqual(code, 1, out)
        self.assertIn("ran out of time in res://tests/unit/test_hang.gd", out)

    def test_it_fails_when_it_finds_no_scripts_or_there_is_no_such_runner(self) -> None:
        self.assertEqual(self._main("--shard", "4", "--of", "3")[0], 2)
        self._write_config(dict(self.config, prefix="nothing_"))
        self.assertEqual(self._main()[0], 1)

    def test_the_times_come_from_the_logs_of_whole_runs(self) -> None:
        logs = []
        for number, seconds in enumerate((4.0, 6.0, 20.0)):
            log = self.root / f"run{number}.log"
            line = gut_run.TIMES_MARK + json.dumps({"res://tests/unit/test_a.gd": seconds})
            log.write_text(f"2026-12-22T03:00:00.0000000Z {line}\nother\n", encoding="utf-8")
            logs.append(str(log))
        self.assertEqual(self._main("--record", *logs)[0], 0)
        self.assertEqual(json.loads(self.times.read_text(encoding="utf-8")), {"res://tests/unit/test_a.gd": 6.0})
        (self.root / "empty.log").write_text("nothing\n", encoding="utf-8")
        self.assertEqual(self._main("--record", str(self.root / "empty.log"))[0], 1)


class TheProject(unittest.TestCase):
    """The real game/.gutconfig.json: CI's groups run every test_*.gd under tests/unit once."""

    def test_the_groups_run_every_unit_test_script_once(self) -> None:
        config = json.loads((GAME / ".gutconfig.json").read_text(encoding="utf-8"))
        times = json.loads(gut_run.TIMES_FILE.read_text(encoding="utf-8"))
        on_disk = sorted("res://" + path.relative_to(GAME).as_posix() for path in (GAME / "tests" / "unit").rglob("test_*.gd"))
        self.assertGreater(len(on_disk), 100)
        paths = gut_run.collect(GAME, config)
        alone = [path for path in paths if gut_run.runs_alone(GAME, path)]
        self.assertIn("res://tests/unit/test_terrain_build_time.gd", alone)
        groups = gut_run.deal([path for path in paths if path not in alone], times, 16)
        joined = [path for index in (1, 2, 3, 4) for group in gut_run.runner_groups(groups, index, 4) for path in group]
        self.assertEqual(sorted(joined + alone), on_disk)


if __name__ == "__main__":
    unittest.main()
