# Design

## Decisions

- **D1 Merge at the save, by what each side changed.** Each copy remembers the file as it last had it. The other's value stands where this copy changed nothing; where both did, ids are joined and counts add their gains.
- **D2 One run, one count.** The keeper names the run it closes by its seed, and the file keeps the last one. When another copy closes the same seed, a gain counts once, the larger one. Otherwise two windows of one co-op run would bank double points and move the level twice.
- **D3 A window keeps its own view during a run.** The carried skills are measured against what the run began with, so another window's gains are not taken in halfway. The Recuerdos page and every purchase read the file again first.
- **D4 Turns by making a folder**, a single step on Windows, Linux and Mac. A turn still there after 300 ms was left by a game that died, and is taken over.
- **D5 A broken or newer file is never merged from**; `lo-guardado`'s rules hold.
- **D6 One window's name, volume or keys changed in the other show at the next launch**, not at once.
- **Rejected:** a separate profile for a second window (its progress would be lost to the player), and refusing to open twice (it is how co-op is tried on one computer).

## Reference games

Not a mechanic. Shattered Pixel Dungeon, Brogue CE, DCSS and Don't Starve Together were not consulted.
