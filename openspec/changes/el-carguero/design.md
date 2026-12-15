# Design: el-carguero

## Context

See proposal.md for why. `el-faro` built standing POIs (`PoiData.stands`, a `poi` line in the island text, `IslandLayout.poi_cells`), the shelter drawn by chain (`ShelterArtData`), the first fork on island 4 and the run bot's headings; `el-manglar` added island 3's fork. Islands 5 and 6 are still `reef_traps`. `docs/ISLANDS.md` §8 describes the shipwreck reef: a freighter broken on the reef, a hull camp with beds and graffiti, the galley (nails, a pot, old canned food), the captain's cabin with a sealed chest (pick one of three), the flooded engine room (the outboard, three dives, the tiger shark), Ramón's son's raft; routes: repair the boat, the raft, the signal boat; threats: the tiger shark, morays, rotten decks.

Two built threads point at it. `la-foto` lays Ramón's photo beside `balsa_del_hijo` "for the shipwreck reef" (falling back to an empty raft), and `los-encargos` lays Yunior's uncle's watch beside `balsa_vacia` and left "El ahogado's row on the shipwreck reef when that island lands" as its next step. A sibling task owns balance and difficulty numbers; this change sets no meter, drain, damage or spawn count.

## Goals / Non-Goals

**Goals:**

- The shipwreck reef as a generated chain, the same on every peer, winnable with exactly 1 player offline.
- Island 5 deals two of the reef, the storm key (`el-ciclon`) and the shipwreck reef.
- Homes on it for the threads that wait: Ramón's son's raft and Yunior's watch.
- Data only beside one painter line: no new script, no network message.

**Non-Goals:**

- The captain's sealed chest (pick one of three, the others lock): no POI can hold a choice yet; the binoculars lie by the hull for now.
- The flooded engine room and its three dives, the outboard, and the tiger shark hunting there (a dive mechanic of its own). El Tigre comes to the island's water by its reef rule, as on a reef.
- Rotten decks (falling through): the hull is scenery over its camp, not a walkable deck; the POI names the hazard in its data for the change that builds the decks.
- The 20% spoiled canned food (old cans): a food-poison rule is the sibling difficulty task's call.
- The signal boat (El pescador de Miami), *Las cartas de la Yuma*, El ahogado as a body on the beach, beds, sugar in the galley.
- The yacht-graveyard variant (`docs/ISLANDS.md` "Chain variants").
- A shipwreck reef on island 6: a pool cannot yet skip a visited chain, so it is island 5's alone.

## Reference games

- **Shattered Pixel Dungeon**, `levels/rooms/special/StorageRoom.java` (`paint`, `prize`): a walled storeroom whose few prizes lie scattered inside it behind one barricade. **Borrowed:** the hull's loot is laid within a few tiles of it, in named groups (the galley, the camp, the captain's things), so a wreck reads as a room you search. **Rejected:** a barricade to burn open; the hull's camp is open shelter, the place balseros live.
- **SPD**, `levels/rooms/special/WeakFloorRoom.java` (`paint`): a room whose floor gives way to the level below. **Deferred:** rotten decks are this idea, kept for the change that makes the decks walkable; the POI already names the hazard (`ROTTEN_DECKS`) so that change is data on the hull.
- **Brogue CE**, `variants/GlobalsBrogue.c` blueprint "Mixed item library -- can check one item out at a time" (built by `Architect.c` `buildAMachine`): a vault where taking one item cages the others. **Deferred** for the captain's chest; nothing in our POI data can hold such a choice yet, and building it here would be a new mechanic inside an island change.
- **Dungeon Crawl**, `dat/des/portals/desolation.des` (`desolation_ruin_*_intact` beside `desolation_ruin_*_wrecked`): the same building drawn whole and wrecked. **Borrowed:** the hull is one drawn piece standing over a known footprint, and what was a ship is now a ruin people live in; its art (rust, graffiti painted over and painted again, a tarp over the camp hole) tells that story without text.
- **Don't Starve Together**, wiki "Siesta Lean-to": a structure whose shade is a safe place to rest by day. **Borrowed:** the hull's camp is the island's only shade, so the party gathers there at noon, as at the keeper's house.
- **DST**, wiki "Sunken Chest": salvage that has to be raised from the sea floor and broken open. **Rejected for now:** our engine-room dives are that kind of salvage and wait for their own change.

## Decisions

### D1. The reef's painter, the freighter's numbers

`IslandGenerator.PAINTERS` maps `FREIGHTER` to `ReefRingPainter`, as `el-faro` did for the lighthouse. The template gives a long spine (40–56 tiles, bend 20–80°) with a narrow half-width (8–11), a 96×72 grid and 1,300–1,700 land cells: a thin rocky key. A rock shore (shore terrain rock) with a little beach on the west lee (2–3), and inside six parts rock to four of scrub. No growth row and no shape row: the same size wherever it is dealt. **Why:** a new chain with an existing painter is data (island-generation "Chain template as data"); a painter that lays decks and holds would be the rotten-decks change.

### D2. The hull stands on the rock shore, 5 tiles from the water

