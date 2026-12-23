## Reference games

- **Brogue CE** (`Architect.c`: a vault's key is made with the vault, by the same machine) and **DCSS** (`dat/dlua/lm_tmsg.lua`: the notice of a timed portal belongs to the portal's own marker): what points somewhere is only laid where that place exists. Borrowed.
- **Shattered Pixel Dungeon** (the quests that `levels/PrisonLevel.java` and `levels/CavesLevel.java` spawn): a quest is spawned on floors that leave room to finish it. Borrowed.
- **Don't Starve Together** (the wiki's "Message in a Bottle"; `docs/REFERENCE_DST.md`): the bottle marks a place on the same map. The next island is our same map.

## Decisions

1. **The bottle is taken out after the plan is rolled**, as for a run that has already found one. Not rolling it would shift every later draw of the last crossing on every seed.
2. **No other note for the last crossing.** A line of its own would be one more text for a crossing where nobody has a hand free to read it.

## Solo

The test is one offline player leaving the last island on a seed whose dice hold a bottle.
