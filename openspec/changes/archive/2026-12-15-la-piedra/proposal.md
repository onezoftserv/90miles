# Proposal: la-piedra

## Why

The owner's list of missing v1 pieces (2026-12-13) names the rocky key among the island types (`docs/ISLANDS.md` §5, the colony variant): a black ironshore rock with ten thousand birds and one hermit with a radio, where nothing grows, the only water is what the rain leaves in the rock and the only shade is the hermit's cave. Today the rock family has no chain, the cliff terrain exists only as an id, and island 4 offers only the reef or the lighthouse. This change builds the rocky key as a generated chain and adds it to island 4's pool.

## What Changes

- **A new painter, `RockColonyPainter`** (layout rule `BIRD_CLIFFS`): the reef's landmass steps with the rocky key's numbers (a compact, high rock), a band of cliffs on the windward coast with deep water right at their foot, a beach of stones on the lee shore, bare rock everywhere else, and a ring of shallows that never runs under the cliffs.
- **Cliff ground.** Cliff cells are the walkable tops of the cliffs. A player who steps off a cliff into the sea falls: the host takes health for it (a new cause of death, *la caída*) and the player comes up swimming in the deep water below. Every peer moves the body the same way; only the host harms it.
- **A shingle beach that is still a beach.** The lee shore is beach ground for every rule (landing, the raft site, driftwood, patrols), drawn as shingle on this chain only: a chain can name the look its beach is drawn with.
- **A new chain, `rock_colony`** (family rock, mid band): the same island at any index. POIs: the bird colony (the signature, on the cliff tops: eggs that the birds lay again each dawn, guarded by three or four gull colonies), the radio cave (the island's only shade, where the hermit lives), the cairn on the cliff top (the binoculars, always), the rain pools (three stacks of rain water in the rock, filled again when a squall ends) and the flotsam on the shingle (tubes, jugs, rope). Driftwood on the shingle, more after each squall. Nothing grows: no palms, no plants.
- **Gull colonies near a POI.** A creature post rule can be limited to some chains, roll a count, and stand its posts within some tiles of a POI's cell: the rocky key's gull colonies stand round the bird colony.
- **The binoculars in the cairn.** A chain can say that it lays a route's finds itself: the rocky key's cairn holds the binoculars that the binoculars-and-swim route needs, so the route's own find is not laid again elsewhere.
- **El loco de la radio**, a new NPC who lives in the radio cave and sells "news": a handwritten talk of Radio Bemba gossip, satire of the radio on both sides of the Straits and the weather he swears is coming. No quest.
- **Routes.** The raft and the binoculars-and-swim route are always offered; the fishing boat is rolled (the cliff fire is seen for miles).
- **Threats.** The gull colonies and their swarms, the mid-band patrol (30% a run), falling off the cliffs, no shade and no water but the rain's. Fire ants are another change.
- **The fork.** Island 4 (`journey.tres` stop 4) holds `reef_traps`, `lighthouse_caridad` and `rock_colony`, equal weights, two offered: the run seed deals which two and in what order.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Cliff ground", "The rock colony painter", "Rocky key contents".
- `player-movement`: ADDED "Falling off a cliff".
- `survival-meters`: ADDED "The fall" (the harm and its cause).
- `creatures-ai`: ADDED "Posts round a POI" (chain-limited, counted creature posts near a POI's cell).
- `escape-routes`: ADDED "Finds the island lays itself".
- `npcs-dialogue`: ADDED "El loco de la radio".
- `art-pass`: ADDED "A chain's beach look".
- `journey`: ADDED "The rocky key at island 4".

## Impact

- Data: `chains/rock_colony.tres`; POIs `colonia_de_aves`, `cueva_de_la_radio`, `mojon`, `pocetas` (and the reef's `flotsam_line` reused); `npcs/el_loco.tres`, his look and his talk; `creature_posts.tres` (the colony's gull colonies); `journey.tres` stop 4; `death_one_liners.tres` (the fall); `survival_tuning.tres` (the fall's harm); art for the bird colony, the radio cave, the cairn and the rain pools.
- Code: `RockColonyPainter` (new), `IslandGenerator.PAINTERS`, cliff in `IslandLayout.WALKABLE`, `PoiPlacer.LAND_TERRAIN` and the island text, `PoiPlacer`'s `CLIFF_TOP` placement, the fall (`PlayerBody`, `DeathCause.FALL`), `CreaturePostRule` (chains, count, near a POI), `ChainRouteEntryData` (the island lays the finds) and `RouteFinds`, `ChainData.beach_look` and `TerrainView`, the island's squall refill (a stack taken in part is filled again).
- Tests: `test_la_piedra.gd` (generation over seeds), `test_la_piedra_solo.gd` (1 player, offline: the fall, the rain pools, the binoculars, the shade, El loco, and island 3's post turned to the rocky key), `test_la_piedra_net.gd` (the fall's harm on the host and every peer, the pools refilled for a client); the island 4 tests that read its pool.
- Docs: `docs/ISLANDS.md` §5, `docs/GAME_DESIGN.md` run length, `TASKS.md`.
- No new autoload. Solo: a lone player finds the binoculars, the water and the raft's parts alone; nothing needs a teammate.
