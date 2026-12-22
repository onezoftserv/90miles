# Design: una-vez-por-viaje

## Decisions

**D1. A deal, not a memory.** The islands of a run are made from the seed alone, by every peer, in any order, and a peer that joins at island 5 has never seen island 3. So a reef may not ask what the last one laid. `ParajeDeck` shuffles the chain's once-a-run parajes with the run seed and deals them round the stops that may hold the chain (3, 4 and 5 for the reef). Any peer asks for the hand of any island and gets the same.

**D2. Dealt to the stops that may hold a reef, not to those the party takes.** The party's way is not known when island 3 is made. A run that takes one reef sees three of the nine and the rest wait for another run, which is a reason to sail again.

**D3. The last stop first.** Nine cards over three stops are three each. When a card is added, the later islands get it first: they are bigger and lay more.

**D4. The thicket and the dogtooth rock may repeat.** They are ground, not scenes: no sign, no landmark anyone remembers. They fill what the deal leaves. The scenes weigh twice as much as the ground, so a reef lays its scenes first.

**D5. No wood, no tubes.** The parajes of a reef never lay driftwood or an inner tube: the raft's wood stays exact. What each scene leaves is small and of a piece with it: a bottle at the bus stop, wire and cable at the antenna, cloth on the straw man.

**D6. The hole, once.** An island whose draw gives the hole stands as the standard when an earlier stop of the run was *offered* the reef and drew it too. Offered, not taken: the same reason as D2. With the hole at the same weight as the standard, a run with two reefs is offered it three times in four, and always beside a plain reef.

**D7. The hole's own scenes.** The deal is by stop, so the hole lays its stop's hand like any reef.

**D8. A roof is no cave.** The tide's inner chamber was looked for beside any shade over rock. The stranded car is a route's starter and casts shade, and where some of it fell on rock three cells near by became deep water at high tide, on the blue hole too, which has no cave. (Found because the reefs of this change draw other islands; a paraje never shades rock.) A cave is now shade the island itself was made with, away from any route's starter; the shade of a paraje is left out as well, so that no later roof can do it.

## The scenes

A place says one thing, in a sign of its own or none. All are things a Cuban knows from land, stood on a reef with nobody: a stop where no bus comes, a slogan with the sea behind it, a tray that caught Miami's channels, a scarecrow in a militia shirt, a sea bicycle (people did cross on them), a refrigerator that somebody meant to sail in. The billboard's words are a slogan of nobody's.

## Reference games

- **Shattered Pixel Dungeon** (`levels/rooms/special/SpecialRoom.java`, `initForRun`, `runSpecials`, `floorSpecials`): a run shuffles its deck of special rooms at the start, and the floors draw from it, so two floors do not open the same vault. Borrowed: the deck of the run. Rejected: a deck that floors take from in order, since our islands are made without each other.
- **DCSS** (`dungeon.cc`, `get_uniq_map_tags`, `you.uniq_map_tags`): a vault tagged unique is laid once a game, remembered with the player. Borrowed: the mark on the data. Rejected: the memory (D1).
- **Brogue CE** (`Architect.c`, `blueprintQualifies`): machines are drawn by weight among those that fit a depth, and may come again. Rejected for scenes with words: a key room is a rule and reads well twice, a dead man's sign does not.
- **Don't Starve Together** (wiki, *Set Piece/DST*; `docs/REFERENCE_DST.md` "Set pieces"): some scenes are capped by world, and one that finds no home is dropped. Borrowed, both: a dealt scene that fits no ground of the island is not laid.

## Risks

- Every test that leaned on a seed's reef scenes, or on a seed's hole, moves. The ground, the wood and the pick-ups of a reef do not.
