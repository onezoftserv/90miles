"""Runs the GUT unit tests on every core: several headless Godot processes side by side, and in CI
several runners side by side too (ci.yml, job `gut`).

GUT runs one test after another on one core, so a whole run takes over an hour on a CI runner that
has four. This script lists the test scripts GUT would collect from game/.gutconfig.json (file names
that start with "prefix" and end with "suffix" in its "dirs", in subfolders too when
"include_subdirs" is set), deals them into runners x processes groups of about equal length, and
runs this runner's groups at once, one Godot process each, with the project's own GUT settings and
hooks. Every process has its own user:// folder.

It is as strict as one GUT run, and one check stricter. It fails when any process fails, crashes or
runs out of time, and also when a script that was dealt to a process never started there. Nothing is
run again: a test that fails once fails the run.

A test with a limit in real time measures the machine as much as the game, and four busy cores make
it up to three times slower (test_terrain_build_time.gd, 2026-12-22). A script with the line
"## gut_run: alone" runs by itself, before the others start, on the first runner.

How the scripts are dealt: tools/ci/gut_times.json holds how long each script took on CI. The
scripts it names go longest first, each to the group with the least so far; a script it does not
name goes to the group a CRC-32 of its path picks. So the groups depend only on that file and on the
script's own path: a new, changed or deleted test never moves another one to a different group, and a
script's neighbours stay put. A group runs in name order. Deal again (--record) when the groups in
CI drift apart; a test that fails only in a new group leans on the script before it, so make it
stand alone.

Standard library only. From the repository root, after the import:
    python3 -I tools/ci/gut_run.py --godot godot                       # the whole suite, every core
    python3 -I tools/ci/gut_run.py --godot godot --shard 1 --of 3      # one CI runner's part
    python3 -I tools/ci/gut_run.py --record run1.log run2.log          # new times from CI job logs
"""
from __future__ import annotations

import argparse
import json
import os
import re
import signal
import statistics
import subprocess
import sys
import tempfile
import threading
import time
import zlib
from pathlib import Path

RES = "res://"
TIMES_FILE = Path(__file__).resolve().with_name("gut_times.json")
TIMES_MARK = "GUT_TIMES "
ALONE_MARK = "## gut_run: alone"
GUT = "res://addons/gut/gut_cmdln.gd"
_COLOUR = re.compile(r"\x1b\[[0-9;]*m")


def res_to_path(game: Path, res_path: str) -> Path:
    """The file path of a res:// path inside the Godot project folder `game`."""
    if not res_path.startswith(RES):
        raise ValueError(f"not a res:// path: {res_path}")
    return game / res_path[len(RES):]


def collect(game: Path, config: dict) -> list[str]:
    """The res:// paths of every test script GUT collects with this config, sorted."""
    prefix: str = config.get("prefix", "test_")
    suffix: str = config.get("suffix", ".gd")
    deep: bool = bool(config.get("include_subdirs", False))
    found: set[str] = set()
    for res_dir in config.get("dirs", []):
        folder = res_to_path(game, res_dir)
        files = folder.rglob("*") if deep else folder.glob("*")
        for file in files:
            if file.is_file() and file.name.startswith(prefix) and file.name.endswith(suffix):
                found.add(RES + file.relative_to(game).as_posix())
    return sorted(found)


def runs_alone(game: Path, path: str) -> bool:
    """Whether the test script at `path` asks to run while nothing else does (ALONE_MARK)."""
    return ALONE_MARK in res_to_path(game, path).read_text(encoding="utf-8").splitlines()


def deal(paths: list[str], times: dict[str, float], count: int) -> list[list[str]]:
    """`paths` in `count` groups, each in name order (see the module's note on how)."""
    if count < 1:
        raise ValueError(f"cannot deal into {count} groups")
    loads: list[float] = [0.0] * count
    group: dict[str, int] = {}
    # Every recorded script is dealt, deleted ones too, so deleting one moves no other.
    for path in sorted(times, key=lambda path: (-times[path], path)):
        lightest = loads.index(min(loads))
        group[path] = lightest
        loads[lightest] += times[path]
    groups: list[list[str]] = [[] for _ in range(count)]
    for path in sorted(paths):
        groups[group.get(path, zlib.crc32(path.encode("utf-8")) % count)].append(path)
    return groups


