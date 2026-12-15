# Proposal: los-remos

## Why

`docs/ISLANDS.md` gives the lighthouse key three ways off: the raft, the Gulf Stream and "Rowboat (needs oars)", with "The dock: a rowboat with no oars; Papo can make oars from hardwood". `el-faro` built the dock and drew the boat on it, but left the rowboat route for a change of its own, so today the boat is scenery. A party that lands on the lighthouse without a raft (a swim, the dolphins, the turtle, a raft lost at sea) has only the raft to build. This change makes the boat a way off.

## What Changes

- **The rowboat** (route `bote_remos`, "El bote de remos"): a carrier tied at the lighthouse's dock, on the shore water beside the pier. It is half full of rainwater: a player bails it with an 8 s hold. Then it needs two oars, one a use: each is a piece of hardwood shaped into an oar on the spot, or a ready oar (the shovel oar, "Remo pala"), in a 12 s hold. Then everyone within 5 tiles boards. The host keeps its care; every peer and every joiner sees it; once it leaves it is gone for everyone.
- **Papo makes the oars twice as fast.** The boat's care is a repair, so a companion whose skill mends faster (Papo, REPAIR_SPEED ×2) standing near halves the bailing and each oar's hold. Anyone can shape an oar; nobody needs Papo.
- **The hardwood is on the island.** An island offering the rowboat lays 2 hardwood as one stack, like the wreck's nails (route finds). Hardwood carried from the mangrove's hammock or a crossing's flotsam, or an ex-soldier's shovel oar, counts as well.
- **The crossing:** a wooden boat of integrity 120, 75–90 s, threats as for the raft, sharks and squall damage ×0.75, nobody thrown off, not beached (nothing of it is kept at the next island, as with the skiff). The party's own raft, if it has one, stays behind.
- **The lighthouse offers it on every run**, standard and dark alike, beside the raft; one or two of the Gulf Stream, the fishing boat, the dolphins and the sail are still rolled, as now.
- **A care step can take time.** A care step may name its own hold (`CareStepData.hold_s`); 0 keeps today's 1 s. On a carrier whose care is a repair, a companion's REPAIR_SPEED shortens that hold as it shortens the bailing.
- **A starter the island already stands.** A route whose starter POI is one of the island's own standing POIs (the dock) starts there: the generator places no second copy and the island draws the POI once.
- **Art:** the boat at the dock (swamped, bailed with no oars, oars shipped), its deck on the crossing, and the dock drawn without a boat (the boat is the carrier beside it now; once it has gone, the pier stands empty).
- **The run bot** does not row (it does not take the wreck or the skiff either); the lighthouse's bands are measured again because the route roll moves the island's text.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `escape-routes`: ADDED "The rowboat" (the carrier, its care, its crossing, the lighthouse offering it) and "Care step holds" (a step's own hold, shortened by a companion who mends faster).
- `island-generation`: ADDED "A starter the island already stands" (a route's starter POI that is one of the island's own standing POIs is not placed twice and is drawn once).

## Impact

- Data: `routes/bote_remos.tres` (new); `chains/lighthouse_caridad.tres` (the rowboat row with its starter `lighthouse_dock`, guaranteed; `route_count` 3–4); `CareStepData.hold_s`; prompts and the boat's names in `hud_text.tres`; two arrival lines in `survivor_one_liners.tres`; the dock's description.
- Code: `RouteData.care_hold_at`; `RouteSighting` (a step's hold, Papo's factor on it); `PoiPlacer.place_starters` (reuse a placed POI); `IslandLayout._read_pois` (a POI already drawn by its start is not drawn again); `CreatureSpawner.island_pois` (the same POI listed once).
- Art: `creatures/bote_remos.png` and its frames in `sighting_art.tres`; `structures/bote_remos_deck.png` in `structure_art.tres` (`route_decks`); `structures/muelle_faro.png` redrawn; both `License.txt` files and `docs/ASSETS.md`.
- Tests: `test_los_remos.gd` (data, the care hold, Papo's factor, the reused starter over 200 seeds, the island text round trip, the hardwood laid), `test_los_remos_solo.gd` (1 player, offline, through the shell: land on the lighthouse, pick up the hardwood, bail, shape two oars, row to island 5), `test_los_remos_net.gd` (host and client: the care seen by the client, a joiner reads it, the boat gone everywhere); existing lighthouse tests that count its routes.
- Docs: `docs/ISLANDS.md` (the lighthouse's "Built as"), `TASKS.md`.
- No new autoload. Solo: a lone player bails, shapes both oars and rows away; nothing needs a teammate or a companion (Papo only shortens the holds).
