# Design: cada-cosa-a-mano

## Decisions

**D1. Reach and nearness are two questions.** `lo-que-se-ve` made the raft answer from either end by measuring to the nearest spot of its line. The picker used the same number to choose the nearest, so anywhere along the raft its distance was zero and nothing could be nearer. Now the line says whether the raft is within reach, and each thing's own spot says which is nearer. The raft still answers at its far end when nothing else stands there.

**D2. The carriers move, not the raft.** The raft's site is part of the generated ground and of the walk bands. A carrier with no place of its own is laid after the island is built, so moving it costs nothing: the same search, less the shore within three tiles of the raft's ground. Three tiles is twice the reach of a hand. Where no shore is that far the old cell is used, so no route is ever lost.

**D3. Carriers with a place of their own stay there.** The skiff, the rowboat, the family's boat and Vieja lie by their point of interest. The guard's dinghy is drawn where the squad beached it. None of them was covered by the raft in the measure.

**D4. Priority was rejected.** Giving a passing boat a higher priority than the raft would turn the fault round: at noon the raft beside it could not be built.

**D5. One list of what the button is wanted for.** `NpcKeeper.ways_take` gathers the raft's ground and jobs, the carriers' shore, the manual, the shrine and the caches; everybody the host stands or lays asks it. Someone with nowhere else to stand stands where they did: a person covered is better than a person missing.

**D6. The dice are not touched.** The manual and the shrine draw their cells as before, and only a cell in the way is moved, to the nearest that is not. Islands with nothing in the way stay as they were.

## What other games do

- **Brogue CE** (`Architect.c`, `buildAMachine`, the `occupied` grid of "the personal space around each feature"): what is placed claims the cells round it and the next thing keeps off them. Borrowed: the raft and each carrier claim theirs.
- **Shattered Pixel Dungeon** (`levels/RegularLevel.java`, `randomDropCell`): a drop never lands on a cell that already holds a heap, a mob or the exit. Borrowed for the manual, the shrine and the people.
- **DCSS** (`items.cc`, `pickup`, `pickup_menu`): several things on one cell open a list to choose from. Rejected: our button is one press while something chases you, and a list for a boat that passes for a minute is slower than one step.
- **Don't Starve Together** (wiki, *Structures*; our note "Building placement" in `docs/REFERENCE_DST.md`): each structure claims a radius where nothing new is built. Borrowed: the radius of the raft's berth. Its action button takes the nearest thing that offers something, which is D1.

## Solo

The same with one player, offline, who has nobody to stand on the other side and find the boat for them. The tests are one player's.
