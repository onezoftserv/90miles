# Task entries waiting for TASKS.md

A pull request does not edit `TASKS.md`. It adds one file here, named after its change (`tasks/la-boda.md`), so two pull requests never conflict over the list:

```markdown
## 5. Milestone C
closes: Set piece 15, the wedding
- [x] `la-boda`: the wedding on the beach (2026-12-22): what it does, in a line or two
- [ ] A follow-up it leaves open
```

- **The heading** is one of `TASKS.md`'s, whole or its start. A file may have several.
- **`closes:`** is optional and quotes the start of the open box this work closes. The first ticked line takes its place; the other lines go to the end of the section.
- **Every other line** is a box, ticked for what shipped and open for what is left. Do not write whether the OpenSpec change is archived: the `openspec/changes/archive/` folder says so.

Check it with `python3 -I tools/tasks.py check`; CI does too.

To read the whole list with the waiting entries in place: `python3 -I tools/tasks.py show`.

To fold the entries into `TASKS.md`: `python3 -I tools/tasks.py fold`, in a pull request that changes documents only (its checks take about 3 minutes). One such pull request at a time. If main's list moved meanwhile, run `git checkout origin/main -- TASKS.md tasks` and fold again. Edits to boxes that are already in `TASKS.md` go in that pull request too.
