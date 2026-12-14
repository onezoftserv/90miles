# Design: el-hotel

## Context

See proposal.md for why. What the code holds today:

- Chain variants are a layer (`el-faro-apagado`): `ChainVariants.pick` draws one from the run seed, the index and the chain id on its own dice; `apply` writes the variant's meta, names and `variant <id>` text line after the dressing and takes the island hash again. `la-cantera` let a variant change the generation: `ChainVariantData.signature_poi_id` and `poi_walk_s`; `IslandSource.reef_island` draws the variant first and `IslandGenerator.generate` works on `ChainVariants.generating(chain, variant)`, a copy of the grown chain with the variant's signature, before the shape. Its non-goals left out a variant changing the routes.
- `PoiPlacer._place_pois` places the signature (required), then `guaranteed_poi_ids` (required), then the rolled ones, and fails an attempt whose count leaves `poi_count`. `IslandValidator` requires the guaranteed POIs. Routes are rolled from `ChainData.routes` (guaranteed rows, then `route_count` slots by weight among rows whose chance comes up); a rolled route forces its starter POI in, and `starter_required` drops the route if its starter finds no place (the board's rental shack, the almendrón's car).
- `storm_family`: signature `casa_de_la_familia` (shade 3×3, features SHADE, BED, STORM_SHELTER; 2 rain cups and 2 coconuts each dawn), guaranteed `casuarinas`, `campo_de_restos`, `flotsam_line`, rolled `uvero` (0.5); `poi_count` 4–5; routes raft and tarp sail guaranteed, `wreck_repair` at chance 0.5 (starter `varadero`), `route_count` 2–3. Rosita stands at the house by her spawn rule (chain + POI). Only data and the two `el-ciclon` test files name the house; the hurricane, lightning and the run bot find shelter by roofed cells.
- The building over an island's shelter cells is `ShelterArtData.shelter_of(layout)`: by layout id, else by chain id (`casa_familia.tscn` for the storm key), placed by `SandbarIsland._place_shelter` on `built.shelter_cells`.
- Water at a POI: `PoiData.is_drawn_water()` is a time per cup (the lighthouse well, endless) or a capacity on a standing POI (the quarry's pit); `PoiFittings.is_well` stands a `Well` for it. A standing POI with a water item and neither is not drawn: no such POI exists today (the cave, which does not stand, lays its 2 cups as a stack).
- `Asador` (a-la-brasa): the sticks over every fire take any held item whose `cooks_into` names an item, roast it in its `cook_time_s`, and prompt `roast_put` ("Asar:") then `roast_take` ("Quitar del fuego:").
- Fresh-water revives read the item's use (a use that can target others with the revive effect, as the rain cup's).
- The almendrón (`el-almendron`) and the board (`la-tabla`) are routes the reef already rolls: the car's POI carries its own parts, the rental shack its boards, tarp, hardwood and rope; the board needs the trade wind, which the storm key blows for 180 s after its hurricane.
- The run bot draws from any `Well` whose bucket is up (`_well_up`) and drinks what fills the meter it needs. It does not use the sticks on main; la-pesca-del-bot (PR #264, open, Duet's) teaches it to roast FOOD on them (`_roasts`).

## Goals / Non-Goals

**Goals:**
- A variant can add POIs and routes and stand its own building, with the standard's generation untouched, so the village, the twin bars' hut or the buoy can reuse it.
- The resort as a different storm key, not a harder one: the family's daily gifts and their call traded for an endless but unsafe pool, fuel and more ways off.

**Non-Goals:**
- The feral dogs (a creature with a brain of its own: next change), the botija, the apagón set piece, a generator that runs.
- A variant removing a chain's POI or route (the resort keeps Papo's launch at the haul-out; nothing needs a removal yet).
- Rain or the surge changing the pool.

## Reference games

