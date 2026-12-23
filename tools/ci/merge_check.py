"""Checks that a pull request with green checks still works with everything main got since.

CI tests a pull request merged with the main of that moment. By the time the checks are green main
has usually moved on by one to six other pull requests, and two that are each green alone can break
main together: on 2026-12-22 one made item cards show their words whole (#370, with a test that
reads every item) while another added an item with a long text (#377). GitHub's answer is a merge
queue, which only repositories of an organization can have, and running every check again for each
merge would double the wait. This runs the part that can differ, on your own machine, in two to
three minutes:

- the merge itself, in a scratch checkout, so your own working tree is left alone;
- the import and the smoke run (scripts and resources that no longer fit each other);
- every unit test script that either side changed since the two parted, so main's new rules meet the
  pull request's content and the other way round, and the test that loads every test script;
- the tool tests either side changed, whose counts of art and sounds both can raise by one.

It does not replace CI. Given a pull request's number it ends by asking GitHub (`gh`) about the pull
request's own checks, and says "merge it now" only when every one of them is green: no job of CI sums
the others up (ci.yml says why). A change to documents alone, on either side, needs none of the rest,
and the script says so at once.

Standard library only, with git, Godot and gh. From the repository root:
    python3 -I tools/ci/merge_check.py 384            # a pull request
    python3 -I tools/ci/merge_check.py HEAD           # what you have committed
"""
from __future__ import annotations

import argparse
import concurrent.futures
import json
import os
import re
import subprocess
import sys
import tempfile
import time
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))
import changed  # noqa: E402
import gut_run  # noqa: E402

REMOTE = "origin"
UNIT_TESTS = "game/tests/unit/"
# Loads every test script, so it also finds a test that calls what the other side renamed.
ALWAYS = "res://tests/unit/test_suite_integrity.gd"
# What ci.yml's `godot` job runs with Python (test_merge_check.py compares the two), slowest first.
TOOL_TESTS = [
    "-m unittest discover -s tools/art -p test_*.py",
    "-m unittest discover -s tools/audio -p test_*.py",
    "-m unittest discover -s tools -p test_fetch_assets.py",
    "-m unittest discover -s tools -p test_tasks.py",
    "tools/tasks.py check",
    "-m unittest discover -s tools/ci -p test_*.py",
    "-m unittest discover -s tools/build -p test_*.py",
    "-m unittest discover -s tools/page -p test_*.py",
    "-m unittest discover -s tools/net -p test_*.py",
]
# ci.yml's jobs, as GitHub names their checks (test_merge_check.py compares the two): the first runs
# for every change, the rest for any that is not documents alone.
JOBS = ["Import, smoke and tool tests", *(f"Unit tests (GUT {shard} of 4)" for shard in (1, 2, 3, 4)), "Co-op full run (host + three clients)"]
# The step that does the work of each job after the first. For documents alone it is skipped and the job
# ends green all the same, so only this step tells whether the tests ran (test_merge_check.py compares).
WORK = ["Unit tests (GUT, one process a core)", "Four players play a whole run"]
UNKNOWN_S = 5.0
_COLOUR = re.compile(r"\x1b\[[0-9;]*m")
# GUT asks GitHub for its newest version as the editor opens, once a day and always in this check's fresh home;
# GitHub refuses when the address has asked too often, which says nothing about either side.
_ERROR = re.compile(r"^(ERROR|SCRIPT ERROR):(?! \[GUT\] Could not get version info)", re.MULTILINE)


class Failed(Exception):
    """A step that failed, with what to print about it."""


def git(*args: str, cwd: Path | None = None) -> str:
    done = subprocess.run(["git", *args], cwd=cwd, capture_output=True, text=True)
    if done.returncode != 0:
        raise Failed(f"git {' '.join(args)} failed:\n{done.stdout}{done.stderr}")
    return done.stdout.strip()


def fetch(change: str, base: str) -> tuple[str, str]:
    """The commits of the change (a pull request's number, or anything git knows) and of `base`,
    which is fetched first when it is a branch of the remote."""
    if base.startswith(REMOTE + "/"):
        git("fetch", "--quiet", REMOTE, base[len(REMOTE) + 1:])
        base = "FETCH_HEAD"
    main = git("rev-parse", "--verify", f"{base}^{{commit}}")
    if change.isdigit():
        git("fetch", "--quiet", REMOTE, f"refs/pull/{change}/head")
        change = "FETCH_HEAD"
    return git("rev-parse", "--verify", f"{change}^{{commit}}"), main


