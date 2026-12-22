# Design: la-trocha-y-el-alicate

## Context

See proposal.md for why. The pieces this builds on:

- **Tool verbs** (`tool-verbs`, `ToolVerbs`, `tool_verbs.tres`). The item in the player's `held_slot` decides the verb on an `Interactable` whose `tool_kind` has a row: the prompt, the hold (a fixed time, or a share of the target's own) and the wear (`Interactable.use` wears the tool on the host). A row is matched by capability, never by item id. The pliers (`pliers`: OPEN_CAN, PRY_NAILS, REPAIR, 50 uses) and the machete (`machete`: OPEN_COCONUT, CUT_PATH, 60 uses) already have rows on the palm, the harvest, the domino lock and the almendrón's shaft.
- **The mangrove** (`el-manglar`). `MovementModel.ground_factor` halves a step on MANGROVE ground (`MANGROVE_SPEED_FACTOR`, 0.5). It hides a player and shades but keeps no rain off. `TideKeeper.live` floods its rim at high tide. The ground is the same on every peer, so a client predicts its own walk.
- **The freighter's hull** (`el-carguero`, `pois/casco_carguero.tres`). A standing POI on the shipwreck reef. Its galley lays eight nails, its camp is shade.
- **POI fittings** (`PoiFittings.furnish`). They run on every peer, in POI-id order, at the same path, from the POI's data (`Well_`, `Lookout_`, `HoleDive_`, `Generator_`, `Bed_`, `Radio_`).
- **Repair holds.** `RouteSighting.hold_time_for` divides a repair route's freeing hold and its timed care steps by `CompanionSkill.repair_factor_at` (a mending companion near). `Well` and `Generator` divide their fix holds the same way.
- **Island keepers.** `SandbarIsland.furnish` stands session children such as `CandelaKeeper` where the ground has what they watch. They are gone with the island, so their state lasts one stay.

## Goals / Non-Goals

**Goals:**

- The three capabilities `TASKS.md` lists, each read where the docs put it.
- Every number in data: the trail in `trocha_tuning.tres`, the plates on the POI, the tools' holds and wear in `tool_verbs.tres`.
- Nothing a client can't predict: the trail's speed is read from each peer's own copy.

**Non-Goals:**

- Cutting the mangrove into another ground. Hiding, shade and the tide read MANGROVE as before.
- A trail that grows back during the stay.
- Nails from any other wreck, or the captain's sealed chest (ISLANDS §8 "Not yet").
- Repair speed for building sites or vessels. `Oficio` already reads REPAIR_SPEED and BUILD_SPEED there, and the pliers already build ×1.5.

## Decisions

**D1. The trail is a set of cut cells, not a new ground.**
- `TrochaKeeper` holds `cut_cells` on every peer. The terrain grid never changes, so hiding, the canopy's shade, the tide and the generator's art all stay as they are.
- A cut cell multiplies a player's own speed by `trail_ground_factor / ground_factor(MANGROVE)` (0.8 / 0.5), so the model's step comes out at 0.8 of a walk. `PlayerBody` asks `TrochaKeeper.speed_factor` beside its other speed factors.
- **Borrowed:** Brogue CE's dense foliage (`Globals.c`, FOLIAGE promotes to TRAMPLED_FOLIAGE through `TM_PROMOTES_ON_STEP`): a step through it leaves it open. Shattered Pixel Dungeon's `HighGrass.trample` (`levels/features/HighGrass.java`, called from `Level.pressCell`) turns tall grass to short grass under a step. DCSS's `bolt::burn_wall_effect` (`beam.cc`): burnt trees stay floor for the level. DST's roads (the "Cobblestones" and "Turf" wiki pages: walking on a road is faster). The roguelikes' trails change the tile; here the tile keeps its other meanings, so only the speed reads the trail.
- **Rejected:** Brogue's regrowth (`DF_FOLIAGE_REGROW`). A trail that closes again in the same stay asks a player to cut it twice for nothing, and the stay is short.

