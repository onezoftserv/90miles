## Context

- `docs/GAME_DESIGN.md` §8: "the Gulf Stream pushes east: anyone aboard slows the drift to 0.25 tile/s, and a *Maestro*, Navigation 2 or a compass with charts cancels it … Drift pushes you sideways (up to 40 tiles, then you overshoot to a harder chain) but never makes the crossing longer." The crossing spec's "Steering and current" puts it on "mid and far crossings" at 1 tile/s; its "Coast drift" says those crossings "are not built yet". `TASKS.md`: "Drift: the Stream on mid and far crossings once distance bands exist".
- **What already exists.**
  - **The drift** (`CrossingDrift`, `tarp-sail`, `gulf-stream`): a route whose `current_tiles_per_s` is above 0 is pushed east by it times its `drift_multiplier`: whole with nobody aboard (PUSHED), `DriftTuning.steered_factor` 0.25 of it while anyone aboard steers (STEERED), none while a navigator is aboard (HELD); a set sail in a squall's window catches the wrong wind. The host steps the offset and sends it with the mode in the play state; clients extrapolate. It never passes the route's `overshoot_tiles` (40 by default on every route); reaching it is `overshot`: every living rider loses `overshoot_energy` 30 (`Crossing`, from its own route), and the vessel is not beached on the next island (`IslandTravel._beached_result`, `_beach_carriers`, through `CrossingDrift.result_overshot` on the route as the content holds it).
  - **The look and the HUD** (`deriva-a-la-vista`): the sea slides under a drifting vessel, the strip grows a drift gauge on any route with an overshoot line, and the line row warns past `warn_share` 0.6 and tells when a navigator holds the course.
  - **The Strait** (`el-estrecho`, `la-farera`): on the final crossing, once the plan is known, every peer turns the crossing's route into a copy with the Strait's push (`EstrechoPass.strait_route`: `EstrechoTuning.current_tiles_per_s` 1.0, halved under Caridad's beam) for a vessel with less current of its own; swimmers' routes keep theirs. Whether the crossing is the final one is asked of the session's island keeper by method (`FalseShore.is_final` → `is_final_crossing`), so a crossing never names `IslandTravel`.
  - **Distance bands.** Every chain carries one (`ChainData.distance_band`): `reef_traps`, `mangrove_maze`, `rock_colony` and `lighthouse_caridad` mid, `storm_family` and `wreck_freighter` far, `final_sandbar` final. The island keeper answers the band of the island the party is on (`IslandTravel.distance_band`, `el-canal-68`: the chain's band for a generated island, the coast for a drawn one, which the sandbar, the coast cay and the secret cay are), and `ConditionCheck.distance_band_of(node)` asks it by method from any node of the session. The shipped journey's islands 3 and 4 are all mid chains and island 5 a mid or far one. The crossing's creature roll uses another reading of the same idea, the island's place on the journey (`CrossingCreatures.band_for_island`, `la-fauna-del-cruce`); on the shipped journey the two agree. `Crossing.launch` still rolls every plan at COAST, and this change keeps that.

## Goals / Non-Goals

**Goals:**
- The middle of the journey is open sea with a current: a raft leaving island 3, 4 or 5 drifts unless someone steers or a navigator holds it, exactly by the drift rules that already exist.
- Nothing new to learn beyond one line: the gauge, the warning, the navigator's tell and the overshoot are the built ones.
- Every peer works it out from what it already knows; nothing more is sent.

**Non-Goals:**
- **Rolling the crossing's plan by band.** The plan's beats (sharks, rocks, debris) stay rolled at COAST; changing that is a separate rebalance.
- **A chain skip on overshoot** (D3).
- **A run-bot rule.** The bot steers from aboard and climbs back already.
- **A stronger Stream on the far crossing.** The spec gives one number, 1 tile/s; the final crossing's Strait is the strongest because it is the longest (150 s with its last stretch) and the only one at night by design.

## Decisions

### D1. Which crossings
A crossing is in the Stream when the island it leaves is of one of `DriftTuning.stream_bands` [MID, FAR], by the band the island keeper answers (`distance_band`: the island's chain's, data). On the shipped journey that is every crossing from islands 3, 4 and 5. The final crossing is the Strait's (its own current, Caridad's beam). A drawn island is the coast and never drifts: the sandbar and the coast cay (islands 1 and 2) and the secret cay, wherever it was found.
- Why the chain's band and not the island's place on the journey (`band_for_island`, which the creature roll reads): the band is data on the chain, so a designer moves a chain into or out of the Stream without code, and the test journeys of two or three islands (the sandbar and the coast cay standing in for a whole run, which `band_for_island` would call far) keep sailing dead straight. On the shipped journey both readings give the same crossings, except the secret cay found from island 3 to 5, which this change keeps on the coast: a small cay off the line in the lee of the keys.

### D2. How much, and for whom
The push is `DriftTuning.stream_tiles_per_s` 1.0, the spec's number, given exactly as the Strait gives its own: a copy of the route with that current when its own is less (`CrossingDrift.with_current`; the Strait's `strait_route` now calls it too), so `drift_multiplier` still scales it (1 on every route it reaches today) and the overshoot line is the route's (40). Swimmers' routes (`riders_swim`: the binocular swim, the dolphins) and routes with as much current of their own or more (the Gulf Stream route 2.0, the tarp sail 1.0, the board 1.0) keep their own. Boats and carriers get it as they get the Strait's. With a rider aboard the raft drifts 0.25 tiles a second: a 60–120 s crossing ends 15–30 tiles east, under the line; the warning shows past 24 tiles, on the longest ones. With nobody aboard it is 1 tile a second: 40 s in the water from the start carries a raft over.

