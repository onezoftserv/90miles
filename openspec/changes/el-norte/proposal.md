# Proposal: el-norte

## Why

After `agua-dulce` and `la-sequia` the careful player who makes water wins 70% of solo runs (28 of 40) and the veteran 77.5% (31 of 40), over la-medida's targets (careful 35-55%, veteran at most 65%). `la-sequia` showed that water cannot fix it: from 0.2 to 0.8 a stage of reef stock, a slower still, a smaller still and spoiling coconuts all left the careful player with the still at the same wins, with the same seeds lost, and only took wins from the player who does not make water and from the novice.

What the still changed is time. A careful player who knows it lands on a reef, mends the raft, sets the still in the sun and waits out the day for its cups: its winning runs spend about twice as long on the late reefs as those of a careful player without the still (a median of 1,033 s on islands 3 to 6 against 573 s, la-sequia's logs). Water was the reefs' only clock; once it is renewable, nothing on a reef asks the party to move on. The coast has the coast guard's vigilance (`la-vigilancia`) for that, but most reefs have no patrol and island 6 has none.

## What Changes

- **El norte: the reefs' sea builds the longer the party waits there.** On an island from the first reef on (ramp stage 1, island 3), the same stay la-vigilancia counts (seconds with a raft on the beach; building one does not count) brings the norte up a level at each threshold in data (2.5, 5 and 7.5 minutes for one player; each comes later by half of itself for every player past the first, so four players' at 6.25, 12.5 and 18.75 minutes). A new island starts calm. Solo is the same game.
- **From level 2 the sky closes over.** Under the norte's grey sky a solar still and a drying rack count no sun (they keep what they counted) and the screen greys; a calm new island gives the sun back. The still is what made waiting free, so after five minutes on a reef the norte takes exactly that back; a player who does not make water loses nothing ashore.
- **The crossing out is rougher for it.** The crossing that leaves an island is rolled that many ramp stages rougher on top of the island's own stage (more rocks and debris, less flotsam, the shark more likely, a longer crossing up to the cap): the norte's stages per level are data. Nothing else at sea changes.
- **Told in steps.** As each level comes the local player says its line (Cuban voice, one line per level; level 1 warns of the clouds) in a bubble only that peer sees, a far rumble plays, and the HUD's weather window reads the level ("Mar picado", "Norte nublado", "Norte duro") while it holds and until the next island. A player who cannot speak reads it on the notice row. The level is one int the host writes on the sky; it reaches clients in the sky's state.
- **The run bot reads the norte like a careful player, and plays fires safely.** It keeps waiting for its still's next cup while the sun is on it, and the grey sky ends the wait (`--norte-hurry=1`, an experiment, stops the wait at level 1 instead). The run line prints the highest level reached on each island. The bot's lit fires are pruned before they are stepped, so a fire freed with the island it was lit on no longer stalls a run at sea in a loop of script errors.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `weather-daynight`: ADDED "El norte" (the level by the stay on the reefs, synced on the sky), "The norte's grey sky" (no sun for the still and the rack, the greyed screen) and "Telling the norte" (the line, the rumble, the weather window).
- `crossing`: ADDED "The norte at sea" (the crossing out of an island rolls its norte level's stages on top of the ramp).
- `crafting-inventory`: MODIFIED "The solar still" and "Drying rack" (the grey sky pauses them like night and rain).

## Impact

- Data: new `game/resources/norte_tuning.tres` (`NorteTuning`: first stage, thresholds, stages per level, cloud level and tint, lines, hints, cue).
- Code: `scripts/world/norte_tuning.gd` (new), `scripts/world/world_sky.gd` (`norte`, `set_norte`, the optional `norte` key in the sky's state, the grey tint), `scenes/net/coop_session.gd` (the world-state key), `scripts/ai/creature_spawner.gd` (the host writes the level from the stay), `scenes/crossing/crossing.gd` (the roll adds the level's stages), `scenes/structures/destilador.gd` and `scenes/structures/tendedero.gd` (no sun under the grey sky), `scenes/ui/norte_watch.gd` (new) and `scenes/ui/run_hud.gd` (the line and the weather window).
- Test tooling: `tests/helpers/run_bot.gd` (the hurry, the per-island record), `tests/helpers/run_bot_table.gd`, `tests/manual/run_bot_table.gd` (`--norte-hurry`).
- Tests: `test_el_norte_solo.gd` (1 player, offline: data, levels, sync, the solo stay, the rougher roll, the grey sky on the still, the rack and the screen, the HUD).
- Docs: `GAME_DESIGN.md` (weather and the crossing), `TASKS.md`.
- No new autoload.
