# Design: las-noventa-millas

## Context

`docs/ISLANDS.md` §9 describes the final approach: no island, a sandbar at low tide that is gone at high tide, twenty miles from Key West; you can see the glow; one tide to build what you need and one night to cross; the sandbar holds six pieces of driftwood and that is it; the piling (*el pilote*, 50%) six tiles off with an official board; the tide forces departure at 360 s; the only route is to cross. The run's last crossing (`el-estrecho`: the current, the sharks, the squall, the last patrol) is already built and starts whenever the party leaves the run's last island. The chain data already carries `submerged_at_high_tide` ("land exists only at low tide") and `time_limit_s` ("forced departure after this many seconds; 0 means none (final 360 = one tide)"), the `TIDAL_SANDBAR` layout rule and the `FINAL` family; nothing reads them.

The islands thread's shape (new-island-types): every run is 6 islands; island 6 is the final approach, `final_sandbar`, at mile 70. The endings thread reads the last island through `IslandTravel.on_last_island()`, `is_final_crossing()` and `Journey.is_last`, which keep working: the final bar is simply the journey's last island.

## Goals / Non-Goals

**Goals:** the final bar as a generated chain; the last tide that floods it; the forced departure; the piling; a raftless landing that can still leave; the glow; island 6 on every run.

**Non-Goals:** the buoy variant (no land at all; `BUOY` stays unbuilt); the galleguito who rides the last crossing (its own change: a creature, art and the album); Tomás's or Ramón's exchange at the piling about the old dry-feet rule (companion lines at a place: the companions and endings threads); the crossing itself (`el-estrecho`).

## Decisions

### D1. Island 6 is the final approach on every run

`journey.tres`: `islands[5] = final_sandbar`, stop 6 offers only `final_sandbar`, mile 70 (twenty miles from Key West; the miles are shown by the journey row and the libreta and change no rule: `Journey.leg_miles` has no reader). Island 5 moves from mile 50 to 52, so the legs still lengthen and the last (20 miles) stays the longest, as la-travesia set it: 6, 14, 15, 17, 18 and 20. Islands 3 to 5 keep their pools. A test journey that is a line (stops not one per island) keeps working.

### D2. The painter

`FinalBarPainter` (rule `TIDAL_SANDBAR`): the reef's landmass steps (`ReefRingPainter.land_of`, no extra share and no coast bumps) with the final bar's numbers (a long, thin, bent spine) make a low crescent, a band of even width along the spine; every land cell is the chain's shore terrain (beach); water within the chain's shallows width (rolled from `shallows_width_tiles` by the bands dice) of the land is shallows, the rest deep. No interior, no rock, no plants, no lee: the bar has no high side. Integer maths only, like every painter.

- Borrowed: DCSS `dgn-shoals.cc` builds its islands from heights and reads each cell's feature from its height (`_shoals_feature_by_height`: floor above a level, shallow water below, deep water lower still); the bar's sea is the same idea with distance to land for depth.
- Rejected: DCSS's cliffs and plants on the Shoals (the bar has neither); Brogue's lakes (`designLakes`), which wet a dungeon from inside: the bar's water is all outside.
- As built: `land_of` takes a `bumps` count (the reef's 24 by default, so every other island is drawn as before). With the bumps, a bar of a few hundred cells was all bump tops: scattered blobs that the clean-up cut down to 60 to 120 cells, and every attempt failed. With none, the rank cut is a band round the spine.
- As built, the reef off its pool: `IslandShapes.row` deals a shape family only to the journey's stops whose pool holds the chain, so with island 6 the bar a reef painted at index 6 (a fixture journey, the bands' reef lane, a test) reused island 5's family, sized for stage 3, and failed every attempt and its fallback. The island painted now always takes a card; the islands before it still take theirs only where their pool holds the chain, so every journey island is dealt as before (the reef hashes are unchanged).

### D3. The chain

