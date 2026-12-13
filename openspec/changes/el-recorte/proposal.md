# Proposal: el-recorte

## Why

`el-norte` (PR #210) brought the careful player who makes water and the veteran into la-medida's targets by taking the still's sun from a party that lingers on a reef. Two rows it does not reach stayed over the band, both lifted by the harsh review's last fixes (#209: salvage when a landing wrecks the raft, an honest first hour, the oficio's starting kits, a broken raft that floats once): the careful player who does not make water wins 25/40 (62.5%) with the norte on or off, and four careful players 16/20 (80%; 13/20 with the norte off). Neither lingers the way the norte punishes. What decides their runs is the reefs' stock (`la-sequia`'s finding), and #209 left it deeper than a careful player needs.

## What Changes

- **The reefs thin 30% a stage instead of 20%.** `thin_per_stage` 0.2 → 0.3, still from stage 1 (island 3) and never under a fifth of the party's share: ×0.7, ×0.4, ×0.2 and ×0.2 on islands 3 to 6 (it was ×0.8, ×0.6, ×0.4 and ×0.2). A lone player's grove of 5 holds 4, 2, 1 and 1 coconuts on islands 3 to 6 (it was 4, 3, 2 and 1) and the seep gives 1 cup on each (it was 2, 1, 1 and 1). The fifth now binds from island 5: four players keep 4 coconuts of a grove of 5 on islands 5 and 6 (it was 8 and 4) and 1 seep cup on each (it was 2 and 1).
- **Why 0.3 now, when `la-sequia` rejected it.** `la-sequia` measured 0.3 and kept 0.2 because the steeper ramp pushed the player who does not make water under the band (13/40). On main with #209 and the norte, the same step brings that player from 25 to 18/40, and every other row stays in, or comes into, its target (design.md D1).
- **Nothing else changes.** The norte's clock, the per-head shares, the still, the raft's materials (which never thin) and islands 1 and 2 stay as they are.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: MODIFIED "The ramp on islands" (30% a stage from stage 1, down to a fifth of the party's share, which now binds from stage 3).

## Impact

- Data: `party_tuning.tres` (`thin_per_stage` 0.3).
- Code: no logic change (`DifficultyScaling.thin` already reads the tuning; its doc comment names the new step).
- Tests: `test_difficulty_scaling.gd` (the ramp and the share), `test_generated_pickups.gd` (a solo reef's stock by stage), `test_harvest_holds.gd` (island 3's traps keep 1 lobster); `test_run_bot.gd`'s pinned seed is played again on the new stock and re-pinned only if it misses a band.
- Docs: `GAME_DESIGN.md` §10 "Co-op rules" (the ramp) and §5 "El norte" (the numbers), `TASKS.md`.
- No new autoload and no network change. Solo: the ramp is the same rule for one player, offline, and a 1-player test pins a solo reef's stock by stage.