def not_green(checks: list[dict], jobs: list[str]) -> list[str]:
    """What keeps these checks (GitHub's check runs of one commit) from being green: each one that has
    not passed, and each of `jobs` that is not there. Of two of one name the newer counts. A check may be
    skipped only when it is none of `jobs`."""
    newest: dict[str, dict] = {}
    for one in sorted(checks, key=lambda one: one["id"]):
        newest[one["name"]] = one
    problems = [f"{job}: not started" for job in jobs if job not in newest]
    for name, one in newest.items():
        state = one["conclusion"] if one["status"] == "completed" else one["status"]
        if state != "success" and (name in jobs or state not in ("skipped", "neutral")):
            problems.append(f"{name}: {state}")
    return problems


def github(path: str) -> dict:
    """What GitHub's API answers about `path` of this repository."""
    repository = re.sub(r"(\.git)?/?$", "", git("remote", "get-url", REMOTE)).replace(":", "/").split("/")[-2:]
    try:
        done = subprocess.run(["gh", "api", f"repos/{'/'.join(repository)}/{path}"], stdin=subprocess.DEVNULL, capture_output=True, text=True)
    except FileNotFoundError:
        raise Failed("gh is not installed, so nobody asked GitHub whether its own checks are green") from None
    try:
        answer = json.loads(done.stdout) if done.returncode == 0 else None
    except ValueError:
        answer = None
    if not isinstance(answer, dict):
        raise Failed(f"GitHub did not say whether its own checks are green:\n{done.stdout}{done.stderr}")
    return answer


def own_checks(head: str, jobs: list[str]) -> None:
    """Raises Failed unless GitHub says that every check of the pull request's commit `head` passed, and
    that the jobs after the first ran their tests. One commit can have two runs, against two bases: green
    jobs of a run that saw documents alone say nothing about the code, and hide the red ones of the other."""
    checks = github(f"commits/{head}/check-runs?per_page=100").get("check_runs", [])
    problems = not_green(checks, jobs)
    if not problems:
        newest = {one["name"]: one["id"] for one in sorted(checks, key=lambda one: one["id"])}
        for job in jobs[1:]:
            steps = github(f"actions/jobs/{newest[job]}").get("steps", [])  # a job's check has the job's id
            if not any(step["name"] in WORK and step["conclusion"] == "success" for step in steps):
                problems.append(f"{job}: green without running its tests, as for documents alone. Merge main into it and push")
    if problems:
        raise Failed("\n".join(["its own checks are not all green:", *problems]))


def test_scripts(paths: list[str]) -> set[str]:
    """The unit test scripts among these paths, as res:// paths."""
    return {gut_run.RES + path[len("game/"):] for path in paths
            if path.startswith(UNIT_TESTS + "test_") and path.endswith(".gd")}


def tool_tests(paths: list[str]) -> list[str]:
    """The tool tests to run when either side changed these paths. The art and sound tests take a
    minute of a core each, and when neither side touched their folder both passed the same tests
    with their own files already."""
    slow = {tool: f"{folder}/" for tool in TOOL_TESTS for folder in ("tools/art", "tools/audio") if f"-s {folder} " in tool}
    return [tool for tool in TOOL_TESTS if tool not in slow or any(path.startswith(slow[tool]) for path in paths)]


def merge(folder: Path, main: str, head: str) -> None:
    """Puts main merged with the change in `folder`, a new worktree. It makes no commit."""
    git("worktree", "add", "--quiet", "--detach", str(folder), main)
    # git asks for an identity even when it makes no commit.
    nobody = ["-c", "user.name=merge_check", "-c", "user.email=merge_check@localhost"]
    done = subprocess.run(["git", *nobody, "merge", "--no-commit", "--no-ff", "--no-verify", head], cwd=folder, capture_output=True, text=True)
    if done.returncode != 0:
        files = git("diff", "--name-only", "--diff-filter=U", cwd=folder)
        raise Failed(f"it conflicts with main in:\n{files}" if files else f"the merge failed:\n{done.stdout}{done.stderr}")


def run(name: str, command: list[str], folder: Path, env: dict[str, str], no_errors: bool = False) -> str:
    """Runs one step in `folder`. Raises Failed with its output if it fails, or, for Godot, which
    can exit 0 after an error, if it logs one (`no_errors`)."""
    began = time.monotonic()
    done = subprocess.run(command, cwd=folder, env=env, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
                          stderr=subprocess.STDOUT, text=True, encoding="utf-8", errors="replace")
    if done.returncode != 0 or (no_errors and _ERROR.search(_COLOUR.sub("", done.stdout))):
        raise Failed(f"{name} failed:\n{done.stdout}")
    print(f"  {name}: passed in {time.monotonic() - began:.0f} s", flush=True)
    return done.stdout


