## Why

The sign that says somebody is on the island (a small window with smoke and an arrow) hung from the raft arrow's band, which starts 96 px down so that a 9 px arrow clears the windows at both sides. The sign is 54 px tall. Pointing north it stood 20 px over the player's head, on the raft they were building, and it stepped aside every time they said something. Three whole runs watched on 2026-12-23 had it there on the first island each time.

## What Changes

- The sign keeps to a band of its own, which starts right under the rows at the top, so between it and the player there is room for four rows of speech and it does not move for them.
- Where a window is in that place (the meters, the friends, the libreta's card), it slides along the edge until it is clear, as it already did.

## Impact

- Spec: `ui-shell`.
- Code: `smoke_signs.gd`; `site_arrow.gd` and `teammate_pointers.gd` take the band as a value, the same as before when none is given.
- Drawing only.
