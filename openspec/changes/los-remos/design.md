# Design: los-remos

## Context

See proposal.md for why. What the code holds today:

- **Carrier care** (turtle-route, wreck-repair, el-manglar). A SIGHTING route's carrier (`RouteSighting`) is freed by a long hold (`free_hold_s`: the wreck's and the skiff's bailing, 10 s), then takes its care steps (`CareStepData`: `item_ids` any-of, `count`, `prompt_id`), one unit a use, each in the sighting's fixed 1 s hold (`HOLD_S`). The host keeps `freed`, `fed` and `gone` and sends them to every peer and to a joiner (`IslandRoutes.share_care`, `receive_care`). `RouteData.care_is_repair` makes a companion's REPAIR_SPEED (Papo ×2, `CompanionSkill.repair_factor_at`) divide the freeing hold only (`RouteSighting.hold_time_for`). `RouteData.island_finds` lays what a route asks for as host pick-ups (`RouteFinds.furnish`).
- **Starter POIs** (la-red-fantasma, la-tabla, el-almendron, el-manglar). A chain row's `starter_poi_id` makes `PoiPlacer.place_starters` place that POI after every other, by the usual rules, as a copy of its own. The writer records it as a `start <route> <poi> x y` line (`route_starts`, `route_start_pois`). `IslandRoutes.place_sightings` puts the route's carrier on the shore water nearest that cell. The text parser draws the start's POI as decor (`IslandLayout._read_starts`), and `CreatureSpawner.island_pois` lists it for creature posts.
- **The lighthouse** (el-faro). `lighthouse_dock` is one of the island's guaranteed standing POIs (`stands`, `poi_cells`, drawn by `_read_pois`), with 2 driftwood, 2 rope and 2 inner tubes. Its look `muelle_faro.png` draws the pier with the rowboat tied by the bow. The chain rolls `route_count` 2–3 from the raft (guaranteed) and four weighted rows. Other threads and tests read `poi_cells[&"lighthouse_dock"]`.
- **Oars and hardwood.** The shovel oar (`shovel_oar`, "Remo pala") is the game's oar: the wreck and the skiff each take one as their drive, and the ex-soldier makes one from driftwood and rope at a workbench (`pala_de_campana`). `ITEMS.md` says Papo makes it from hardwood; the hardwood's own text says "pa'l mástil, los remos". The lighthouse has no workbench: generated islands get one only from a starter POI with the WORKBENCH feature (the rental shack). It lays no hardwood.
- **Papo** (`npcs/papo.tres`): BUILD_SPEED ×2 and REPAIR_SPEED ×2 within 4 tiles. He joins at a reef's wreck from island 3, so he can be in the party by the lighthouse.
- **The run bot** takes neither the wreck nor the skiff. It builds and sails the raft, with the sail and the Gulf Stream when it can.

## Goals / Non-Goals

**Goals:**
- The rowboat as a way off the lighthouse, built on the carrier care that exists, which a lone player of any background can mend without a companion.
- Papo's oars as his skill already works everywhere: he makes the work faster, he never gates it.
- The dock stays one standing POI, read where other threads read it.

**Non-Goals:**
- A workbench on the lighthouse, oars as a bench recipe, or `RecipeData.availability` NPC_CRAFTS. See D3.
- Rowing on the crossing (a rhythm, an energy cost, steering). The crossing stays automatic, as for every boat.
- Keeping the rowboat after the crossing, or fitting it like the raft.
- Caridad's word on her boat. The endings thread owns her lines; they are told the route exists.
- Digging with oars on the storm key (its own follow-up).

## Decisions

### D1. The rowboat is a tended carrier, not a build site

The rowboat is a SIGHTING route whose carrier needs care (bail, then two oars), like the wreck and the skiff. Care, its sync, its prompts (`care_lines`), the joiner's state and "gone after one trip" are built and tested already, and a found boat to mend is exactly what that pattern models.

*Alternative:* a BUILD_SITE recipe whose site stands on the dock. Rejected. A build site makes a fresh vessel from inputs, and its finished structure would be a second raft-like node beside a boat that is already drawn.

### D2. The dock is the rowboat's starter, reused, not copied

