"""How often the people of the game repeat themselves from run to run.

    python3 -I tools/text/voices.py --godot godot                  # 4 profiles of 10 runs, 4 at a time
    python3 -I tools/text/voices.py --read /tmp/90millas_voices    # adds up rows already made

It plays `game/tests/manual/voices_census.tscn` (its doc says what the player does) once per profile, keeps
each output in `--out`, and prints, over all of them: the lines heard a run; the share of them that this
profile had heard in any earlier run, and in the run just before; and, from the fifth run on, who and what
kind of talk repeats most. A share of "any earlier run" cannot go to zero, since the lines are finite; the
share of "the run before" is what a player notices. Standard library only.
"""
from __future__ import annotations

import argparse
import collections
import subprocess
import sys
import tempfile
from pathlib import Path

SCENE = "res://tests/manual/voices_census.tscn"
ROOT = Path(__file__).resolve().parents[2]
SETTLED = 5
Row = collections.namedtuple("Row", "profile run island person state line")


def play(godot: str, out: Path, profiles: int, runs: int, at_once: int) -> None:
    """Plays every profile, `at_once` at a time, each in its own user data folder."""
    out.mkdir(parents=True, exist_ok=True)
    waiting = [1 + 100 * i for i in range(profiles)]
    going: list[subprocess.Popen[bytes]] = []
    while waiting or going:
        while waiting and len(going) < at_once:
            first = waiting.pop(0)
            with open(out / f"{first}.log", "wb") as log:
                going.append(subprocess.Popen(
                    [godot, "--headless", "--path", str(ROOT / "game"), SCENE, "--", f"--from={first}", f"--runs={runs}"],
                    stdout=log, stderr=subprocess.STDOUT))
        going[0].wait()
        going = [each for each in going if each.poll() is None]


def read(out: Path) -> tuple[list[Row], int]:
    """The rows of every run that was played to its end, and how many runs those are."""
    rows: list[Row] = []
    whole: set[tuple[str, int]] = set()
    for log in sorted(out.glob("*.log")):
        for text in log.read_text(encoding="utf-8", errors="replace").splitlines():
            part = text.split("|")
            if part[0] == "VOZ" and len(part) == 7:
                rows.append(Row(part[1], int(part[2]), int(part[3]), *part[4:]))
            elif part[0] == "RUN":
                whole.add((part[1], int(part[2])))
    return [row for row in rows if (row.profile, row.run) in whole], len(whole)


def report(rows: list[Row], runs: int) -> str:
    heard: dict[tuple[str, int], set[str]] = collections.defaultdict(set)
    for row in rows:
        heard[(row.profile, row.run)].add(row.line)

    def before(row: Row) -> bool:
        return any(row.line in heard[(row.profile, run)] for run in range(1, row.run))

    def last(row: Row) -> bool:
        return row.line in heard[(row.profile, row.run - 1)] if row.run > 1 else False

    def share(some: list[Row], what) -> str:
        return f"{100 * sum(map(what, some)) // max(len(some), 1):3}%"

    settled = [row for row in rows if row.run >= SETTLED]
    out = [f"{runs} runs, {len(rows) // max(runs, 1)} lines a run"]
    out.append("run   heard in an earlier run   in the run before")
    for run in sorted({row.run for row in rows}):
        of = [row for row in rows if row.run == run]
        out.append(f"{run:3}   {share(of, before):>23}   {share(of, last):>17}")
    out.append(f"{SETTLED}+    {share(settled, before):>23}   {share(settled, last):>17}")
    for title, key in (("person", lambda row: row.person), ("talk", lambda row: row.state)):
        out.append(f"\nfrom run {SETTLED} on, by {title}: lines heard, in an earlier run, in the run before, different lines")
        groups: dict[str, list[Row]] = collections.defaultdict(list)
        for row in settled:
            groups[key(row)].append(row)
        for name, some in sorted(groups.items(), key=lambda pair: -sum(map(last, pair[1])))[:30]:
            out.append(f"  {name:34}{len(some):5}  {share(some, before)}  {share(some, last)}{len({row.line for row in some}):5}")
    return "\n".join(out)


def main() -> int:
    parser = argparse.ArgumentParser(description=(__doc__ or "").splitlines()[0])
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--profiles", type=int, default=4)
    parser.add_argument("--runs", type=int, default=10)
    parser.add_argument("--at-once", type=int, default=4)
    parser.add_argument("--out", type=Path, default=Path(tempfile.gettempdir()) / "90millas_voices")
    parser.add_argument("--read", type=Path, default=None, help="add up this folder and play nothing")
    asked = parser.parse_args()
    out: Path = asked.read or asked.out
    if asked.read is None:
        play(asked.godot, out, asked.profiles, asked.runs, asked.at_once)
    rows, runs = read(out)
    if not rows:
        print(f"no finished run in {out}", file=sys.stderr)
        return 1
    print(report(rows, runs))
    return 0


if __name__ == "__main__":
    sys.exit(main())
