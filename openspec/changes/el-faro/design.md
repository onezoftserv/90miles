# Design: el-faro

## Context

See proposal.md for why. `los-rumbos` (PR 225) made each journey stop a pool the run seed deals from and gave the party a heading at a fork; the shipped journey has no stops yet. Islands 3 to 6 are `reef_traps` cays, generated from the run seed and the island index by `IslandGenerator` (one painter, `ReefRingPainter`, keyed by layout rule), grown by stage (`island_growth.tres`) and dealt a shape family (`island_shapes.tres`), then dressed with parajes. A generated island's POIs leave pick-ups, palms and shade in the island text, never their anchors: only a route's starter POI keeps its cell (a `start` line) and is drawn as scenery by its id (`DecorView`, `decor_art.tres`). `docs/ISLANDS.md` §6 describes the lighthouse key: the keeper's house with Caridad, the well (unlimited, 1 cup / 20 s), the lighthouse top (spot every island; the lamp needs kerosene), the dock (a rowboat with no oars), the old garden (noni, aloe, mango, gulls); routes rowboat, Gulf Stream and raft; few threats, one dawn patrol that does not stop.

The endings thread owns La Vieja Caridad (her NPC, the lamp, the navigation lesson, her letter) and stands her in the keeper's house once this change is on main; the companions thread owns Papo's oars. This change builds the island they use.

## Goals / Non-Goals

**Goals:**

- The lighthouse key as a generated chain, the same on every peer, winnable with exactly 1 player offline.
- Island 4 a real fork: reef or lighthouse.
- A way for any generated POI to stand drawn at its anchor and be found there, without moving a single reef hash.
- The run bot's difficulty bands hold with the fork in the run.

**Non-Goals:**

