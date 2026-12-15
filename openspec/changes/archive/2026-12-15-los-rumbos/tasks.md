# Tasks: los-rumbos

## 1. The deal

- [x] 1.1 Add `JourneyStopData` (options, weights, offered) and `JourneyData.stops`; keep the shipped journey with no stops; verify `test_journey.gd` passes unchanged
- [x] 1.2 Add `Journey.stop`, `pool`, `holds`, `offers` (weighted thousandths without replacement from the `journey`/`rumbos` stream; seed 0 = main line first), `is_fork` and `island_name`; verify `test_los_rumbos.gd` (a line has no fork, the same deal on every call, seed 0, weights, a stop offering one, past the journey) passes

## 2. The heading

- [x] 2.1 `IslandTravel`: `headings`, `heading_for`, `next_offers`, `fork_ahead`, `next_heading`, `turn_heading` (host) with the reliable `_heading_set` RPC, `heading_changed` and `heading_held` signals, `lock_heading` (from `SandbarIsland._on_route_started`), the hold freed by `_load`; `next_id()` at a fork reads the heading and `on_journey()` the stop's pool
- [x] 2.2 World state: `headings` (one id per stop, `PackedStringArray`) and `heading_locked` (0/1) in `CoopSession.WORLD_STATE_TYPES` and `checked_world_state`; `_join_extras` sends them and `follow` reads them, dropping ids a stop cannot hold
- [x] 2.3 `IslandShapes.row` deals a card to every stop whose pool holds the chain; verify the reef shape and hash tests pass unchanged

## 3. The post and the words

- [x] 3.1 Draw the arrow post (two 16x24 frames, left and right) by hand in `tools/art/fixes/structures/rumbo_post.png`, add its recipe entry, build `game/assets/art/structures/rumbo_post.png`, write `rumbo_post_frames.tres` and both licence blocks; verify `tools/art/check.py` passes on the structures folder
- [x] 3.2 `RumboPost` (Interactable, 0.6 s hold, prompt `turn_heading` with "(ahora: …)", draws its board) and `RumboKeeper` (attach to travel, the post's cell, place/refresh/remove on every peer, host turns on use); `NpcKeeper` never stands an NPC on the post's cell; `GameShell` attaches the keeper
- [x] 3.3 `RumboWords` on the run HUD: the fork's line 3 s after landing (paged), a turn's line, the held line for whoever is ashore; `hud_text.tres` prompt verb and label and the `rumbo_*` lines

## 4. Tests

- [x] 4.1 `test_los_rumbos_solo.gd`: 1 player, offline, through the shell on a fixture journey with a fork: the post stands on its cell with the first offer, a turn changes the heading and the post's look, a launch holds it and a second turn is refused, the crossing lands on the chosen island at the fork's index; an island with no fork has no post; the notice row names the offers
- [x] 4.2 `test_los_rumbos_net.gd`: host and client: the client's hold at the post turns the heading on both with the client named; a joiner hears the heading; the world state round-trips through `checked_world_state`
- [x] 4.3 Import twice, smoke run, and the related unit tests (journey, travel, shapes, libreta, capture travel, NPC placement, HUD text, run bot); verify all pass and `openspec validate los-rumbos` is valid (22 related files, 177 tests; the run bot's seed 14 lands; on main b723673)

## 5. Docs

- [x] 5.1 `docs/GAME_DESIGN.md` §2 "Run length" and §3 (the fork and the post), `docs/ISLANDS.md` run structure, `TASKS.md` (the branching line ticked, the chains still to come listed)
