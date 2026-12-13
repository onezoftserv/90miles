# Proposal: el-manglar

## Why

The owner's list of missing v1 pieces (2026-12-13) names the mangrove first among the island types (`docs/ISLANDS.md` §3, the maze variant): a maze of red mangrove roots and black water, where an eco-tour boat from Varadero sank and a fisherman's skiff lies on its side in a channel. Today mangrove ground exists only as a terrain id: no island has it, players walk it like sand, and the generator cannot paint it. The croc-boss thread is waiting for this island too: its old crocodile guards the skiff (`esquife_varado`) on chain `mangrove_maze`. This change builds the mangrove as a generated chain and makes island 3 a fork: the reef or the mangrove.

## What Changes

- **Mangrove ground is real ground.** A player walks it at half speed (walking, running, crouching and crawling alike), is hidden in it in any posture (as today), and stands in its shade: the canopy keeps the sun off (heat falls, as under a roof) but not the rain. Nothing can be built on it; the fire, the still, the rain catcher and the shovel pit go on the hammock or the sand. It is walkable ground for every keeper that walks the island (reachability, spawns, NPC places, POI placement), and the generator's walk times count it at half speed. The hardwood hammock (`HAMMOCK`) is dry ground at full speed.
- **A new painter, `MangroveMazePainter`** (layout rule `MANGROVE_MAZE`): the reef's landmass steps with the mangrove's numbers (a fat, round island), a west beach with a sand spit pushed out into the sea, mangrove on every other coast and through the inside, ponds of shallow water where the ground lies low, channels of shallow water winding in from the coast to the ponds, and one hardwood hammock where it lies highest. Mangrove only ever touches shallow water (the generator spec's biome rule).
- **A new chain, `mangrove_maze`** (family mangrove, mid band): the same island at any index. POIs: the sunk eco-tour boat (the signature: its menu board still up; tarps, life vests and rum), the hardwood hammock (hardwood, dry grass; the island's only dry ground inland), the crab mounds (two raw crabs, back each night), the oyster roots (oysters on the mangrove's edge), a few coconut palms on the spit, and the rental shack when the board is rolled.
- **The skiff (`esquife`)**, a new route: a fisherman's skiff on its side in a channel (the starter POI `esquife_varado`). Bail it, nail six planks, caulk it with resin and give it an oar or a fuel drum; the island lays the parts. Everyone within 6 tiles boards. It is the mangrove's own way off and is always offered beside the raft.
- **Threats.** Land crabs on the beach at night; the mid-band patrol as on a reef, but the canopy hides a player in any posture, so a patrol can only spot the party on the beach, the spit, the hammock or the water. No sharks in the channels. Crocodiles, the old crocodile and the mosquitoes are other changes.
- **The fork.** Island 3 (`journey.tres` stop 3) holds `reef_traps` or `mangrove_maze`, both offered, equal weights: the party picks at the arrow post on the coast cay. Island 4 keeps the reef or the lighthouse.
- **The run bot** walks the mangrove at its speed and weighs the roots in its own walk, and takes headings joined by `+` (`--heading=mangrove_maze+main`: the mangrove where offered, the main line elsewhere). It still leaves every island by raft.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Mangrove ground", "Mangrove maze contents", "The mangrove painter", "Channel POIs".
- `player-movement`: ADDED "Walking through mangrove" (half speed, hidden in any posture).
- `survival-meters`: ADDED "Mangrove canopy" (shade from the sun, not from the rain).
- `escape-routes`: ADDED "The skiff".
- `journey`: ADDED "The island 3 fork" (reef or mangrove; the second act renamed "Los cayos").

## Impact

- Data: `chains/mangrove_maze.tres`; POIs `lancha_turistica`, `esquife_varado`, `hamaca_dura`, `cangrejal`, `ostionera` (and the reef's `palm_grove` and `caseta_alquiler` reused); `routes/esquife.tres`; `journey.tres` stop 3; `land_crab.tres` families; `hud_text.tres` prompts for the skiff; art for the sunk boat, the hammock's trees, the crab mounds and the stranded skiff (decor), the skiff's sighting frames and its crossing deck; the recipes of the small fire, the still and the rain catcher list the hammock; a survivor line for those who arrive by skiff.
- Code: `MangroveMazePainter` (new; the reef painter's land steps made public so both share them), `IslandGenerator.PAINTERS`, `IslandLayout.WALKABLE` and `PoiPlacer.LAND_TERRAIN` gain mangrove and hammock, the island text's glyphs for them, a weighted walk (`IslandGrid.chamfer_walk` reads a cost mask), `PoiPlacer` placements `CHANNEL` and `MANGROVE_EDGE`, `MovementModel` (mangrove speed), `GridTerrain.is_shaded` (canopy), `SitePlacer` (no building on mangrove), `PoiPlacer` (a guaranteed, required route starter that fits nowhere rerolls the attempt), the run bot's headings.
- Tests: `test_el_manglar.gd` (generation over seeds), `test_el_manglar_solo.gd` (1 player, offline: the walk, the shade, the skiff, the fork), `test_el_manglar_net.gd` (a client's speed in the mangrove matches the host's; the skiff's care through the host); the run bot's heading; tests that read island 3 as a reef.
- Docs: `docs/ISLANDS.md` §3 and run structure, `docs/GAME_DESIGN.md` run length, `TASKS.md`.
- No new autoload. Solo: the lone player repairs the skiff and crosses the maze alone; nothing needs a teammate.