- Caridad, the lamp, the lesson, her letter and her list (endings thread).
- The rowboat route (a later change of its own, with Papo's oars): the boat lies at the dock with no oars.
- The dark-lighthouse variant (`docs/ISLANDS.md` "Chain variants", Variant B).
- Gulls in the garden: the generator writes no nest palms yet, so a nest-palm rule finds none on a generated island.
- The dawn patrol that passes and does not stop (flavour; the patrol never lands here, which is the rule that matters).
- The libreta marking the forks ahead (until island 5 forks there is one fork, and the post already names it).

## Reference games

- **Shattered Pixel Dungeon**, `actors/blobs/WellWater.java` (`affectHero`, `affectItem`, `affectCell`): a well is a fixture of the level whose water acts once and then is gone (its `volume` drops to nothing). **Borrowed:** the well is a place on the map you walk to, not an item. **Rejected:** a well that runs dry; ours never does, and its limit is the bucket's pace.
- **SPD**, `actors/blobs/WaterOfAwareness.java` (`affectHero`): the level's whole map and its secrets are shown at once. **Borrowed** for the lookout: one climb finds every escape route of the island at once (`IslandRoutes.reveal_all`, as Tomás does on arrival). **Rejected:** showing threats or items; the top shows ways off and islands ahead, not loot.
- **Brogue CE**, `Items.c` `readScroll` case `SCROLL_MAGIC_MAPPING` and `magicMapCell`: magic mapping is a consumable scroll. **Rejected** as an item; the lookout is a place, climbed as often as you like, paid in energy and time on an island whose stay clock (el-norte) is running.
- **Dungeon Crawl (DCSS)**, `map-knowledge.cc` `magic_mapping()` (a radius and a share of the map) and `terrain.cc` `feat_is_fountain` with `DNGN_DRY_FOUNTAIN` (fountains that are now only scenery): **Borrowed:** a reveal names places, and scenery can stand for a service that is gone (the dark lighthouse, the boat with no oars). **Rejected:** a partial, random reveal; the lookout is exact, so the party can plan.
- **Don't Starve Together**, wiki "Bee Box": a structure fills on a timer up to a cap and waits to be harvested. **Borrowed:** a source that refills on its own clock. **Changed:** the bucket holds one cup, so a well left alone stores nothing; its worth is the time spent at it, which the stay clock prices.
- **DST**, wiki "Map" and "Map Scroll": a few structures reveal an area to everyone. **Borrowed:** what the lookout shows is the party's, told to every player on every peer, as `docs/REFERENCE_DST.md` "Map and fog of war" decided (one party map, not per player).

## Decisions

### D1. The reef's painter, the lighthouse's numbers

`IslandGenerator.PAINTERS` maps `LIGHTHOUSE_ISLAND` to `ReefRingPainter`. The painter is a landmass round a spine with a shore band and an interior mix; nothing in it is a reef. The lighthouse's template gives a short spine (28–40 tiles, bend 0–60°) with a wide half-width (9–12), an 88×68 grid and 1,250–1,600 land cells: a compact oval, about two thirds of the stage-1 reef's land, its far end 8–24 s from the landing (the reef's 14–30 band failed every attempt: the oval is shorter than a reef's ring). Rock shore with beach on the west lee, as the reef; inside, scrub with a fifth of rock. The chain has no growth row and no shape row: it is the same size at any index. **Why:** a new chain with an existing painter is data (island-generation "Chain template as data"); a painter of its own would be code with nothing to add.

### D2. Standing POIs

`PoiData.stands` marks a POI whose structure stands at its anchor. The writer adds one `poi <id> <x> <y>` line per placed standing POI, sorted by id, after the `start` lines; an island with none writes none, so every reef's text and hash stay as they are. The parser reads them back (an id twice, an unknown id or a cell off the map refuses the text). `IslandLayout` reads them into `poi_cells` (POI id to cell) and adds each as a decor cell under the POI's id: `DecorView` draws its look if `decor_art.tres` has one (none for the house and the well, which draw otherwise), and every keeper that keeps off scenery (NPC places, buried caches, heavy finds, tide band, arrival scatter) keeps off it with no change. **Why:** the croc nest and Caridad need a POI's cell on a generated island, and so does every structure the new chains bring; route starters already proved the pattern (`start` lines, decor by id).

A standing POI's art rises behind its base (`PoiData.rows_behind`: the tower 4 rows, the house 3 behind its porch, the well, dock and mango tree 1). The placer keeps those cells, as wide as the base and at least 3 wide, free of pick-ups (a POI whose back is taken is placed elsewhere), so nothing lies hidden behind a wall. The house also keeps 5 tiles from water (`anchor_min_water_tiles`), so its back stands on land. Over 200 seeds every island generated, 1.6 attempts on average and no fallback. **Why:** the art stands bottom-centre on its cell and y-sorts with the players; a coil of rope behind the house would be invisible.

### D3. Fittings come from the POI's data, not a scene

`PoiFittings.furnish` stands, on every peer in the same order and at the same path, the service a standing POI's data names: a POI with a water item, no capacity (unlimited) and `seconds_per_cup` gets a `Well`; a POI with a vantage gets a `Lookout`. Nodes are named by the POI id (`Well_lighthouse_well`), so a host's message finds the same node on a client. **Why:** `PoiData.scene` would load a scene inside the generator's worker thread with the thread's catalog, and the fields that say what a well or a lookout does already exist and are documented on `PoiData` ("Seconds to draw one cup", "What can be spotted from it"). A new well or lookout on another chain is data.

### D4. The well: one bucket, a cup every 20 s

The well holds one cup when its bucket is up. Holding interact for 1 s takes it into the player's hands (`Inventory.add`); a full player takes nothing and the cup stays. The bucket goes down and is up again `seconds_per_cup` (20) later. Unlimited: it never runs dry, the stage never thins it and a party gets the same pace (the bucket is the bucket). The host counts; every client hears the bucket up or down by a reliable message on each change and with the join state, and the prompt shows the wait ("[E] Esperar el cubo (sube en 12 s)"); pressing while it is down does nothing. A well cup gives 30 thirst (`well_cup.tres`, already in the game), so a lone player drinks 90 thirst a minute here, and a party of four 22 each. **Why:** "unlimited, slow" (ISLANDS §6). A hold of 20 s was rejected: it pins a player to a button and four players would each hold their own well. A bucket that stores cups while nobody looks was rejected (D's Bee Box): the stay clock is the price of water here, so the water must cost time on the island.