The chain row names `starter_poi_id = lighthouse_dock`, guaranteed and `starter_required`. `PoiPlacer.place_starters` first looks for a POI the island has already placed with that id. If there is one, it records that POI's anchor and centre as the route's start: no `_find_spot`, no cells taken, no loot laid again, and no draw from the starters' dice. The writer writes its `start` line as for any starter. The parser draws a standing POI once when a start already drew it at the same cell (`_read_pois` skips a decor entry already listed), and `CreatureSpawner.island_pois` skips a generated POI already listed by a start with the same id and anchor.

`route_starts[&"bote_remos"]` is then the dock's anchor, so the carrier floats on the shore water nearest the pier, and readers of the start find it as they find the skiff's.

*Alternatives:*
- Drop the dock from the guaranteed list and let the starter place it. Rejected: starters do not enter `poi_cells`, which other threads and the lighthouse tests read.
- Have the furnish step look up the dock's cell. Rejected: the start would be missing from the island text, so a client parsing the host's text, the dressing and the creature posts would not see it.

### D3. Oars are shaped at the boat: a care step with its own hold

The boat's second step takes two units, each `[hardwood, shovel_oar]` (hardwood listed first), each in a 12 s hold ("Tallarle un remo"). `CareStepData` gains `hold_s` (0 = the sighting's 1 s, so the wreck, the skiff and the turtle are unchanged). `RouteData.care_hold_at(given)` returns the hold of the unit being given. `RouteSighting._apply_stage` uses it in FEED, and `hold_time_for` divides it by the companion's REPAIR_SPEED when `care_is_repair`, as it divides the bailing. The order puts the hardwood in before a carried shovel oar, so a player keeps a digging tool when they have both.

Why not the alternatives:
- **A bench recipe (hardwood → oar).** The lighthouse has no workbench. A bench at the dock would stand on the pier's anchor over its look. A bench anywhere also opens every bench recipe on island 4, which is a balance change of its own.
- **NPC_CRAFTS (only Papo makes oars).** A route the island offers on every run must be usable by a lone player of any background with no companion (CLAUDE.md, solo first-class). Gating it on Papo leaves it dead on most runs.
- **A new `remo` item.** The shovel oar already is the game's oar, the wreck's and the skiff's drive. A second oar item would split the same thing in two.

### D4. Papo: twice as fast, through REPAIR_SPEED

`care_is_repair` is true, so Papo near the boat halves the bailing (8 → 4 s) and each oar (12 → 6 s). That puts "Papo can make oars from hardwood" (`ISLANDS.md`) into his existing skill rather than a new rule. Papo has BUILD_SPEED ×2 as well, so reading REPAIR_SPEED for the shaping gives the same number with one flag.

### D5. The hardwood is laid by the route

`island_finds = {hardwood: 2}`: one stack of 2, on walkable land at least 10 steps from the landing, with the route finds' own dice after everything else, so nothing the generator placed moves. The finds are laid in offer order and the rowboat is always second, so on a lighthouse that also offers the Gulf Stream its compass and charts are drawn after the hardwood and lie on other cells than before (one stack each, by the same rules).

