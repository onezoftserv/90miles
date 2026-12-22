## Context

Nothing in the import, the smoke run, the unit tests or the co-op run reads `docs/`, `openspec/` or the Markdown at the top. The manual capture scripts write pictures into `docs/`, and no check runs them.

## Decisions

- **Any doubt gets the full run.** An empty list, a git error or a push answers "full". If the question itself fails, the unit tests are skipped and the verdict fails, because it only accepts a skip that comes with the answer "documents only".
- **A moved file counts at both its places** (`git diff --no-renames`), so a script moved into `docs/` is a change to the game.
- **Markdown and licences under `game/` are not documents.** Tests read `game/assets/CREDITS.md` and the art folders' `License.txt`.
- **A guard test** (`test_no_check_reads_the_documents`) fails when a game script or a unit test starts to open a file under `docs/` or `openspec/`, since the skip would then hide a failure. It runs in the tool tests, which are never skipped.
- **Pushes to `main` are never light.** GitHub keeps one waiting run for `main` and drops the older one. A light run for a documents commit would replace the waiting full run of the code commit before it, and that code would go untested on `main`.
- **Rejected: `paths-ignore` on the workflow.** The check would then never report, and a thread that waits for "Godot headless checks" would wait for good.
- **Cost:** the question adds one short job (about 15 s) before the unit tests and the co-op run of every pull request.

## References

None borrowed: this is our own CI.
