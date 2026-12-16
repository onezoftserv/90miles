## Context

- `docs/ISLANDS.md` §"Set pieces" describes the floating cooler as "a sealed cooler drifting 6 tiles out, full of food and one beer. Sharks are circling it." The expansion table lists it as row 1, "Any". `la-nevera` named it as a non-goal: "a pick-up that holds a bundle does not exist yet; that set piece brings it."
- **What already exists.**
  - The closed cooler (`nevera_cerrada`) is a sealed bundle. It is one strip slot whose `InventorySlot.bundle` holds up to 4 stacks. It floats (`kept_overboard`), and nothing steals from it or counts inside it. "Abrir" brings out what fits and leaves the empty cooler.
  - `Inventory.add_bundle(id, contents)` puts a bundle in a free slot on the host and refuses one that has no slot or passes the carry limit.
  - A bundle cannot lie on the ground as a `WorldItem`: what a cooler holds only lives inside an inventory.
- **Set pieces on generated islands are keepers.** `DroneKeeper` (`el-dron`) and `ConcursoKeeper` (`el-concurso`) stand where the piece fits the chain (`SetPieceSites.fits`: families, ids, bands) and its roll holds (`SetPieceSites.rolled`). The roll is one draw against `chance` on dice of the piece's own (run seed, island number, piece id), never at run seed 0. A once-a-run piece checks its choice's run flag (`SetPieceSites.taken`). `SetPieceData` already has `placement` (OFFSHORE), `offshore_distance_tiles`, `spawns` (the only place creature rows are allowed), `contents` and `choices`. No keeper has read `spawns` or `contents` yet.
- **Only islands 3 to 6 are built from chains.** The mid band holds the reef, the mangrove, the rocky key and the lighthouse; the far band the storm key and the shipwreck; the final band the last bar. Islands 1 and 2 (the sandbar and the coast cay) are drawn layouts with no `ChainData`, and `SetPieceSites.fits` lets a chainless island hold only a piece with no filter.
- **The reef shark** (`reef_shark.tres`, `PatrolCircleStrike`):
  - it patrols water at least 2 tiles from land, investigates a swimmer within 8 tiles and circles them 6–10 s;
  - it strikes only one who bleeds or has under 20 energy, and leaves anyone else alone for 20 s;
  - its patrol goals are drawn within 10 tiles of where it swims. `la-desembocadura` taught the machine a home range: with the data's `prowl_tiles` above 0, goals are drawn round the creature's post (`Creature.nest`), only in water joined to its own.
  - A swimmer with more than 15 of weight drains energy twice as fast (`ItemData.weight`).
  - `CreatureSpawner.spawn_at(data, at)` spawns one creature on the host, and it replicates to clients as every island creature does.
- **Run flags reach every peer.** The host's `RunRecord.flag_changed` goes to every client (`CoopSession.receive_run_flag`), and a joiner gets every flag set so far (`receive_run_flags`). `NoteLabel.show_in` puts a line on this peer's note label. `CoopSession.join_state_sent` tells keepers a joiner has its world state.
- **The rum** (`docs/ITEMS.md`, crafting-inventory "Drinking the batch's cups and rum") is the one alcohol: thirst +5, morale +15, energy −10 and thirst −10 a minute later. `la-botija` added meter effects for the players nearby (`EffectData.Target.NEARBY_PLAYERS`, `radius_tiles`), which land on every living player within the radius, the actor included.

## Goals / Non-Goals

**Goals:**
- A sealed cooler floats 6 tiles out on some generated islands before the last, with two reef sharks circling it. A swimmer who reaches it takes it as a closed cooler holding food and one beer.
- The danger is the reef shark's own: a clean, rested swimmer is safe, and a bleeding, tired or overloaded one is struck. The island's spear and sleeping bait already answer it.
- Everything comes from data the game has: the closed cooler, the reef shark, the set piece's `spawns`, `contents` and `choices`. Only the beer is new.
- Solo first: one offline player meets it, takes it and drinks the beer alone.

**Non-Goals:**
- **A cooler that drifts.** It bobs in place. A moving pick-up would need a current, a drift path and a sync for each frame, and "drifting" reads well enough as afloat.
- **Enforcing "at most one set piece per island".** No keeper does today: the drone and the apagón can share the resort. The cooler rolls on its own dice like the others.
- **A cooler on the drawn islands 1 and 2, or on the last bar.**
- **Sharks scaled by party size**, an Ánimo for the grab, or the sharks leaving once it is taken.
- **A run-bot rule to fetch it.**

## Decisions

