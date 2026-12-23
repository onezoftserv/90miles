"""Tells CI whether a pull request changes only documents (ci.yml, jobs `gut` and `coop`).

A pull request that touches nothing but documents skips the unit tests and the co-op run, because
nothing they load can have changed; it still runs the import, the smoke run and the tool tests. Each
of the two jobs asks for itself, so neither waits in the queue behind a job that would ask for both.
Documents are files under docs/, openspec/ and tasks/, and Markdown files at the top of the repository
(TASKS.md, CLAUDE.md, README.md and the like). Everything else, a credits or licence file under
game/ included, gets the full run, and so does any doubt: a push, an empty change, or a git error.

Standard library only. From a checkout of the pull request's merge commit and its parents:
    python3 -I tools/ci/changed.py --base HEAD^1 >> "$GITHUB_OUTPUT"     # full=true or full=false
"""
from __future__ import annotations

import argparse
import subprocess
import sys

DOCUMENT_FOLDERS = ("docs/", "openspec/", "tasks/")


def is_document(path: str) -> bool:
    """Whether `path` (from the repository root, with forward slashes) is a document."""
    return path.startswith(DOCUMENT_FOLDERS) or ("/" not in path and path.endswith(".md"))


def needs_full_run(paths: list[str]) -> bool:
    """Whether a change to `paths` needs every check: yes unless all of them are documents."""
    return not paths or not all(is_document(path) for path in paths)


def changed_paths(base: str, head: str = "HEAD") -> list[str]:
    """The paths that differ between two commits. A moved file counts at both its places."""
    out = subprocess.run(["git", "diff", "--name-only", "--no-renames", "-z", base, head],
                         check=True, capture_output=True, text=True).stdout
    return [path for path in out.split("\0") if path]


def main(argv: list[str]) -> int:
    parser = argparse.ArgumentParser(description="Print full=true, or full=false for a change to documents only.")
    parser.add_argument("--base", required=True, help="the commit the change is measured from; empty for a full run")
    args = parser.parse_args(argv)
    full = True
    if args.base:
        try:
            paths = changed_paths(args.base)
            full = needs_full_run(paths)
            others = [path for path in paths if not is_document(path)]
            print(f"{len(paths)} files changed, {len(others)} of them not documents: {', '.join(others[:5])}", file=sys.stderr)
        except subprocess.CalledProcessError as error:
            print(f"git diff failed, so every check runs: {error.stderr}", file=sys.stderr)
    print(f"full={'true' if full else 'false'}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
