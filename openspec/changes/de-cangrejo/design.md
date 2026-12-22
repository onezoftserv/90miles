# Design: de-cangrejo

## References
- **Don't Starve Together** (wiki pages "Ghost Characters" and "Death/DST"; `docs/REFERENCE_DST.md` "Ghost form and haunting"): the dead move about the world on their own and can touch it a little. Borrowed: a body of your own to walk while you wait, and play that is mostly comedy. Rejected: flying over the whole map, haunting that backfires on the living, draining their morale, and coming back by it.
- **Shattered Pixel Dungeon, Brogue CE, DCSS:** a dead hero's game is over. Nothing borrowed; no code was read for this.

## Decisions
1. **A crab, because it is funny and small.** It explains by itself why it cannot fight, build or harvest.
2. **Near the living only:** 14 tiles from the nearest one ashore. Beyond 20 (they walked off) it turns up beside them. It is company, not a scout.
3. **It carries what an ánima may nudge** (`Anima.loose_item_near`): one loose thing, light, not hidden, not sealed. It saves the living steps and adds nothing to the island. A load slows it, and stays behind when the party leaves the island, so it is no extra room on the raft.
4. **Its warning is the ánima's,** on the same cooldown, so being both gives nothing twice, and a warning is never false.
5. **A joke lifts 3 Ánimo, once in 2 minutes for each living player** however many crabs joke. A death takes far more than that away, so dying never pays. The joke itself may be told every 25 s.
6. **The host moves it.** A client says which way it walks, ten times a second; the host says where every crab is, as often, to everybody. All of it is unreliable traffic, repeated: a joiner needs nothing special, and a lost message corrects itself. `Cangrejos` is a child of the session on every peer and outlives the island (`IslandTravel.SESSION_NODES`).
7. **Keys:** attack turns into the crab and back. Interact, use and give, the ánima's three, become carry, warn and joke. Walking walks, so it no longer changes whom you watch.
8. **Sealed bundles can no longer be nudged.** The nudge laid the bundle again without what was in it. Carrying shares the fix (`WorldItem.carried_out`).

## Limits
- Ashore only. At sea the dead are ánimas, as before.
- Bots do not play dead players, so nothing here is measured; it was played in two windows by script. Whether it is fun for ten minutes needs people (`docs/PLAYTEST.md`).
- The crab's player sees it with the delay of the network: it is not predicted.
