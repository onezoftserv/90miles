# Design: el-casco-por-dentro

## Context

See proposal.md for why. What this builds on:

- **The generator** (`IslandGenerator`): a painter makes the terrain, `PoiPlacer` places the landing, POIs and pick-ups, `IslandLayoutWriter` turns the grid into text (its hash is the island's), `IslandValidator` checks it. The shipwreck reef used the reef's painter as it is.
- **Movement** (`PlayerBody._move`): nothing has ever stopped a step. Water is swum, cliffs are fallen off, and no collider stands on an island. The host simulates from intents, and each client replays its own through the same function.
- **The tide's live ground** (`TideKeeper.live`): the one `GridTerrain` every player reads. Changing a cell and raising `revision` redraws it; `CreatureNav.set_tide_cell` moves the navigation grids.
- **Island keepers** (`TrochaKeeper`): a session child on every peer, gone with the island, which acts on the host and sends its cells to clients and joiners.

## Goals / Non-Goals

**Goals:** a ship a player walks through, with walls, rooms and floors that give, all from data.

**Non-Goals:** ladders and a second deck level (the game has one ground level); the chest, the dives and El ahogado (the next changes); walls anywhere else; sight blocked by walls (no patrol comes here, and the only sight that matters is the sharks', in water).

## Decisions

**D1. The ship is stamped into the island, not a level of its own.**
- A separate interior would need its own loading, its own join state, its own creatures and a rule for a party split between two places. The stamp uses everything an island has.
- `HullPlanData` holds rows of glyphs, room names and named spots. The yacht graveyard, or any wreck, is another file.
- **Borrowed:** DCSS's vaults (`dat/des/*.des`: maps drawn in rows of glyphs with a legend, laid by `maps.cc`), and Brogue's blueprints, which reject a site and try again (`Architect.c`, `buildAMachine`). SPD's `SpecialRoom.paint` fills a room by rectangles in code, which would need a script for each wreck: rejected.

**D2. Where she lies.**
- The reef is painted first on a wider grid (120×72, was 96×72) and moved west until it meets the margin. That leaves open sea to the east, and the lee landing stays on the far side of the island from the ship.
- A berth needs land under the camp and deep water under the engine room. The three nearest the middle of the land are drawn from. 200 seeds: no fallback, 1 attempt at the median, 4 at most, about 0.4 s each.
- Decks and bulkheads are not land for the generator's counts (land cells, margin, landmass), so the bands still measure the key. They are ground a player walks.

**D3. Walls are terrain.**
- `BULKHEAD` is a kind of ground, so the island's text, hash, map and navigation all carry it with no new object.
- `PlayerBody._move` clips the motion against bulkhead cells before it moves: a small foot box, one axis at a time (so a slanted step slides), in sub-steps under half a tile. Same ground, same function, so a client's replay agrees with the host.
- A body already in a wall moves freely. Being stuck for ever is worse than a step through steel.
- **Rejected:** physics bodies for the walls. `move_and_collide` against them would also stop, but every peer and every test would have to build them, and the creatures, companions and the bot, which read cells, would need a second copy of the same walls.

**D4. Rotten plates break on time, not on chance.**
- A rule a player can learn: crouch and it holds; two steps and it holds; more and it gives. 0.6 s upright at a walk (4 tiles a second) is 2.4 tiles, and at a run 3.6, so the passage's three plates catch a walker and let a runner through who takes the straight line and does not stop. That is a gamble a player may take, and it costs energy.
- The count is the time in a row on any rotten plate, so hopping from one to the next saves nothing.
- The plate that gives is the one underfoot, and it stays a hole. The hole is shallows, so nobody is cut off, no companion is stranded, and the way on is wet instead of hurt.
- The fall is a cliff's (10 health, cause `fall`) plus bleeding, which costs up to 12 more unless it is dressed.
- **Borrowed:** SPD's `Chasm.heroLand` (a fall hurts and leaves you bleeding) and `WeakFloorRoom.paint` (a whole room of floor that will not hold, with a prize past it, and a mark at its door in `Notes`). Brogue's collapsing ground (`Globals.c`, MACHINE_COLLAPSE_EDGE_SPREADING: "cracks are appearing in the ground beneath your feet!"): the warning comes before the drop and there is time to leave. DST's sinkhole attack (the "Antlion" wiki page): the ground shakes, then opens, and the hole stays.
- **Rejected:** SPD's hidden pits and DCSS's shafts (`traps.cc`, `DNGN_TRAP_SHAFT`), found by falling in. A player should be able to see it coming. Rejected too: a fall to another level (one ground level), a plate that breaks under companions (they cannot be told to crouch), and weight (a heavier bag falling sooner is one more number to explain, for a trip of a few seconds).

**D5. The host counts and breaks; every peer creaks.**
- `DeckKeeper` counts on the host, breaks, harms, and sends the cell and the peer who fell. Clients change the cell and tell the one who fell. A joiner gets the list after the join state, as the trail does.
- The creak and the shake are each peer's own reading of who stands where, so nothing is sent for them.

**D6. The loot goes to its rooms.**
- `SpawnEntryData.room` names a room. Same items, same counts, same groups: this change is about the way in, not about what the ship pays.
- The camp keeps the reef for a floor, because fires, stills, racks and beds are placed by ground and the camp is where people use them.
- The binoculars lie in the cabin until the captain's chest takes them.
- The nail plates the pliers work on move from the camp to the galley's door, a spot of the plan.

**D7. Two ways aft.**
- The passage is rotten across its whole width, three plates in a row. Through the hold the rotten plates come one or two at a time, so whoever looks where they step gets aft upright.
- The stern is open. Swimming round costs energy and passes the sharks' water. Nothing needed for the raft is past the passage, so a player who wants neither loses only the cabin and the hold.

**D8. The run bot.** It treats rotten plates as ground it crouches over: the same rule a careful player reads on the sign.

## Risks / Trade-offs

- **The island is wider, so the text is longer** (120×72, 8.6 kB against 6.9 kB). It is under the limits of the join state and the parser (128 cells a side).
- **Walls are new to everything that moves.** The tests walk a player, a companion and a rat through a door, and the generator's reach check covers every pick-up.
- **A hole made by a player moves the creatures' water.** The hole is shallows closed in by decks, so no sea creature can reach it.

## Migration

None. An island is built from its seed when a party lands, and a run in progress is not saved.
