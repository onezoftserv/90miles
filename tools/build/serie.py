"""The series: which deal this copy makes (OpenSpec change la-serie).

    python3 -I tools/build/serie.py card  --godot godot   # what this checkout deals
    python3 -I tools/build/serie.py check --godot godot   # against the card of the last release
    python3 -I tools/build/serie.py write --godot godot   # for a release: writes the card, raises the series

The number is Serie.NUMBER in game/scripts/run/serie.gd; the card of the last release is docs/release/serie.txt. The
card is made by serie_card.gd, which asks the game's own dice, so the checkout has to be imported (CLAUDE.md,
Testing). `write` compares with the card and the number of the last release: those in the commit where this branch left main, not
the working tree's, so writing again in one release gives the same number and never a higher one. It raises the number
by one when a part that was on that card moved, or with --raise (the maker finds the trip clearly easier or harder: say
it again every time you write), and leaves it alone otherwise. It refuses to write a card where a part that may never
move did, and a number raised by hand above its own. With no card yet the number stays and only the date is set.
"""
import argparse
import datetime
import os
import re
import subprocess
import sys
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
CARD = "docs/release/serie.txt"
NUMBER_FILE = "game/scripts/run/serie.gd"
# serie_card.gd: PREFIX and END.
PREFIX = "SERIE-CARD "
END = "end"
# What the daily will deal from, which must never move, not even with the series: the numbers its rule gives ten dates
# and the words of a clave. Each is on the card from the release that brings it.
KEPT = {
    "dates": "the numbers of the ten dates moved: every day anybody wrote down would open another trip",
    "words": "the words moved: every clave anybody wrote down would open another trip",
}
# What each part is, to whoever reads that it moved.
NAMES = {
    "land": "the land", "lies": "what lies on the land", "pieces": "the set pieces", "people": "the people",
    "weather": "the weather", "seas": "the seas", "loose": "the loose rolls", "oficios": "the oficios of ten dates",
    "dates": "the numbers of ten dates", "days-again": "the days dealt again", "words": "the words of a clave",
}
NUMBER_LINE = re.compile(r"^const NUMBER: int = (\d+)$", re.M)
SINCE_LINE = re.compile(r"^const SINCE: int = (\d+)$", re.M)
ERROR_LINE = re.compile(r"^(ERROR|SCRIPT ERROR):.*", re.M)
COLOUR = re.compile(r"\x1b\[[0-9;]*m")
# Godot starts a script only if it is a main loop; the card's is a node, as an autoload has to be.
ASK = """extends SceneTree


func _initialize() -> void:
\troot.add_child.call_deferred(load(%s).new())
"""


class SerieError(Exception):
    pass


def number_in(source: str) -> int:
    found = NUMBER_LINE.search(source)
    if found is None:
        raise SerieError(f"{NUMBER_FILE} has no NUMBER")
    return int(found.group(1))


def with_number(source: str, number: int, since: int) -> str:
    source, first = NUMBER_LINE.subn(f"const NUMBER: int = {number}", source)
    source, second = SINCE_LINE.subn(f"const SINCE: int = {since}", source)
    if first != 1 or second != 1:
        raise SerieError(f"{NUMBER_FILE} has no NUMBER and SINCE")
    return source


def parse(card: str) -> tuple[int, dict[str, str]]:
    """(series, {part: "<how many> <hash>"}) of a card. Its `commit` line is no part of the deal."""
    number, parts = None, {}
    for line in card.splitlines():
        name, _space, rest = line.strip().partition(" ")
        if name == "serie":
            number = int(rest)
        elif name and name != "commit":
            parts[name] = rest
    if number is None or not parts:
        raise SerieError("not a card: it has no series, or no part")
    return number, parts


def moved(last: str, now: str) -> list[str]:
    """The parts that were on the card `last` and read otherwise on `now`. A part new on the card moved nothing."""
    before, after = parse(last)[1], parse(now)[1]
    return [name for name, value in before.items() if after.get(name) != value]


def differences(source: str, program: str) -> list[str]:
    """Every line by which two cards of one commit differ, by name: the series and each part, new ones too."""
    (number, before), (other, after) = parse(source), parse(program)
    wrong = [f"serie: {number} from the source, {other} from the program"] if number != other else []
    return wrong + [f"{name}: {before.get(name, 'nothing')} from the source, {after.get(name, 'nothing')} from the program"
                    for name in sorted(before.keys() | after.keys()) if before.get(name) != after.get(name)]


def named(parts: list[str]) -> str:
    return ", ".join(NAMES.get(name, name) for name in parts)


def verdict(last: str | None, now: str) -> str:
    """How the card `now` compares with the last release's, in one line or two."""
    if last is None:
        return "no release has a card yet, so there is nothing to compare with"
    series, parts = parse(last)[0], moved(last, now)
    mine = parse(now)[0]
    if not parts:
        return f"deals what the last release dealt (series {series})" + (f"; it says series {mine}" if mine != series else "")
    said = f"deals otherwise than the last release (series {series}): {named(parts)} moved"
    if mine <= series:
        said += f"\nthe next release is series {series + 1}: serie.py write raises it"
    return said


def card_in(said: str) -> str:
    """The card among the lines a program or a phone wrote, with whatever stands before each of them."""
    lines = []
    for line in said.splitlines():
        _before, found, rest = line.partition(PREFIX)
        if found:
            if rest.strip() == END:
                if len(lines) < 2:
                    break
                return "\n".join(lines) + "\n"
            lines.append(rest.strip())
    raise SerieError("no whole card was written:\n" + said[-2000:])


