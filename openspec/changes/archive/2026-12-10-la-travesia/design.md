# Design: la-travesia

## Shared contract (read first)

Three slices are built in parallel and meet only here:

- `Journey` (`game/scripts/run/journey.gd`) and `JourneyData` (`game/resources/journey.tres`) exist and are tested (`tests/unit/test_journey.gd`). Do not change their signatures; add functions if needed.
- The island index of the island the party is on is `IslandTravel.of(session).history.current_index()` (1-based), the same on every peer.
- Slice A (run and pressure) owns: `game/scripts/levels/`, `game/scripts/crossing/`, `game/scripts/components/` (meters), `game/scripts/net/difficulty_scaling.gd`, tuning `.tres`, routes, chains, pois, creatures.
- Slice B (HUD) owns: `game/scenes/ui/` HUD scenes and `game/scripts/ui/`, `game/resources/hud_text.tres`.
- Slice C (story) owns: new `game/scripts/run/libreta*.gd`, `game/resources/dialogue/libreta_*.tres`, the intro and ending cards under `game/scenes/shell/` or `game/scenes/ui/` (new files), `game/scripts/run/run_summary.gd`, the summary screen, and the profile file.
- A slice that must touch another slice's file keeps the edit small and says so in its report.

## Reference games

- **Shattered Pixel Dungeon** (`reference/`, read for ideas only): depth drives everything (`Dungeon.depth` scales mob and item tables); borrowed as `Journey.stage`. Stairs are always legal; kept: sailing on is legal until the raft says no.
- **Brogue CE**: the amulet level count on the HUD and the depth number as the run's one progress figure; borrowed as the miles row. Brogue's "the deeper, the fewer free heals" is the flotsam cut.
- **DCSS**: the hunger clock it removed in 0.26 because it only punished slow play; our hunger drain is kept slow for the same reason, a second problem late in a run, not a timer.
- **Don't Starve Together** (wiki, own words; `docs/REFERENCE_DST.md`): Hound/DST (threat that ramps with world age, per-player counts): the ramp and per-head scaling. Boats and Sail (a vessel that wears by sailing): the lashings. Food/DST (the sea should not be a larder): the flotsam cut. Sanity and Health (a rate arrow on each gauge; gauges that appear only while relevant, as on Wetness/DST): trend marks and conditional rows. Guide to Don't Starve Lore (story in fragments, no cutscenes): the libreta. Rejected: the max-health penalty on revive (Death/DST), seasons, spoilage (a second clock on top of thirst is too much for a 60-minute run).

## Decisions (the owner reviews these after playing)

1. Wear plus a refusal under 30, not wear alone. The review left this open. A warning nobody has to obey did not change the bot's behaviour in `island-stop`.
2. Six islands, four of them reefs, until other chains exist (owner, 2026-12-08: "repeat reefs for now").
3. The libreta is handwritten Spanish, Cuban voice, per CLAUDE.md. It never names a real person, never jokes about the dead, and never shows a count.
4. The final crossing reuses the crossing scene with the last stage's numbers; its own set piece is a later change.