- **DCSS**, `dat/des/builder/shops.des` (the `abandoned_shop` feature) and `dungeon.cc` `dgn_place_map`: a closed shop is a building that stands with nobody in it, and a level takes extra vaults on top of its layout. **Borrowed:** the hotel is a building nobody keeps, placed as the variant's own on top of the chain's island. **Rejected:** an empty shell with nothing to use: ours is the island's shelter.
- **Brogue CE**, `GlobalsBrogue.c` `blueprintCatalog`, "Shrine -- safe haven constructed and abandoned by a past adventurer" (a room with a bedroll and an item left behind), built by `buildAMachine` into a level that keeps its own features. **Borrowed:** a refuge someone built and left, holding what they left (the generator's drums and fuel). **Rejected:** a bedroll that heals (the hotel has no bed; the family's bed is theirs).
- **Shattered Pixel Dungeon**, `items/food/MysteryMeat.java` `effect()` (eaten raw: one of four harms, or nothing) and `items/Heap.java` `burn()` (fire turns mystery meat into `ChargrilledMeat`). **Borrowed:** a supply that is risky raw and made safe by fire, with no recipe. **Rejected:** a table of different harms: one known risk (the raw-meat sickness) the player can weigh.
- **Don't Starve Together**, wiki "Set Piece/DST" ("Abandoned Base", "Failed Survivors": what earlier survivors left, sometimes trapped) and "Monster Meat/DST" with "Cooking" (harmful raw, much less so cooked on a fire). **Borrowed:** an abandoned camp as a find with leftovers, and cooking at a fire as the way to make an unsafe supply safe. **Rejected:** trapped leftovers (the generator is not a trap; the danger the resort keeps is the hurricane, and the dogs later), and DST has no thirst, so nothing of its water rules applies.

## Decisions

**D1. A variant adds POIs and routes; it removes nothing.** `ChainVariantData.poi_ids` (placed required, right after the signature and before the chain's guaranteed POIs: see D2), `routes` (`ChainRouteEntryData` rows appended to the chain's table) and `route_count` (0 keeps the chain's). `changes_generation()` is true when any of the signature, `poi_ids`, `routes` or a `route_count` is set. *Alternative:* a variant that names a whole second POI table and route table. Rejected: a copy of the chain's tables in every variant drifts from the chain as the chain changes, and nothing needs a removal yet.

**D2. `generating` builds the copy.** On top of the signature swap and the merged walk bands: `guaranteed_poi_ids` gains the variant's `poi_ids` in front of the chain's (no duplicates, never the signature again), `poi_count` rises by the number added (both ends), `routes` gains the variant's rows, and `route_count` takes the variant's when set. The copy keeps the chain id. The draw is unchanged, so a standard island, and a variant that changes nothing, are generated byte for byte as before (tested over seeds 1–40, as `la-cantera` did).

*As built, the order.* Appended after the chain's guaranteed POIs, the pool and the shed failed spacing on most seeds: `PoiPlacer` keeps a new POI its own `min_distance_tiles` from the ones placed, while `IslandValidator` checks each pair by the earlier POI's distance, so a late POI with a short distance next to an early one with a long distance passed the placer and failed the validator. The variant's POIs now go right after the signature, each with distance 10 (the house's), so both read the same number. Probe with the hotel pinned at island 5 (a throwaway test, deleted): 200 seeds in 217 attempts, no fallback, no validator problem; routes offered: raft 200, tarp sail 200, board 128, almendrón 104, Papo's launch 52; route counts 3 on 114 islands, 4 on 85, 2 on one (a starter found no place, so its route was dropped). The failed attempts: `flotsam_line` fit nowhere 14, POI count 14, walk 2, land count 1. The unit test generates seeds 1–40 (45 attempts); 200 seeds take 52 s, too slow for the suite.

**D3. The resort: weight 0.5, the house's place.** 500 tickets of 1,500, as the quarry: about one storm key in three. The hotel's shell takes the house's anchor rule (scrub, kept back from the water, 10 tiles from other POIs) and walk band (4–28 s), so the shelter is as far from the landing as the family's. The pool stands on scrub 3–24 s from the landing (near the hotel by its band, not tied to it), the generator shed on scrub or dune 6–30 s. `poi_count` goes from 4–5 to 6–7; routes from 2–3 to 3–4: the raft and the sail are always there, so 1–2 slots go to Papo's launch (chance 0.5), the almendrón (0.8) and the board (1.0).

**D4. The shell is the house's shelter, not its home.** `hotel_a_medio_hacer`: category SHELTER, shade 3×3, features SHADE and STORM_SHELTER (no BED), no loot, `stands` with four rows behind (the art is 48×64: the ground floor's three columns over the 3×3 roof, the upper floor, the top slab, the rebar and the faded sign). Its roofed cells are what the hurricane, the wind, lightning and the run bot already read as shelter, so none of them changes. `absent_npc_ids` lists Rosita (her rule also needs the house, so she could not stand there anyway; the list says it plainly and keeps a later family member out too).