### D3. The overshoot
The spec's "skips to a harder chain" was written before the journey had forks (`los-rumbos`): the party now picks each next island at the arrow post, and every run is six islands and 90 miles. A skip would take that choice away and change the journey's length. The overshoot is the one "Riding a current" already has for every drifting route: the riders land on the island they chose, each living one 30 energy down, and the raft is lost to the current. The design doc's §8 line is changed to say so.
- The landing asks `CrossingDrift.result_overshot` of the route as the content holds it, whose own current is 0 for a raft, so it would never see a raft the Stream carried past and would beach it. It now reads the route's overshoot line and the result's offset alone: a crossing that never drifted has an offset of 0, so nothing else changes, and a raft or a car the Stream (or the Strait) carried over is lost like a sail's.

### D4. Where it is decided
`Crossing.enter_strait` (its comment now says it is where a crossing enters its current) runs once the plan is known on every peer: the host at launch, a client when the plan arrives, a joiner from its snapshot. The final crossing enters the Strait as before; any other enters the Stream when its band calls for it and its vessel takes the push (`in_stream`). The band is asked of the session's island keeper by method through `ConditionCheck.distance_band_of`, the way conditions ask it, so a crossing never names `IslandTravel`; a session with no keeper (unit tests) answers no band and never drifts. The island keeper keeps the island left for the whole crossing (its history moves on only when the next island loads, on every peer from the host's message, a joiner from the host's state), so every peer reads the same band. Tests set the band with a fake keeper, as `el-canal-68`'s do.

### D5. The words
One opening line on a crossing in the Stream, from the start for `CrossingText.stream_line_s` (6 s: it is two rows, longer than a beat's warning), right where the Strait's opening shows (which only the final crossing has) and above every beat's warning: «¡La corriente del Golfo tira pa'l este! Alguien arriba aguantando el rumbo.» / "The Gulf Stream pulls east! Someone stay aboard and hold the course." A rider shouting on the raft: Cuban speech, as every crossing warning, and the navigator's built tell answers it («¡Rumbo aguantao, asere!»). It fits the line row's two rows of 40 glyphs (`letra-entera`). `CrossingText.stream_opening`. The drift warning and the navigator's tell are the built ones.

### D6. The run bot and the bands
The bot rides aboard, ties down in squalls and climbs back when it falls in, so it steers the Stream at the quarter push and overshoots only after a long swim. Measured on the shipped journey in frozen worktrees against this change's base: BANDS_TBD.

## References

- Shattered Pixel Dungeon, `levels/RegularLevel.java`, `trapClasses()` and its overrides in each region's level (`levels/CavesLevel.java`, `levels/CityLevel.java`): a hazard set that belongs to a region, declared by the region and the same rules everywhere it appears. Borrowed: the Stream belongs to the chains of the open sea (their band, data), with the drift rules every current already has.
- Brogue CE, `src/brogue/Items.c`, `updateFloorItems` (items on `T_MOVES_ITEMS` water drift a cell): water that carries what nobody holds. Borrowed, as `gulf-stream` did: the unsteered raft is carried.
- DCSS, `crawl-ref/source/dgn-shoals.cc`, `_shoals_run_tide` / `shoals_apply_tides`: a sea force that only one branch has, stepped by the game and the same for everyone there. Borrowed: one push for the whole band, stepped by the host and known to every peer. Rejected: the tide's rise and fall; our push is constant through a crossing.
- Don't Starve Together wiki, "Ocean" (the ocean turns from coastal to swell to rough the farther from land) and "Steering Wheel" / "Anchor" (someone must hold a boat against what moves it). Borrowed: the sea gets harder past the coast, and it takes a player aboard to hold the course. Rejected: DST's waves and its anchor item; our navigator rule already holds the course.

## Risks / Trade-offs

- [A party that all swims is carried over] → that is the Stream's danger, told by the opening line and the gauge; it costs 30 energy each and the raft, never the run. The bands measure it.
- [Crossing tests that leave a generated mid or far island meet drift] → the full suite shows them; a test about something else keeps its crossing off the Stream by its fixture (a drawn island, or a session with no keeper), as most crossing tests already are.
- [Joiners mid-crossing] → the band comes from the island keeper, which a joiner has with the world state (the island's chain id and index), as `is_final_crossing`; the offset comes in the play state as on every drifting route.
