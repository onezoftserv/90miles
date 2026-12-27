"""Plays whole runs of two friends in two real games, one language each, and writes what both screens said.

    python3 -I tools/text/two_screens.py --seed=1 --runs=2 --out=/tmp/two
    python3 -I tools/text/two_screens.py --seed=7 --langs=en,es --policy=novice --join-at=3 --out=/tmp/two

For each run it starts `game/tests/manual/two_screens.tscn` twice (the host's game and the friend's), waits for both and
writes `<out>/two_<seed>.txt`: the host's screen at the left, the friend's farther in (`diary.py both`). A run takes ten to
twenty minutes of two cores. Whatever else is given goes to both games. Standard library only.
"""
from __future__ import annotations

import argparse
import subprocess
import sys
from pathlib import Path

HERE = Path(__file__).resolve()
ROOT = HERE.parents[2]
SCENE = "res://tests/manual/two_screens.tscn"
FPS = 20


def command(godot: str, side: str, seed: int, language: str, port: int, out: Path, rest: list[str]) -> list[str]:
    return [godot, "--headless", "--path", str(ROOT / "game"), "--fixed-fps", str(FPS), SCENE, "--", f"--as={side}", f"--seed={seed}",
            f"--lang={language}", f"--port={port}", f"--out={out}", *rest]


def screen(out: Path, seed: int, side: str, language: str) -> Path:
    return out / f"two_{seed}_{side}_{language}.tsv"


def play(godot: str, seed: int, languages: tuple[str, str], port: int, out: Path, rest: list[str], limit_s: float) -> bool:
    sides = dict(zip(("host", "guest"), languages))
    games = []
    for side, language in sides.items():
        log = (out / f"{side}_{seed}.log").open("w", encoding="utf-8")
        games.append(subprocess.Popen(command(godot, side, seed, language, port, out, rest), stdout=log, stderr=subprocess.STDOUT))
    try:
        for game in games:
            game.wait(limit_s)
    except subprocess.TimeoutExpired:
        for game in games:
            game.kill()
    files = [screen(out, seed, side, language) for side, language in sides.items()]
    if not all(path.exists() and path.stat().st_size for path in files):
        print(f"seed {seed}: a screen is missing; see {out}/host_{seed}.log and guest_{seed}.log", file=sys.stderr)
        return False
    page = subprocess.run([sys.executable, "-I", str(HERE.with_name("diary.py")), "both", *map(str, files)], capture_output=True, text=True, check=True)
    (out / f"two_{seed}.txt").write_text(page.stdout, encoding="utf-8")
    print(out / f"two_{seed}.txt")
    return True


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--seed", type=int, default=1)
    parser.add_argument("--runs", type=int, default=1)
    parser.add_argument("--langs", default="es,en", help="the host's language, the friend's")
    parser.add_argument("--port", type=int, default=24680, help="this one and the one 1000 over it are used")
    parser.add_argument("--out", type=Path, required=True)
    parser.add_argument("--godot", default="godot")
    parser.add_argument("--limit", type=float, default=7200.0, help="seconds a run may take")
    args, rest = parser.parse_known_args()
    host, _, friend = args.langs.partition(",")
    args.out.mkdir(parents=True, exist_ok=True)
    good = True
    for run in range(args.runs):
        good = play(args.godot, args.seed + run, (host, friend or host), args.port, args.out.resolve(), rest, args.limit) and good
    return 0 if good else 1


if __name__ == "__main__":
    sys.exit(main())