def runner_groups(groups: list[list[str]], index: int, count: int) -> list[list[str]]:
    """The groups runner `index` (1 to `count`) runs: every `count`-th one."""
    if count < 1 or not 1 <= index <= count:
        raise ValueError(f"there is no runner {index} of {count}")
    return groups[index - 1::count]


def group_config(config: dict, tests: list[str]) -> dict:
    """The project's GUT config with the group's scripts in place of its folders."""
    out = dict(config)
    out["dirs"] = []
    out["tests"] = tests
    return out


class Process:
    """One Godot process running one group of test scripts, its output and its scripts' times."""

    def __init__(self, name: str, tests: list[str], command: list[str], env: dict[str, str]) -> None:
        self.name = name
        self.tests = tests
        self.lines: list[str] = []
        self.times: dict[str, float] = {}
        self.timed_out = False
        self.took_s = 0.0
        self._wanted = set(tests)
        self._current = ""
        self._since = self._began = time.monotonic()
        # Its own process group, so that the time limit stops whatever it started too.
        self._popen = subprocess.Popen(
            command, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT,
            text=True, encoding="utf-8", errors="replace", start_new_session=True)
        self._reader = threading.Thread(target=self._read, daemon=True)
        self._reader.start()

    def _read(self) -> None:
        assert self._popen.stdout is not None
        summary = False
        for line in self._popen.stdout:
            line = line.rstrip("\n")
            self.lines.append(line)
            plain = _COLOUR.sub("", line).strip()
            # GUT prints a script's path alone on a line when it starts it; the summary, which names
            # the failed scripts the same way, comes after every script.
            if summary:
                continue
            if plain in self._wanted and plain not in self.times:
                self._close_script()
                self._current = plain
                self.times[plain] = 0.0
            elif plain == "= Run Summary":
                self._close_script()
                summary = True
        self.took_s = time.monotonic() - self._began

    def _close_script(self) -> None:
        now = time.monotonic()
        if self._current:
            self.times[self._current] = now - self._since
        self._current = ""
        self._since = now

    def wait(self, deadline: float) -> None:
        """Waits for the process to end, and stops it at `deadline` (time.monotonic())."""
        try:
            self._popen.wait(timeout=max(0.0, deadline - time.monotonic()))
        except subprocess.TimeoutExpired:
            self.timed_out = True
            os.killpg(self._popen.pid, signal.SIGKILL)
            self._popen.wait()
        self._reader.join(timeout=10.0)

    def problems(self) -> list[str]:
        """What went wrong, empty when every script dealt to the process ran and passed."""
        found: list[str] = []
        if self.timed_out:
            at = f" in {self._current}" if self._current else ""
            found.append(f"ran out of time{at}")
        elif self._popen.returncode != 0:
            found.append(f"exited with {self._popen.returncode}")
        missing = [path for path in self.tests if path not in self.times]
        if missing:
            found.append(f"{len(missing)} of its {len(self.tests)} scripts never ran: {', '.join(missing)}")
        return found


def run_groups(groups: list[list[str]], config: dict, game: Path, godot: str, deadline: float,
               name: str = "process") -> list[Process]:
    """Runs every group at once and waits for all of them, until `deadline` (time.monotonic()) at
    most. Empty groups are left out."""
    processes: list[Process] = []
    with tempfile.TemporaryDirectory(prefix="gut_run_") as scratch:
        for number, tests in enumerate(groups, start=1):
            if not tests:
                continue
            home = Path(scratch) / f"process_{number}"
            home.mkdir()
            config_file = home / "gut.json"
            config_file.write_text(json.dumps(group_config(config, tests), indent="\t") + "\n", encoding="utf-8")
            env = dict(os.environ, XDG_DATA_HOME=str(home / "data"), XDG_CONFIG_HOME=str(home / "config"),
                       XDG_CACHE_HOME=str(home / "cache"))
            command = [godot, "--headless", "--path", str(game), "-s", GUT, f"-gconfig={config_file}", "-gexit"]
            processes.append(Process(f"{name} {number} of {len(groups)}", tests, command, env))
        for process in processes:
            process.wait(deadline)
    return processes


