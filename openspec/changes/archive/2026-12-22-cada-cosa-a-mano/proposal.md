# cada-cosa-a-mano: the raft no longer covers the boat, and nothing covers anything else

## Why

On a reef a player stood beside the fishing boat, pressed E and read "Construir Balsa". The boat is laid on the shore water nearest the raft's site, so on nearly every island it floats beside the raft, and since the raft answers along its whole length (`lo-que-se-ve`) the raft takes the press over all of it.

Measured on 60 runs, 360 islands, trying every spot a player can stand on:

- the fishing boat could not be hailed from the beach on 26 of the 72 islands that have it, and from nowhere at all on 4;
- the dolphins could not be followed from the beach on 11 of 49;
- a balsero and their pile, a palm and a page of the manual lay under the raft's site, out of reach until it was gone;
- a heavy find and the manual's stand lay under a shrine, and a page under Ramón: gone for the whole island;
- the raft's locker opened from nowhere on 2 islands, under a sign and under a camp.

A way off the island that cannot be used is the worst of these, and nothing on the screen says why.

## What Changes

- What stands nearer wins the press. The raft still answers along its whole length, but it no longer beats what stands beside it or under its far end.
- The boat, the dolphins and every other carrier with no place of its own float three tiles or more from the raft, so no spot belongs to both.
- People, camps, signs and the domino box keep off the raft's ground and its jobs, off the carriers' shore, and off the manual, the shrine and the buried caches.
- The manual's stand and pages keep off the raft, the shrine and the heavy finds; the shrine keeps off the heavy finds.
- The raft's jobs open on a side with no palm.

## Capabilities

### Modified Requirements

- `player-movement`: "A long thing answers along its length".
- `escape-routes`: "Sightings", "A route granted by an effect".

### New Requirements

- `island-generation`: "Every thing within a hand's reach".

## Impact

- `InteractionPicker`, `IslandRoutes`, `IslandLayout.raft_berth`, `NpcKeeper.ways_take`, `ManualPuzzle`, `AnimoPlaces`, `Raft.work_offset`.
- No island changes its ground, its palms or its finds: only what is laid on top moves, and only where it was in the way. The carriers move a few tiles along the shore on nearly every island that has one.
