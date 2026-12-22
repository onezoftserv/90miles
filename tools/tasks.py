"""TASKS.md without conflicts: each pull request writes its entry in a file of its own under tasks/.

Nearly every pull request ticks a box or adds one, and two that do it in the same part of TASKS.md
conflict, so the second has to merge main and wait for every check again. A pull request leaves
TASKS.md alone and adds `tasks/<change>.md` instead:

    ## 5. Milestone C
    closes: Set piece 15, the wedding
    - [x] `la-boda`: the wedding on the beach (2026-12-22): what it does, in a line or two
    - [ ] A follow-up it leaves open

The heading is one of TASKS.md's, whole or its start, as long as only one fits. `closes:` is
optional and quotes the start of an open box: the entry's first ticked line takes that box's place,
and every other line goes to the end of the section. One file may have several headings, and several
`closes:` lines under one, each with its own ticked line, in the same order. When no open box, or
more than one, starts with the quote (another pull request may have closed it first), the ticked
line goes to the end too and a note says so; that never fails a check, so one entry cannot turn
everyone else's pull request red.

Now and then a documents-only pull request folds the waiting entries into TASKS.md:

    python3 -I tools/tasks.py check     # every entry is well formed (CI runs this)
    python3 -I tools/tasks.py show      # TASKS.md with the waiting entries in place, printed
    python3 -I tools/tasks.py fold      # the same, written to TASKS.md; the entries are deleted

If two folds meet, take main's TASKS.md and tasks/ and fold again. Standard library only.
"""
from __future__ import annotations

import argparse
import re
import sys
from dataclasses import dataclass, field
from pathlib import Path

README = "README.md"
CLOSES = "closes:"
_HEADING = re.compile(r"^#{2,}\s+\S")
_BOX = re.compile(r"^(\s*)- \[([ xX])\] (.*)$")


class EntryError(ValueError):
    """An entry that cannot be placed, with the reason."""


@dataclass
class Block:
    """What one entry file says under one heading."""

    heading: str
    closes: list[str] = field(default_factory=list)
    # Each box with the indented lines under it.
    boxes: list[list[str]] = field(default_factory=list)


def parse(text: str) -> list[Block]:
    """The blocks of one entry file."""
    blocks: list[Block] = []
    for number, line in enumerate(text.splitlines(), start=1):
        if not line.strip():
            continue
        if _HEADING.match(line):
            blocks.append(Block(line.strip()))
        elif not blocks:
            raise EntryError(f"line {number}: start with a heading of TASKS.md, such as '## 5. Milestone C'")
        elif line.startswith(CLOSES):
            blocks[-1].closes.append(line[len(CLOSES):].strip())
        elif line[0].isspace() and blocks[-1].boxes:
            blocks[-1].boxes[-1].append(line.rstrip())
        elif _BOX.match(line):
            blocks[-1].boxes.append([line.rstrip()])
        else:
            raise EntryError(f"line {number}: neither a heading, '{CLOSES}' nor a box ('- [x] ' or '- [ ] '): {line[:60]}")
    if not blocks:
        raise EntryError("it is empty")
    for block in blocks:
        if not block.boxes:
            raise EntryError(f"no box under '{block.heading}'")
        if "" in block.closes:
            raise EntryError(f"'{CLOSES}' under '{block.heading}' quotes no box")
        if len(block.closes) > sum(_ticked(box) for box in block.boxes):
            raise EntryError(f"'{block.heading}' closes more boxes than it has ticked lines ('- [x] ')")
    return blocks


def _ticked(box: list[str]) -> bool:
    match = _BOX.match(box[0])
    return match is not None and match[2] != " "


def _section(lines: list[str], heading: str) -> tuple[int, int]:
    """The section under the one heading that is, or else starts with, `heading`: the line of the
    heading and the line after the section's last, before the next heading of any level."""
    headings = [index for index, line in enumerate(lines) if _HEADING.match(line)]
    found = [index for index in headings if lines[index].strip() == heading]
    found = found or [index for index in headings if lines[index].startswith(heading)]
    if len(found) != 1:
        raise EntryError(f"{'no heading' if not found else f'{len(found)} headings'} of TASKS.md fit '{heading}'")
    later = [index for index in headings if index > found[0]]
    return found[0], later[0] if later else len(lines)


def _open_boxes(lines: list[str], start: int, end: int, quote: str) -> list[int]:
    """The lines of the section's open boxes that start with `quote`."""
    found = []
    for index in range(start, end):
        match = _BOX.match(lines[index])
        if match and match[2] == " " and match[3].startswith(quote):
            found.append(index)
    return found


def place(lines: list[str], blocks: list[Block], notes: list[str]) -> list[str]:
    """TASKS.md's lines with one entry's blocks in their places. `notes` gets each quote that did
    not find its box."""
    lines = list(lines)
    for block in blocks:
        boxes = list(block.boxes)
        for quote in block.closes:
            start, end = _section(lines, block.heading)
            found = _open_boxes(lines, start, end, quote)
            if len(found) != 1:
                notes.append(f"{len(found)} open boxes under '{lines[start].strip()}' start with '{quote}'; its line goes to the end")
                continue
            at = found[0]
            indent = _BOX.match(lines[at])[1]
            ticked = next(box for box in boxes if _ticked(box))
            boxes.remove(ticked)
            lines[at:at + 1] = [indent + line for line in ticked]
        start, end = _section(lines, block.heading)
        # After the section's last line of text: its boxes end it.
        while end > start + 1 and not lines[end - 1].strip():
            end -= 1
        added = [line for box in boxes for line in box]
        if added and end == start + 1:
            added.insert(0, "")
        lines[end:end] = added
    return lines


def entries(folder: Path) -> list[Path]:
    """The waiting entry files, in name order."""
    return sorted(path for path in folder.glob("*.md") if path.name != README)


def folded(root: Path) -> tuple[str, list[str], list[str]]:
    """TASKS.md with every waiting entry in place, what is wrong with the ones left out, and the
    notes on the ones whose box was not found."""
    lines = (root / "TASKS.md").read_text(encoding="utf-8").splitlines()
    problems: list[str] = []
    notes: list[str] = []
    for path in entries(root / "tasks"):
        own: list[str] = []
        try:
            lines = place(lines, parse(path.read_text(encoding="utf-8")), own)
        except EntryError as error:
            problems.append(f"tasks/{path.name}: {error}")
        notes += [f"tasks/{path.name}: {note}" for note in own]
    return "\n".join(lines) + "\n", problems, notes


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="The task entries waiting under tasks/, and TASKS.md.")
    parser.add_argument("command", choices=["check", "show", "fold"])
    parser.add_argument("--root", default=str(Path(__file__).resolve().parents[1]), help="the repository (default: this one)")
    args = parser.parse_args(argv)
    root = Path(args.root)
    text, problems, notes = folded(root)
    for line in problems + [f"note: {note}" for note in notes]:
        print(line, file=sys.stderr)
    if args.command == "show":
        print(text, end="")
    waiting = entries(root / "tasks")
    if problems:
        return 1
    if args.command == "check":
        print(f"{len(waiting)} entries waiting under tasks/, all well formed")
    elif args.command == "fold":
        # newline="\n": the repository keeps LF everywhere, Windows included.
        (root / "TASKS.md").write_text(text, encoding="utf-8", newline="\n")
        for path in waiting:
            path.unlink()
        print(f"{len(waiting)} entries folded into TASKS.md")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
