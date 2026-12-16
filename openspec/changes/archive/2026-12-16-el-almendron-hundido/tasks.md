# Tasks

Built 2026-12-16 without waiting for owner answers (the owner's standing word: build, merge once checks pass).

## 1. Gate

- [x] 1.1 `extra_requirements` FLAG_SET `almendron_hundido` negated on every almendrón row (`reef_traps.tres`, `storm_family.tres`, `coast_cay_caserio.tres`).
- [x] 1.2 `IslandRoutes.closed_by_run` and its use in `IslandRoutes.setup`.

## 2. Tests

- [x] 2.1 `test_almendron_hundido.gd`: every almendrón row is gated; no flag shuts nothing; the flag shuts the car rows only; 1 player, offline, through the shell: a capture after the car crossing sets the flag and the island's routes offer the raft and not the car. Closes `balsero-lore` 9b.1.
- [x] 2.2 Import, smoke run and GUT (CI).