def run_unit_tests(folder: Path, paths: list[str], config: dict, godot: str) -> None:
    """Runs these test scripts in one Godot process."""
    [process] = gut_run.run_groups([paths], config, folder / "game", godot, time.monotonic() + 1200.0)
    if process.problems():
        gut_run.report([process])
        lines = [_COLOUR.sub("", line).strip() for line in process.lines]
        failures = dict.fromkeys(line for line in lines if line.startswith("[Failed]"))
        raise Failed("\n".join(["unit tests failed (output above):", *failures]))
    print(f"  {len(paths)} unit test scripts: passed in {process.took_s:.0f} s", flush=True)


def check(folder: Path, paths: list[str], godot: str) -> None:
    """Runs every check the changed `paths` ask for on the merged tree, one a core at a time."""
    game = folder / "game"
    config = json.loads((game / ".gutconfig.json").read_text(encoding="utf-8"))
    wanted = test_scripts(paths) | {ALWAYS}
    scripts = [path for path in gut_run.collect(game, config) if path in wanted]
    alone = [path for path in scripts if gut_run.runs_alone(game, path)]
    together = [path for path in scripts if path not in alone]
    known: dict[str, float] = json.loads(gut_run.TIMES_FILE.read_text(encoding="utf-8"))
    cores = os.cpu_count() or 1
    groups = gut_run.deal(together, {path: known.get(path, UNKNOWN_S) for path in together}, cores)
    with tempfile.TemporaryDirectory(prefix="merge_check_home_") as home, concurrent.futures.ThreadPoolExecutor(cores) as pool:
        env = dict(os.environ, XDG_DATA_HOME=f"{home}/data", XDG_CONFIG_HOME=f"{home}/config", XDG_CACHE_HOME=f"{home}/cache")
        engine = [godot, "--headless", "--path", "game"]
        jobs = [pool.submit(run, f"python3 -I {tool}", [sys.executable, "-I", *tool.split()], folder, env) for tool in tool_tests(paths)]
        # As in CI: a first import on a fresh checkout logs errors once, the second must be clean.
        subprocess.run([*engine, "--import"], cwd=folder, env=env, stdin=subprocess.DEVNULL, capture_output=True)
        run("import", [*engine, "--import"], folder, env, no_errors=True)
        jobs.append(pool.submit(run, "smoke run", [*engine, "-s", "res://tests/smoke.gd"], folder, env, no_errors=True))
        jobs += [pool.submit(run_unit_tests, folder, group, config, godot) for group in groups if group]
        problems = [str(job.exception()) for job in jobs if job.exception()]
        if problems:
            raise Failed("\n\n".join(problems))
        # A test with a limit in real time (gut_run.py), once nothing else runs.
        if alone:
            run_unit_tests(folder, alone, config, godot)


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Check that a pull request works with what main got since its checks ran.")
    parser.add_argument("change", help="a pull request's number, or a commit or branch")
    parser.add_argument("--base", default="origin/main", help="what it will be merged into (default: origin/main)")
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="the Godot binary (default: $GODOT, or godot)")
    args = parser.parse_args(argv)
    began = time.monotonic()
    name = f"PR {args.change}" if args.change.isdigit() else args.change
    waiting = False  # whether only the pull request's own checks are left to look at
    try:
        head, main_now = fetch(args.change, args.base)
        parted = git("merge-base", main_now, head)
        theirs, ours = changed.changed_paths(parted, main_now), changed.changed_paths(parted, head)
        jobs = JOBS if changed.needs_full_run(ours) else JOBS[:1]
        if not any(not changed.is_document(path) for path in theirs) or not any(not changed.is_document(path) for path in ours):
            git("merge-tree", "--write-tree", "--name-only", main_now, head)  # fails on a conflict
            if args.change.isdigit():
                waiting = True
                own_checks(head, jobs)
            print(f"{name}: only documents changed on one side since {parted[:8]}, so its own checks still hold.")
            return 0
        print(f"{name} ({head[:8]}) with main ({main_now[:8]}), parted at {parted[:8]}:", flush=True)
        with tempfile.TemporaryDirectory(prefix="merge_check_") as scratch:
            folder = Path(scratch) / "merged"
            try:
                merge(folder, main_now, head)
                check(folder, theirs + ours, args.godot)
            finally:
                subprocess.run(["git", "worktree", "remove", "--force", str(folder)], capture_output=True)
        if args.change.isdigit():
            waiting = True
            own_checks(head, jobs)
    except Failed as failure:
        print(failure)
        if waiting:
            print(f"\n{name} works with main {main_now[:8]}, but do not merge it before its own checks are green.", file=sys.stderr)
            return 1
        print(f"\n{name} does not work with main as it is now: merge main into it, fix it and push.", file=sys.stderr)
        return 1
    print(f"{name} works with main {main_now[:8]} ({time.monotonic() - began:.0f} s). Merge it now, or run this again if main moves first.")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
