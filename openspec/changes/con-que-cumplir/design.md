# Design: con-que-cumplir

## Decisions

**D1. The island is topped up, not stocked.** Four nails laid on every island with the crew would be four free nails on the half that has enough, and nails are what the launch, the skiff and the raft's work ask for. A lay's row can now be `only_short`: it lays what is missing between what the favour takes and what the party holds and the ground shows. An island that could already answer gets nothing.

**D2. What counts as there.** The bags of everybody alive on the island, and what lies in the open. A buried cache, a trader's stock or the raft's locker do not count: whoever is asked does not know of them, or must pay for them. Somebody who can already pay (a Mecánico, Papo) means nothing is short.

**D3. Laid at the ask.** The traps, Caridad's drums and Dayana's aloe are laid when their owner asks, so the nails and the rag are too. An island where nobody talks to the crew keeps its loot, and the crew's line can say the nails are about, because by then they are.

**D4. Near, dry and reachable.** Within twelve tiles of the crew, three apart, on ground a player walks to from them, off the raft's berth and the other places the button is wanted. Walking there is now part of every lay's rule: a trap or an aloe was already always in reach on the islands measured, so none of them moves.

**D5. The small deck lays closer, and only it.** `RouteFinds` asks for ten steps from the landing and eight tiles between finds. No cell of the buoy's deck is ten steps away. Where no such cell is left the finds go on any free dry cell, two apart, off the raft's ground and off whatever else lies there (a found page now looks too: on the bar a watch lay on the charts in 2 runs of 50). Every other island has room for the old rule and lays exactly what it did. Taking the Stream off the buoy was rejected: a party that brought its own instruments sails it from there.

**D6. The last wrack, not an earlier Yunior.** Standing him only up to island 4 would mend his errands too, and would take him from two runs in five that have him. The charger is worth most on the last island, where it makes the call at once. The wrack line is where the sea leaves things, and the shipwreck, the reef's flotsam and the drowned man keep first claim: a run gives each thing once.

**D7. Left as they are.** Each was measured or read and is a cost or a chance, not a dead end:

- the dark lighthouse's jug is the party's own fuel, by design (4 of 4 runs had passed one);
- the fishing boat asks for a mirror or, at night, any fire;
- a sail told of where there is no tarp says "if you carry one", and a sail travels with the raft;
- El Loco's contest needs a radio from the village, and says so as a joke when there is none;
- Alfredo's pills, the wedding's rum and the queue each have another answer.

## What other games do

- **Shattered Pixel Dungeon** (`actors/mobs/npcs/Wandmaker.java`, `Quest.spawnRoom` and `spawnWandmaker`): the room with what he asks for is added to the floor first, and he only stands on a floor that got it. Borrowed: who asks and what is asked for come together. Rejected: a room of its own for four nails.
- **Brogue CE** (`Architect.c`, `buildAMachine`, `MF_OUTSOURCE_ITEM_TO_MACHINE`): a locked room hands its key to another part of the level, and if no place takes the key the whole room is undone. Borrowed as the test: nothing may ask for what the level cannot hold. Ours mends the island in place of undoing the asker.
- **DCSS** (`dungeon.cc`, `dgn_place_map` and the levels rebuilt when a needed vault does not fit): a level that lacks what the game needs is thrown away and built again. Rejected: a stop's island is dealt from the run's seed and shared by every peer, so it is topped up after.
- **Don't Starve Together** (wiki, *Crabby Hermit*, *Hermit Island*; our note "Favours and friendship" in `docs/REFERENCE_DST.md`): most of the favours can be done with what grows or washes up round her. Borrowed: the answer is to be found near the asker. Rejected: things that grow back; a stop lasts minutes.

## Solo

One player, offline, has one bag and nobody to send looking, so the shortage hit them hardest. Every rule here is the same alone, and the tests are one player's; a second test counts the bags of two.
