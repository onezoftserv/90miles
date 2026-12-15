# Design: la-piedra

## Context

See proposal.md for why. `el-faro` (PR 235) made island 4 a fork between the reef and the lighthouse and taught the generator standing POIs and their fittings; `el-manglar` made island 3 a fork between the reef and the mangrove, gave the island text glyphs for ground only some chains paint (`EXTRA_TERRAIN_GLYPHS`) and weighted the generator's walk by ground (`IslandGrid.walk_costs`). The terrain enum already has `ROCK`, `CLIFF` and `SHINGLE`, and the terrain art draws all three (plain rows 0, 2 and 1). `ROCK` is walkable land on every reef; `CLIFF` and `SHINGLE` are on no island. The patrol's mid-band rule already names the rock family (30% a run). `binoculars_swim` exists (the binoculars start it; the route lays its own binoculars somewhere on the island), and so do `bird_eggs`, the gull colony (a creature that stands at a post, stirs and sends a swarm of gulls) and the reef's `flotsam_line`.

`docs/ISLANDS.md` §5 describes the rocky key and its two variants; this change builds the colony variant (`rock_colony`). The backlog thread builds the fire ants; the companions thread owns Yunior (whose phone charger the doc puts in the radio cave).

## Goals / Non-Goals

**Goals:**
- A generated rocky key, valid for any run seed: cliffs on the windward side, a stony beach on the lee, bare rock, and the doc's POIs that the game can hold.
- Cliffs that can be fallen from, the same on every peer.
- Water only from the rain (and what a party carries), shade only in the cave, food from the birds.
- Island 4 a fork among three chains, two offered; every path still 6 islands.
- Bands held with the rocky key always taken.

