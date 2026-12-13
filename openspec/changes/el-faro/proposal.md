# Proposal: el-faro

## Why

`los-rumbos` built forks but the shipped journey has none: every run still sails sandbar, coast cay and four reefs. The owner's list of missing v1 pieces (2026-12-13) names the lighthouse key first among the island types (`docs/ISLANDS.md` §6): a Spanish-era lighthouse, dark since 1991, a keeper's house, a well with the only unlimited water in the game, a dock with a rowboat with no oars, an old garden, and few threats: "the breath before the far chains". It is also the island the endings thread is waiting for (La Vieja Caridad lives in the keeper's house). This change builds it as a generated chain and makes island 4 the run's first real fork: the reef or the lighthouse.

## What Changes

- **A new chain, `lighthouse_caridad`** (family lighthouse, mid band, layout rule `LIGHTHOUSE_ISLAND`). It is painted by the reef's painter with its own numbers: a short, wide spine makes a compact oval about half the stage-1 reef's land, a rock shore with beach on the lee, scrub and a little rock inside. No reef growth or shape deal: the same size wherever it appears.
- **Standing POIs.** A POI whose data says it `stands` keeps its anchor in the island text (one `poi <id> <x> <y>` line each, none on an island without one, so every reef keeps its hash). The island reads them into `poi_cells` and stands each as scenery, so its look is drawn there and nothing else is laid, placed or scattered on it. The endings thread finds the keeper's house by it.
- **Five POIs:** the keeper's house (the signature: the island's shade, drawn as a porch house), the lighthouse tower, the well, the dock and the old garden.
- **The well.** Unlimited, slow water: its bucket brings up one well cup at a time, and the next is up 20 s after the last was drawn (`PoiData.seconds_per_cup`). Any player takes the cup into their hands; it never runs dry and the island's stage never thins it. Host state; every client sees the bucket up or down and reads the wait on the prompt.
- **The lookout.** Climbing the tower (3 s, 5 energy, like a palm) finds every escape route of the island at once and tells everyone what can be seen from the top: every island left on the journey, every island each fork ahead may offer.
- **The dock and the garden.** The dock holds the old planks, rope and inner tubes for a raft; the rowboat lies there with no oars (its route is a later change). The garden's mango tree drops mangoes each dawn, with sea grapes and an aloe.
- **Few threats.** Land crabs come out on the beach at night; the mid-band coast guard patrol never lands on the lighthouse; no sharks, no boss.
- **The fork.** Island 4 (`journey.tres` stop 4) holds `reef_traps` or `lighthouse_caridad`, both offered, equal weights: the party picks at the arrow post on island 3.
- **The run bot** picks a heading by policy (the deal's first offer by default) and draws from a well like a still with cups.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `island-generation`: ADDED "Standing POIs", "POI fittings", "Lighthouse key contents", "The lighthouse well", "The lighthouse lookout", "Lighthouse key threats".
- `journey`: ADDED "The shipped forks" (island 4: reef or lighthouse).

## Impact

- Data: `chains/lighthouse_caridad.tres`, POIs `keepers_house`, `lighthouse_tower`, `lighthouse_well`, `lighthouse_dock`, `old_garden`; `journey.tres` stops; `land_crab.tres` and `patrol_boat.tres` families; `hud_text.tres` prompts and lines; art: the tower, the dock, the mango tree, the well and the keeper's house (hand sources, recipe entries, built sheets, frames, licence blocks), `decor_art.tres` looks, `shelter_art.tres` entries.
- Code: `PoiData.stands`, `IslandLayoutData.poi_cells`, `IslandLayoutWriter` (`poi` lines), `IslandLayout.poi_cells`, `IslandGenerator.PAINTERS`, `PoiFittings` (new), `Well` and `Lookout` (new), `SandbarIsland` (furnishing, the shelter by chain), `ShelterArtData`, `RumboWords` (the lookout's line).
- Tests: `test_el_faro.gd` (generation over seeds), `test_el_faro_solo.gd` (1 player, offline: the fork, the well's pace, the lookout), `test_el_faro_net.gd` (a client draws and climbs, a joiner sees the bucket); the run bot's heading policy and well; journey tests that read island 4.
- Docs: `docs/ISLANDS.md` §6 and run structure, `docs/GAME_DESIGN.md` run length, `TASKS.md`.
- No new autoload. Solo: the lone player draws every cup and climbs the tower; nothing needs a teammate.