A party carrying hardwood (the mangrove's hammock, flotsam) or an ex-soldier's shovel oar needs no find. The 2 hardwood can instead strengthen a raft, which keeps the choice real.

### D6. Bailing 8 s

The rowboat is tied up with rainwater in it, in better shape than the wreck or the skiff (10 s each). An 8 s hold is short enough that bailing is never the bottleneck.

### D7. The crossing: between a fresh raft and the skiff

| Vessel | Integrity | Time | Threats | Sharks | Squall damage | Thrown off | Kept |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Rowboat | 120 | 75–90 s | ×1 | ×0.75 | ×0.75 | nobody | no |
| Raft | 100 | 60–90 s | ×1 | ×1 | ×1 | in a squall | yes |
| Skiff | 160 | 60–75 s | ×0.5 | ×0.5 | ×0.5 | nobody | no |

- **Rowing is slow.** The rowboat never comes in under 75 s, so it spends longer on threats than a raft at its quickest.
- **The trade:** wooden sides keep the riders aboard, but it is not kept.
- **Who wants it:** a party that keeps its raft lands on the lighthouse with it (`vessel_kept_on_arrival`) and has little reason to row. The rowboat is for a party that came without a raft, or whose raft is spent. Taking it leaves the raft behind, and island 5 starts without one.

Everyone within 5 tiles boards (capacity ALL; the wreck and the skiff take 6). The patrol can see the launch (`seen_at_launch`).

### D8. The lighthouse's roll

The rowboat row is guaranteed and `route_count` goes from 2–3 to 3–4. The raft and the rowboat are always offered, and the other four keep their one or two picks.

`_roll_routes` takes the guaranteed rows first and draws the rest with the same dice, so the same seeds pick the same extras. Measured over run seeds 1–200 at index 4, before and after: 331 attempts and no fallback both times, and the same extras on every seed (the Gulf Stream on 117, the fishing boat on 73, the dolphins on 61, the sail on 53); 104 islands offer four routes and 96 three. The rowboat starts on the dock's cell on all 200, each with one dock drawn and its 2 inner tubes laid once. The island text gains the route and its start, so its hash moves; that hash is the art key only (buried caches, trails and the ánimo places are seeded from the rows, which do not change). The bands are still run again (D11). Both variants share the chain's rows, so the dark lighthouse offers the rowboat too.

The row's hint (paged on the notice row when the route is found): "Al bote del muelle le faltan los remos. Achícalo y tállale dos de madera dura, o ponle un remo pala; la madera anda tirá por el cayo." Its English: "The rowboat at the dock has no oars. Bail it and shape two from hardwood, or give it a shovel oar; the hardwood lies about the key."

### D9. Art (own work, hand-drawn, one master palette)

- `creatures/bote_remos.png`: six 48×32 frames side-on, two per look (a bob), in the skiff's layout so the boat's sighting offset fits: a white hull with a blue strake and a red bottom, the painter rope off the bow:
  - swamped: low in the water, rainwater up to the thwarts;
  - bailed: riding high, no oars;
  - mended: two oars laid along the thwarts, their blades over the transom.
  It goes in `sighting_art.tres` `route_frames`.
- `structures/bote_remos_deck.png`: three 64×32 frames from above on the skiff deck's footprint (whole, worn, breaking): three thwarts, two oars, a wooden rail, the white hull and red bottom. It goes in `structure_art.tres` `route_decks`.
- `structures/muelle_faro.png` redrawn: the pier alone, centred, the painter hanging off its end post and a coil of rope on the planks. The boat is the carrier beside it now, so once it leaves the pier stands empty.

Licence blocks go in both `License.txt` files, and rows in `docs/ASSETS.md`.

### D10. Words

| Prompt | Spanish | English |
| --- | --- | --- |
| Route | "Zarpar en" + "el bote" | "Sail" + "the rowboat" |
| Bailing | "Achicar" + "el bote" | "Bail out" + "the rowboat" |
| Oar step | "Tallarle un remo" + "al bote" | "Shape an oar for" + "the rowboat" |

- The care line reads "Madera dura o remo pala: 0/2" for a player carrying either, "Te falta madera dura o remo pala: 0/2" for one carrying neither, from `care_lines`.
- The dock's description says the rowboat is tied there full of rainwater, and keeps that its oars are nowhere: "…y un bote de remos amarrao, con agua de lluvia hasta los bancos. Los remos no aparecen por ningún lao."
- Two arrival lines go in `survivor_one_liners.tres` (la-cuenta: every route has its own).

### D11. The run bot does not row; bands re-measured

The bot does not take tended carriers (the wreck, the skiff). The rowboat is a backup to the raft it builds anyway, so teaching it to row would measure a path players rarely take.

The roll moves the lighthouse's text, so the careful lane is run again on the first 40 lighthouse seeds (the dark change's list, heading `lighthouse_caridad+main`), paired against the dark change's standard numbers (25/40). The result goes in Bands below. There is no tuning unless a lane leaves its band because of this change.

### Reference games

