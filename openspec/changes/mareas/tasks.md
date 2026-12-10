# Tasks

## 1. Data and pure logic

- [x] 1.1 `TideTuning`, `TideLoot`, `game/resources/tide_tuning.tres`; `Tide` (low or high, time to the turn, warning steps). Verified by `test_mareas.gd` (two lows and two highs, the same every day, bad turns reported).
- [x] 1.2 `TideBand.cells`, `cave_cells`, `chamber`, `mark_cell`. Verified by `test_mareas.gd` (the sandbar's band; 12 generated reefs at island 4).

## 2. The keeper

- [x] 2.1 `TideKeeper`: the live ground, the turn, the band; furnished by `SandbarIsland.furnish` (one added line). Verified by `test_mareas.gd` (low uncovers, high floods, the built layout unchanged, a player on the band only wades).
- [x] 2.2 The chamber and `CaveCache`: searched only at low tide, once; caught by the flood. Verified by `test_mareas.gd` and `test_mareas_net.gd` (client, joiner, a client's player caught on the host).
- [x] 2.3 Drawing: band, chamber, the coming turn in steps, the mark on the rocks.

## 3. Creatures

- [x] 3.1 `CreatureNav.set_tide_cell`, `kind_at`; the keeper binds the island's spawner, moves stranded creatures. Verified by `test_mareas.gd` (grids, a later grid, a path over the dry cell, the real spawner on the sandbar) and the existing `test_creature_nav.gd`, `test_island_creatures.gd`, `test_raid_director.gd`.
- [x] 3.2 The run bot waits out raids past the band (`game/tests/helpers/run_bot.gd`, dated).

## 4. HUD

- [x] 4.1 `TideMark` beside the clock window, from `RunHud.refresh` (one added line); `hud_text.tres` verb and label for the crevice. Verified by `test_mareas.gd` (low, pips, warning, clear of both windows, hidden with no tide).

## 5. Documents

- [x] 5.1 Spec deltas: `weather-daynight`, `island-generation`, `creatures-ai`, `ui-shell`.
- [ ] 5.2 Read the three roguelikes once `reference/` is cloned and name files and functions in design.md.
- [x] 5.3 `docs/GAME_DESIGN.md` §5 and `docs/ISLANDS.md` (the reef's cave) say what the tide does today. `TASKS.md` lines are reported to the lead.
