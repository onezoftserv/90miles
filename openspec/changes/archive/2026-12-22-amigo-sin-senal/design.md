# Design: amigo-sin-senal

## References

Shattered Pixel Dungeon, Brogue CE and DCSS are played on one machine and have no teammate to lose; their clones were not available in this session and no file is cited. Nothing is borrowed from Don't Starve Together: what it shows for a lagging player was not looked up.

## Decisions

1. **The host counts, everyone reads.** Only the host hears every client. It writes `net_silent` beside `net_dropped` in the synced state, so all peers and late joiners agree.
2. **The same 2 seconds as for a silent host**, counted in physics steps, so the host's own freeze is not taken for the others' silence.
3. **A sign of life of its own.** Downed and captive players send no intents. Four small unreliable messages a second mean seven in a row can be lost before the 2 seconds are up.
4. **A client that waits for a silent host sends none**, so if only one direction of the line fails, the others still learn why that friend stands still.
5. **Counted from the first word.** A joiner still building its world is arriving, not silent.
6. **"Caído" comes before "Sin señal"** in the teammate list: a downed friend needs help now, whatever their line does.
7. **Nothing else changes.** A silent player's body is as exposed as before, until the drop is noticed.