**D2. Who cuts, and what it costs.**
- Host, each physics frame: every living player on the island, not downed, not captive, not taken, with an item in hand that has `TrochaTuning.capability` (CUT_PATH), cuts the MANGROVE cell they stand on. Standing still cuts that one cell once.
- With the tool in hand, uncut roots are also waded at 0.8. The cutter's own step and the cut happen in the same stretch, and a client predicting its walk doesn't wait for the host's message.
- The tool loses a use for every `cells_per_use` (10) new cells that player cut. A cell already cut costs nothing. The roots on a mangrove key run a few hundred cells, so a fresh machete (60 uses) cuts the whole key and is still worth carrying. A cutting tool is not a tool verb row: the roots are not an `Interactable` and have no hold.
- **Rejected:** a hold per cell, the roguelikes' digging (SPD's `Hero.actMine` with a pickaxe). A hold for every step in a maze is a chore, and the point is to walk.

**D3. The trail on every peer.**
- The host sends each physics frame's new cells to every client with a player in the run, in one reliable message (`receive_cuts`, x and y pairs). A joiner or a returning player hears the whole trail after the join state.
- A client walking with a machete predicts 0.8 at once (D2). A client walking without one on a cell the host has just cut walks slower for the moments before the message lands, and the host corrects it as it corrects any prediction.

**D4. The freighter's nails are a fitting with a count.**
- `PryData` on a POI: the item (`nails`), how many a pull gives (2), how many pulls a stay (4) and the kind of target the tool verb table works on (`nail_plate`). `PoiFittings` stands a `PrySpot` named `Pry_<poi id>` on the POI's cell.
- Its own hold is 0 and it has a `tool_kind`. With the pliers in hand, the tool verb (PRY_NAILS on `nail_plate`) gives the prompt "Sacarle clavos con el alicate", a 4 s hold and a use of wear. With bare hands or another tool, the prompt reads that it takes pliers, and a press does nothing: `Interactable.use` reports `used_verb` null, so the spot gives nothing.
- The host gives what fits of a pull (`Inventory.add` returns the count added) and takes that from the plates. A pull that fits nothing doesn't count.
- **Borrowed:** DST's "Hammer" (a tool takes materials back out of a built thing). SPD's dark gold veins (`MiningLevel`, `Hero.actMine`): a wall gives ore only to a pickaxe, and runs out. Here the plates run out after four pulls and the reef's galley nails stay where they lie.
- **Rejected:** prying nails out of any wreck or crate. That would make nails free wherever wood is. The data names one place.

**D5. The plates on every peer.**
- The host keeps how many nails are left and sends it to every client with a player on each change (`receive_left`), and to a joiner after the join state. Each peer draws a rusted plate with up to four nail heads, by the share left.

**D6. Pliers halve a repair hold.**
- A tool verb row on the kind `repair` (REPAIR, a share of 0.5, wear 0). `ToolVerbs.repair_share(by)` reads it: 0.5 with pliers in hand, 1.0 otherwise. No target stands for `repair`, so the row never changes a prompt.
- It multiplies the holds a mending companion divides: a repair route's freeing hold and its timed care steps (`RouteSighting`), a broken well's fix (`Well`) and a cut generator's fix (`Generator`). A companion and pliers together give both.
- A stage whose own tool verb already applies (the almendrón's shaft, the pliers ×0.5) keeps that hold, with no second half.
- It never wears: the pliers make the same job quicker, as the harvest rows do.
- **Borrowed:** DST's "Sewing Kit" and "Boat Patch" (a tool for mending). The roguelikes have no repair tool worth borrowing.

**D7. The run bot.**
- `tests/helpers/run_bot.gd` only takes jugs, fishing tools and pots in hand, and holds nothing otherwise. It never wades the roots with a machete or repairs with pliers. Its bands stay as they are, and none are re-run.

## Risks / Trade-offs

- A machete now changes a mangrove crossing. That is the docs' point, and it costs uses.
- A client walking a fresh cut can be corrected once (D3). It is a few frames at most and only when another player cut it.