**Non-Goals:**
- Fire ants (the backlog thread), the quarry variant (scorpions, the flooded pit).
- The signal fire seen by patrols (the fishing boat's fire works as on any island; a cliff fire that also draws the patrol is its own change).
- Yunior's phone charger and the car battery (the companions thread), radio fragments (no such item).
- A rocky key on island 3: a pool cannot yet skip a chain the party has visited.

## Reference games

- **DCSS**, `dgn-shoals.cc` (`_shoals_feature_by_height`, `_shoals_build_cliff`, `_shoals_deepen_edges`): the Shoals turn one height field into bands of features, and raise cliffs of rock along short lines. **Borrowed:** the island's ground by band (cliff, rock, beach) from one shared land mask, and deep water kept off the edges. **Changed:** DCSS cliffs are walls; ours are walkable tops you can fall from, laid on the windward coast so they face the open sea.
- **Brogue CE**, `Time.c` `playerFalls` and the `CHASM_EDGE` terrain: a fall into deep water does no harm, onto floor it injures; the brink of a chasm is safe ground that warns. **Borrowed:** the fall lands in water and the cliff top is safe to stand on. **Changed:** our sea is not a soft landing: a fall from the cliff costs health (the rocks under the surface), because the doc lists falling as a threat; and no brink is drawn beyond the cliff tile itself, whose edge the art shows.
- **Shattered Pixel Dungeon**, `levels/features/Chasm.java` (`heroFall`, `heroLand`): falling asks for a confirmation, then the landing cripples and bleeds the hero, scaled so it rarely kills from full health. **Borrowed:** a fall is never instant death: a fixed harm, small against a full health bar. **Rejected:** the confirmation (a real-time step has no prompt) and the bleeding (the swim back is the cost).
- **Don't Starve Together**, wiki "Rockyland": boulders and bare turf, few plants, little food, valuable stone, tallbirds guarding their nests. **Borrowed:** a ground where nothing grows and food is what the birds guard.
- **DST**, wiki "Pengull": a flock comes to a breeding ground and lays eggs; an egg is safe to take while the bird is not hiding it, and an attack turns the flock. **Borrowed:** eggs laid again by the birds (each dawn), guarded by colonies that stir and swarm (the existing gull colony).

## Decisions

### D1. Cliff ground

`CLIFF` is walkable land at full speed, in no shade: the top of the cliffs. It joins `IslandLayout.WALKABLE`, `PoiPlacer.LAND_TERRAIN`, `NpcPlacement`'s dry ground and the island text (`EXTRA_TERRAIN_GLYPHS`, written only when used, so every reef keeps its text and hash). The generator walks it at cost 1. **Why:** the doc's "cliff top" holds the cairn, and its colony nests on the cliffs.

### D2. The fall

A player whose step takes them from a `CLIFF` cell onto a water cell falls. Every peer moves the body the same way (no terrain blocks a step, here or anywhere); the host alone harms it: `SurvivalTuning.cliff_fall_health` (10 of 100) through `SurvivalMeters.harm` with the new cause `DeathCause.FALL` (`fall`, "la caída"), once per fall, and counts it; the body's `fell` signal sends the fall to every other peer (`CoopSession.receive_fall`), so a client's replayed steps never count one twice, and the owner's HUD shows the notice line and plays the splash (`big_splash`; the hit sound comes with the health). The player is then swimming in deep water under a cliff; climbing back onto the cliff from the sea is allowed (no rule blocks a step) but the swim to the stony beach is shorter on most islands. A body that is down, captive, dragged or riding never falls (none of them takes its own step). **Why:** the doc's "falling (cliff edges)" as a threat, with the harm in data.

### D3. The painter

`RockColonyPainter.paint(chain, land_rng, bands_rng)` returns what `ReefRingPainter.paint` returns. Integer maths only.

1. **Land.** The reef's land steps (`ReefRingPainter.land_of`, no extra percent): the rocky key's numbers make a compact, high rock.
2. **The windward coast.** The coast cells that face away from the lee: from each, a straight ray away from the lee reaches the grid's edge over water only (`ReefRingPainter.coast_facing`, the lee coast's ray loop made public; `lee_coast_cells` is now `coast_facing` toward the lee).
3. **Bands.** Shore cells (land within the band's width of water) within the cliff width (2) 8-way steps of a windward coast cell are `CLIFF` (`ReefRingPainter.lee_shore` with the windward coast); shore cells within the shore width (2–3) of the lee coast are `BEACH` (the stony beach); a cell in both is beach. All other land is `ROCK`.
4. **The sea.** Shallows ring the land (1–2 wide), except that a water cell whose nearest land (Chebyshev, ties by reading order) is a cliff stays deep: the cliffs drop straight into the sea, and water that touches only cliff is always deep.

The painter's `land_count` is the reef's; `landmass_count` 1. The validator counts `CLIFF` as land (its land count and share were short by the cliff cells without it).

### D4. The chain

`rock_colony`: family rock, mid band, rule `BIRD_CLIFFS`, features `CLIFF_EDGES`. Grid 72×96, taller than wide (margin 8): the spine runs north and south, so the lee beach and the windward cliffs are the island's long sides. 1,300–1,700 land cells (land fraction 0.18–0.25), no cell more than 15 tiles from water. Shape: length 30–42, bend 0–60°, half-width 9–12. Shallows 1–2, the lee shore 2–3, lee facing west. Landing on the stony beach, the raft site 3–8 s from it, the far end 8–24 s (a compact rock: its far end is near). No growth row and no shape deal (the same island at any index, as the lighthouse and the mangrove). Hazards `NO_SHADE`, `CLIFF_FALL`. No parajes. Fallback seed 1965.

Over run seeds 1–200 at index 4: 270 attempts, no fallback (about 150 ms an attempt); the rerolls were a cell more than 15 tiles from water (58) and the flotsam with no room on the beach (12). An island holds about 1,070 rock, 230 beach and 175 cliff cells. (The first numbers, a 96×72 grid with a 26–38 spine 10–14 wide, made a fat island that failed the inland check on most attempts and its far end on all of them.)

### D5. POIs

All placed by the usual rules, five a run:
- `colonia_de_aves` (signature, stands, `CLIFF_TOP`): white-streaked rock with the nests. Six bird eggs within 4 tiles, back each dawn (`DAILY`; a bigger party finds more, by the island's food rule).
- `cueva_de_la_radio` (stands, on rock, at least 3 from water): the cave mouth with a wire antenna; a 3×3 shade round it (the island's only shade); one rope and one cloth. El loco de la radio stands there (D8).
- `mojon` (stands, `CLIFF_TOP`): a cairn of stones; the binoculars lie beside it (one cell away), laid by the island for the binoculars route (D7). The cairn is also a lookout (vantage: the next island): climbing it costs 5 energy, finds the island's routes not yet found and names the next cay, as the lighthouse's tower names what is left. **Why:** the doc's "from the top you can see the next cay", with the fitting the lighthouse already has.
- `pocetas` (stands, flat, on rock): three rock bowls with rain water: three stacks of 3 rain cups within 3 tiles on rock, laid again after each squall (`SQUALL`).
- `flotsam_line` (the reef's, on the shingle): 2 inner tubes, 2–3 jugs, 2 rope.

Driftwood: 6 on the beach (back after a squall) and 2 on rock beside the beach (rock beside the water barely exists between the beach band and the cliff band, so that entry found no room on most attempts). The pools' cups scale with the party as every island's water does (a party of two finds more than nine). With the cave's rope a lone player has a whole raft (6 driftwood, 2 tubes, 3 rope). Nothing grows: no palms, no plants. **Why:** ISLANDS §5's table, less what does not exist yet; the doc's 40 eggs and 10 driftwood are scaled to a lone player's island.

### D6. The rain pools refill

The island's squall refill (`SandbarIsland._refill` on the squall's end) puts back a taken stack and now also tops up a stack taken in part to its laid count (the count syncs to every peer since PR 235). Only `SQUALL` pick-ups are refilled, so the reef's daily seep and every other pick-up are unchanged. `PoiData.WaterRefill.RAIN` maps to the squall (rain only falls in a squall; no POI used it before, so nothing else changes). **Why:** "full after rain"; a pool half drunk before the storm is full after it.

### D7. Finds the island lays itself

`ChainRouteEntryData.island_lays_finds`: the chain lays the route's finds in its own POIs, and `RouteFinds` skips that route. The rocky key's `binoculars_swim` entry sets it, so the only binoculars on the island are the cairn's. Off by default: every other chain and route is unchanged. **Why:** "binoculars (always, hidden in a cairn); the only place binoculars are guaranteed".

### D8. El loco de la radio

`npcs/el_loco.tres`: a minor NPC (no quest, no trade), spawn rule `rock_colony` + `cueva_de_la_radio`, a look from the body parts every NPC uses, and a handwritten talk (`dialogue/el_loco_talk.tres`): Radio Bemba (the street's rumour mill) read out as news, satire of the radio on both sides of the Straits and of the shortages, and a weather forecast he swears by. Spanish first in the Cuban voice, English with the slang kept; no real people, no invented quotes. **Why:** ISLANDS §5's hermit "sells news"; a voice for the island without a system the island does not need.

### D9. Gull colonies round the colony

`CreaturePostRule` gains `chain_ids` (only on these chains), `count` (posts per island, default 1) and `near_poi_id` + `near_tiles` (within these tiles of that POI's cell). A new rule stands 3–4 gull colonies on rock or cliff within 6 tiles of `colonia_de_aves` on `rock_colony` (chance 1, clear 1, at least 8 tiles from the landing); an island without the POI gets none. Rules roll in table order and the new one is last, so no other island's posts move; a rule of several posts draws its count and all its spots every time, whether or not the island may have it, for the same reason. The beach gulls' rule (50% a run from island 2) can still stand one more on the stony beach, as on any island with a beach. `CreaturePosts.place` passes the chain the island came from (`IslandSource.source_id`). **Why:** the doc's "gull swarms"; the colony as a guarded place, not a free larder.

### D10. The fork

`journey.tres` stop 4 holds `reef_traps`, `lighthouse_caridad` and `rock_colony` (weights 1, 1, 1), two offered: each run sees two of the three, dealt by the run seed. Run seed 0 deals the reef and the lighthouse. Island 3 is unchanged. **Why:** "you cannot see every chain in one run"; the rock's no-water, no-shade island belongs later than island 3.

### D11. A chain's beach look

`ChainData.beach_look` (default `BEACH`): the terrain the beach is drawn as. `TerrainView.drawn_grid` hands the land layers, the foam, the decals and the sea masks a copy of the grid with every beach cell that terrain (the shade comes along); the simulation, the island text and the hash never see it. The rocky key's is `SHINGLE`. **Why:** a stony beach for the eye, a beach for every rule (landing, raft site, driftwood, patrols, tides) without touching any of them.

**Plain kin.** On the plain layer a corner counts only when its four cells are all the cell's own terrain (K39), so a sand seam ran between every rock, cliff and shingle cell. `TerrainArtData.plain_kin` groups plain terrains: a corner also counts when its cells are of the cell's kin. Rock, shingle and cliff are one kin; the mangrove, the hammock and every other plain terrain have none and keep their edges (an "any plain counts" rule made the mangrove's hammock blocky).

### D12. Art

Own work, hand-drawn in `tools/art/fixes/structures/` and rimmed by the builder (features at least 3 px thick): the bird colony (48×32, upright), the radio cave (48×32, upright), the cairn (16×32, upright), the rain pools (32×16, flat). Rock, cliff and shingle use their terrain tiles. El loco's look is data.

### D13. The run bot

The bot draws rain cups and eats eggs like any pick-up and walks the cliff tops like rock (`IslandLayout.WALKABLE` holds them). Deep water is solid in its land grid and the shallows are kept off the cliffs, so it never plans a step off one; a fall it takes anyway counts in the bands. Headings `--heading=rock_colony+main`; since island 4 deals two of three, the bands deal it the reef and the rocky key on every seed (`--set=res://resources/journey.tres:stops/3/weights=PackedFloat32Array(1, 0, 1)`, on both lanes), so the rocky key is always taken.

## Risks / Trade-offs

- **Island 4's deal reshuffles.** Every seed's island 4 offers change; tests that pinned a seed to land on the lighthouse or the reef at island 4 move to fixture journeys or turned headings.
- **Falls in co-op.** The fall's harm is the host's; a client's predicted step off a cliff matches the host's (same terrain, same model), so the harm arrives with the health it already shows.
- **Water.** Nine cups on a dry run is little for a party of four; the per-head scaling, the still and the rain catcher carry them, and the bands say whether it is enough.

## Bands

Measured 2026-12-14 on a frozen tree of this change on main 06e2f2f3 (the careful bot of `el-recado`, #238; seed by seed it plays as on main cd70eaa7, checked on seeds 1–17), with island 4 dealing the reef and the rocky key only (`--set=res://resources/journey.tres:stops/3/weights=PackedFloat32Array(1,0,1)`, so the lighthouse never takes a seed from either side). G = `--heading=rock_colony+main` (the rocky key at island 4, the reef everywhere else), M = `--heading=main` (the reef path); careful = attentive with `--sight=11`; paired by seed, two-sided sign test on the seeds that differ.

| Lane | G (rocky key) | M (reef) | Seeds that differ | p | Band |
|---|---|---|---|---|---|
| Careful, solo, seeds 1–40 | 27/40 (68%) | 25/40 (62%) | G only 5, M only 3 | 0.73 | 35–55% |
| Careful, four, seeds 1–20 | 12/20 (60%) | 10/20 (50%) | G only 5, M only 3 | 0.73 | — |
| Veteran (`--meta=0`), solo, seeds 1–40 | 22/40 (55%) | 22/40 (55%) | G only 7, M only 7 | 1.00 | ≤ 65% |
| Novice, solo, seeds 1–20 | 0/20 | — | — | — | ≤ 15% |

The rocky key path plays as the reef path: no lane moves beyond the noise of its seeds, and its losses are the reef's (thirst first, then hunger). Veteran and novice are in band. The careful solo lane is over its 55% on both paths: that is main's level since the careful bot learnt to read the norte (`el-recado`), not the rocky key's, so nothing here is tuned; the next rebalance pass owns it. The no-still lane was dropped: the still is no different on the rock (it stands on rock as on any ground and the rain pools add 9 cups, measured with the careful lane).