### D5. The lookout

Holding interact for 3 s at the tower climbs it, at the energy cost of the POI's `harvest_effects` (5, as a palm). From the top, on the host, every route of the island not yet found is found (`IslandRoutes.reveal_all`, whose hints the notice row already pages), and every peer is told who climbed: each peer writes the line itself from the journey and the run seed in its own language, so nothing but the climber's peer id is sent. `ALL_CHAIN_ISLANDS` names every stop left on the journey and, at a fork, every island it may offer ("Desde arriba se ve lo que queda: el cayo del arrecife, y después el cayo del arrecife."); `NEXT_ISLAND` names the next stop only; on the last island the top shows only water. The line shows on the notice row of every player on the island, through `RumboWords` (the HUD's watch for where the journey goes). A climb can be repeated; the routes are found once. **Why:** ISLANDS §6 "spot every island in the chain"; los-rumbos D-deferred: "the lighthouse's top shows the forks ahead". Revealing the routes is our addition: the top is where you see the turtle in the net and the fishing boat's lane, and it is cheap to build on `reveal_all`.

### D6. The keeper's house is the island's shade

`keepers_house` is the signature: the only POI with shade (a 3×3 porch), drawn as a house with a tiled roof and a porch whose shade is the hut's. `ShelterArtData` is looked up by layout id and then by the layout's chain id, so a generated island's shade can have a shelter; the lighthouse's is `casa_farero.tscn`. Its features are shade, a structure and patrol-safe (the patrol never lands here, so the last is data for later). It stands (D2) so the endings thread finds it. **Why:** the reef's shade is a cave and the lighthouse has a house; the shelter lookup by layout id could not name a generated island.

### D7. The dock and the garden

The dock stands on the shore beside the shallows: the old planks (2 driftwood), the mooring rope (2) and the fenders (2 inner tubes), the rowboat drawn lying there with no oars. With the beach's driftwood (4) and the rock shore's (2) a lone player can build a whole raft here (6 driftwood, 2 tubes, 3 rope, the house's coil the third). The garden's mango tree drops 2 mangoes that grow back each dawn, beside 2 sea grapes and an aloe. **Why:** a fork must not strand a party whose raft broke on the way, and the lighthouse has no flotsam line. The doc's noni waits: it is one of the identify game's plants, which stay unlaid until that game hides their names (`test_item_sources` WAITS_ON); sea grapes take its place, a little food on a key with no palms.

### D8. Few threats

Land crabs come out on the beach at night (the land crab's rule gains the lighthouse family). The mid-band patrol rule (a 30% chance of 1–2 boats) loses the lighthouse family: the patrol never lands here. No sharks, no boss, no parajes. **Why:** ISLANDS §6 "Few. This is the breath before the far chains."

### D9. The fork

`journey.tres` gets one stop per island: islands 1–3 and 5–6 hold their main line alone; island 4 holds `reef_traps` (weight 1) and `lighthouse_caridad` (weight 1) and offers both. The deal orders them, so half the runs default to the lighthouse when nobody turns the post. Its miles, stage (1) and act are island 4's whichever is taken. **Why:** the lighthouse belongs to the mid band (ISLANDS "Chains and distance": islands 3–5) and the endings thread expects it on island 4; island 3 stays a reef so the first fork comes after a full reef has taught the reef.

People follow their rules, which name `reef_traps`: Mirta's stall stands on the reef of island 4 only, so a party that takes the lighthouse trades her for the well and the tower (and, with the endings thread, Caridad); Dayana (a reef, islands 3–5) can still be met on 3 or 5, and Papo (any island from 3) can stand on the lighthouse. **Why:** a fork is a trade; a trader on both sides would make the choice about nothing but water.

### D10. The run bot at a fork

The bot gets a heading policy: `first` (default: the deal's first offer, no turn), `main` (the stop's main line), a chain id (turn to it when it is offered) or `random` (its own dice). It turns the heading at the post as a player does. On an island with a well it draws cups as it takes a still's: when thirsty, and while it carries fewer than its spare drinks. **Why:** the bands must hold for a party that does not care where it goes (`first`) and for one that always picks the easier island.

### D11. What is left of a pick-up reaches every peer

The four-player check (`coop_full_run`, seed 1, which turns to the lighthouse) failed at island 4's raft: the host's presses at the raft site took one of the garden's two mangoes, and every client still drew two. A take that leaves some behind changed the count on the host alone; so did a crab's or a gull's theft and a piece burnt on the ground. The session now gives every pick-up it spawns a synchronizer for its count (spawn state and on change, as the fires' sticks and the rain catchers have), so a client follows each change and a joiner gets what is left. **Why:** the lighthouse's garden lays the first stack of two by a raft site; the bug is older than the garden, and the fix belongs where every pick-up is made, not in the garden. A stack of one, taken whole, never needed it (the spawner removes it everywhere).

## Risks / Trade-offs

- **The lighthouse is easier than the reef at island 4** (water without limit, no patrol). That is the design ("the breath"), and the price is the stay clock: drawing ten cups takes over three minutes of a norte that greys the sky at two. The bands are measured with `first` and with the lighthouse always taken; see Bands.
- **Tests that read island 4 as a reef.** With seed 0 the deal's first offer is the main line (`reef_traps`), so fixtures with no seed stay on the reef; tests with a run seed that travel to island 4 may land on the lighthouse and are named in the tasks.
- **A standing POI's look is drawn at its anchor only**, with no collision, as every decor piece. The tower is a landmark players walk round by eye.

## Bands

Measured 2026-12-13 with the run bot on main 6a11154 plus this change (before the rebase onto la-foto, and with two nonis in the garden where the change now lays two sea grapes: food either way), on one frozen tree, the same seeds down both forks: **L** turns to the lighthouse at island 3's post every run (`--heading=lighthouse_caridad`), **M** keeps the main line, the reef (`--heading=main`). Careful is `--policies=attentive --sight=11`; veteran adds `--meta=0`; no-still adds `--water=0`; novice is `--policies=novice`. A real party meets the fork as `first` does: the seed deals which island comes first, about half each, so a run's numbers sit between the two columns.

| Row | L (lighthouse) | M (reef) | Seeds won on one path only |
| --- | --- | --- | --- |
| Careful solo, 1–40 | 25/40 | 23/40 | L 5, M 3 |
| Careful solo, no still, 1–40 | 16/40 | 16/40 | L 4, M 4 |
| Veteran solo, 1–40 | 26/40 | 20/40 | L 13, M 7 |
| Novice solo, 1–20 | 0/20 | | |
| Careful four, 1–20 | 11/20 | 13/20 | L 0, M 2 |
| Veteran four, 1–20 | 15/20 | 14/20 | L 3, M 2 |

Losses on both paths are thirst on islands 5 and 6. **Call: no tuning.** Every row's gap is inside paired-seed noise: the widest is the veteran solo's 6 (20 seeds go different ways, 13 to 7: a sign test gives p ≈ 0.26), and a real run takes the lighthouse about half the time, so a run's veteran sits near 23/40 (58%), under the 65% ceiling; the lighthouse column alone is at it (26/40). The careful solo row is over its 35–55% band on both paths, as on main (another thread owns that), and the veteran four is over the 65% ceiling on both paths by one win (14 and 15 of 20, against 13), so that is main's too: a note for the next rebalance, not this change's.
