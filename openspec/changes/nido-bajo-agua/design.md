# Design

## Decisions
- **The nest asks the ground it stands on, not the tide.** `CreatureNav.dry()` is the same ground the raiders walk, kept by the tide, the king tide, the surge and the last tide alike. No rule here names any of them.
- **The wait stops, it does not start over.** A sleeping nest already does the same (`sueno-acumulado`).
- **The sea keeps the crabs in as the hurricane does** (`ni-los-cangrejos`, merged while this one waited): one question at the head of the tick, and the same three answers to it.
- **A wave called home with no way home ends by itself**: raiders that stand still for 8 s dig in. The sea only has to call them.
- **The nest itself stays.** On a bar with no sand left it is a mound under the shallows until the raft leaves with everybody. Taking it away would need a message of its own for a few seconds nobody spends looking at it.

## Solo
The lone player with no raft is the one who is still there when the bar goes under. The same rule holds for a party.

## Reference games
- Don't Starve Together (wiki: "Hound", "Depths Worm"): a wave comes to where the players are and picks its way by the ground there; at sea other creatures come instead. Borrowed: a wave belongs to a kind of ground.
- Brogue CE spawns its wandering hordes only on cells the horde can stand on (`Monsters.c`, `spawnHorde` and its forbidden flags). Borrowed: ask before spawning.
- DCSS places monsters only on squares they can live on (`mons_place`, `mon-place.cc`). Borrowed: no place, no band.
- Shattered Pixel Dungeon's respawner (`Level.java`) tries again a little later when it finds no cell. Borrowed: it waits instead of skipping the night.
