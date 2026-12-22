# Proposal

## Why

The 2026-12-22 art review found the fishing village half dressed:

- **Its dock is a short ladder lying on the sand** that never reaches the water. It is the lighthouse's boat ladder, borrowed.
- **Its three houses are one house three times.**
- **The wedding is five people standing on a beach**: the text speaks of a party, rum and rings of wire, and nothing of it is there. **The queue at the well has nobody's jug**, in a line whose whole point is the water.

## What Changes

- A wrecked dock runs from the sand out over the bay, more posts than planks, a tyre on its side for the boats.
- The north house is blue, with a string of fish and an oar in its shed; the south one is salmon under a roof of palm thatch, a tyre by its corner. The middle one stays green: the raft in its living room has pictures of its own.
- The wedding gets an arch of palm leaves and flowers with a string of bottle caps, a table with the cake and the rum, and a radio on a crate, where its music comes from.
- Each one in the queue has something to carry water in, a stone with a hat keeps somebody's turn at the end, and the list everybody talks about is nailed up beside the well. They go when the queue goes.

## Capabilities

### Modified Capabilities

- `art-pass`: three requirements are added; "The village's art" names the coats and the dock's own picture.

## Impact

`village_house.gd` (new), `set_piece_people.gd`, one line where the island stands its buildings, the dock's entry in `decor_art.tres`, eight pictures. A stray white pixel between the two roofs goes from the four older pictures of the house. No change to the simulation, the net or the run bot. Tests in `test_las_cosas_del_caserio.gd` (one offline player).
