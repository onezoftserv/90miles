"""Splits the GUT unit tests into shards for CI's parallel jobs (ci.yml, job `gut`).

Reads game/.gutconfig.json and lists the test scripts GUT would collect from its "dirs" (file
names that start with "prefix" and end with "suffix", in subfolders too when "include_subdirs"
is set). Each script runs in the shard a CRC-32 of its res:// path picks, so the shards together
run every script exactly once, and adding or removing a script never moves another one to a
different shard (a script's neighbours, and so any test that leans on the one before it, stay
put). A shard runs its scripts in name order. It writes the config GUT runs with: the same
settings and hooks, no "dirs", and the shard's scripts as "tests".

Standard library only. Usage, from the repository root:
    python3 -I tools/ci/gut_shard.py --shard 1 --of 3 --out /tmp/gut_shard.json
"""
from __future__ import annotations

import argparse
import json
import sys
import zlib
from pathlib import Path

RES = "res://"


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


def shard_of(path: str, count: int) -> int:
    """The shard (1 to `count`) that runs the script at res:// path `path`: it depends on nothing else."""
    return zlib.crc32(path.encode("utf-8")) % count + 1


def shard(paths: list[str], index: int, count: int) -> list[str]:
    """Shard `index` (1 to `count`) of the sorted paths: the ones whose path picks it, in order."""
    if count < 1 or not 1 <= index <= count:
        raise ValueError(f"there is no shard {index} of {count}")
    return [path for path in paths if shard_of(path, count) == index]


def shard_config(config: dict, tests: list[str]) -> dict:
    """The project's GUT config with the shard's scripts in place of its folders."""
    out = dict(config)
    out["dirs"] = []
    out["tests"] = tests
    return out


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Write the GUT config for one shard of the unit tests.")
    parser.add_argument("--game", default="game", help="the Godot project folder (default: game)")
    parser.add_argument("--shard", type=int, required=True, help="this shard, counted from 1")
    parser.add_argument("--of", type=int, required=True, help="how many shards there are")
    parser.add_argument("--out", required=True, help="where to write the shard's GUT config")
    args = parser.parse_args(argv)
    game = Path(args.game)
    config = json.loads((game / ".gutconfig.json").read_text(encoding="utf-8"))
    paths = collect(game, config)
    if not paths:
        print('no test scripts found: check "dirs" and "prefix" in .gutconfig.json', file=sys.stderr)
        return 1
    try:
        tests = shard(paths, args.shard, args.of)
    except ValueError as error:
        print(error, file=sys.stderr)
        return 2
    Path(args.out).write_text(json.dumps(shard_config(config, tests), indent="\t") + "\n", encoding="utf-8")
    print(f"GUT shard {args.shard} of {args.of}: {len(tests)} of {len(paths)} test scripts")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
