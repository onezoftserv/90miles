# Design

## D1. Read, not sent
`StormToll` keeps what stands on the island while the storm is still to come (the raft and its points, the stills and rain catchers) and counts again one second after it comes in, so a client has heard the host. Nothing new goes over the wire, and a player who joins with the storm already blowing is told nothing false.

## D2. One line each, when the row is free
The raft's first, then the gear's. Both wait for the notice row, as `LandingWear` does after a landing, and are dropped if the player leaves the island.

## D3. The list opens on the goal
The raft's list already opens on the mend of a worn raft. While the tie is offered and not made it goes before the mend, because it is what the goal row asks for in those two minutes and a half.

## Alternatives
- A bubble over the player: rejected, they are already saying that the storm is here, and one line would cover the other.
- Tying with fewer ropes: rejected, that is a difficulty number.

## Reference games
- Shattered Pixel Dungeon names each thing that fire takes out of the bag as it goes (`Burning.act`, its "burnsup" line). Borrowed as an idea: a loss the world causes is named at once.
- Brogue CE says which item on the floor burned when the player can see it (`burnItem` in `Time.c`). Borrowed: the thing by name, not "something".
- DCSS: nothing to borrow, it no longer destroys what the player carries.
- Don't Starve Together (wiki, "Boat", "Leak"): a boat is lost in steps that are seen and heard, each with a repair. Rejected for the storm, whose rule is one: tied or not.

## Alone and together
The same for a player alone. With friends, each reads it on their own screen.