- **Brogue CE.** `Architect.c` `buildAMachine` and `addMachineNumberToKey`, with the blueprint flags `MF_GENERATE_ITEM`, `MF_OUTSOURCE_ITEM_TO_MACHINE` and `MF_KEY_DISPOSABLE` (`Rogue.h`): a vault's key is generated on the same level, often inside another machine, and is used up where it opens. `Movement.c` `useKeyAt`. *Borrowed:* what the way out needs is laid on the same island (the hardwood, D5) and is used up in the boat. *Rejected:* hiding the parts inside another puzzle. The lighthouse is the breath before the far chains, and the boat's parts lie in the open.
- **Shattered Pixel Dungeon.** `Wandmaker.Quest` (`actors/mobs/npcs/Wandmaker.java`, `spawnWandmaker`): the level that holds the quest NPC also holds what he asks for, and he pays when it is brought. *Borrowed:* a guaranteed request whose answer the same level guarantees. *Rejected:* an NPC as the only way to turn the item in. The boat takes the oars itself, and Papo only speeds the work.
- **DCSS.** `main.cc` `_can_take_stairs`, "Rune locks": a way on (out of the Vaults, into Zot) needs items found elsewhere in the dungeon, counted in the pack and never spent. *Borrowed:* a way on gated by carried parts, with the prompt naming what is missing. *Rejected:* parts kept after use. Our oars go into the boat and leave with it.
- **Don't Starve Together** (wiki: [Boat](https://dontstarve.wiki.gg/wiki/Boat), [Oar](https://dontstarve.wiki.gg/wiki/Oar), [Leak](https://dontstarve.wiki.gg/wiki/Leak), [Boat Patch](https://dontstarve.wiki.gg/wiki/Boat_Patch); `docs/REFERENCE_DST.md` "Oars", "Boat health and leaks"). A boat moves by players rowing with oars held in hand, a leak drains it until plugged, and a patch is a separate item from a repair. *Borrowed:* the oar as a separate made tool the boat needs (an oar is a hand-made item in DST too), and bailing as the first step of a boat that took water. *Rejected:* rowing as a held control during the crossing (`REFERENCE_DST.md` "Oars": drift is cut by being aboard, which keeps solo viable), and leaks during the crossing (a separate change if wanted, noted in `REFERENCE_DST.md` "Boat health and leaks").

## Risks / Trade-offs

- **[A reused starter POI is drawn or listed twice]** → `_read_pois` skips a decor entry already listed, `island_pois` skips a POI already listed at the same anchor, and the generation test counts one dock look and one set of dock loot over 200 seeds.
- **[Moving the lighthouse's text moves seeds other tests pinned]** → the lighthouse tests that pin a seed for the standard variant (the dark change's 8 files) and those that count the routes are run. The endings thread's fixture journeys use the chain id, not a seed's layout.
- **[The rowboat makes the lighthouse easier for real players]** → mostly a backup for a party without a raft, and taking it gives the raft up (D7). The bot bands cannot see it, so this is recorded as untested by the bot.
- **[A hardwood stack can lie far from the dock]** → route finds keep it on walkable land 10 or more steps from the landing on an island whose far end is 8–24 s away. A lone player walks to it as to the wreck's parts.
- **[Two oars of different kinds]** → the step is any-of, one unit each, as the wreck's drive step is; a test gives one of each.

## Migration Plan

None. New data, two optional fields with defaults that keep every other carrier and starter as it is.

## Bands

The careful lane (attentive, sight 11, solo) on the first 40 run seeds whose island 4 offers the lighthouse (3, 6, 8, 9, 10, 12, 15 to 56 as listed in el-faro-apagado), heading `lighthouse_caridad+main`, the standard lighthouse pinned (`--variant=lighthouse_caridad:`), on a tree frozen at 079fb08b, paired against el-faro-apagado's standard lane (S, frozen at bd2a8755):

| Lane | With the rowboat | Without (S) |
|---|---|---|
| careful | 25/40 | 25/40 |

The same seeds win and lose on both (no seed changes side; 29 of the 40 runs are the same to the second), and the losses are the same: 9 to thirst, 3 drowned, 2 to the boa, 1 sent back. As expected: the bot does not row, and the 2 hardwood laid and the Gulf Stream's finds moving cells change no outcome. Over the 35-55% band on both, as main is since the difficulty tuning in the owner's other chat (el-faro-apagado records the same); this change moves nothing, so no tune here.