### D1. Where and how often
- **Where:** the piece's place filter is the mid and far bands (`distance_bands` [MID, FAR], no family or id filter), which covers islands 3 to 5 on every journey. The table says "Any", and the bands are the closest reading.
  - The drawn sandbar and coast cay have no chain to read: a chainless island fits only an unfiltered piece, and an unfiltered piece would also fit the secret cay's layout.
  - The last bar's stay ends with its tide, and the buoy is a steel deck in open water.
  - An off-graph island never stands it, whatever the filter.
- **How often:** `chance` 0.2 on the piece's own dice. Three eligible stays give it to about half the runs (1 − 0.8³ ≈ 49%). That is a find for some runs, not a fixture.
- **Once a run:** `once_per_run`, with one choice, `agarrar`. Once taken, its run flag `set_piece:floating_cooler:agarrar` keeps it off every later island (`SetPieceSites.taken`, read on every peer as `el-concurso` reads its win). A cooler left floating may come again on a later island. The run did not take it, so another can drift by.

### D2. Its cell
- **The rule:** a DEEP cell whose Chebyshev distance to the nearest land cell is exactly `offshore_distance_tiles` (6). Land is the POI placer's land (`PoiPlacer.LAND_TERRAIN`: beach, dune, scrub, rock, mangrove, hammock, cliff, steel deck), the measure `las-noventa-millas` gave the piling. The cell is chosen on the piece's own dice (run seed, island number, piece id, "cell") among every such cell in index order.
- **Fallback:** with no DEEP cell at 6 (a reef whose flats run past 6 tiles), the first of 7, 5 and 8 that has one. Further out is tried first because a cell nearer than 6 sits by shallows. With none of those the piece does not stand.
- **Why the built island:** the keeper reads `built.terrain` as the island was built, not the tide's live ground. The tide floods and dries shallows and beach, never DEEP, so the cell is the same at every hour. It is the same on every peer with no message.
- **Why deep water:** the reef shark never leaves deep water near land, and the player must swim (deep water is always swum) for the grab to cost a swim.
- **Alternatives rejected:**
  - A POI with OFFSHORE placement, as the piling is: it would need a row in every chain, pass through the generator's dice and move other POIs.
  - Picking from cells near the landing: the island's walk already brings players to its shores. A cooler they must look for is found by those who look.

### D3. The sharks
- **Who spawns them:** the piece's `spawns` row (CREATURE `reef_shark`, count 2). The host spawns them with `CreatureSpawner.spawn_at`, on deep cells within 3 tiles of the cooler, chosen on the piece's own dice ("sharks"), at least 2 tiles from land.
- **Why the keeper is made after the island's creatures:** `SandbarIsland` makes it right after `_place_creatures()`. The spawner then exists and its own rules have spawned first, so its counts and dice are untouched. With no creatures (a test without them, or `with_creatures` off) the cooler still floats with no sharks.
- **Their post and range:** each shark gets the cooler's position as its post (`Creature.nest`) and `Creature.home_range_tiles` 4. `PatrolCircleStrike` reads `Creature.prowl_range()`: its own range when above 0, else its data's `prowl_tiles`. So the reef shark's patrol is drawn round the cooler, only in water joined to its own, as the bull shark's is round its river.
- **What stays the reef shark's:** investigating, circling, striking, leaving and its nose and bait counters. The spawner's despawns and fire rules count them as the island's creatures.
- **Why not a new creature file or a rule in `reef_shark.tres`:**
  - Sea creatures and their data belong to the Duet chat's lane, and the rule to keep is "reuse, never add".
  - A range of its own, set by whoever spawns it, is a field on the creature, not a second shark.
  - The data's `prowl_tiles` stays 0 for the reef shark, so every other reef shark patrols as before.
- **Not scaled by party size.** Two sharks for one cooler is a scene. A party of four has more swimmers to share the risk, and the sharks strike only the weak among them.

