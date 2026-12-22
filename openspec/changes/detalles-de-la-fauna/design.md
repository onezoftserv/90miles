## Decisions

1. **The decoy is a place, not a chance.** The leap's roll is unchanged; only where it goes changes, fixed when it begins, so the rider sees it pass over the rail. Farther than the needlefish's own reach of the fire (1.5 tiles) is "away": one number for both rules. Several bearers: the farthest.
2. **The bearer is not hit.** The bestiary offers the torch as the counter; its cost is the hand, the fuel and nobody at that rider's oar.
3. **The navigator is the crossing's own** (`CrossingDrift.is_navigator`: a Maestro, Navegación 2, or compass and charts), so one player aboard is enough for all.
4. **CALLED is a state of the bloom**, last in the enum. The host decides it; every peer reads the synced state and position, so a joiner hears it too. The sides are "izquierda" and "derecha": the screen's own.
5. **The long effect line.** With three cures the aloe's line lost the number that says whether it is worth using. The item card, which wraps, still lists them all.

## Reference games

- **Shattered Pixel Dungeon** (`items/bombs/Noisemaker.java`, which `beckon`s mobs to its cell). *Borrowed*: a thing that draws attackers to where it is. *Rejected*: throwing it away; here it stays in a hand.
- **Brogue CE** (`Items.c`, `makePlayerTelepathic`). *Borrowed*: knowing of a creature before it is in sight is something you bring along. *Rejected*: showing the creature itself; the HUD says only the side.
- **DCSS**: nothing looked for beyond its files for a decoy item (none found in `mon-behv.cc`); nothing borrowed.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, the darkness that speaks an alarmed line before it hits). *Borrowed*: a danger is said before it arrives.