`casco_carguero` is a standing POI (`stands`, `rows_behind` 3, `shade_tiles` 1, `min_distance` 10), placed on rock 5 tiles from the water (`anchor_terrain` rock, `anchor_min_water_tiles` 5, as the keeper's house): aground on the rocky shore, with its back on land. A first draft kept it 3 tiles from the water, and seed 2 put the top row of its art over the sea. Over 200 seeds every island generated (1.23 attempts on average, no fallback), the hull's back stood on land every time, a lone player had a whole raft every time, and the rolled routes came up as the wreck repair 104 times, the dolphins 78, the fishing boat 65 and the sail 55. Its art is 48×48 like the keeper's house, so it rises three rows behind its base and the placer keeps those cells free of pick-ups. Its shaded cells are the island's shelter, and `shelter_art.tres` draws `casco_carguero.tscn` there by the chain id (`shelters` and `hut_shade`), so the hull covers its camp exactly as the house covers its porch. **Why:** the hull camp is the place three decades of balseros slept; the shelter is the island's sleeping place.

### D3. What lies by the hull

The hull's loot, within 4 tiles on beach, rock or scrub: the galley (8 nails as one heap, the caldero), 3 cans of food, the camp (2 cloth, a rope) and the captain's binoculars. The flotsam line, the palms and Ramón's son's raft are guaranteed; with the beach and rock-shore driftwood and the scrub's grass a lone player finds a whole raft (6 driftwood, 2 inner tubes, 3 rope). **Why:** ISLANDS §8's galley as written; the camp's cloth and rope for the beds and the tarp; the binoculars from the captain's chest until the chest is built.

### D4. Routes

The raft always; then one or two of the wreck repair (the starter `varadero`, weight 1.5, since a wreck island is the place to find a boat to mend), the fishing boat, the dolphins and the tarp sail, each with its Spanish and English hint. The engine repair and the signal boat wait (non-goals).

### D5. Threats

Land crabs at night (their families gain shipwreck). The reef rules of the morays, the reef sharks and El Tigre name the shipwreck family beside the reef, so the wreck's water holds what a far reef holds, El Tigre's included: the island's boss by data (`boss_id el_tigre`, stage 1). No patrol rule names it: the patrol does not come to the far band in the docs, and a wreck is a place it would not stop. No spawn count, chance or damage changes. **Why:** the sibling difficulty task owns numbers; reusing the reef's rules adds no number.

### D6. Ramón's son's raft and Yunior's watch

`balsa_del_hijo` is guaranteed, so `la-foto`'s photo finds its first home here from island 4 on. `found_pages.tres` gains a row: the watch beside `casco_carguero` (from island 4, once a run, while `companion_yunior_alive`), after the row beside `balsa_vacia`. Rows that lay the same item share their count and the first matching row on an island lays it, so a run still finds one watch: beside the hull on the wreck, beside an empty raft elsewhere. **Why:** the watch is El ahogado's, "on the beach below" the hull camp; the freighter has no empty raft, so without a row the errand would vanish on this path.

### D7. The fork

Island 5 (`journey.tres` stop 5) holds `reef_traps`, `storm_family` (`el-ciclon`) and `wreck_freighter`, weight 1 each, and offers two, so the run seed deals two of the three; the party turns the arrow post on island 4. Island 5's mile (52), stage and act are the same whichever is taken. The `islands` main line is unchanged, so every test that sails the main line still lands on a reef.

## Risks / Trade-offs

- **Seed pins.** Tests that sail island 5 with a fixed seed and no heading may now be dealt the wreck. Each one either names its heading (the run bot's `--heading=main`) or lists island 5 among the forks.
- **Merges.** `journey.tres` and the fork tests are also touched by the rocky key and the final approach in the 90miles island thread; their stops differ (the rocky key is not island 5), so the conflicts are line-level.
- **The hull is not a dungeon yet.** ISLANDS §8 calls the wreck a dungeon. This change makes it a camp under a drawn hull; the decks, the cabin's chest and the engine room are the follow-ups listed in `TASKS.md`.

## Bands

Run bot, careful policy (`attentive --sight=11`), seeds 1–20, on this branch:

| Heading | Solo wins | Four wins | Solo losses |
| --- | --- | --- | --- |
| `main` (every fork the reef) | 5 / 20 | 10 / 20 | thirst 11, drowning, land crab, moray, crab raid |
| `wreck_freighter+main` (the wreck on island 5, the reef elsewhere) | 11 / 20 | | thirst 7, drowning 2 |
| `wreck_freighter` (the wreck on 5, each other fork the deal's first) | 13 / 20 | 14 / 20 | thirst 3, drowning 2, devuelto, El Viejo |

The paired row (`main` against `wreck_freighter+main`, the same seeds with only island 5 changed: 7 seeds won only with the wreck, 1 only with the reef, sign test p 0.07) says a solo run that takes the wreck on island 5 wins more often than one that stays on the reef. Of the runs that reached the wreck, one four-player run starved there, and seed 16 solo (in both wreck batches) was caught after it, sent back to the wreck and drowned leaving it again; every other run crossed it. The likely reasons: a reef on island 5 is a grown, thinned stage (reef growth and el-recorte), while the wreck has no growth row, and it lays the caldero and three cans by the hull. No number was tuned here: the difficulty task owns that call, and it may want to thin the wreck's loot or give it a growth row.
