"""Reads what `game/tests/manual/screen_diary.tscn` wrote down: every text of a run, in the order it showed.

    python3 -I tools/text/diary.py sheet /tmp/diary/ana_1_es.tsv          # the run as a page to read
    python3 -I tools/text/diary.py again /tmp/diary/ana_*_es.tsv          # what a run says twice, and how soon
    python3 -I tools/text/diary.py both /tmp/two/two_1_host_es.tsv /tmp/two/two_1_guest_en.tsv

`sheet` drops orders that come back (rocks, fins) and says where each text was and who spoke. `again` prints, run
by run, the texts that share most of their words with another that showed less than ten minutes before. `both` puts
the two screens of one co-op run (`two_screens.tscn`) in one page: the host's at the left, the friend's farther in.
Standard library only.
"""
from __future__ import annotations

import argparse
import re
import sys
import unicodedata
from pathlib import Path
from typing import NamedTuple


class Row(NamedTuple):
    island: int
    at: float
    stays: float
    place: str
    who: str
    text: str


# A piece of the place -> how the sheet calls it, in the order they are tried.
PLACES = [
    ("Clock/Words/Phase", "hour"), ("WeatherPanel", "weather"), ("ObjectiveRow", "goal"), ("Notice/Line", "notice"),
    ("NpcTalkPanel", "talk"), ("ScenePanel", "capture"), ("CallWindows", "shout"), ("SpeechBubble", "says"),
    ("ScreenFade/Header", "landing"), ("ScreenFade/Text", "landing"), ("LibretaCard", "libreta"), ("SignNote", "paper"),
    ("NoteLabel", "note"), ("SetPiecePanel", "choice"), ("SceneLines", "ending"), ("SceneTitle", "ending"), ("LeftLines", "ending book"),
    ("RightLines", "ending book"), ("LibretaBox", "summary book"), ("Crossing", "sea"), ("RestOverlay", "rest"),
    ("WhyTags", "meter"), ("@PanelContainer", "hint"),
]
# Orders at a glance keep one wording on purpose: the sheet shows each once a crossing.
ORDER = re.compile(r"al frente|por la (izquierda|derecha)|ahead!|on the (left|right)|to (port|starboard)|port side|starboard", re.I)


def read(path: Path) -> list[Row]:
    rows: list[Row] = []
    for line in path.read_text(encoding="utf-8").splitlines():
        part = line.split("\t")
        if len(part) == 6:
            rows.append(Row(int(part[0]), float(part[1]), float(part[2]), part[3], part[4], part[5]))
    return rows


def kind(row: Row) -> str:
    for piece, name in PLACES:
        if piece in row.place:
            return name
    return "summary"


def sheet(rows: list[Row]) -> str:
    out: list[str] = []
    island = -1
    orders: set[str] = set()
    for row in rows:
        what = kind(row)
        if what == "summary book":
            continue
        if row.island != island:
            island = row.island
            orders = set()
            out.append(f"\n===== {'island ' + str(island) if island else 'at sea (or a screen between)'} =====")
        if ORDER.search(row.text) and what == "sea":
            if row.text in orders:
                continue
            orders.add(row.text)
        clock = f"{int(row.at) // 60:02d}:{int(row.at) % 60:02d}"
        who = f" {row.who}" if row.who and row.who != "1" else (" the player" if row.who == "1" else "")
        out.append(f"{clock} [{what}{who}] {row.text}")
    return "\n".join(out)


def _line(row: Row) -> str:
    who = f" {row.who}" if row.who and not row.who.isdigit() else (" player " + row.who if row.who else "")
    return f"{int(row.at) // 60:02d}:{int(row.at) % 60:02d} [{kind(row)}{who}] {row.text}"


def both(host: list[Row], guest: list[Row]) -> str:
    """The two screens in one page, by the run's clock. A peer's number says whose words a bubble holds: 1 is the host's
    player. The words beside the bars (why a meter moves) come back all the time: each shows once an island."""
    out: list[str] = []
    seen: dict[str, set[str]] = {"": set(), "| ": set()}
    island: dict[str, int] = {"": -1, "| ": -1}
    mixed = sorted([(row.at, n, "", row) for n, row in enumerate(host)] + [(row.at, n, "| ", row) for n, row in enumerate(guest)], key=lambda r: (r[0], r[2], r[1]))
    for _at, _n, side, row in mixed:
        if row.island != island[side]:
            island[side] = row.island
            seen[side] = set()
            out.append(f"{side and '            '}{side}===== {'island ' + str(row.island) if row.island else 'at sea (or a screen between)'} =====")
        what = kind(row)
        if what == "summary book":
            continue
        if what == "meter" or (what == "sea" and ORDER.search(row.text)):
            if row.text in seen[side]:
                continue
            seen[side].add(row.text)
        out.append(f"{side and '            '}{side}{_line(row)}")
    return "\n".join(out)


LITTLE = set("de la el que y a en un una los las se no lo por con al del es mi me te tu su le ya ni o si más como cuando pa pa'l pa' 'tá to' na' the a an of to and in it is i you that on for with my your at be this they he she was are but not so if from".split())


def words(text: str) -> set[str]:
    plain = "".join(c for c in unicodedata.normalize("NFD", text.lower()) if unicodedata.category(c) != "Mn")
    return {w for w in re.findall(r"[a-z']{3,}", plain) if w not in LITTLE}


def again(rows: list[Row], within_s: float, share: float) -> list[tuple[Row, Row]]:
    said = [(row, words(row.text)) for row in rows if kind(row) not in ("hour", "weather", "goal", "summary", "summary book", "ending book", "choice")]
    found: list[tuple[Row, Row]] = []
    for i, (row, mine) in enumerate(said):
        if len(mine) < 3 or ORDER.search(row.text):
            continue
        for before, theirs in reversed(said[:i]):
            if row.at - before.at > within_s:
                break
            if len(theirs) >= 3 and len(mine & theirs) / min(len(mine), len(theirs)) >= share:
                found.append((before, row))
                break
    return found


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("what", choices=["sheet", "again", "both"])
    parser.add_argument("files", nargs="+", type=Path)
    parser.add_argument("--within", type=float, default=600.0, help="seconds of the run (again)")
    parser.add_argument("--share", type=float, default=0.5, help="the share of the shorter text's words (again)")
    args = parser.parse_args()
    if args.what == "both":
        if len(args.files) != 2:
            parser.error("both takes the host's file and the friend's")
        print(both(read(args.files[0]), read(args.files[1])))
        return 0
    for path in args.files:
        rows = read(path)
        if args.what == "sheet":
            print(sheet(rows))
            continue
        print(f"--- {path.name}")
        for before, row in again(rows, args.within, args.share):
            print(f"{row.at - before.at:5.0f} s  [{kind(before)} {before.who}] {before.text}\n         [{kind(row)} {row.who}] {row.text}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
