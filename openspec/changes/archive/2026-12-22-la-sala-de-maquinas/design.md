# Design: la-sala-de-maquinas

## Context

See proposal.md for why. What this builds on:

- **Dives that raise a prize** (`el-hoyo-azul`): `HoleDive` counts the party's dives near the middle of a shut-in hole and lays a heavy find on its rim; the outboard, its fitting on the raft (`raft_fuera_borda`: less time on the next crossing) and the notice row exist.
- **El Tigre** (`el-tigre`): `TigerHunt` circles and strikes any swimmer two or more tiles from land; a home range of a creature's own exists since `la-nevera-a-la-deriva` (`Creature.home_range_tiles`).
- **The ship** (`el-casco-por-dentro`): the plan's named spots, its painted signs, bulkheads that count as land to a shark, `HullLook`.

## Goals / Non-Goals

**Goals:** a reason to go to the stern, a boss the player beats by leaving with her engine, and no new system.

**Non-Goals:** air as a meter (a dive already spends energy and ends at 5 s); the run bot diving; the oars (the lighthouse has them); a different boss.

## Decisions

**D1. The dives are the blue hole's, at a spot of the ship.** The blue hole finds its middle by flooding the water beside its sign, which here is the whole sea. `PoiData.dive_spot` names a spot of the ship's plan instead, resolved as the pry job's spot is. The outboard lands on the nearest dry cell, which the plan makes the catwalk.

**D2. The danger is called, not placed.**
- She already roams this reef. Until now a diver in the stern met her by chance or never. Each pull that counts makes the engine room her home, 10 tiles round, and she swims there. The first dive is nearly safe, the second is a gamble, the third is a race.
- A call never breaks off a hunt: whoever she is after, she finishes with.
- It lasts for the stay. A party that wants her away from the west beach before it launches can ring the iron for her: that is a trick, and a fair one, since the diver pays for it.
- **Borrowed:** Brogue's flooded key room (`GlobalsBrogue.c`, "Flood room": the key sits in the open and lifting it brings the water and the eels): taking the prize is what starts the danger. SPD's `PoolRoom.paint` puts the piranhas in the pool from the start, with the prize across it and a way round for whoever has the right potion. DST's Pinchin' Winch (wiki page) drags a sunken thing up as a heavy object to be carried; its Rockjaw (wiki page) is the shark that comes for whoever is over deep water.
- **Rejected:** spawning a second shark at the third dive (a boss who is one animal, with one eye and a name, must not double). A scripted attack (she can be driven off with a hit in her tell, killed, or be busy elsewhere, and all of that should count).

**D3. The wall is the answer, and it is written there.** A shark keeps two tiles off land, and a bulkhead is land to her. So the room has a safe rim one cell wide and a middle that is hers, with the engine in the middle. The rule was true already; the sign says it, because nobody would guess it: "PÉGATE A LA PARED, QUE AHÍ NO CABE".

**D4. Out by the passage.** The outboard is dragged at 0.3 of a walk alone, or at a walk by two, and never over water: so not round by the sea, but forward through the ship. On all fours no plate gives. Upright, a plate gives, and its hole is water the outboard cannot cross: a party that has broken both rows of the passage has the hold's way left. Whoever breaks everything has lost the motor, not the run.

**D5. What is seen and heard.** `HullLook` draws the engine through the water, with the outboard on it and, once raised, without. Each pull that counts creaks (`dive_sound`) from the engine room on every screen, and the notice row says who else heard it. The drawing reads the dives' keeper as it reads the deck's.

## Risks / Trade-offs

- [She arrives before a slow diver has three] → the count is kept for the stay: wait at the wall until she gives up or is driven off, and dive again.
- [The outboard makes the last crossings shorter, so the run is easier] → it costs up to 60 health a bite and about half a minute's drag, and the blue hole has offered the same since island 3.
- [`los-yates` (a variant of this chain without the freighter) uses the same keeper] → the new fields are the hull's POI's, which that variant does not have.