**D5. The pool is an endless drawn water fitting.** `is_drawn_water()` becomes true for any standing POI with a water item (a time per cup still counts for one that does not stand, as before). The only standing water POIs today have a time or a capacity, so nothing else moves; the cave does not stand and keeps its stack. `piscina`: water item `agua_de_piscina`, no capacity (endless), no time (the next cup at once), its own `fitting_frames` (`up` and `down` both the whole 48×32 sheet: the bucket never goes down, and a look that names `down` still draws the pool) and the target label `draw_water.piscina` ("de la piscina"). *Alternative:* a large capacity (60 cups). Rejected: a pool that runs dry reads wrong, and a wait would need a prompt word that is not the bucket's.

**D6. Pool water: risky raw, boiled on the sticks.** `agua_de_piscina`: DRINK, 25 thirst, the raw-meat sickness (status, 20 health over 30 s) at chance 0.5, no revive use; `cooks_into` `agua_hervida`, 20 s. `agua_hervida`: the rain cup's uses (25 thirst, the revive). Both stack 4, weigh 0.5. 25 is the rain cup's thirst (the well cup's 30 is for slow, safe water). At half a chance of sickness a desperate gulp is a real bet, and the fire turns it safe for 20 s of waiting. *Alternative:* boiling in the pot, like distilling seawater. Rejected: the pot is an item the party may not carry, and the sticks are on every fire already. *Alternative:* boiled pool water as a rain cup. Rejected: the name and the icon would lie.

**D7. The sticks' word per item.** `ItemData.cook_prompt_id` (empty: `roast_put`). `Asador.point_prompt` returns the held item's word when the put is offered; `hud_text` gains `boil_put` ("Hervir:", "Boil:"). The take stays `roast_take`. Every peer reads the same item in the same hand, so nothing is sent.

**D8. The shelter by variant.** `ShelterArtData.shelter_of(layout)` tries `<chain>:<variant>` first when the layout is a variant, then the layout id, then the chain id. `shelter_art.tres` gains `storm_family:hotel` (the hotel's scene). The dark lighthouse names none and keeps the keeper's house.

**D9. Run bot.** It draws pool water from the pool like any well. Every policy but the novice treats pool water as raw: it boils it on a burning fire's sticks before drinking it. The novice drinks it raw. The bot table's report gains the cups boiled and the sick rolls taken.

*As built* (#264 is still open, so its own steps, written the way #264 writes the roast so the two meet easily): raw water is a WATER item that names a cooked form (`_raw_water`), and `_boils` it for every policy but the novice. `_carried_source` skips it while the thirst is out of the red (20), so in the red a careful player drinks it raw rather than go on. With only raw water to drink, `_feed` goes to `_boil(light)`, light while thirsty (under `drink_at`) or with driftwood to spare: draw more first while the sticks have room (three cups) and the pool is up, then walk to the nearest burning fire within 20 tiles whose sticks are bare or hold water (no other's claim, no full pot), else light a fogatica for it (two sticks and tinder fetched first, energy for friction, never with a patrol boat near; no spot backs off 30 s). At the sticks (`_boil_here`) an empty pot comes off, the raw cups go on with the put word (`Asador.put_prompt_of`), the 20 s are waited out beside the fire (a stick on it when it burns low and there is wood to spare), and the boiled cups come off; raw cups left on a fire that went out come off raw. `_well_up` draws raw water no faster than the sticks boil it (three cups carried at most). The sticks over every burning fire are stepped in `_step` (their frame is paused with the tree), the same lines #264 adds. The water line gains `boil_fires`, `boiled`, `raw_cups` and `sick`. Four careful runs on pinned hotels (seeds 2, 4, 8, 9) all won; two boiled three cups each, two never needed to.

**D10. Tests pin the standard where they need the family.** Tests that read the house on chosen seeds pin the standard through the variant test hook (`ChainVariants.pin(&"storm_family", &"")` before each test, `unpin_all()` after), as `test_la_piedra_solo` pins the colony. The resort's own tests pin `hotel`. *As built:* the solo storm journey puts the storm key at island 2, where seed 1 draws the hotel (at islands 1 and 5 it draws the standard), so the pin went into `test_el_ciclon_net`, `test_los_rayos_solo`, `test_los_rayos_net` and `test_la_iguana_solo`; `test_el_ciclon` and `test_el_ciclon_solo` pass as they are. `test_item_sources` now reads a variant's own signature, POIs and route rows, and any drawn water.

**D11. Bands.** Frozen worktree, the first 40 seeds, heading `storm_family+main`. Lanes: careful with the resort pinned (R, `--variant=storm_family:hotel`) against careful with the standard pinned (S, `--variant=storm_family:`), veteran R and S, no-still R, four players R and S (20 seeds), novice R (20). Targets: careful 35–55%, veteran at most 65%, novice at most 15%. If R is out of band and S is not, tune only the resort's numbers (the pool water's sickness chance, then the generator's loot). Measured below.

## Risks / Trade-offs

- **Seven POIs on a narrow key.** The storm key is 12–16 tiles wide; three more POIs and up to two route starters may not fit on some seeds. → The 200-seed probe with the hotel pinned; if attempts climb or the fallback appears, narrow the generator shed's band or drop it to a rolled POI.
- **A hidden tie to #264.** If the bot's roasting lands first, D9 is one line; if not, a second roast path lives in the bot until the two meet. → Apply after checking main; if both exist at merge time, keep one.
- **The family's cups are gone.** A party that cannot light a fire drinks risky water or the rain. → The resort is a third of the storm keys, the sticks are on every fire, and the bands are measured.
- **The variant layer grows.** Adding without removing keeps it small; a variant that must remove something will need its own decision.
- **The car's and the rental shack's shade are roofs on the resort.** Their shade cells count as roofed like the shell's, so a player under the almendrón or in the shack is sheltered from the hurricane, those cells take the hut-shade look and count in the island's hut cells. Accepted: both are roofs. `SandbarIsland.shelter_block` picks the shell's own 3×3 (the block holding the signature's cell) for the shelter art, so the hotel never draws over the car.
- **One island in 200 offers two routes.** When a rolled route's starter finds no place, the route is dropped (`starter_required`), as on the reef. Accepted: the raft and the sail are always there.

## Migration Plan

None: data and code ship together; no saves hold islands.

## Bands

Measured 2026-12-14 in a frozen worktree at bb255cd6, seeds 1–40 (four players and novice: 1–20), heading `storm_family+main`, paired by seed. R pins the resort (`--variant=storm_family:hotel`), S the family's key (`--variant=storm_family:`).

| Lane | R (resort) | S (family) | Target | Paired by seed |
| --- | --- | --- | --- | --- |
| careful, 1 player | 19/40 (48%) | 16/40 (40%) | 35–55% | 5 R only, 2 S only, sign p = .45 |
| veteran (`--meta=0`) | 27/40 (68%) | 23/40 (58%) | at most 65% | 8 R only, 4 S only, p = .39 |
| careful, 4 players | 12/20 (60%) | 9/20 (45%) | 35–55% | 3 R only, 0 S only, p = .25 |
| no still (`--water=0`) | 19/40 (48%) | not run | — | — |
| novice | 0/20 | not run | at most 15% | — |

The storm key was reached on 29 of the 40 careful seeds (36 veteran, 13 of 20 four, 4 of 20 novice), so the other seeds end the same either way. Careful losses: R thirst 10, hunger 6, drowning 4, boa 1; S thirst 17, drowning 6, boa 1. The pool takes the thirst deaths away and the longer stays give some back to hunger. The bot drew pool water on 20 careful seeds and boiled it on 18 (69 cups); it fell sick on 7. The novice never boils, drank raw pool water on 3 seeds and died of thirst (12), lightning (4) and drowning (4).

No tuning in this change. The resort is a few seeds easier than the family's key on every lane, and no lane differs beyond chance. The veteran and the four-player lanes are each one seed over their targets (26/40 and 11/20 would be in). D11 says to tune the resort when R is out of band and S is not, but the resort's own danger is the feral pack, which is the next change (la-jauria) on this same island. Those two lanes are measured again there with the pack, and tuned in that change if they are still over: the pack's numbers first, then the pool water's sickness chance.