`chains/final_sandbar.tres`: family final, band final, slot last, rule `TIDAL_SANDBAR`, `submerged_at_high_tide`, `time_limit_s` 360. Numbers set by generating seeds: grid 64×48 with an 8-tile margin, spine 26 to 34 tiles bent 30° to 90°, half-width 2 to 3, land 140 to 200 cells (`land_fraction` 0.04 to 0.07 so the grid's share does not ask for more), at most 4 tiles inland, shallows 6 to 8 wide so a piling six tiles off stands in shallows (the generator's walk crosses shallows, never deep water), 50 attempts, the last 5 relaxed, fallback seed 2017.

- Generated (200 seeds): 202 attempts, no fallback; land 140 to 199 cells; the deepest ring 3 on 172 bars, 2 on 19, 4 on 9; the piling on 92 (46%); six driftwood and the three routes on every bar.

- POIs: `resaca_del_banco` (always): the flotsam on the sand, six pieces of driftwood, nothing more. `el_pilote` (chance 0.5): the piling, an `OFFSHORE` POI in the shallows six tiles from the nearest sand, carrying a sign (D6).
- Routes: the raft and its two ways out, all guaranteed (`route_count` 3): the raft, the raft under its sail (`tarp_sail`, in the trade wind) and the raft on the Gulf Stream (`gulf_stream`, with the compass, the charts and someone who reads them). A launch from the raft sails the first that holds, as on every island. The fishing boat, the swim and the carriers are not offered: "cross, that is the only route". The sail's and the Gulf Stream's rows carry the bar's hints; the raft's carries none, as on every chain (rutas-claras: the raft needs no hint, and an island whose own row has no hint borrows the first chain's that does, which the bar would be for every island).
- No palms, no water, no shade, no creatures (`creature_types_per_island` 0, and the chain is listed by no creature's island rule).
- No set piece roll: generated islands place POIs; the piling is a POI rolled at 50% rather than a `SetPieceData` (the set-piece roll exists only for the Ánimo places, and a POI is placed and drawn by the generator like every other chain's contents).

### D4. The last tide

A chain with `submerged_at_high_tide` floods instead of turning the day's tide (`TideKeeper`, the island's keeper of the live ground):

- No day tide on the bar: no band, no chamber. Its one tide is the flood.
- Rings: each sand cell's ring is its Chebyshev distance to the nearest water of the built terrain (1 at the water's edge). The sea climbs the rings from the water inward.
- Steps: `TideTuning.flood_at` lists fractions of the chain's `time_limit_s` (0.5, 0.75, 1.0: at 180, 270 and 360 s as shipped). After step k (1-based) of n on a bar whose deepest ring is d, every ring up to max(1, k·d/n) (integer division, never d before the last step) is shallows; at the last step every sand cell is. The edge goes at the first step and the ridge only at the last, whatever the bar's depth (`TideKeeper.ring_cut`): with "every ring up to k", a bar two rings deep (one in ten) would have been gone at the second step, a minute and a half early.
- Clock: the host's own, from the moment the island is furnished, advanced in the physics step (so a paused tree, the solo pause menu, stops it). Not the norte's clock: the norte counts only the wait with a raft on the beach and stretches with the party; the tide waits for nobody and is the same for 1 or 4 players.
- Sync: the host sends each step to every client (`receive_bar_step`) and to a joiner with the rest of its join state; every peer applies it to its own live ground, so the bodies, the terrain art (`live.revision`) and the creatures' grids follow. The built layout's terrain is never changed (everything placed from it is the same on every peer).
- Beside the king tide (`la-marea-viva`, merged first, #247): the same keeper also holds the sandbar's king tide (`flood`, `king`, `flooded(on)`), so the last tide's members carry a `bar_` prefix (`bar_floods`, `bar_step`, `bar_clock_s`, `bar_drowned`, `advance_bar`, `receive_bar_step`, signal `bar_flooded(step, steps)`; the rings keep plain names, `rings` and `deepest_ring`: they are only the land's distance to the sea). The king tide never paints the final bar: a bar's keeper leaves its `flood` cells empty, and its day tide (where the king tide lives) never runs there.

- Borrowed: DCSS `_shoals_apply_tide` spreads the tide from the sea through wet cells only, and a rising tide turns floor into shallow water and never into deep water: the bar floods from its edge inward and never drops a player into deep water. DST Tides (Shipwrecked): beach tiles near the shore flood, flooded ground wets and slows, flooded fire pits stop working.
- Rejected: DCSS's tide that rises and falls on a velocity curve and its tide callers (the bar's tide only rises, once); DST's nightly tides that grow with the moon and its sandbags (no counterplay: the bar is a landmark, not a refuge).

### D5. What the flood does

- A player on a flooded cell swims (`MovementModel`: shallows are water), with what swimming costs. Nothing harms them for being caught: the bar's water is shallow.
- A lit fire on a flooded cell goes out, on the host (Brogue's flood water carries `TM_EXTINGUISHES_FIRE`; DST's flooded fire pits stop).
- Pick-ups stay where they lie, now in the water, and can be taken by a swimmer (the cave chamber's flood already leaves what it takes floating).
- The host's creature grids follow every change, as the day tide's do.

### D6. The piling and its board

`el_pilote` carries a sign at its anchor: `PoiData.sign_es`, `sign_en` and `sign_look`; `IslandLayoutWriter.emit` gives the anchor cell a glyph of its own and the layout an `IslandSignData`, written and read back by the island's text like a dressed island's signs (an island with no such POI writes no sign: every other chain's text and hash are unchanged). The level places it as every flavour sign: E opens the note on the reader's HUD, and reading changes nothing (the board's +5 morale in `ISLANDS.md` is dropped: signs change nothing by rule, and no read reaches the host).

The board is an official notice, so its Spanish is formal (CLAUDE.md: official notices keep formal Spanish, because that is the joke). It satirises the paperwork of the dry-feet years, which ended in 2017, without quoting anyone real. Its look `pilote` is a 16×32 concrete column in the water with a rusted board.

### D7. The tide takes the bar

At the last step the host calls `IslandRoutes.force_out()`: every player still on the island who could board (not dead, downed or in a last stand) leaves on the raft as it stands: no requirement check, no refusal line under 30, no patrol sight, nothing spent, no boarding radius; the raft's variant (the sail in the trade wind, the Gulf Stream) when one holds for the first rider, as a launch from the raft picks; companions beside the raft board as they do. The crossing that follows is the last one (`el-estrecho`), with the raft's integrity as it was: a loose raft that leaves under the tide is a loose raft at sea. With no raft standing (the site never finished), nothing leaves: the players swim on the flooded bar, and the build site still takes work in the water.

- Borrowed: DCSS `lm_timed.lua` (TimedMarker: a portal vault that closes at its time whatever the player is doing) with `lm_tmsg.lua`'s messages that grow as the end nears: the tide's steps are the warnings, the last one acts.
- Rejected: Shattered Pixel Dungeon has no timed level (its pressure is `Hunger.java` alone); a death or a capture at the deadline (the raft and the Straits are the consequence; a run should end at sea, not on a vanished sandbar).

### D8. A landing with no raft

`ChainData.raftless_kit`: what the island's build site holds when the party lands with no raft at all (by a swim, a carrier or a release, and no landing salvage). The site takes each item up to what the party's raft needs (`BuildSite.put_in` clamps). The final bar's is two inner tubes, six ropes and six pieces of driftwood ("someone else's raft"): for one player that is the whole raft and only the work is left; for four (twelve driftwood, six ropes) the bar's own six pieces of driftwood finish it. Without it, a party that swam or rode to the bar (the binoculars swim is not offered on the last island, but is on the one before it) could not leave. Every other chain's kit is empty.

### D9. Telling the tide

- The tide mark (`TideMark`) on a flooding island: rising arrow, one pip per step still to come, orange from the last step's warning; drawing only.
- `FloodWatch` (the run HUD's, beside `NorteWatch`, the same shape): when this peer's keeper reports a new step, this peer's own player says the step's line in a bubble only this peer sees (or the notice row shows the step's hint); `hint()` gives the weather window the flood's hint while a step holds. `NorteWatch` says nothing on a flooding island: two voices about the sea at once is one too many, and the norte's effects (the grey sky, the rougher crossing) still apply.

### D10. The glow

`KeyWestGlow`: on an island of the final family, a warm band of light on the north edge of the screen, faint at dusk, strongest at night, none by day; a CanvasLayer under the HUD, drawn by every peer from its own sky. Drawing only.

### D11. The bot

The run bot plays the bar with its usual rules (mend, launch when ready); the forced departure ends any stay at 360 s. Checked in the bands (D12).

### D12. Bands

Measured on a frozen copy of this change's tree on the el-recado bot: G = island 6 the final bar, M = the same tree with island 6 back to the reef (`--set=res://resources/journey.tres:islands=...` and `stops/5/options` on M), both `--heading=main`, paired by seed (two-sided sign test on the seeds only one lane won):

| Lane | G | M | Only G won / only M won |
|---|---|---|---|
| Careful solo (`attentive --sight=11`), seeds 1–40 | 25/40 (63%) | 26/40 (65%) | 4 / 5 (p 1.00) |
| No still (`--water=0`), seeds 1–40 | 20/40 | 21/40 | 6 / 7 (p 1.00) |
| Veteran solo (`--meta=0`), seeds 1–40 | 26/40 (65%) | 22/40 (55%) | 6 / 2 (p 0.29) |
| Careful four, seeds 1–20 | 9/20 | 7/20 | 4 / 2 (p 0.69) |
| Novice solo, seeds 1–20 | 0/20 | | |

Thirst takes 14 of G's 15 careful solo losses, as on M. The bar moves no lane by more than chance: the veteran lane's four seeds come from the forced departure, which ends the last stay at 360 s while the party still has water. Careful solo stands over its 35–55% band on M as much as on G: main's careful solo has been about 62% since the el-recado bot, and that is for the difficulty tuning (the Duet chat's), not this change. The veteran lane is at its 65% cap, not over it, and the novice at 0% (cap 15%). Nothing tuned here.

### D13. The people of the old last reef

Three people stood on the reef at island 6, which no run reaches now: Fefa's Comité post (`palm_grove`) and Tito's stall (`flotsam_line`) were pinned to island 6, and Alfredo's lot drew island 5 or 6. They move to island 5, the last reef: Fefa and Tito exactly, and Alfredo's range becomes 5 to 5 (his lot roll, his chance and whom he is drawn with are unchanged; only a draw of 6 becomes 5, so a run that draws him always meets him, where half of those runs would now have lost him). Island 5 already holds Eusebio, Yoyo and the companions whose range reaches it; people of one island never share a cell (`NpcPlacement.cell_for` with `occupied`), so Tito and Yoyo share the flotsam line on two cells. Their texts call it "the last reef", which island 5 now is. Ramón's last-island rule (the endings' own) stands him on the bar; the bar is that rule's to read.

## Risks / Trade-offs

- The bar has no water and no food: the sixth island stops being a place to restock, so the last crossing starts with what the party brought. That is the design (`ISLANDS.md` §9); the bands decide whether it needs softening (D12).
- A forced departure on a loose raft can sink the run at sea. The steps warn three times, and the bar's driftwood and the raft's mends are there to use.
- The flood changes the live ground under bodies and creatures on every peer; the day tide's keeper already does this for its band and chamber, and the bar uses the same path.