def report(processes: list[Process]) -> bool:
    """Prints every process's output, the slowest scripts and the times line; True when all passed."""
    in_ci = os.environ.get("GITHUB_ACTIONS") == "true"
    # Failed processes last, so their output is what the log ends with.
    for process in sorted(processes, key=lambda process: bool(process.problems())):
        title = f"{process.name}: {len(process.tests)} scripts, {process.took_s:.0f} s"
        print(f"::group::{title}" if in_ci else f"--- {title} ---")
        print("\n".join(process.lines))
        if in_ci:
            print("::endgroup::")
    times = {path: seconds for process in processes for path, seconds in process.times.items()}
    print("slowest scripts:")
    for path in sorted(times, key=lambda path: -times[path])[:10]:
        print(f"  {times[path]:6.1f} s  {path}")
    print(TIMES_MARK + json.dumps({path: round(times[path], 1) for path in sorted(times)}))
    passed = True
    for process in processes:
        problems = process.problems()
        passed = passed and not problems
        print(f"{process.name}: {len(process.times)} of {len(process.tests)} scripts in {process.took_s:.0f} s, "
              f"{'FAILED' if problems else 'passed'}")
        for problem in problems:
            print(f"{'::error::' if in_ci else ''}{process.name} {problem}")
    return passed


def record(logs: list[str]) -> dict[str, float]:
    """Each script's median time over the times lines (TIMES_MARK) in these logs."""
    seen: dict[str, list[float]] = {}
    for log in logs:
        for line in log.splitlines():
            _, mark, times = line.partition(TIMES_MARK)
            if mark:
                for path, seconds in json.loads(times).items():
                    seen.setdefault(path, []).append(float(seconds))
    return {path: round(statistics.median(seen[path]), 1) for path in sorted(seen)}


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Run the GUT unit tests on every core.")
    parser.add_argument("--game", default="game", help="the Godot project folder (default: game)")
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="the Godot binary (default: $GODOT, or godot)")
    parser.add_argument("--shard", type=int, default=1, help="this runner, counted from 1 (default: 1)")
    parser.add_argument("--of", type=int, default=1, help="how many runners share the suite (default: 1)")
    parser.add_argument("--processes", type=int, default=os.cpu_count() or 1, help="Godot processes at once (default: one a core)")
    parser.add_argument("--timeout", type=float, default=3300.0, help="seconds before what still runs is stopped and fails (default: 3300)")
    parser.add_argument("--times", default=str(TIMES_FILE), help="how long each script takes (default: tools/ci/gut_times.json)")
    parser.add_argument("--record", nargs="+", metavar="LOG", help="write --times from these logs of whole runs, and run nothing")
    args = parser.parse_args(argv)
    times_file = Path(args.times)
    if args.record:
        times = record([Path(log).read_text(encoding="utf-8", errors="replace") for log in args.record])
        if not times:
            print(f'no "{TIMES_MARK.strip()}" line in these logs', file=sys.stderr)
            return 1
        times_file.write_text(json.dumps(times, indent="\t") + "\n", encoding="utf-8")
        print(f"{times_file}: {len(times)} scripts, {sum(times.values()) / 60:.1f} minutes")
        return 0
    game = Path(args.game)
    config = json.loads((game / ".gutconfig.json").read_text(encoding="utf-8"))
    paths = collect(game, config)
    if not paths:
        print('no test scripts found: check "dirs" and "prefix" in .gutconfig.json', file=sys.stderr)
        return 1
    times = json.loads(times_file.read_text(encoding="utf-8")) if times_file.exists() else {}
    alone = [path for path in paths if runs_alone(game, path)]
    together = [path for path in paths if path not in alone]
    try:
        groups = runner_groups(deal(together, times, args.of * args.processes), args.shard, args.of)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    first = [alone] if alone and args.shard == 1 else []
    print(f"GUT runner {args.shard} of {args.of}: {sum(map(len, first + groups))} of {len(paths)} test scripts, "
          f"{sum(map(len, first))} by themselves and then {len(groups)} processes at once", flush=True)
    deadline = time.monotonic() + args.timeout
    processes = run_groups(first, config, game, args.godot, deadline, "alone")
    processes += run_groups(groups, config, game, args.godot, deadline)
    return 0 if report(processes) else 1


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