def card_of(godot: str, game: Path, script: Path = HERE / "serie_card.gd", minutes: int = 10) -> str:
    """The card of the project at `game`, which is already imported."""
    with tempfile.TemporaryDirectory(prefix="90-millas-serie-") as held:
        asks = Path(held) / "ask.gd"
        quoted = '"%s"' % script.resolve().as_posix().replace("\\", "\\\\").replace('"', '\\"')
        asks.write_text(ASK % quoted, encoding="utf-8", newline="\n")
        done = subprocess.run([godot, "--headless", "--path", str(game.resolve()), "-s", str(asks)],
                              capture_output=True, check=False, timeout=minutes * 60)
    said = COLOUR.sub("", (done.stdout + done.stderr).decode("utf-8", errors="replace"))
    wrong = [found.group(0) for found in ERROR_LINE.finditer(said)]
    if done.returncode != 0 or wrong:
        raise SerieError(f"the card could not be made (exit {done.returncode}):\n" + "\n".join(wrong[:20] or [said[-2000:]]))
    return card_in(said)


def git(root: Path, *args: str) -> str:
    done = subprocess.run(["git", *args], cwd=root, capture_output=True, check=False)
    if done.returncode != 0:
        raise SerieError(f"git {args[0]}: {done.stderr.decode('utf-8', errors='replace').strip()}")
    return done.stdout.decode("utf-8", errors="replace").strip()


def main_commit(root: Path = ROOT) -> str:
    """The commit of main the card was made on. A file cannot hold the hash of the commit that carries it, and a
    branch's own is lost when it reaches main as one commit."""
    for name in ("origin/main", "main"):
        try:
            return git(root, "merge-base", "HEAD", name)
        except SerieError:
            continue
    raise SerieError("this checkout knows no main: git fetch origin")


def data_changed(last: str, root: Path = ROOT) -> list[str]:
    """The data files changed since the commit of the card `last`: a harder crab moves no island, and whether the trip
    got easier or harder is for the person to say."""
    found = re.search(r"^commit ([0-9a-f]+)$", last, re.M)
    if found is None:
        return []
    return git(root, "diff", "--name-only", found.group(1), "--", "game/resources").splitlines()


def last_card(root: Path = ROOT) -> str | None:
    path = root / CARD
    return path.read_text(encoding="utf-8") if path.is_file() else None


def released(commit: str, path: str, root: Path = ROOT) -> str | None:
    """The file at `path` as `commit` holds it, or None where it has none."""
    if not git(root, "ls-tree", "--name-only", commit, "--", path):
        return None
    return git(root, "show", f"{commit}:{path}") + "\n"


def write(now: str, commit: str, root: Path = ROOT, raised: bool = False, today: datetime.date | None = None) -> int:
    """Writes the card `now`, made on `commit` of main, raising and dating the number when it must: against the card
    of `commit`, which is the last release's, whatever this release has written since. Returns the series written."""
    last = released(commit, CARD, root)
    source_path = root / NUMBER_FILE
    source = source_path.read_text(encoding="utf-8")
    mine = number_in(source)
    day = int((today or datetime.datetime.now(datetime.timezone.utc).date()).strftime("%Y%m%d"))
    goes_up = False
    number = mine
    if last is not None:
        parts = moved(last, now)
        for name in parts:
            if name in KEPT:
                raise SerieError(f"refused: {KEPT[name]}")
        goes_up = bool(parts) or raised
        number = parse(last)[0] + goes_up
    if mine > number:
        why = "one above the last release's" if goes_up else "the last release's, with nothing moved and no --raise"
        raise SerieError(f"refused: {NUMBER_FILE} says series {mine}, above the {number} of this release ({why}). "
                         f"Put NUMBER and SINCE back as on main{'' if goes_up else ', or write with --raise'}")
    if mine < number and not goes_up:
        raise SerieError(f"{NUMBER_FILE} says series {mine} and the last release's card says {number}, with nothing moved")
    # An earlier write of this release dated this number: it keeps its date.
    mine_written = last_card(root)
    dated = mine == number and mine_written is not None and parse(mine_written)[0] == number
    if (last is None or goes_up) and not dated:
        source_path.write_text(with_number(source, number, day), encoding="utf-8", newline="\n")
    lines = [line for line in now.splitlines() if line.split(" ")[0] not in ("serie", "commit")]
    (root / CARD).write_text("\n".join([f"serie {number}", f"commit {commit}", *lines]) + "\n", encoding="utf-8", newline="\n")
    return number


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="The series: which deal this copy makes.")
    parser.add_argument("what", choices=("card", "check", "write"))
    parser.add_argument("--godot", default=os.environ.get("GODOT", "godot"), help="the Godot editor (default: $GODOT, or godot)")
    parser.add_argument("--out", type=Path, help="card: write it here too")
    parser.add_argument("--raise", dest="raised", action="store_true", help="write: raise the series though no part moved")
    asked = parser.parse_args(argv)
    try:
        now = card_of(asked.godot, ROOT / "game")
        # `write` compares with the last release's card, which an earlier write of this release has replaced here.
        base = main_commit() if asked.what == "write" else ""
        last = released(base, CARD) if base else last_card()
        if asked.what == "card":
            print(now, end="")
            if asked.out:
                asked.out.write_text(now, encoding="utf-8", newline="\n")
            return 0
        print(verdict(last, now))
        changed = data_changed(last) if last is not None else []
        if changed:
            print("data files changed since the last card:\n" + "\n".join(f"  {name}" for name in changed))
        if asked.what == "check":
            return 1 if last is not None and moved(last, now) else 0
        print(f"{CARD}: series {write(now, base, raised=asked.raised)}")
    except (SerieError, subprocess.TimeoutExpired) as error:
        print(f"serie: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    sys.exit(main())