### D4. The grab
- **Where:** the keeper holds a grab point (`Interactable`, priority 0, prompt `grab_cooler`: "Agarrar" + "la nevera", hold 1 s) at the cooler's cell, at the same path on every peer.
- **Who is offered it:** a player whose movement is SWIM or DIVE, who can act (`NpcRole.can_act`: alive, on their feet, nobody's captive), while it floats. The picker offers it within its usual reach (`InteractionPicker.REACH_PX`, 1 tile); the host takes the hold's end within 1.5 tiles, so a swimmer the water moves a little during the hold still gets it.
- **Why swimming:** it floats in deep water, so a player beside it is swimming anyway. Offering it only to swimmers keeps the grab from passing to anyone standing on a nearby rock, and makes clear the cooler is out in the water.
- **The host's take:** it builds the bundle from the piece's `contents` (each row's id and fixed count, in data order) and calls `add_bundle(&"nevera_cerrada", stacks)`.
  - **Taken:** it sets the run flag and the cooler is gone.
  - **Refused** (no free slot, or over the carry limit): the holder reads «No tienes dónde cargar la nevera.», the `agarrar` choice's own refusal, so the line is data on the set piece. The host says it at once for its own player and sends it to a client holder (`receive_refused`). The cooler still floats.
  - The first hold to finish wins. A second finishing in the same frame finds the flag set and does nothing.
- **Alternative rejected: a WorldItem that holds a bundle.** It would touch every pick-up path (wire, pick-up, merge, the strip) for one find. The bundle only ever lives inside an inventory.

### D5. What is inside
- **The contents** (fixed counts, not scaled by party size or Experiencia): `canned_food` ×2, `pescado_salao` ×2, `compota` ×1, `cerveza` ×1. That is 4 stacks, the cooler kind's limit.
- **Why these:**
  - "Full of food" with a catch in each: the carne rusa needs a knife, the salted fish makes you thirsty, and the compota feeds and waters.
  - The beer is the doc's "one beer".
  - Nothing there is a source-bound find (the lighthouse's mangos, the village's grapefruit), so whoever lost it can be anyone.
- **Weight:** 4.4 with the cooler. Under the swim limit alone, so what else a swimmer carries decides whether they tire twice as fast.

### D6. The can of beer
- **The item:** `cerveza`, "Lata de cerveza", category WATER, stack 4, weight 0.4, no spawn weight, no trade value. Like the rum it has no `water` tag: it does not quench, and it is never scaled as the island's water. It is found only in this cooler.
- **Drinking it** (DRINK, 1.5 s):
  - the drinker gets +5 thirst at once and −5 after 60 s (`delay_s`), which nets to nothing;
  - every living player within 3 tiles gets +10 Ánimo (NEARBY_PLAYERS), the drinker included.
- **Why not quench and why share:**
  - The rum already says alcohol gives little and takes some back. A beer that does not quench is the honest Cuban joke ("no quita la sed, pero alegra").
  - Shared Ánimo is what one can among balseros does. Solo, the drinker alone gets the 10.
  - No energy cost: it is a weaker drink than rum, and the rum keeps its own place.
- **Its words carry no brand.**

### D7. The first-sight line
- **When:** every peer, for its own player on the island (`DroneKeeper.on_the_island`), the first time they come within 10 tiles of the floating cooler in this stay. It is read once: «Allá afuera flota una nevera cerrada... y hay aletas dándole la vuelta.» (English: "Out there a closed cooler is floating... and fins are circling it."). Nothing is sent.
- **Why 10 tiles:** a player on the nearest shore is 6 to 8 tiles from it, so walking that shore finds it. The sharks' fins are already drawn by their art, and the line ties them to the cooler.
- **Alternative rejected:** the creature sightings (`Sightings.see`). They are the first sight of a kind of creature in a run, with its codex entry, not of a scene.

### D8. Its look
- **Drawn on every peer** (`NeveraDerivaView`, a child of the keeper): the closed cooler's own icon (`assets/art/items/nevera_cerrada.png`) on the cell's centre, bobbing 1 px on a 1.6 s sine loop. A thin foam ellipse is drawn at its waterline in the palette's foam white, with no shadow, at the z of things on the water (under a swimmer).
- **Gone** the moment the run flag is set.
- **No new picture:** the closed cooler is already drawn, and players will recognise it from `la-nevera`.
- **The can's icon** is hand-drawn (`tools/art/fixes/items/cerveza.png`), built into `game/assets/art/items/` with its licence blocks. Item icons go from 136 to 137.

### D9. On every peer
- **The keeper** stands at `NeveraDeriva` in the session on every peer, from the same roll and the same cell.
- **The sharks** are host creatures and replicate as all of them do.
- **The grab** is the client's own interaction, held on the host.
- **The take** reaches every client as the run flag it sets. Each peer's keeper reads its run record for the flag every physics step, as the tide keeper reads `MareaViva.FLAG`, and takes the cooler off the water once it is set. A joiner gets every flag with its join state: before it furnishes, the keeper never stands (`SetPieceSites.taken`); after, the flag takes it away as for anyone. So no message of the keeper's own is needed but the refusal.
- **Solo:** nothing is sent.

### D10. Nothing else moves
- The keeper reads the built island and rolls only its own dice.
- The generator, its POIs and pick-ups, and the spawner's rules and dice are untouched. The two sharks spawn after the island's own creatures.
- What may differ in a run where it stands is later behaviour: the sharks' patrols draw from the creature world's shared dice, as any creature's do.

### D11. The run bot and the bands
- **No rule:** the bot never swims out for it or drinks the beer.
- **What can change a run:** the two sharks, for a bot that swims near them (to the reef's flats, the blue hole or a dive), on the islands where the piece stands.
- **The bands** (main 622e198c against this change, the piece rolling as shipped, paired by seed):

| Lane | Main | This change | Target |
| --- | --- | --- | --- |
| Careful solo, seeds 1–20 | 9/20 (45%) | 9/20 (45%) | 35–55% |
| Four players, seeds 1–10 | 4/10 (40%) | 4/10 (40%) | 35–55% |

- The cooler stood on an island of 10 of the 30 runs (careful seeds 1, 3, 5, 7, 14 and 20, four-player seeds 1, 3, 5 and 7). The 20 runs that never met it are identical.
- Of the 10 that met it, 5 play the same, 4 end the same way a few seconds apart (careful seeds 1 and 7, four-player seeds 3 and 5), and 1 ends sooner.
- That one is careful seed 20, with the cooler on its rocky key and its storm key. Islands 1 to 4 play the same (the bot spent 43 s on the rocky key). The first difference is on the storm key, where the resort's dogs hunt 11 s sooner, because the cooler's sharks draw on the creature world's shared dice (D10). The raft breaks at the same second of the crossing out of the storm key in both runs. On main the swimmer reaches the last bar and starves there; here the swimmer drowns on the way.
- Losses by cause, main then this change: thirst 8 and 8, hunger 4 and 3, drowning 3 and 4, the hammerhead 2 and 2.
- Nothing tuned.

## References

- **Shattered Pixel Dungeon, `levels/rooms/special/PoolRoom.java` (`paint`, `prize`).** A prize chest on a pedestal across a room of water with three piranhas, and a potion of invisibility placed elsewhere on the level as the way across.
  - Borrowed: a prize guarded by hunters that live in the water.
  - Rejected: an item laid on purpose as the key. The island's spear and sleeping bait already counter the reef shark, and the plain way across is to swim out rested and clean.
- **Brogue CE, `src/variants/GlobalsBrogue.c`, the blueprint "Flood room -- key on an altar in a room with pools of eel-infested waters; take key to flood room with shallow water".**
  - Borrowed: the prize sits among water hunters, and reaching it means entering their water.
  - Rejected: the room changing when the prize is taken. The sharks simply stay round where it floated.
- **DCSS, `dat/des/variable/float.des`, vault `gammafunk_steamed_eel`.** Loot behind water held by electric eels, with a wand of flame offered as the way through.
  - Borrowed: the danger is known and readable before you commit (their fins circle in sight).
  - Rejected: a tool handed out for the crossing.
- **Don't Starve Together, the wiki's "Sunken Chest" and "Underwater Salvageable" pages.** A sealed chest found at sea is brought ashore and opened there.
  - Borrowed: what is found at sea is sealed and opened later. Here that is the cooler's own "Abrir" from `la-nevera`, ashore or anywhere.
  - Rejected: a heavy carry that slows its carrier. The cooler weighs what it holds, and only the swim's own weight rule bites.
- **Don't Starve Together, the wiki's "Set Piece (DST)" page.** World generation places hand-made scenes once in the world. Noted: ours roll per island on their own dice, so nothing else of the island moves.

## Risks / Trade-offs

- **[A cooler on an island with no deep cell 6–8 tiles out]** → The piece does not stand there. A probe of 100 seeds of each of the six mid and far chains found a cell on all 600 islands, every one exactly 6 tiles out. The test reads 30 seeds of each and expects a cell on every one, 6 tiles out on at least 95%.
- **[Two more sharks on a reef that already has 3 or more]** → They keep within 4 tiles of the cooler, 2 to 10 tiles out. A clean swimmer is never struck, and the bands did not move (D11).
- **[The grab offered only to swimmers]** → A player standing on a reef flat beside deep water cannot reach it from there. That is the point of it being at sea.
- **[The keeper made after the creatures]** → Every other keeper is made before them. Moving this one later changes no other keeper's order, and the island's furniture order matters only to tests that count session children by order. Those are checked by the full suite.
- **[A beer that nets no thirst]** → The bot never holds it. Players read that it does not quench in its description.
